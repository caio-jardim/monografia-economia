clear all

********************************************************************************
*								MAIN PROGRAM
********************************************************************************

capture program drop main
program define main
	paths
	
	***** Build datataset local politicians
	build_amm_loc
	
	***** Clean datataset local politicians	
	clean_amm_loc
	
	***** Build dataset at the muni-year level
	build_muni_year
	
	***** Build dataset for heterogeneity analysis 
	dataset_hetero
end
	
********************************************************************************
*								SUB PROGRAMS
********************************************************************************
*------------------------------------------------------------------------------*
*								Define Path Macros
*------------------------------------------------------------------------------*
capture program drop paths
program define paths
	* Paths
	global root "XXX" // Insert here the path to the replication folder
	cd "${root}/"

end

*------------------------------------------------------------------------------*
*				Build Dataset Local Politicians
*------------------------------------------------------------------------------*
capture program drop build_amm_loc
program define build_amm_loc
	
	******** 1) Build Dataset Local Politicians
	*** Import files
	foreach year of numlist 1986/2020 {
		import delimited "data/Amministratori_comunali_31dic`year'.csv", delimiter(";") clear 
		tostring data_ballottaggio, replace
		compress
		save "data/Amministratori_comunali_31dic`year'.dta", replace
	}

	*** Append
	clear
	gen year=.
	foreach year of numlist 1986/2020 {
		append using "data/Amministratori_comunali_31dic`year'.dta"
		replace year=`year' if year==.
	}

	compress
	save "data/Amministratori_comunali_1986_2020.dta", replace
	 
	 
	keep descrizione_comune sigla_provincia istat
	duplicates drop 
	save "data/lista_comuni.dta", replace
	
	*** Erase intermediate files
	foreach year of numlist 1986/2020 {
		erase "data/Amministratori_comunali_31dic`year'.dta"
	}

	******** 2) Build Dataset Accessori

	*** Generate a xwalk between istat codes and codice catastale for the matched sample
	* Import the file containing the xwalk b/w
	import excel "data/tabella_comuni.xlsx", clear sheet("Foglio1") firstrow
	gen comune_l=lower(Denominazionecomune)
	rename CodiceISTATdelcomune istat_codice_comune
	destring istat_codice_comune, replace
	drop if istat_codice_comune==.
	keep Codice* istat_codice_comune
	duplicates drop
	save "data/tabella_comuni.dta", replace


	* import muni pairing other region
	import excel "data/Muni_Pairing_otherregion.xls", sheet("Sheet1") firstrow clear

	bys codice_comune_old: egen n_shocks_temp=total(d0)
	bys codice_comune_old (anno): gen counter=_n
	gen year_shock=anno
	rename codice_comune_old Codicecatastaledelcomune
	merge m:1 Codicecatastaledelcomune year_shock using "data/Comuni_commissariati_jan2017.dta", keepusing(year_shock)
	drop if _merge==2
	gen treated=(_merge==3)
	drop _merge
	bys strata: egen check=total(treated)
	assert check==1
	drop check year_shock
	rename Codicecatastaledelcomune codice_cat 
	rename anno year_shock
	compress
	save "data/Muni_Pairing_otherregion.dta", replace

	preserve
		keep codice_cat n_shocks_temp
		duplicates drop
		save "data/n_shocks.dta", replace
	restore

	keep codice_cat
	duplicates drop
	save "data/list_Muni_Pairing_otherregion.dta", replace


	use "data/lista_comuni.dta", clear

	merge m:1 istat_codice_comune using "data/tabella_comuni.dta", keepusing(Codicecatastaledelcomune Codicecatastaleattualedelcom)
	drop if _merge==2

	rename Codicecatastaledelcomune codice_cat
	merge m:1 codice_cat using "data/list_Muni_Pairing_otherregion.dta", gen(m_cat)
	assert m_cat!=2

	* keep only the matched sample
	keep if m_cat==3
	keep istat_ codice_cat
	duplicates drop

	compress

	save "data/xwalk_istat_codice_cat_matched sample.dta", replace

end	


*------------------------------------------------------------------------------*
*				Build Dataset Local Politicians
*------------------------------------------------------------------------------*
capture program drop clean_amm_loc
program define clean_amm_loc

	*** 1) Generate only one istat code for the whole period
	* Some muni change istat code and province throughout the period. I assign 
	*	the latest istat code and the latest province to all periods. I identify
	*	each municipality as a combination of descrizione_comune and descrizione_regione
	use "data/Amministratori_comunali_1986_2020.dta", clear
	replace descrizione_comune="VERRÈS" if istat_codice_comune==7073
	replace descrizione_comune="EMARÈSE" if istat_codice_comune==7025
	replace descrizione_comune="PETTENASCO" if istat_codice_comune==3116
	replace descrizione_comune="CERRINA MONFERRATO" if istat_codice_comune==6059
	replace descrizione_comune="SAN GIORGIO DI MANTOVA" if istat_codice_comune==20057
	replace descrizione_comune="CAMPIGLIONE-FENILE" if istat_codice_comune==1049
	replace descrizione_comune="NEGRAR" if istat_codice_comune==23052
	
	bys descrizione_comune descrizione_regione: egen max_anno=max(year)
	keep if year==max_anno
	keep codice_regione descrizione_regione codice_provincia descrizione_provincia ///
		descrizione_comune sigla_provincia istat_codice_comune
	duplicates drop
	drop if descrizione_comune=="PEDASO" & descrizione_provincia=="ASCOLI PICENO"
	save "data/codici_istat_ultimo_anno.dta", replace
		
	*** 2) Generate counter for the election
	use "data/Amministratori_comunali_1986_2020.dta", clear
	
	replace descrizione_comune="VERRÈS" if istat_codice_comune==7073
	replace descrizione_comune="EMARÈSE" if istat_codice_comune==7025
	replace descrizione_comune="PETTENASCO" if istat_codice_comune==3116
	replace descrizione_comune="CERRINA MONFERRATO" if istat_codice_comune==6059
	replace descrizione_comune="SAN GIORGIO DI MANTOVA" if istat_codice_comune==20057
	replace descrizione_comune="CAMPIGLIONE-FENILE" if istat_codice_comune==1049
	replace descrizione_comune="NEGRAR" if istat_codice_comune==23052
	
	* use the latest istat code, if multiple
	drop codice_regione codice_provincia descrizione_provincia ///
		sigla_provincia istat_codice_comune
	merge m:1 descrizione_comune descrizione_regione using "data/codici_istat_ultimo_anno.dta"	
	assert _merge==3
	drop _merge
	
	order codice_regione descrizione_regione codice_provincia descrizione_provincia sigla_provincia descrizione_comune istat_codice_comune
	
	* I keep only sindaco, vicesindaco, assessori, consiglieri
	gen to_drop=1 if substr(descrizione_carica, 1,11)=="Commissario" ///
		| substr(descrizione_carica, 1,15)=="Sub commissario" ///
		| substr(descrizione_carica, 1,10)=="Presidente" ///
		| substr(descrizione_carica, 1,14)=="Vicepresidente" ///
		| substr(descrizione_carica, 1,6)=="Delega" ///
		| substr(descrizione_carica, 1,11)=="Commissione"
	drop if to_drop==1
	
	gen anno_elez=substr(data_elezione, -4,4)
	destring anno_elez, replace
	
	keep istat_codice_comune anno_elez
	duplicates drop
	bys istat_codice_comune (anno_elez): gen counter=_n
	
	compress
	save "data/lista_comune_elezione.dta", replace
	
	xtset istat_codice_comune anno_elez
	gen anno_nextelec=anno_elez[_n+1] if istat_codice_comune==istat_codice_comune[_n+1]
	compress
	save "data/lista_comune_elezione_long.dta", replace
	
	
	*** 3) Generate clean dataset amministratori locali (only sindaco, vicesindaco, assessori e consiglieri)	
	use "data/Amministratori_comunali_1986_2020.dta", clear
	
	replace descrizione_comune="VERRÈS" if istat_codice_comune==7073
	replace descrizione_comune="EMARÈSE" if istat_codice_comune==7025
	replace descrizione_comune="PETTENASCO" if istat_codice_comune==3116
	replace descrizione_comune="CERRINA MONFERRATO" if istat_codice_comune==6059
	replace descrizione_comune="SAN GIORGIO DI MANTOVA" if istat_codice_comune==20057
	replace descrizione_comune="CAMPIGLIONE-FENILE" if istat_codice_comune==1049
	replace descrizione_comune="NEGRAR" if istat_codice_comune==23052
	
	* use the latest istat code, if multiple
	drop codice_regione codice_provincia descrizione_provincia ///
		sigla_provincia istat_codice_comune
	merge m:1 descrizione_comune descrizione_regione using "data/codici_istat_ultimo_anno.dta"	
	assert _merge==3
	drop _merge
	
	order codice_regione descrizione_regione codice_provincia descrizione_provincia sigla_provincia descrizione_comune istat_codice_comune
	
	* I keep only sindaco, vicesindaco, assessori, consiglieri
	gen to_drop=1 if substr(descrizione_carica, 1,11)=="Commissario" ///
		| substr(descrizione_carica, 1,15)=="Sub commissario" ///
		| substr(descrizione_carica, 1,10)=="Presidente" ///
		| substr(descrizione_carica, 1,14)=="Vicepresidente" ///
		| substr(descrizione_carica, 1,6)=="Delega" ///
		| substr(descrizione_carica, 1,11)=="Commissione"
	drop if to_drop==1
	drop to_drop 
	
	gen anno_elez=substr(data_elezione, -4,4)
	destring anno_elez, replace
	
	merge m:1 istat_codice_comune anno_elez using "data/lista_comune_elezione.dta"
	assert _merge==3
	drop _merge
	
	merge m:1 istat_codice_comune anno_elez counter using "data/lista_comune_elezione_long.dta"
	assert _merge==3
	drop _merge
	
	gen to_drop=1 if year<anno_elez | (year>=anno_nextelec & year!=anno_elez)
	drop if to_drop==1
	drop to_drop
	
	* Educ
	gen educ=3 if titolo_di_studio=="3^ ELEMENTARE - PROSCIOGLIMENTO"
	replace educ=5 if titolo_di_studio=="TITOLI O DIPLOMI PROFESSIONALI POST LIC.ELEMENTARE"
	replace educ=5 if titolo_di_studio=="LICENZA ELEMENTARE"
	replace educ=8 if titolo_di_studio=="LICENZA DI SCUOLA MEDIA INF. O TITOLI EQUIPOLLENTI"
	replace educ=8 if titolo_di_studio=="TITOLI O DIPLOMI PROFESSIONALI POST MEDIA INFER."
	replace educ=8 if titolo_di_studio=="LICENZA MEDIA INFERIORE"
	replace educ=13 if titolo_di_studio=="LICENZA MEDIA SUPERIORE"
	replace educ=13 if titolo_di_studio=="LICENZA DI SCUOLA MEDIA SUP. O TITOLI EQUIPOLLENTI"
	replace educ=13 if titolo_di_studio=="TITOLI O DIPLOMI PROFESSIONALI POST MEDIA SUPER."
	replace educ=15 if titolo_di_studio=="LAUREA  BREVE"
	replace educ=18 if titolo_di_studio=="LAUREA"
	replace educ=18 if titolo_di_studio=="ALTRI TITOLI  POST-LAUREA"
	replace educ=18 if titolo_di_studio=="SPECIALIZZAZIONE POST LAUREA / DOTTORATO DI RICERCA"
	replace educ=0 if titolo_di_studio=="SA LEGGERE E SCRIVERE - SENZA TITOLO DI STUDIO"
	replace educ=0 if titolo_di_studio=="NESSUN TITOLO DI STUDIO POSSEDUTO"
	
	gen educ_dg=5 if titolo_di_studio=="3^ ELEMENTARE - PROSCIOGLIMENTO"
	replace educ_dg=5 if titolo_di_studio=="TITOLI O DIPLOMI PROFESSIONALI POST LIC.ELEMENTARE"
	replace educ_dg=5 if titolo_di_studio=="LICENZA ELEMENTARE"
	replace educ_dg=8 if titolo_di_studio=="LICENZA DI SCUOLA MEDIA INF. O TITOLI EQUIPOLLENTI"
	replace educ_dg=8 if titolo_di_studio=="TITOLI O DIPLOMI PROFESSIONALI POST MEDIA INFER."
	replace educ_dg=8 if titolo_di_studio=="LICENZA MEDIA INFERIORE"
	replace educ_dg=13 if titolo_di_studio=="LICENZA MEDIA SUPERIORE"
	replace educ_dg=13 if titolo_di_studio=="LICENZA DI SCUOLA MEDIA SUP. O TITOLI EQUIPOLLENTI"
	replace educ_dg=13 if titolo_di_studio=="TITOLI O DIPLOMI PROFESSIONALI POST MEDIA SUPER."
	replace educ_dg=18 if titolo_di_studio=="LAUREA  BREVE"
	replace educ_dg=18 if titolo_di_studio=="LAUREA"
	replace educ_dg=18 if titolo_di_studio=="ALTRI TITOLI  POST-LAUREA"
	replace educ_dg=18 if titolo_di_studio=="SPECIALIZZAZIONE POST LAUREA / DOTTORATO DI RICERCA"
	replace educ_dg=0 if titolo_di_studio=="SA LEGGERE E SCRIVERE - SENZA TITOLO DI STUDIO"
	replace educ_dg=0 if titolo_di_studio=="NESSUN TITOLO DI STUDIO POSSEDUTO"
	
	gen anno_nasc=substr(data_nascita, -4,4)
	destring anno_nasc, replace
	
	gen age=year-anno_nasc
	gen male=(sesso=="M")
	
	bys istat_codice_comune anno_elez: egen partito_gov=mode(partito_lista_coalizione), minmode
	bys istat_codice_comune year: egen partito=mode(partito_lista_coalizione), minmode
	label var partito_gov "Partito Magg. del Gov."
	label var partito "Partito Magg. del Gov.-Year"
	
	** Spectrum
	replace partito=strtrim(partito)
	replace partito=upper(partito)
	replace partito_gov=strtrim(partito_gov)
	replace partito_gov=upper(partito_gov)

	gen spectrum=.
	replace spectrum=1 if substr(partito,1,3)=="PCI" | substr(partito,1,3)=="PDS" ///
		| substr(partito,1,7)=="LA RETE" | partito=="MOVIMENTO DEMOCRATICI PROGRESSISTI" ///
		| substr(partito,1,18)=="PARTITO SOCIALISTA" | substr(partito,1,3)=="PSI" ///
		| substr(partito,1,4)=="PSDI" | partito=="RIFONDAZIONE COMUNISTA" | substr(partito,1,2)=="SI" ///
		| partito=="SINISTRA"

	replace spectrum=2 if substr(partito,1,7)=="CEN-SIN" | partito=="ALLEANZA DEMOCRATICA" ///
		|substr(partito,1,11)=="DEMOCRATICI"  |partito=="CONCENTRAZIONE DEMOCRATICA REPUBBLICANA" ///
		| partito=="EMILIANO PER BARI" | partito=="DL.LA MARGHERITA" | partito=="INTESA DEMOCRATICA" ///
		| partito=="L'ULIVO" | partito=="LA MARG." | partito=="LA MARGHERITA" |	substr(partito,1,19)=="PARTITO DEMOCRATICO" ///
		| partito=="PROGRESSISTI (1994)" | substr(partito,1,3)=="SDI" | partito=="SOCIALDEMOCRAZIA" ///
		| partito=="UNIONE DEMOCRATICA"

	replace spectrum=3 if substr(partito,1,6)=="CENTRO" | substr(partito,1,10)=="A.P. UDEUR" ///
		| substr(partito,1,21)=="ALLEANZA PER L'ITALIA" | substr(partito,1,3)=="CCD" ///
		| substr(partito,1,3)=="CDU" | substr(partito,1,40)=="ASSOCIAZIONE CATTOLICA LAVORATORI ITALIA" ///
		| substr(partito,1,2)=="DC" | substr(partito,1,4)=="CEN."  | partito=="INSIEME" | partito=="NUOVO PSI" ///
		| substr(partito,1,10)=="P.POPOLARE" | substr(partito,1,8)=="PANNELLA" | substr(partito,1,3)=="PPI" ///
		| substr(partito,1,3)=="PRI" | substr(partito,1,6)=="RINNOV" | partito=="SICILIA DEMOCRATICA" ///
		| partito=="T.PDS" | substr(partito,1,7)=="U.D.EUR" | substr(partito,1,3)=="UDC" ///
		| substr(partito,1,16)=="UNIONE DI CENTRO" | partito=="CRIST.SOC."

	replace spectrum=4 if substr(partito,1,7)=="CEN-DES" | substr(partito,1,24)=="IL POPOLO DELLA LIBERTA'"  ///
		| substr(partito,1,20)=="CASA DELLE LIBERTA'" | substr(partito,1,3)=="CDL" | substr(partito,1,12)=="FORZA ITALIA" ///
		| partito=="FUTURO E LIBERTA'" | partito=="MOVIMENTO PER L'AUTONOMIA" | substr(partito,1,3)=="PDL" ///
		| substr(partito,1,3)=="PLI" | substr(partito,1,4)=="POLO" | partito=="POPOLARI"

	replace spectrum=5 if substr(partito,1,12)=="ALLEANZA NAZ" | substr(partito,1,17)=="FRATELLI D'ITALIA" | ///
		 substr(partito,1,4)=="LEGA" | partito=="CONCENTRAZIONE NAZIONALE" | partito=="MSI-DN"

	replace spectrum=6 if substr(partito,1,12)=="LISTA CIVICA" | substr(partito,1,6)=="CIVICA" ///
		| substr(partito,1,6)=="CITTA'" | substr(partito,1,5)=="LISTA" | substr(partito,1,13)=="LISTE CIVICHE" ///
		| substr(partito,1,19)=="CEN-SIN(LS.CIVICHE)" | partito=="ETEROGENEA" | partito=="FRONTE DEGLI ITALIANI" ///
		| partito=="I DEMOCRATICI" | substr(partito,1,11)=="IL MEGAFONO" | partito=="CON BIANCO" ///
		| partito=="COLORE POLITICO NON PERVENUTO" | partito=="LA SVOLTA" | partito=="UNITI" ///
		| partito=="UNITI PER CAMBIARE" | partito=="IND" | partito=="IND.SIN." |substr(partito,1,18)=="MOVIMENTO 5 STELLE"
	
	replace spectrum=8 if partito=="" 

	label define spectrum 1 "Left" 2 "Center Left" 3 "Center" 4 "Center Right" 5 "Right" 6 "Lista Civica" 8 "Missing"
	label values spectrum spectrum

	label var partito "Political Spectrum Partito Magg. Gov"

	** Spectrum gov
	gen spectrum_gov=.
	replace spectrum_gov=1 if substr(partito_gov,1,3)=="PCI" | substr(partito_gov,1,3)=="PDS" ///
		| substr(partito_gov,1,7)=="LA RETE" | partito_gov=="MOVIMENTO DEMOCRATICI PROGRESSISTI" ///
		| substr(partito_gov,1,18)=="partito_gov SOCIALISTA" | substr(partito_gov,1,3)=="PSI" ///
		| substr(partito_gov,1,4)=="PSDI" | partito_gov=="RIFONDAZIONE COMUNISTA" | substr(partito_gov,1,2)=="SI" ///
		| partito_gov=="SINISTRA"
	
	replace spectrum_gov=2 if substr(partito_gov,1,7)=="CEN-SIN" | partito_gov=="ALLEANZA DEMOCRATICA" ///
		|substr(partito_gov,1,11)=="DEMOCRATICI"  |partito_gov=="CONCENTRAZIONE DEMOCRATICA REPUBBLICANA" ///
		| partito_gov=="EMILIANO PER BARI" | partito_gov=="DL.LA MARGHERITA" | partito_gov=="INTESA DEMOCRATICA" ///
		| partito_gov=="L'ULIVO" | partito_gov=="LA MARG." | partito_gov=="LA MARGHERITA" |	substr(partito_gov,1,19)=="partito_gov DEMOCRATICO" ///
		| partito_gov=="PROGRESSISTI (1994)" | substr(partito_gov,1,3)=="SDI" | partito_gov=="SOCIALDEMOCRAZIA" ///
		| partito_gov=="UNIONE DEMOCRATICA"
	
	replace spectrum_gov=3 if substr(partito_gov,1,6)=="CENTRO" | substr(partito_gov,1,10)=="A.P. UDEUR" ///
		| substr(partito_gov,1,21)=="ALLEANZA PER L'ITALIA" | substr(partito_gov,1,3)=="CCD" ///
		| substr(partito_gov,1,3)=="CDU" | substr(partito_gov,1,40)=="ASSOCIAZIONE CATTOLICA LAVORATORI ITALIA" ///
		| substr(partito_gov,1,2)=="DC" | substr(partito_gov,1,4)=="CEN."  | partito_gov=="INSIEME" | partito_gov=="NUOVO PSI" ///
		| substr(partito_gov,1,10)=="P.POPOLARE" | substr(partito_gov,1,8)=="PANNELLA" | substr(partito_gov,1,3)=="PPI" ///
		| substr(partito_gov,1,3)=="PRI" | substr(partito_gov,1,6)=="RINNOV" | partito_gov=="SICILIA DEMOCRATICA" ///
		| partito_gov=="T.PDS" | substr(partito_gov,1,7)=="U.D.EUR" | substr(partito_gov,1,3)=="UDC" ///
		| substr(partito_gov,1,16)=="UNIONE DI CENTRO" | partito_gov=="CRIST.SOC."
	
	replace spectrum_gov=4 if substr(partito_gov,1,7)=="CEN-DES" | substr(partito_gov,1,24)=="IL POPOLO DELLA LIBERTA'"  ///
		| substr(partito_gov,1,20)=="CASA DELLE LIBERTA'" | substr(partito_gov,1,3)=="CDL" | substr(partito_gov,1,12)=="FORZA ITALIA" ///
		| partito_gov=="FUTURO E LIBERTA'" | partito_gov=="MOVIMENTO PER L'AUTONOMIA" | substr(partito_gov,1,3)=="PDL" ///
		| substr(partito_gov,1,3)=="PLI" | substr(partito_gov,1,4)=="POLO" | partito_gov=="POPOLARI"
	
	replace spectrum_gov=5 if substr(partito_gov,1,12)=="ALLEANZA NAZ" | substr(partito_gov,1,17)=="FRATELLI D'ITALIA" | ///
		 substr(partito_gov,1,4)=="LEGA" | partito_gov=="CONCENTRAZIONE NAZIONALE" | partito_gov=="MSI-DN"
	
	replace spectrum_gov=6 if substr(partito_gov,1,12)=="LISTA CIVICA" | substr(partito_gov,1,6)=="CIVICA" ///
		| substr(partito_gov,1,6)=="CITTA'" | substr(partito_gov,1,5)=="LISTA" | substr(partito_gov,1,13)=="LISTE CIVICHE" ///
		| substr(partito_gov,1,19)=="CEN-SIN(LS.CIVICHE)" | partito_gov=="ETEROGENEA" | partito_gov=="FRONTE DEGLI ITALIANI" ///
		| partito_gov=="I DEMOCRATICI" | substr(partito_gov,1,11)=="IL MEGAFONO" | partito_gov=="CON BIANCO" ///
		| partito_gov=="COLORE POLITICO NON PERVENUTO" | partito_gov=="LA SVOLTA" | partito_gov=="UNITI" ///
		| partito_gov=="UNITI PER CAMBIARE" | partito_gov=="IND" | partito_gov=="IND.SIN." |substr(partito_gov,1,18)=="MOVIMENTO 5 STELLE"
	
	replace spectrum_gov=8 if partito_gov=="" 

	label define spectrum_gov 1 "Left" 2 "Center Left" 3 "Center" 4 "Center Right" 5 "Right" 6 "Lista Civica" 8 "Missing"
	label values spectrum_gov spectrum_gov

	label var spectrum_gov "Political Spectrum Partito Magg. Gov-Year"

	compress
	recast str202 cognome
	
	save "data/Amministratori_comunali_1986_2020_clean.dta", replace

end	

*------------------------------------------------------------------------------*
*				Build Muni - Year data
*------------------------------------------------------------------------------*
capture program drop build_muni_year
program define build_muni_year
	
	***** 1) GENERATE THE SHARE OF POLITICIANS THAT WERE IN A GOVERNMENT BUT NOT IN THE
	*			PREVIOUS GOVERNMENT
	
	** Generate share of politicians not in prev gov
	use "data/Amministratori_comunali_1986_2020_clean.dta", clear

	sum counter
	local max_counter=`r(max)'
	di "`max_counter'"

	foreach counter of numlist 1 {
		preserve
			di "counter **`counter'**"
			keep if counter==`counter'
			keep istat_codice_comune year nome cognome counter anno_elez
			duplicates drop
			gen n_gov=1
			keep if counter==`counter'
			duplicates tag istat_codice_comune year nome cognome, gen(tag1)
			assert tag==0
			collapse (sum) n_gov, by(istat_codice_comune year anno_elez counter)
			compress
			save "data/counter`counter'_year.dta", replace
		restore
	}
	
	foreach counter of numlist 2/`max_counter' {
		* generate the list of names of politicians in the previous government
		preserve
			local counter_m1=`counter'-1
			di "counter **`counter'** and counter minus 1 **`counter_m1'**"
			keep if counter==`counter_m1'
			keep istat_codice_comune nome cognome 
			duplicates drop
			compress
			save "data/temp_names_previous_gov.dta", replace
		restore
		
		preserve
			keep if counter==`counter'
			keep istat_codice_comune year nome cognome counter anno_elez
			duplicates drop	
			merge m:1 istat_codice_comune nome cognome using "data/temp_names_previous_gov.dta"
			drop if _merge==2 // drop politicians in previous gov only
			gen not_prev_gov=1 if _merge==1 // politicians not in the previous gov
			gen n_gov=1
			collapse (sum) n_gov not_prev_gov, by(istat_codice_comune year anno_elez counter)
			compress
			save "data/counter`counter'_year.dta", replace
		restore
	}
	
	** Append small datasets
	clear
	foreach counter of numlist 1/`max_counter' {
		append using "data/counter`counter'_year.dta"
		
	}
	* checks
	xtset istat_codice_comune year
	assert n_gov!=.
	
	compress
	save "data/counter_all_year.dta", replace
	

	***** 2) GENERATE THE SHARE OF FIRST TIME POLITICIANS (POLITICIANS THAT WERE 
	*			IN A GOVERNMENT BUT NOT IN ANY PREVIOUS GOVERNMENT) 
	
	** Generate share of first time politicians
	use "data/Amministratori_comunali_1986_2020_clean.dta", clear
	
	sum counter
	local max_counter=`r(max)'
	di "`max_counter'"
	
	foreach counter of numlist 2/`max_counter' {
		* generate the list of names of politicians in all previous government
		preserve
			di "counter **`counter'**"
			keep if counter<`counter'
			keep istat_codice_comune nome cognome 
			duplicates drop
			compress
			save "data/temp_names_allprevious_gov.dta", replace
		restore
		
		preserve
			keep if counter==`counter'
			keep istat_codice_comune year nome cognome counter anno_elez
			duplicates drop	
			merge m:1 istat_codice_comune nome cognome using "data/temp_names_allprevious_gov.dta"
			drop if _merge==2 // drop politicians in previous gov only
			gen firsttime=1 if _merge==1 // politicians not in any of the previous gov
			collapse (sum) firsttime, by(istat_codice_comune year anno_elez counter)
			compress
			save "data/counter_first`counter'_year.dta", replace
		restore
	}
	
	** Append small datasets
	clear
	foreach counter of numlist 2/`max_counter' {
		append using "data/counter_first`counter'_year.dta"
		
	}
	
	xtset istat_codice_comune year
	
	compress
	save "data/counter_firsttime_all_year.dta", replace
	
	
	***** 3) MERGE ALL DATASETS
	***** 3.1 Generate muni-year dataset
	use "data/Amministratori_comunali_1986_2020_clean.dta", clear

	collapse (mean) male educ* age (first) partito partito_gov spectrum* , by(codice_regione descrizione_regione codice_provincia descrizione_provincia istat_codice_comune descrizione_comune sigla_provincia istat_codice_comune year anno_elez counter)
	
	merge 1:1 istat_codice_comune year using "data/counter_all_year.dta"
	assert _merge==3 
	drop _merge
	
	merge 1:1 istat_codice_comune year using "data/counter_firsttime_all_year.dta"
	assert _merge==1 if counter==1 
	assert _merge!=2
	drop _merge
	
	gen sh_not_prev_gov=not_prev_gov/n_gov
	gen sh_firsttime=firsttime/n_gov
	
	assert sh_firsttime<=sh_not_prev_gov
	assert firsttime==. if not_prev_gov==.
	assert not_prev_gov==. if firsttime==.
	
	label var n_gov "N members of gov"
	label var not_prev_gov "N members not in the previous gov"
	label var sh_not_prev_gov "Share of members not in the previous gov"
	label var sh_firsttime "Share of first-time politicians"
	label var male "Share of Male Politicians"
	label var firsttime "N of first-time politicians"
	label var educ "Education"
	label var educ_dg "Education (Daniele and Geys, 2015)"
	label var age "Age"
	
	gen left=(spectrum==1| spectrum==2)
	gen center=(spectrum==3)
	gen right=(spectrum==4| spectrum==5)
	gen lista_civica=(spectrum==6)
	label var left "Left"
	label var right "Right"
	label var center "Center"
	label var lista_civica "Lista Civica"
	
	cap label values spectrum spectrum
	cap label values spectrum_gov spectrum_gov
	
	compress
	save "data/Governi_1986_2020_muni_year.dta", replace
	
	***** 3.2 Generate muni-year dataset for matched sample CCDs for Mafia
	use "data/Governi_1986_2020_muni_year.dta", clear
	sum year
	local min_year=`r(min)'
	local max_year=`r(max)'
	local n_year= `max_year' - `min_year' +1
	di "`n_year'"
	keep codice_regione descrizione_regione codice_provincia descrizione_provincia sigla_provincia descrizione_comune istat_codice_comune
	duplicates drop
	bys istat (descrizione_regione descrizione_comune): gen num=_n
	assert num==1 | num==2
	keep if num==1
	drop num
	
	expand `n_year'
	bys istat_codice_comune: gen obs=_n
	gen year=1985+obs
	
	merge 1:1 istat_codice_comune year using "data/Governi_1986_2020_muni_year.dta"
	assert _merge!=2
	drop _merge
	
	rename counter order_elez
	
	xtset istat_codice_comune year
	
	replace istat_codice_comune=96011 if istat_codice_comune==96086
	merge m:1 istat_codice_comune using "data/xwalk_istat_codice_cat_matched sample.dta"
	assert _merge!=2

	keep if _merge==3
	drop _merge
	
	xtset
	gen obs_id=_n

	merge m:1 codice_cat using "data/n_shocks.dta"
	assert _merge!=2
	drop _merge

	expand n_shocks_temp

	bys obs_id year: gen counter=_n

	merge m:1 codice_cat counter using "data/Muni_Pairing_otherregion.dta"
	assert _merge==3
	drop _merge
		
	egen codice_comune_new=group(istat_codice_comune counter)
	xtset codice_comune_new year
	
	drop d0
	gen d0=1 if year==year_shock
	bys codice_comune_new: egen aa=total(d0)
	assert aa==1
	drop aa
	
	gen event_time=0 if d0==1
	foreach y of numlist 1/`n_year' {
		replace event_time=-(`y') if F`y'.d0==1
		replace event_time=(`y') if L`y'.d0==1
	}
	
	local var_list educ educ_dg male age n_gov not_prev_gov firsttime sh_not_prev_gov sh_firsttime
	foreach y of local var_list {
		replace `y'=. if treated==1 & (event_time==0 | event_time==1)
	}
	
	save "data/Governi_1986_2020_muni_year_matched.dta", replace
	
	* Final Dataset Baseline Sample
	use "data/Governi_1986_2020_muni_year_matched.dta", clear
	
	label var educ_dg "Education"
	
	gen anno=year	

	replace d0=0 if d0==.
	xtset
	* Generate leads and lags of d0
	foreach num of numlist 1/34 {
		gen dm`num'=F`num'.d0
		replace dm`num'=0 if dm`num'==.
		gen dp`num'=L`num'.d0
		replace dp`num'=0 if dp`num'==.
	}
	
	* Bin up end points	
	foreach num of numlist 10/34 {
		replace dp10=1 if dp`num'==1
	}

	foreach num of numlist 5/34 {
		replace dm5=1 if dm`num'==1
	}
	
	* Generate leads and lags of d0_T 
	gen d0_T=d0*treated
	foreach num of numlist 1/34 {
		gen dm`num'_T=dm`num'* treated
		gen dp`num'_T=dp`num'* treated
	}
	
	gen dummy_pre=(event_time<0)
	gen dummy_pre_T=dummy_pre*treated
	
	gen dummy_post=(event_time>=0)
	gen dummy_post_T=dummy_post*treated	
	
	save "data/Baseline_politicians.dta", replace
	
	***** 3.3 Generate muni-year dataset for matched sample CCDs unrelated to Mafia
	
	* Import list of CCDs unrelated to Mafia
	use "data/sc1990-2015_comm.dta", clear
	drop if Codicecatastaledelcomune==""
	
	keep Codicecatastaledelcomune year
	duplicates drop 
	
	save "data/2015_comm_short.dta", replace
	
	* Import list of CCDs unrelated to Mafia
	import excel "data/Muni_Pairing_otherregion_comm.xls", sheet("Sheet1") firstrow clear
	
	bys codice_comune_old: egen n_shocks_temp=total(d0)
	bys codice_comune_old (anno): gen counter=_n
	
	rename codice_comune_old Codicecatastaledelcomune
	rename anno year
	
	merge m:1 Codicecatastaledelcomune year using "data/2015_comm_short.dta", gen(m1)
	drop if m1==2
	gen treated=(m1==3)
	drop m1
	
	* check
	bys strata: egen aa=total(treated)
	assert aa==1
	drop aa
	
	rename year anno
	
	merge m:1 Codicecatastaledelcomune using "data/tabella_comuni.dta"
	assert _merge!=1
	keep if _merge==3
	drop _merge	
	
	rename anno year_shock
	compress
	save "data/Muni_Pairing_otherregion_comm.dta", replace
	
	preserve
		keep istat_codice_comune n_shocks_temp
		duplicates drop
		save "data/n_shocks_comm.dta", replace
	restore
	
	* Build
	use "data/Governi_1986_2020_muni_year.dta", clear
	sum year
	local min_year=`r(min)'
	local max_year=`r(max)'
	local n_year= `max_year' - `min_year' +1
	di "`n_year'"
	keep codice_regione descrizione_regione codice_provincia descrizione_provincia sigla_provincia descrizione_comune istat_codice_comune
	duplicates drop
	bys istat (descrizione_regione descrizione_comune): gen num=_n
	assert num==1 | num==2
	keep if num==1
	drop num
	
	expand `n_year'
	bys istat_codice_comune: gen obs=_n
	gen year=1985+obs
	
	merge 1:1 istat_codice_comune year using "data/Governi_1986_2020_muni_year.dta"
	assert _merge!=2
	drop _merge
	
	rename counter order_elez
	
	xtset istat_codice_comune year
	tsfill , full
	
	replace istat_codice_comune=96029 if istat_codice_comune==96085
	replace istat_codice_comune=97080 if istat_codice_comune==16215
	
	xtset
	gen obs_id=_n

	merge m:1 istat_codice_comune using "data/n_shocks_comm.dta"
	assert _merge!=2
	drop _merge

	expand n_shocks_temp

	bys obs_id year: gen counter=_n

	merge m:1 istat_codice_comune counter using "data/Muni_Pairing_otherregion_comm.dta"
	assert _merge!=2
	keep if _merge==3
	drop _merge
		
	egen codice_comune_new=group(istat_codice_comune counter)
	xtset codice_comune_new year
	
	drop d0
	gen d0=1 if year==year_shock
	bys codice_comune_new: egen aa=total(d0)
	assert aa==1
	drop aa
	
	gen event_time=0 if d0==1
	foreach y of numlist 1/`n_year' {
		replace event_time=-(`y') if F`y'.d0==1
		replace event_time=(`y') if L`y'.d0==1
	}
	
	local var_list educ educ_dg male age n_gov not_prev_gov firsttime sh_not_prev_gov sh_firsttime
	foreach y of local var_list {
		replace `y'=. if treated==1 & (event_time==0 | event_time==1)
	}
	
	save "data/Governi_1986_2020_muni_year_matched_comm.dta", replace
	
	* Final Dataset Mafia-Unrelated CCDs
	
	use "data/Governi_1986_2020_muni_year_matched_comm.dta", clear
	
	label var educ_dg "Education"
	
	gen anno=year

	replace d0=0 if d0==.
	xtset
	* Generate leads and lags of d0
	foreach num of numlist 1/34 {
		gen dm`num'=F`num'.d0
		replace dm`num'=0 if dm`num'==.
		gen dp`num'=L`num'.d0
		replace dp`num'=0 if dp`num'==.
	}
	
	* Bin up end points	
	foreach num of numlist 10/34 {
		replace dp10=1 if dp`num'==1
	}

	foreach num of numlist 5/34 {
		replace dm5=1 if dm`num'==1
	}
	
	* Generate leads and lags of d0_T
	gen d0_T=d0*treated
	foreach num of numlist 1/34 {
		gen dm`num'_T=dm`num'* treated
		gen dp`num'_T=dp`num'* treated
	}
	
	gen dummy_pre=(event_time<0)
	gen dummy_pre_T=dummy_pre*treated
	
	gen dummy_post=(event_time>=0)
	gen dummy_post_T=dummy_post*treated
	
	save "data/Mafia_Unrelated_CCDs_politicians.dta", replace
	
	******* erase intermediate files
	
	foreach counter of numlist 2/9 {
		erase "data/counter`counter'_year.dta"
		
	}
	
	foreach counter of numlist 2/9 {
		erase "data/counter_first`counter'_year.dta"
		
	}
	erase "data/counter_all_year.dta"
	erase "data/counter_firsttime_all_year.dta"
	erase "data/codici_istat_ultimo_anno.dta"
	erase "data/temp_names_previous_gov.dta"
	erase "data/temp_names_allprevious_gov.dta"
	
end

*------------------------------------------------------------------------------*
*				Dataset for Heterogeneity Analysis
*------------------------------------------------------------------------------*
capture program drop dataset_hetero
program define dataset_hetero
	
	***** Generate share of politicians not in prev gov
	use "data/Amministratori_comunali_1986_2020_clean.dta", clear
	
	sum counter
	local max_counter=`r(max)'
	di "`max_counter'"

	foreach counter of numlist 1 {
		preserve
			di "counter **`counter'**"
			keep if counter==`counter'
			keep istat_codice_comune anno_elez nome cognome counter 
			duplicates drop
			gen n_gov=1
			keep if counter==`counter'
			collapse (sum) n_gov, by(istat_codice_comune anno_elez)
			compress
			save "data/counter`counter'.dta", replace
		restore
	}
	
	foreach counter of numlist 2/`max_counter' {
		preserve
			local counter_m1=`counter'-1
			di "counter **`counter'** and counter minus 1 **`counter_m1'**"
			keep if counter==`counter' | counter==`counter_m1'
			keep istat_codice_comune anno_elez nome cognome counter 
			duplicates drop
			duplicates tag istat_codice_comune nome cognome, gen(tag) 
			assert tag==1 | tag ==0
			gen not_prev_gov=1 if tag==0 & counter==`counter'
			gen n_gov=1
			keep if counter==`counter'
			collapse (sum) n_gov not_prev_gov, by(istat_codice_comune anno_elez)
			compress
			save "data/counter`counter'.dta", replace
		restore
	}
	
	** Append small datasets
	clear
	foreach counter of numlist 1/`max_counter' {
		append using "data/counter`counter'.dta"
		
	}
	compress
	save "data/counter_all.dta", replace

	***** Generate share of first time politicians
	use "data/Amministratori_comunali_1986_2020_clean.dta", clear
	
	sum counter
	local max_counter=`r(max)'
	di "`max_counter'"

	foreach counter of numlist 2/`max_counter' {
		preserve
			di "counter **`counter'**"
			keep if counter<=`counter'
			keep istat_codice_comune anno_elez nome cognome counter 
			duplicates drop
			duplicates tag istat_codice_comune nome cognome, gen(tag) 
			gen firsttime=1 if tag==0 & counter==`counter'
			keep if counter==`counter'
			collapse (sum) firsttime, by(istat_codice_comune anno_elez)
			compress
			save "data/counter_first`counter'.dta", replace
		restore
	}
	
	** Append small datasets
	clear
	foreach counter of numlist 2/`max_counter' {
		append using "data/counter_first`counter'.dta"
		
	}
	compress
	save "data/counter_firsttime_all.dta", replace
	
	***** Build Governi_1986_2020.dta
	use "data/Amministratori_comunali_1986_2020_clean.dta", clear
	
	collapse (mean) male educ* age (first) partito partito_gov spectrum*, by(codice_regione descrizione_regione codice_provincia descrizione_provincia istat_codice_comune descrizione_comune sigla_provincia istat_codice_comune anno_elez counter)
	
	merge 1:1 istat_codice_comune anno_elez using "data/counter_all.dta"
	assert _merge==3 
	drop _merge
	
	merge 1:1 istat_codice_comune anno_elez using "data/counter_firsttime_all.dta"
	assert _merge==1 if counter==1 
	assert _merge!=2
	drop _merge
	
	gen sh_not_prev_gov=not_prev_gov/n_gov
	gen sh_firsttime=firsttime/n_gov
	
	assert sh_firsttime<=sh_not_prev_gov
	
	label var n_gov "N members of gov"
	label var not_prev_gov "N members not in the previous gov"
	label var sh_not_prev_gov "Share of members not in the previous gov"
	label var sh_firsttime "Share of first-time politicians"	
	
	label values spectrum_gov spectrum_gov
	label values spectrum spectrum	

	compress
	save "data/Governi_1986_2020.dta", replace
	
	***** Build dataset containing variables for heterogeneity analysis
	use "data/Governi_1986_2020.dta", clear
	
	sum anno_elez
	local min_year=`r(min)'
	local max_year=`r(max)'
	local n_year= `max_year' - `min_year' +1
	di "`n_year'"
	keep codice_regione descrizione_regione codice_provincia descrizione_provincia sigla_provincia descrizione_comune istat_codice_comune
	duplicates drop
	bys istat (descrizione_regione descrizione_comune): gen num=_n
	assert num==1 | num==2
	keep if num==1
	drop num
	
	expand `n_year'
	bys istat_codice_comune: gen obs=_n
	gen anno_elez=1981+obs
	
	merge 1:1 istat_codice_comune anno_elez using "data/Governi_1986_2020.dta"
	assert _merge!=2
	keep if _merge==3	
	drop _merge
	
	rename counter order_elez
	
	xtset istat_codice_comune anno_elez
	tsfill
	gen year=anno_elez
	
	replace istat_codice_comune=96011 if istat_codice_comune==96086
	merge m:1 istat_codice_comune using "data/xwalk_istat_codice_cat_matched sample.dta"
	assert _merge!=2

	keep if _merge==3
	drop _merge
	
	xtset
	gen obs_id=_n

	merge m:1 codice_cat using "data/n_shocks.dta"
	assert _merge!=2
	drop _merge

	expand n_shocks_temp

	bys obs_id year: gen counter=_n

	merge m:1 codice_cat counter using "data/Muni_Pairing_otherregion.dta"
	assert _merge==3
	drop _merge
	
	drop if descrizione_regione=="" & year!=year_shock
	
	* Indicator for the Gov before the CCD
	sort codice_cat counter year
	gen gov_beforeCCD=1 if year_shock==year & descrizione_regione!=""
	sort codice_cat counter year
	replace gov_beforeCCD=1 if year[_n+1]==year_shock[_n+1] & gov_beforeCCD[_n+1]==. ///
		& year[_n+1]!=. & descrizione_comune[_n+1]==""
	label var gov_beforeCCD "Indicator Gov. before CCD"
	
	* Each muni has a government before CCD
	bys codice_cat counter: egen aa=total(gov_beforeCCD)
	assert aa==1
	drop aa
	
	* Indicator for the Gov after CCD
	sort codice_cat counter year
	gen gov_afterCCD=1 if year[_n-1]==year_shock[_n-1] & year[_n-1]!=. & descrizione_comune[_n-1]==""
	replace gov_afterCCD=1 if year[_n-1]==year_shock[_n-1] & year[_n-1]!=. & descrizione_comune[_n-1]==descrizione_comune
	
	* Each muni has a government after CCD
	bys codice_cat counter: egen aa=total(gov_afterCCD) 
	assert aa==1 | aa==0
	assert (year_shock==2016 | year_shock==2015) if aa==0
	
	
	replace gov_afterCCD=1 if aa==0 & gov_beforeCCD==1
	bys codice_cat counter: egen bb=total(gov_afterCCD)
	assert bb==1
	drop aa bb
	
	foreach var of varlist sh_not_prev_gov {
		gen `var'_T_pre_temp=`var' if treated==1 & gov_beforeCCD==1
		gen `var'_T_post_temp=`var' if treated==1 & gov_afterCCD==1
		
		bys strata: egen `var'_T_pre=mean(`var'_T_pre_temp)
		bys strata: egen `var'_T_post=mean(`var'_T_post_temp)
		
		* Variable for heterogeneity analysis
		gen h_`var'_1=(`var'_T_post-`var'_T_pre) 
		
		drop *_*_pre_temp *_*_post_temp
	}
	
	* Keep only the variables for heterogeneity
	keep year_shock codice_cat strata h_* 
	duplicates drop
	
	compress
	save "data/variables_for_heterogeneity.dta", replace
	
	******* erase intermediate files
	
	foreach counter of numlist 2/9 {
		erase "data/counter`counter'.dta"
		
	}
	
	foreach counter of numlist 2/9 {
		erase "data/counter_first`counter'.dta"
		
	}
	erase "data/counter_all.dta"
	erase "data/counter_firsttime_all.dta"
	
	
end	
	
********************************************************************************
*				RUN MAIN PROGRAM
********************************************************************************
main
exit
