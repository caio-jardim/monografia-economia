
clear all
set seed 1234

********************************************************************************
*								MAIN PROGRAM
********************************************************************************

capture program drop main
program define main
	
	***** Build main municipality-year datset 
	*	this program builds the main data in three steps
	*		- 1983-2004
	*		- 2005-2015
	*		- 2016-2017
	build_az_year
	
	***** Build additional variables at the municipality level
	build_az_year_addendum
	
	***** Aggregate all the datasets into one dataset the municipality level
	build_muni_level
	
	*** Import public procuremnt at INPS 
	import_public_procurement
	
end
	
********************************************************************************
*								SUB PROGRAMS
********************************************************************************

*------------------------------------------------------------------------------*
*							 BUILD FIRM-YEAR PANEL
*------------------------------------------------------------------------------*

capture program drop build_az_year
program define build_az_year

	/*
	This program creates an aziende-anno panel datasets and it is made up of the 
		following sections
		1) DEFINE LOCALS
		2) BUILD SMALL DATASETS
		3) BUILD FIRM-YEAR PANEL 2005-2015
		4) BUILD FIRM-YEAR PANEL 1983-2004
		5) BUILD FIRM-YEAR PANEL 2016-2017
	*/


	*							1) DEFINE GLOBALS
	clear all

	global original_dataset "data\visitinps_aziende_annuali_27_07_2016.dta"
	global original_dataset_ante2005 "data\visitinps_aziende_annuali_ante_2005.dta"

	cd "data"

	
	*							2) BUILD SMALL DATASETS
	* Crosswalk province-regions
	clear
	use "data\listacomuni.dta", clear
	keep provincia regione
	duplicates drop
	compress
	save "data\province_region.dta", replace

	** Tabella Comuni
	clear
	tempfile o
	save `o', emptyok
	
	import excel "data\tabella_comuni.xlsx", sheet("Comuni italiani") firstrow clear
	keep Denominazionecomune Sigladellaprovincia ///
		Flagcambioprovincia Flagaccorpamento Codicecatastaleattualedelcom ///
		Denominazioneattualedelcomune Sigladellaprovinciaprecedente
	rename Denominazionecomune dencomune_old
	rename Sigladellaprovincia prov_sigla
	rename Codicecatastaleattualedelcom codice_comune
	rename Denominazioneattualedelcomune dencomune
	rename Sigladellaprovinciaprecedente prov_sigla_old
	order *, alpha
	duplicates drop
	save `o', replace
	
	** COMUNI COMMISSARIATI
	clear
	tempfile c
	save `c', emptyok

	clear
	tempfile a
	save `a', emptyok
	use "data\Comuni_commissariati_jan2017.dta", clear
	keep if shock_b==1
	keep year_shock Codicecatastaleattualedelcom shock_b
	duplicates tag Codicecatastaleattualedelcom, gen(n_shocks)
	replace n_shocks=n_shocks+1
	label var n_shocks "# of shocks per municipality"
	save `a', replace
	
	** ID WHICH GOT REASSIGNED (ARZANO INPS SHUT DOWN DUE TO MAFIA INFILTRATION)
	import delimited "data\visitinps_LISTA_vecchie_e_nuove_matricole.csv", ///
		delimiter(comma, collapse) clear
	sort id_azienda_old id_impresa_old
	gen n=_n
	duplicates tag id_azienda_new, gen(tag1)
	bys id_azienda_new: egen min=min(n)
	drop if min==n & tag1==1
	drop n tag1 min
	
	compress	
	save "data\visitinps_LISTA_vecchie_e_nuove_matricole.dta", replace
	
	
	**** GENERATE MATRICOLA MADRE Ale
	** 
	* 1st step: get the list of id_azienda
	use "data/temp2_2005_2015_ale.dta",  clear
	drop ateco_91 csc
	append using "data/temp2_1983_2004_ale.dta"
	keep if _merge==3
	drop ateco_91 csc

	* 2nd step: Select only one id_azienda for each codice fiscale, and I am picking
	*	the one with more employees
	collapse dipendenti, by(id_impresa id_azienda id_azienda_madre)

	replace dipendenti=int(dipendenti)

	bys id_impresa: egen max_dip=max(dip)

	gen id_azienda_madre_ale=id_azienda if dipendenti==max_dip

	keep if id_azienda_madre_ale!=.

	* There are still some duplicates, do I choose one at random
	duplicates tag id_impresa, gen(t1)
	set seed 1234
	gen u=runiform() if t1>0
	bys id_impresa: egen max_u=max(u)
	drop if t1>0 & max_u!=u

	duplicates tag id_impresa, gen(t2)
	assert t2==0
	drop t1 t2

	gen cf=id_impresa

	keep id_azienda
	compress
	save "data/id_azienda_madre_ale.dta", replace
	
	*					3) BUILD FIRM-YEAR PANEL 2005-2015

	**** This is dataset with the unique ids for the 2005-2015 period
	use "$original_dataset", clear
	
	keep id_azienda codice_comune
	drop if codice_comune=="    "
	duplicates drop
	gen r=runiform()
	gen u=runiform()
	gen pc=floor(u*100)
	save "data\visitinps_aziende_annuali_id_2005_2015.dta", replace

	clear
	set seed 12345

	foreach p_num of numlist 0(1)99 {

		clear
		di "Loop: `p_num'"
		tempfile t_`p_num'
		save `t_`p_num'', emptyok
		use "data\visitinps_aziende_annuali_id_2005_2015.dta", clear
		
		keep if pc==`p_num'
		
		expand 33
		bys id_azienda: gen obs=_n
		gen anno=obs+1982
		drop obs
		
		** Merge with comuni commissariati
		gen year_shock=anno
		gen Codicecatastaleattualedelcom=codice_comune
		merge m:1 year_shock Codicecatastaleattualedelcom using `a'
		drop if _merge==2
		drop _merge

		* I am working on the data till 2015 included
		drop if anno>=2016
 
		xtset id_azienda anno
		rename shock_b d0
		replace d0=0 if d0==.
		bys id_azienda: egen treated_agg=total(d0)
		gen treated=(treated_agg>0)
		foreach num of numlist 1/33 {
		gen dm`num'=F`num'.d0
		replace dm`num'=0 if dm`num'==.
		gen dp`num'=L`num'.d0
		replace dp`num'=0 if dp`num'==.
		}
		
		gen dt0=d0 if treated==1
		foreach num of numlist 1/33 {
		gen dtm`num'=F`num'.dt0 if treated==1
		replace dtm`num'=0 if dtm`num'==. & treated==1
		gen dtp`num'=L`num'.dt0 if treated==1
		replace dtp`num'=0 if dtp`num'==. & treated==1
		}
		
		di "Merge: `p_num'"
		merge 1:1 id_azienda anno using "$original_dataset", gen(merge1)
		drop if merge1==2
		
		save `t_`p_num'', replace
		di "Dataset: `t_`p_num''"
	}

	*** Append
	clear
	use `t_0'
	foreach p_num of numlist 1(1)99 {
		append using `t_`p_num''

	}

	compress
	save "data/balanced_panel_shocks_2005_2015.dta", replace

	clear
	use "data/balanced_panel_shocks_2005_2015.dta", clear

	drop if merge1==1
	drop r u pc merge1 year_shock Codicecatastaleattualedelcom

	tostring data_costituzione, replace
	tostring data_cessazione, replace
	gen anno_costituzione=substr(data_costituzione, 1, 4)
	gen anno_cessazione=substr(data_cessazione, 1, 4)
	destring anno_cessazione, replace
	destring anno_costituzione, replace
	gen birth=1 if anno==anno_costituzione
	gen death=1 if anno==anno_cessazione
	
	drop if anno_costituzione>anno_cessazione

	save "data/temp1_2005_2015_ale.dta", replace

	egen id_collapse=group(codice_comune anno)

	gen f=1 if tipo_codice=="F"
	gen g=1 if tipo_codice=="G"

	** Constructing Event study dummies for collapse
	local variables "dm33 dm32 dm31 dm30 dm29 dm28 dm27 dm26 dm25 dm24 dm23 dm22 dm21 dm20 dm19 dm18 dm17 dm16 dm15 dm14 dm13 dm12 dm11 dm10 dm9 dm8 dm7 dm6 dm5 dm4 dm3 dm2 dm1 d0 dp1 dp2 dp3 dp4 dp5 dp6 dp7 dp8 dp9 dp10 dp11 dp12 dp13 dp14 dp15 dp16 dp17 dp18 dp19 dp20 dp21 dp22 dp23 dp24 dp25 dtm25 dtm24 dtm23 dtm22 dtm21 dtm20 dtm19 dtm18 dtm17 dtm16 dtm15 dtm14 dtm13 dtm12 dtm11 dtm10 dtm9 dtm8 dtm7 dtm6 dtm5 dtm4 dtm3 dtm2 dtm1 dt0 dtp1 dtp2 dtp3 dtp4 dtp5 dtp6 dtp7 dtp8 dtp9 dtp10 dtp11 dtp12 dtp13 dtp14 dtp15 dtp16 dtp17 dtp18 dtp19 dtp20 dtp21 dtp22 dtp23 dtp24 dtp25 treated n_shocks dp26 dp27 dp28 dp29 dp30 dp31 dp32 dp33 dtm32 dtm33 dtm31 dtm30 dtm29 dtm28 dtm27 dtm26 dtp26 dtp27 dtp28 dtp29 dtp30 dtp31 dtp32 dtp33 "
	foreach var of local variables {
		bys id_collapse: egen `var'_c=mean(`var')
	}	

	* Check
		foreach num of numlist 1/33 {
		assert dm`num'_c==0 |  dm`num'_c==1 
		assert dp`num'_c==0 |  dp`num'_c==1 
		}
		
		foreach num of numlist 1/33 {
		assert dm`num'_c==0 if treated_c==0
		assert dp`num'_c==0 if treated_c==0
		}
		
		foreach num of numlist 1/33 {
		assert dtm`num'_c==0 |  dtm`num'_c==1 |  dtm`num'_c==.
		assert dtp`num'_c==0 |  dtp`num'_c==1 |  dtp`num'_c==. 
		}

	* Merge with Anagrafica Aziende
	merge m:1 id_azienda id_impresa data_costituzione using "data\visitinps_anagrafica_aziende.dta" , ///
		keepusing(forma_giuridica id_azienda_madre tipo_cessazione data_riattivazione cap comune)

	save "data/temp2_2005_2015_ale.dta", replace 
	keep if _merge==3 
	
	merge m:1 id_azienda using "data/id_azienda_madre_ale.dta", gen(m_id_az)
	drop if m_id_az==2
	gen double id_azienda_madre_ale=id_azienda_madre if m_id_az==3
	
	
	format id_azienda %19.0f
	format id_azienda_madre_ale %19.0f
	/*
	The sede di Arzano was closed in 2012, so I am cleaning the fake births and deaths
	*/
	
	* Fix for deaths
	gen double id_azienda_old=id_azienda
	format id_azienda_old %19.0f
	merge m:1 id_azienda_old using "data\visitinps_LISTA_vecchie_e_nuove_matricole.dta", gen(merge_arzano_d)
	drop if merge_arzano_d==2
	* This is because I have been told that the definitive deaths are true deaths
	gen fake_death_arzano=1 if merge_arzano_d==3 & tipo_cessazione!=2
	drop merge_arzano_d id_azienda_old id_impresa_old id_azienda_new id_impresa_new
	
	* Fix for births
	gen double id_azienda_new=id_azienda
	format id_azienda_new %19.0f
	merge m:1 id_azienda_new using "data\visitinps_LISTA_vecchie_e_nuove_matricole.dta", gen(merge_arzano_d)
	drop if merge_arzano_d==2
	gen fake_birth_arzano=1 if merge_arzano_d==3
	drop merge_arzano_d id_azienda_old id_impresa_old id_azienda_new id_impresa_new
	
	replace death=. if fake_death_arzano==1
	replace birth=. if fake_birth_arzano==1

	gen birth_ia=1 if birth==1 & id_azienda==id_azienda_madre & fake_birth_arzano!=1
	gen death_ia=1 if death==1 & id_azienda==id_azienda_madre & fake_death_arzano!=1
	
	gen birth_re=1 if anno==anno_costituzione & tipo_cessazione==4 & fake_birth_arzano!=1
	gen death_temp=1 if anno==anno_cessazione & tipo_cessazione==1 & fake_death_arzano!=1
	gen death_def=1 if anno==anno_cessazione & tipo_cessazione==2 & fake_death_arzano!=1
	gen death_susp=1 if anno==anno_cessazione & tipo_cessazione==3 & fake_death_arzano!=1
	gen birth_ia_re=1 if anno==anno_costituzione & tipo_cessazione==4 & ///
		id_azienda==id_azienda_madre & fake_birth_arzano!=1
	gen death_ia_temp=1 if anno==anno_cessazione & tipo_cessazione==1 & ///
		id_azienda==id_azienda_madre & fake_death_arzano!=1
	gen death_ia_def=1 if anno==anno_cessazione & tipo_cessazione==2 & ///
		id_azienda==id_azienda_madre & fake_death_arzano!=1
	gen death_ia_susp=1 if anno==anno_cessazione & tipo_cessazione==3 & ///
		id_azienda==id_azienda_madre & fake_death_arzano!=1
	
	gen birth_ia2=1 if birth==1 & id_azienda==id_azienda_madre_ale & fake_birth_arzano!=1
	gen death_ia2=1 if death==1 & id_azienda==id_azienda_madre_ale & fake_death_arzano!=1
	
	gen birth_ia2_re=1 if anno==anno_costituzione & tipo_cessazione==4 & ///
		id_azienda==id_azienda_madre_ale & fake_birth_arzano!=1
	gen death_ia2_temp=1 if anno==anno_cessazione & tipo_cessazione==1 & ///
		id_azienda==id_azienda_madre_ale & fake_death_arzano!=1
	gen death_ia2_def=1 if anno==anno_cessazione & tipo_cessazione==2 & ///
		id_azienda==id_azienda_madre_ale & fake_death_arzano!=1
	gen death_ia2_susp=1 if anno==anno_cessazione & tipo_cessazione==3 & ///
		id_azienda==id_azienda_madre_ale & fake_death_arzano!=1
		
	* Ateco 07
	replace ateco_07=. if ateco_07==0
	replace ateco_07=. if ateco_07>990000
	
	* drop if Ateco 07 is missing
	drop if ateco_07==.
	
	tostring ateco_07, gen(ateco_07_string)
	gen l=length(ateco_07_string)
	gen ateco07_2d=substr(ateco_07_string, 1,2) if l==6
	replace ateco07_2d=substr(ateco_07_string, 1,1) if l==5

	* Ateco 07 Aggregate
	gen ateco_07_agg=1 if ateco07_2d=="10" | ateco07_2d=="11"
	replace ateco_07_agg=2 if ateco07_2d=="12"
	replace ateco_07_agg=3 if ateco07_2d=="13" | ateco07_2d=="14" | ateco07_2d=="15"
	replace ateco_07_agg=4 if ateco07_2d=="16" | ateco07_2d=="17" | ateco07_2d=="18"
	replace ateco_07_agg=5 if ateco07_2d=="19"
	replace ateco_07_agg=6 if ateco07_2d=="20" | ateco07_2d=="21"
	replace ateco_07_agg=7 if ateco07_2d=="22" | ateco07_2d=="23"| ateco07_2d=="24"| ateco07_2d=="25"
	replace ateco_07_agg=8 if ateco07_2d=="26" | ateco07_2d=="27"| ateco07_2d=="28"| ateco07_2d=="29"| ateco07_2d=="30"
	replace ateco_07_agg=9 if ateco07_2d=="31" | ateco07_2d=="32"
	replace ateco_07_agg=10 if ateco07_2d=="33"
	replace ateco_07_agg=11 if ateco07_2d=="35" 
	replace ateco_07_agg=12 if ateco07_2d=="36" | ateco07_2d=="37"  | ateco07_2d=="38"  | ateco07_2d=="39"
	replace ateco_07_agg=13 if ateco07_2d=="41" | ateco07_2d=="42" | ateco07_2d=="43"
	replace ateco_07_agg=14 if ateco07_2d=="45"
	replace ateco_07_agg=15 if ateco07_2d=="46" 
	replace ateco_07_agg=16 if ateco07_2d=="47"
	replace ateco_07_agg=17 if ateco07_2d=="49" | ateco07_2d=="50" | ateco07_2d=="51" | ateco07_2d=="52" | ateco07_2d=="53"
	replace ateco_07_agg=18 if ateco07_2d=="55" | ateco07_2d=="56" | ateco07_2d=="79"
	replace ateco_07_agg=19 if ateco07_2d=="58" | ateco07_2d=="59" | ateco07_2d=="60" | ateco07_2d=="61" | ateco07_2d=="62" | ateco07_2d=="63"
	replace ateco_07_agg=20 if ateco07_2d=="64" | ateco07_2d=="65" | ateco07_2d=="66"
	replace ateco_07_agg=21 if ateco07_2d=="68"
	replace ateco_07_agg=22 if ateco07_2d=="69" | ateco07_2d=="70" | ateco07_2d=="70" | ateco07_2d=="71" | ateco07_2d=="72" | ateco07_2d=="73" | ateco07_2d=="74" | ateco07_2d=="75"
	replace ateco_07_agg=23 if ateco07_2d=="77" 
	replace ateco_07_agg=24 if ateco07_2d=="80" | ateco07_2d=="81" | ateco07_2d=="82"
	replace ateco_07_agg=25 if ateco07_2d=="85" 
	replace ateco_07_agg=26 if ateco07_2d=="86" | ateco07_2d=="87" | ateco07_2d=="88"
	replace ateco_07_agg=27 if ateco07_2d=="96" 
	replace ateco_07_agg=28 if ateco07_2d=="93"
	replace ateco_07_agg=29 if ateco07_2d=="94" 
	replace ateco_07_agg=30 if ateco07_2d=="95" 
	replace ateco_07_agg=31 if ateco07_2d=="1" | ateco07_2d=="2" | ateco07_2d=="3"
	replace ateco_07_agg=32 if ateco07_2d=="5" | ateco07_2d=="6" | ateco07_2d=="7" | ateco07_2d=="8" | ateco07_2d=="9"
	replace ateco_07_agg=33 if ateco_07_agg==. & ateco07_2d!=""


	label define ateco_07_agg 1 "Food and Drink" 2 "Tobacco" 3 "Textile-Garment-Leather" ///
		4 "Wood and Paper" 5 "Oil" 6 "Chemical and Pharmaceutical" 7 "Plastic and Metal" ///
		8 "Vehicles-Machines-Appliances" 9 "Other Manufacturing" 10 "Mantainance/Repair/Installation" ///
		11 "Electricity/Gas/Vapor" 12 "Waste Disposal" 13 "Construction" 14 "Car dealing" ///
		15 "Whole Sale" 16 "Retail" 17 "Transportation and Warehouse" 18 "Tourism" ///
		19 "Information and Communication" 20 "Finance and Insurance" 21 "Real Estate" ///
		22 "Scientific and Professiontal Services" 23 "Rental" 24 "Support to Firms" ///
		25 "Education" 26 "Health" 27 "Services to the Person" 28 "Sport and Entertainment" ///
		29 "Associations" 30 "Repair Home Appl. and Comp." 31 "Ag. and Fishing" ///
		32 "Mining and Extraction" 33"Other"
		
	label values ateco_07_agg ateco_07_agg

	tab ateco_07_agg, gen(ateco_07_agg_dumm)

	label var ateco_07_agg_dumm1 "Food and Drink"
	label var ateco_07_agg_dumm2 "Tobacco"
	label var ateco_07_agg_dumm3 "Textile-Garment-Leather"
	label var ateco_07_agg_dumm4 "Wood and Paper"
	label var ateco_07_agg_dumm5 "Oil"
	label var ateco_07_agg_dumm6 "Chemical and Pharmaceutical"
	label var ateco_07_agg_dumm7 "Plastic and Metal"
	label var ateco_07_agg_dumm8 "Vehicles-Machines-Appliances"
	label var ateco_07_agg_dumm9 "Other Manufacturing"
	label var ateco_07_agg_dumm10 "Mantainance/Repair/Installation"
	label var ateco_07_agg_dumm11 "Electricity/Gas/Vapor"
	label var ateco_07_agg_dumm12 "Waste Disposal"
	label var ateco_07_agg_dumm13 "Construction"
	label var ateco_07_agg_dumm14 "Car dealing"
	label var ateco_07_agg_dumm15 "Whole Sale"
	label var ateco_07_agg_dumm16 "Retail"
	label var ateco_07_agg_dumm17 "Transportation and Warehouse"
	label var ateco_07_agg_dumm18 "Tourism"
	label var ateco_07_agg_dumm19 "Information and Communication"
	label var ateco_07_agg_dumm20 "Finance and Insurance"
	label var ateco_07_agg_dumm21 "Real Estate"
	label var ateco_07_agg_dumm22 "Scientific and Professiontal Services"
	label var ateco_07_agg_dumm23 "Rental"
	label var ateco_07_agg_dumm24 "Support to Firms"
	label var ateco_07_agg_dumm25 "Education"
	label var ateco_07_agg_dumm26 "Health"
	label var ateco_07_agg_dumm27 "Services to the Person"
	label var ateco_07_agg_dumm28 "Sport and Entertainment"
	label var ateco_07_agg_dumm29 "Associations"
	label var ateco_07_agg_dumm30 "Repair Home Appl. and Comp."
	label var ateco_07_agg_dumm31 "Ag. and Fishing"
	label var ateco_07_agg_dumm32 "Mining and Extraction"
	label var ateco_07_agg_dumm33 "Other"

	* This variable identifies all the businesses which should be local
	gen local=1 if ateco07_2d=="47" /// Retail
		| ateco07_2d=="52" /// Warehouse
		| ateco07_2d=="55"  ///Tourism
		| ateco07_2d=="56"  /// Tourism
		| ateco07_2d=="95"  /// Riparazioni beni personali and Services to the person (next line)
		| ateco07_2d=="96"  	
	replace local=0 if local==. & ateco07_2d!="."

	* This variable identifies all the businesses which should be local defined in a
	*	broader way
	gen local2=local
	replace local2=1 if ateco07_2d=="77" /// Noleggio
		| ateco07_2d=="69" ///  Consulting
		| ateco07_2d=="70" ///  Analisi tecniche a collaudi
		| ateco07_2d=="71" ///  idem + vigilanza (next line)
		| ateco07_2d=="80"  

	gen local_agg=1 if ateco07_2d=="47" // Retail 	
	replace local_agg=2 if ateco07_2d=="52" // Warehouse
	replace local_agg=3 if ateco07_2d=="55"  // Hotels and lodging
	replace local_agg=4 if ateco07_2d=="56"  // Restaurants
	replace local_agg=5 if ateco07_2d=="95"  // Mantainance of appliances and other goods
	replace local_agg=6 if ateco07_2d=="96"  // Services to the person
	
	tab local_agg, gen(local_agg_dum)
	label var local_agg_dum1 "Retail"
	label var local_agg_dum2 "Warehous4e"
	label var local_agg_dum3 "Hotels and lodging"
	label var local_agg_dum4 "Restaurants"
	label var local_agg_dum5 "Mantainance of appliances and other goods"
	label var local_agg_dum6 "Services to the person"
	
	gen local2_agg=local_agg
	replace local2_agg=7 if ateco07_2d=="69" //  
	replace local2_agg=8 if ateco07_2d=="70" | ateco07_2d=="71"  //  Management, Consulting and testing
	replace local2_agg=9 if  ateco07_2d=="80" // Security
	replace local2_agg=10 if  ateco07_2d=="77" // Rental
	
	tab local2_agg, gen(local2_agg_dum)
	label var local2_agg_dum1 "Retail"
	label var local2_agg_dum2 "Warehouse"
	label var local2_agg_dum3 "Hotels and lodging"
	label var local2_agg_dum4 "Restaurants"
	label var local2_agg_dum5 "Mantainance of appliances and other goods"
	label var local2_agg_dum6 "Services to the person"
	label var local2_agg_dum7 "Legal and Accounting Consulting"
	label var local2_agg_dum8 "Management, Consulting, Testing"
	label var local2_agg_dum9 "Security"
	label var local2_agg_dum10 "Rental"
	
	* a and b
	gen atrisk=1 if ateco07_2d=="38"
	* c and d
	replace atrisk=1 if ateco_07==81100
	replace atrisk=1 if ateco_07==81200
	replace atrisk=1 if ateco_07==89901
	replace atrisk=1 if ateco_07==89909
	replace atrisk=1 if ateco_07==99001
	replace atrisk=1 if ateco_07==99009
	replace atrisk=1 if ateco_07==236100
	replace atrisk=1 if ateco_07==236300
	replace atrisk=1 if ateco_07==236900
	replace atrisk=1 if ateco_07==192040
	replace atrisk=1 if ateco_07==431200
	* e and g
	replace atrisk=1 if ateco_07==771200
	replace atrisk=1 if ateco_07==773993
	replace atrisk=1 if ateco_07==773999
	replace atrisk=1 if ateco_07==439902
	* h
	replace atrisk=1 if ateco_07==494100
	* i
	replace atrisk=1 if ateco_07==801000
	replace atrisk=0 if atrisk==. & ateco_07!=.
	
	** Construct variables for collapse:
	local variables "dipendenti_gen dipendenti_feb dipendenti_mar dipendenti_apr dipendenti_mag dipendenti_giu dipendenti_lug dipendenti_ago dipendenti_set dipendenti_ott dipendenti_nov dipendenti_dic dipendenti_part_time_gen dipendenti_part_time_feb dipendenti_part_time_mar dipendenti_part_time_apr dipendenti_part_time_mag dipendenti_part_time_giu dipendenti_part_time_lug dipendenti_part_time_ago dipendenti_part_time_set dipendenti_part_time_ott dipendenti_part_time_nov dipendenti_part_time_dic forza_aziendale_gen forza_aziendale_feb forza_aziendale_mar forza_aziendale_apr forza_aziendale_mag forza_aziendale_giu forza_aziendale_lug forza_aziendale_ago forza_aziendale_set forza_aziendale_ott forza_aziendale_nov forza_aziendale_dic dipendenti retribuzione_complessiva stagionali indeterm determ media_dir media_imp media_ope media_app media_nc birth death f g dipendenti_full_time dipendenti_part_time birth_ia death_ia birth_re death_temp death_def death_susp birth_ia_re death_ia_temp death_ia_def death_ia_susp birth_ia2 death_ia2 birth_ia2_re death_ia2_temp death_ia2_def death_ia2_susp"
	foreach var of local variables {
		bys id_collapse: egen `var'_c=total(`var')
	}

	local variables dir imp app ope nc
	foreach var of local variables {
		gen retmedmens_`var'_weighted=retmedmens_`var'*media_`var'
		bys id_collapse: egen retmedmens_`var'_c=total(retmedmens_`var'_weighted)
	}
	
	gen retmedmens_tot_c=retmedmens_dir_c+ retmedmens_imp_c +retmedmens_app_c+ retmedmens_ope_c +retmedmens_nc_c

	bys id_collapse: egen n_aziende=count(id_azienda)	
	
	gen n_az=1
	gen n_imp=1 if id_azienda== id_azienda_madre
	bys id_collapse: egen n_imp_c=total(n_imp)
	drop n_imp
	rename n_imp_c n_imp
	
	gen n_imp2=1 if id_azienda==id_azienda_madre_ale
	bys id_collapse: egen n_imp2_c=total(n_imp2)
	drop n_imp2
	rename n_imp2_c n_imp2
	
	gen ret_comp=retribuzione_complessiva
	local variables "dipendenti_gen dipendenti_feb dipendenti_mar dipendenti_apr dipendenti_mag dipendenti_giu dipendenti_lug dipendenti_ago dipendenti_set dipendenti_ott dipendenti_nov dipendenti_dic dipendenti_part_time_gen dipendenti_part_time_feb dipendenti_part_time_mar dipendenti_part_time_apr dipendenti_part_time_mag dipendenti_part_time_giu dipendenti_part_time_lug dipendenti_part_time_ago dipendenti_part_time_set dipendenti_part_time_ott dipendenti_part_time_nov dipendenti_part_time_dic forza_aziendale_gen forza_aziendale_feb forza_aziendale_mar forza_aziendale_apr forza_aziendale_mag forza_aziendale_giu forza_aziendale_lug forza_aziendale_ago forza_aziendale_set forza_aziendale_ott forza_aziendale_nov forza_aziendale_dic dipendenti retribuzione_complessiva stagionali indeterm determ media_dir media_imp media_ope media_app media_nc birth death f g dipendenti_full_time dipendenti_part_time n_az n_imp birth_ia death_ia birth_re death_temp death_def death_susp birth_ia_re death_ia_temp death_ia_def death_ia_susp ret_comp n_imp2 birth_ia2 death_ia2 birth_ia2_re death_ia2_temp death_ia2_def death_ia2_susp"
	foreach var of local variables {
		* Waste disposal
		gen `var'_wd=`var'*ateco_07_agg_dumm12
		* Construction
		gen `var'_co=`var'*ateco_07_agg_dumm13
		* Local
		gen `var'_l=`var'*local
		gen `var'_l2=`var'*local2
		* At Risk
		gen `var'_ar=`var'*atrisk
		* Collapsed variables
		bys id_collapse: egen `var'_wd_c=total(`var'_wd)
		bys id_collapse: egen `var'_co_c=total(`var'_co)
		bys id_collapse: egen `var'_l_c=total(`var'_l)
		bys id_collapse: egen `var'_l2_c=total(`var'_l2)
		bys id_collapse: egen `var'_ar_c=total(`var'_ar)
		}

	local variables "ateco_07_agg_dumm1 ateco_07_agg_dumm2 ateco_07_agg_dumm3 ateco_07_agg_dumm4 ateco_07_agg_dumm5 ateco_07_agg_dumm6 ateco_07_agg_dumm7 ateco_07_agg_dumm8 ateco_07_agg_dumm9 ateco_07_agg_dumm10 ateco_07_agg_dumm11 ateco_07_agg_dumm12 ateco_07_agg_dumm13 ateco_07_agg_dumm14 ateco_07_agg_dumm15 ateco_07_agg_dumm16 ateco_07_agg_dumm17 ateco_07_agg_dumm18 ateco_07_agg_dumm19 ateco_07_agg_dumm20 ateco_07_agg_dumm21 ateco_07_agg_dumm22 ateco_07_agg_dumm23 ateco_07_agg_dumm24 ateco_07_agg_dumm25 ateco_07_agg_dumm26 ateco_07_agg_dumm27 ateco_07_agg_dumm28 ateco_07_agg_dumm29 ateco_07_agg_dumm30 ateco_07_agg_dumm31 ateco_07_agg_dumm32 ateco_07_agg_dumm33"
	foreach var of local variables {
		bys id_collapse: egen `var'_c=total(`var')
		}
	
	gen prova=ateco_07_agg_dumm1_c +ateco_07_agg_dumm2_c +ateco_07_agg_dumm3_c + ///
	ateco_07_agg_dumm4_c +ateco_07_agg_dumm5_c +ateco_07_agg_dumm6_c+ ///
	ateco_07_agg_dumm7_c+ ateco_07_agg_dumm8_c +ateco_07_agg_dumm9_c+ ///
	ateco_07_agg_dumm10_c+ ateco_07_agg_dumm11_c+ ateco_07_agg_dumm12_c+ ///
	ateco_07_agg_dumm13_c +ateco_07_agg_dumm14_c+ ateco_07_agg_dumm15_c + ///
	ateco_07_agg_dumm16_c+ ateco_07_agg_dumm17_c+ ateco_07_agg_dumm18_c+ ///
	ateco_07_agg_dumm19_c+ ateco_07_agg_dumm20_c +ateco_07_agg_dumm21_c + ///
	ateco_07_agg_dumm22_c +ateco_07_agg_dumm23_c+ ateco_07_agg_dumm24_c + ///
	ateco_07_agg_dumm25_c+ ateco_07_agg_dumm26_c +ateco_07_agg_dumm27_c+ ///
	ateco_07_agg_dumm28_c+ ateco_07_agg_dumm29_c+ ateco_07_agg_dumm30_c+ ///
	ateco_07_agg_dumm31_c+ ateco_07_agg_dumm32_c +ateco_07_agg_dumm33_c
	
	* Check that the number of the azienda_id actually sums up to the total number 
	*	of azienda_id in each municipality and year
	assert prova== n_aziende
	drop prova
	
	local variables "local local2 local_agg_dum1 local_agg_dum2 local_agg_dum3 local_agg_dum4 local_agg_dum5 local_agg_dum6 local2_agg_dum1 local2_agg_dum2 local2_agg_dum3 local2_agg_dum4 local2_agg_dum5 local2_agg_dum6 local2_agg_dum7 local2_agg_dum8 local2_agg_dum9 local2_agg_dum10"
		foreach var of local variables {
		bys id_collapse: egen `var'_c=total(`var')
		}
	
	gen prova_local=local_agg_dum1_c +local_agg_dum2_c+ local_agg_dum3_c+ ///
		local_agg_dum4_c +local_agg_dum5_c+ local_agg_dum6_c
	assert prova_local==local_c
	drop prova_local
	
	gen prova_local2=local2_agg_dum1_c +local2_agg_dum2_c+ local2_agg_dum3_c+ ///
		local2_agg_dum4_c +local2_agg_dum5_c+ local2_agg_dum6_c + local2_agg_dum7_c ///
		+local2_agg_dum8_c + local2_agg_dum9_c+ local2_agg_dum10_c
	assert prova_local2==local2_c
	drop prova_local2
	
	keep codice_comune anno id_collapse provincia* *_c n_aziende comune n_imp n_imp2

	* Rename variables
	local variables "d0 dipendenti_gen dipendenti_feb dipendenti_mar dipendenti_apr dipendenti_mag dipendenti_giu dipendenti_lug dipendenti_ago dipendenti_set dipendenti_ott dipendenti_nov dipendenti_dic dipendenti_part_time_gen dipendenti_part_time_feb dipendenti_part_time_mar dipendenti_part_time_apr dipendenti_part_time_mag dipendenti_part_time_giu dipendenti_part_time_lug dipendenti_part_time_ago dipendenti_part_time_set dipendenti_part_time_ott dipendenti_part_time_nov dipendenti_part_time_dic forza_aziendale_gen forza_aziendale_feb forza_aziendale_mar forza_aziendale_apr forza_aziendale_mag forza_aziendale_giu forza_aziendale_lug forza_aziendale_ago forza_aziendale_set forza_aziendale_ott forza_aziendale_nov forza_aziendale_dic dipendenti retribuzione_complessiva stagionali indeterm determ media_dir media_imp media_ope media_app media_nc birth death f g treated n_shocks retmedmens_dir retmedmens_imp retmedmens_app retmedmens_ope retmedmens_nc retmedmens_tot dipendenti_full_time dipendenti_part_time birth_ia death_ia birth_re death_temp death_def death_susp birth_ia_re death_ia_temp death_ia_def death_ia_susp birth_ia2 death_ia2 birth_ia2_re death_ia2_temp death_ia2_def death_ia2_susp"
	foreach var of local variables {
		rename `var'_c  `var'
	}
	local variables "ateco_07_agg_dumm1 ateco_07_agg_dumm2 ateco_07_agg_dumm3 ateco_07_agg_dumm4 ateco_07_agg_dumm5 ateco_07_agg_dumm6 ateco_07_agg_dumm7 ateco_07_agg_dumm8 ateco_07_agg_dumm9 ateco_07_agg_dumm10 ateco_07_agg_dumm11 ateco_07_agg_dumm12 ateco_07_agg_dumm13 ateco_07_agg_dumm14 ateco_07_agg_dumm15 ateco_07_agg_dumm16 ateco_07_agg_dumm17 ateco_07_agg_dumm18 ateco_07_agg_dumm19 ateco_07_agg_dumm20 ateco_07_agg_dumm21 ateco_07_agg_dumm22 ateco_07_agg_dumm23 ateco_07_agg_dumm24 ateco_07_agg_dumm25 ateco_07_agg_dumm26 ateco_07_agg_dumm27 ateco_07_agg_dumm28 ateco_07_agg_dumm29 ateco_07_agg_dumm30 ateco_07_agg_dumm31 ateco_07_agg_dumm32 ateco_07_agg_dumm33"
	foreach var of local variables {
		rename `var'_c  `var'
	}
	local variables "dipendenti_gen dipendenti_feb dipendenti_mar dipendenti_apr dipendenti_mag dipendenti_giu dipendenti_lug dipendenti_ago dipendenti_set dipendenti_ott dipendenti_nov dipendenti_dic dipendenti_part_time_gen dipendenti_part_time_feb dipendenti_part_time_mar dipendenti_part_time_apr dipendenti_part_time_mag dipendenti_part_time_giu dipendenti_part_time_lug dipendenti_part_time_ago dipendenti_part_time_set dipendenti_part_time_ott dipendenti_part_time_nov dipendenti_part_time_dic forza_aziendale_gen forza_aziendale_feb forza_aziendale_mar forza_aziendale_apr forza_aziendale_mag forza_aziendale_giu forza_aziendale_lug forza_aziendale_ago forza_aziendale_set forza_aziendale_ott forza_aziendale_nov forza_aziendale_dic dipendenti retribuzione_complessiva stagionali indeterm determ media_dir media_imp media_ope media_app media_nc birth death f g dipendenti_full_time dipendenti_part_time n_az n_imp birth_ia death_ia birth_re death_temp death_def death_susp birth_ia_re death_ia_temp death_ia_def death_ia_susp ret_comp n_imp2 birth_ia2 death_ia2 birth_ia2_re death_ia2_temp death_ia2_def death_ia2_susp"
	foreach var of local variables {
		rename `var'_wd_c `var'_wd
		rename `var'_co_c `var'_co
		rename `var'_l_c `var'_l
		rename `var'_l2_c `var'_l2
		rename `var'_ar_c `var'_ar
	}

	label var ateco_07_agg_dumm1 "Food and Drink"
	label var ateco_07_agg_dumm2 "Tobacco"
	label var ateco_07_agg_dumm3 "Textile-Garment-Leather"
	label var ateco_07_agg_dumm4 "Wood and Paper"
	label var ateco_07_agg_dumm5 "Oil"
	label var ateco_07_agg_dumm6 "Chemical and Pharmaceutical"
	label var ateco_07_agg_dumm7 "Plastic and Metal"
	label var ateco_07_agg_dumm8 "Vehicles-Machines-Appliances"
	label var ateco_07_agg_dumm9 "Other Manufacturing"
	label var ateco_07_agg_dumm10 "Mantainance/Repair/Installation"
	label var ateco_07_agg_dumm11 "Electricity/Gas/Vapor"
	label var ateco_07_agg_dumm12 "Waste Disposal"
	label var ateco_07_agg_dumm13 "Construction"
	label var ateco_07_agg_dumm14 "Car dealing"
	label var ateco_07_agg_dumm15 "Whole Sale"
	label var ateco_07_agg_dumm16 "Retail"
	label var ateco_07_agg_dumm17 "Transportation and Warehouse"
	label var ateco_07_agg_dumm18 "Tourism"
	label var ateco_07_agg_dumm19 "Information and Communication"
	label var ateco_07_agg_dumm20 "Finance and Insurance"
	label var ateco_07_agg_dumm21 "Real Estate"
	label var ateco_07_agg_dumm22 "Scientific and Professiontal Services"
	label var ateco_07_agg_dumm23 "Rental"
	label var ateco_07_agg_dumm24 "Support to Firms"
	label var ateco_07_agg_dumm25 "Education"
	label var ateco_07_agg_dumm26 "Health"
	label var ateco_07_agg_dumm27 "Services to the Person"
	label var ateco_07_agg_dumm28 "Sport and Entertainment"
	label var ateco_07_agg_dumm29 "Associations"
	label var ateco_07_agg_dumm30 "Repair Home Appl. and Comp."
	label var ateco_07_agg_dumm31 "Ag. and Fishing"
	label var ateco_07_agg_dumm32 "Mining and Extraction"
	label var ateco_07_agg_dumm33 "Other"
	
	foreach num of numlist 1/33 {
	rename ateco_07_agg_dumm`num' n_az_at07_`num'
	}
	
	foreach num of numlist 1/33 {
	gen fr_az_at07_`num'= n_az_at07_`num'/n_aziende
	}
	label var fr_az_at07_1 "Food and Drink"
	label var fr_az_at07_2 "Tobacco"
	label var fr_az_at07_3 "Textile-Garment-Leather"
	label var fr_az_at07_4 "Wood and Paper"
	label var fr_az_at07_5 "Oil"
	label var fr_az_at07_6 "Chemical and Pharmaceutical"
	label var fr_az_at07_7 "Plastic and Metal"
	label var fr_az_at07_8 "Vehicles-Machines-Appliances"
	label var fr_az_at07_9 "Other Manufacturing"
	label var fr_az_at07_10 "Mantainance/Repair/Installation"
	label var fr_az_at07_11 "Electricity/Gas/Vapor"
	label var fr_az_at07_12 "Waste Disposal"
	label var fr_az_at07_13 "Construction"
	label var fr_az_at07_14 "Car dealing"
	label var fr_az_at07_15 "Whole Sale"
	label var fr_az_at07_16 "Retail"
	label var fr_az_at07_17 "Transportation and Warehouse"
	label var fr_az_at07_18 "Tourism"
	label var fr_az_at07_19 "Information and Communication"
	label var fr_az_at07_20 "Finance and Insurance"
	label var fr_az_at07_21 "Real Estate"
	label var fr_az_at07_22 "Scientific and Professiontal Services"
	label var fr_az_at07_23 "Rental"
	label var fr_az_at07_24 "Support to Firms"
	label var fr_az_at07_25 "Education"
	label var fr_az_at07_26 "Health"
	label var fr_az_at07_27 "Services to the Person"
	label var fr_az_at07_28 "Sport and Entertainment"
	label var fr_az_at07_29 "Associations"
	label var fr_az_at07_30 "Repair Home Appl. and Comp."
	label var fr_az_at07_31 "Ag. and Fishing"
	label var fr_az_at07_32 "Mining and Extraction"
	label var fr_az_at07_33 "Other"
 
	gen prova2=n_az_at07_1 +n_az_at07_2 +n_az_at07_3+ n_az_at07_4+ n_az_at07_5+ ///
	n_az_at07_6+ n_az_at07_7 +n_az_at07_8+ n_az_at07_9+ n_az_at07_10+ ///
	n_az_at07_11+ n_az_at07_12+ n_az_at07_13+ n_az_at07_14+ n_az_at07_15 + ///
	n_az_at07_16 + n_az_at07_17+ n_az_at07_18+ n_az_at07_19+ ///
	n_az_at07_20+ n_az_at07_21+ n_az_at07_22+ n_az_at07_23+ n_az_at07_24 + ///
	n_az_at07_25+ n_az_at07_26+ n_az_at07_27+ n_az_at07_28+ n_az_at07_29+ ///
	n_az_at07_30 +n_az_at07_31+ n_az_at07_32 +n_az_at07_33	
	
	* Check that the number of the azienda_id actually sums up to the total number 
	*	of azienda_id in each municipality and year
	assert prova2== n_aziende
	drop prova2
	
	gen prova3=fr_az_at07_1 +fr_az_at07_2 +fr_az_at07_3+ fr_az_at07_4+ fr_az_at07_5+ ///
	fr_az_at07_6+ fr_az_at07_7 +fr_az_at07_8+ fr_az_at07_9+ fr_az_at07_10+ ///
	fr_az_at07_11+ fr_az_at07_12+ fr_az_at07_13+ fr_az_at07_14+ fr_az_at07_15 + ///
	fr_az_at07_16 + fr_az_at07_17+ fr_az_at07_18+ fr_az_at07_19+ ///
	fr_az_at07_20+ fr_az_at07_21+ fr_az_at07_22+ fr_az_at07_23+ fr_az_at07_24 + ///
	fr_az_at07_25+ fr_az_at07_26+ fr_az_at07_27+ fr_az_at07_28+ fr_az_at07_29+ ///
	fr_az_at07_30 +fr_az_at07_31+ fr_az_at07_32 +fr_az_at07_33	
	
	* Check that the sum over the aggregated ateco codes is one (up to some rounding
	*	error)
	assert prova3>=0.999
	
		local variables "local local2 local_agg_dum1 local_agg_dum2 local_agg_dum3 local_agg_dum4 local_agg_dum5 local_agg_dum6 local2_agg_dum1 local2_agg_dum2 local2_agg_dum3 local2_agg_dum4 local2_agg_dum5 local2_agg_dum6 local2_agg_dum7 local2_agg_dum8 local2_agg_dum9 local2_agg_dum10"
	foreach var of local variables {
		rename `var'_c  `var'
	}
	rename local n_az_local
	foreach num of numlist 1/6 {
	rename local_agg_dum`num' n_az_local_`num'
	}
	
	foreach num of numlist 1/6 {
	gen fr_az_local_`num'= n_az_local_`num'/n_az_local
	}
	
	rename local2 n_az_local2
	foreach num of numlist 1/10 {
	rename local2_agg_dum`num' n_az_local2_`num'
	}
	
	foreach num of numlist 1/10 {
	gen fr_az_local2_`num'= n_az_local2_`num'/n_az_local2
	}
	
	gen prova4=fr_az_local_1+fr_az_local_2+fr_az_local_3+fr_az_local_4+ ///
		fr_az_local_5+ fr_az_local_6
	* Check that the sum over the aggregated local codes is one (up to some rounding
	*	error)
	assert prova4>=0.999	
	drop prova4
	
	gen prova5=fr_az_local2_1+fr_az_local2_2+fr_az_local2_3+fr_az_local2_4+ ///
		fr_az_local2_5+ fr_az_local2_6+fr_az_local2_7+fr_az_local2_8+ ///
		fr_az_local2_9+fr_az_local2_10
	* Check that the sum over the aggregated local codes is one (up to some rounding
	*	error)
	assert prova5>=0.999	
	drop prova5
	
	label var fr_az_local_1 "Retail"
	label var fr_az_local_2 "Warehous4e"
	label var fr_az_local_3 "Hotels and lodging"
	label var fr_az_local_4 "Restaurants"
	label var fr_az_local_5 "Mantainance of appliances and other goods"
	label var fr_az_local_6 "Services to the person"
	

	label var fr_az_local2_1 "Retail"
	label var fr_az_local2_2 "Warehouse"
	label var fr_az_local2_3 "Hotels and lodging"
	label var fr_az_local2_4 "Restaurants"
	label var fr_az_local2_5 "Mantainance of appliances and other goods"
	label var fr_az_local2_6 "Services to the person"
	label var fr_az_local2_7 "Legal and Accounting Consulting"
	label var fr_az_local2_8 "Management, Consulting, Testing"
	label var fr_az_local2_9 "Security"
	label var fr_az_local2_10 "Rental"
	
	* Collapse 
	bys id_collapse: gen obs=_n
	keep if obs==1

	order codice_comune anno provincia*
	
	* Merge regions
	rename provincia_sede provincia
	merge m:1 provincia using "data\province_region.dta"
	drop if provincia==""
	assert _merge==3
	drop _merge
	rename provincia provincia_sede

	compress
	save "data/municipality_year_2005_2015.dta", replace


	*					4) BUILD FIRM-YEAR PANEL 1983-2004


	**** This is dataset with the unique ids for the 1983-2004 period
	use "$original_dataset_ante2005", clear
	keep id_azienda codice_comune
	drop if codice_comune=="    "
	duplicates drop
	gen r=runiform()
	gen u=runiform()
	gen pc=floor(u*100)
	save "data\visitinps_aziende_annuali_id_1983_2004.dta", replace

	clear
	set seed 12345

	foreach p_num of numlist 0(1)99 {

		clear
		di "Loop: `p_num'"
		tempfile t_`p_num'
		save `t_`p_num'', emptyok
		use "data\visitinps_aziende_annuali_id_1983_2004.dta", clear
		
		keep if pc==`p_num'
		
		expand 33
		bys id_azienda: gen obs=_n
		gen anno=obs+1982
		drop obs
		
		** Merge with comuni commissariati
		gen year_shock=anno
		gen Codicecatastaleattualedelcom=codice_comune
		merge m:1 year_shock Codicecatastaleattualedelcom using `a'
		drop if _merge==2
		drop _merge

		* I am working on the data till 2015 included
		drop if anno>=2016
 
		xtset id_azienda anno
		rename shock_b d0
		replace d0=0 if d0==.
		bys id_azienda: egen treated_agg=total(d0)
		gen treated=(treated_agg>0)
		foreach num of numlist 1/33 {
		gen dm`num'=F`num'.d0
		replace dm`num'=0 if dm`num'==.
		gen dp`num'=L`num'.d0
		replace dp`num'=0 if dp`num'==.
		}
		
		gen dt0=d0 if treated==1
		foreach num of numlist 1/33 {
		gen dtm`num'=F`num'.dt0 if treated==1
		replace dtm`num'=0 if dtm`num'==. & treated==1
		gen dtp`num'=L`num'.dt0 if treated==1
		replace dtp`num'=0 if dtp`num'==. & treated==1
		}
		
		di "Merge: `p_num'"
		merge 1:1 id_azienda anno using "$original_dataset_ante2005", gen(merge1)
		drop if merge1==2
		
		save `t_`p_num'', replace
		di "Dataset: `t_`p_num''"
	}

	*** Append
	clear
	use `t_0'
	foreach p_num of numlist 1(1)99 {
		append using `t_`p_num''

	}

	compress
	save "data/balanced_panel_shocks_1983_2004.dta", replace

	clear
	use "data/balanced_panel_shocks_1983_2004.dta", clear

	drop if merge1==1
	drop r u pc merge1 year_shock Codicecatastaleattualedelcom

	tostring data_costituzione, replace
	tostring data_cessazione, replace
	gen anno_costituzione=substr(data_costituzione, 1, 4)
	gen anno_cessazione=substr(data_cessazione, 1, 4)
	destring anno_cessazione, replace
	destring anno_costituzione, replace
	gen birth=1 if anno==anno_costituzione
	gen death=1 if anno==anno_cessazione
	
	* Drop if there is some inconsistence b/t the two dates (238 obs)
	drop if anno_costituzione>anno_cessazione

	save "data/temp1_1983_2004_ale.dta", replace

	egen id_collapse=group(codice_comune anno)

	gen f=1 if tipo_codice=="F"
	gen g=1 if tipo_codice=="G"

	** Constructing Event study dummies for collapse
	local variables "dm33 dm32 dm31 dm30 dm29 dm28 dm27 dm26 dm25 dm24 dm23 dm22 dm21 dm20 dm19 dm18 dm17 dm16 dm15 dm14 dm13 dm12 dm11 dm10 dm9 dm8 dm7 dm6 dm5 dm4 dm3 dm2 dm1 d0 dp1 dp2 dp3 dp4 dp5 dp6 dp7 dp8 dp9 dp10 dp11 dp12 dp13 dp14 dp15 dp16 dp17 dp18 dp19 dp20 dp21 dp22 dp23 dp24 dp25 dtm25 dtm24 dtm23 dtm22 dtm21 dtm20 dtm19 dtm18 dtm17 dtm16 dtm15 dtm14 dtm13 dtm12 dtm11 dtm10 dtm9 dtm8 dtm7 dtm6 dtm5 dtm4 dtm3 dtm2 dtm1 dt0 dtp1 dtp2 dtp3 dtp4 dtp5 dtp6 dtp7 dtp8 dtp9 dtp10 dtp11 dtp12 dtp13 dtp14 dtp15 dtp16 dtp17 dtp18 dtp19 dtp20 dtp21 dtp22 dtp23 dtp24 dtp25 treated n_shocks dp26 dp27 dp28 dp29 dp30 dp31 dp32 dp33 dtm32 dtm33 dtm31 dtm30 dtm29 dtm28 dtm27 dtm26 dtp26 dtp27 dtp28 dtp29 dtp30 dtp31 dtp32 dtp33 "
	foreach var of local variables {
		bys id_collapse: egen `var'_c=mean(`var')
	}	

	* Check
		foreach num of numlist 1/33 {
		assert dm`num'_c==0 |  dm`num'_c==1 
		assert dp`num'_c==0 |  dp`num'_c==1 
		}
		
		foreach num of numlist 1/33 {
		assert dm`num'_c==0 if treated_c==0
		assert dp`num'_c==0 if treated_c==0
		}
		
		foreach num of numlist 1/33 {
		assert dtm`num'_c==0 |  dtm`num'_c==1 |  dtm`num'_c==.
		assert dtp`num'_c==0 |  dtp`num'_c==1 |  dtp`num'_c==. 
		}

	* Merge with Anagrafica Aziende
	merge m:1 id_azienda id_impresa data_costituzione using "data\visitinps_anagrafica_aziende.dta", ///
		keepusing(forma_giuridica id_azienda_madre tipo_cessazione data_riattivazione cap comune)

	save "data/temp2_1983_2004_ale.dta", replace 
	keep if _merge==3 
	
	merge m:1 id_azienda using "data/id_azienda_madre_ale.dta", gen(m_id_az)
	drop if m_id_az==2
	
	format id_azienda %19.0f
	gen double id_azienda_madre_ale=id_azienda_madre if m_id_az==3
	format id_azienda_madre_ale %19.0f
	
	gen birth_ia=1 if birth==1 & id_azienda==id_azienda_madre
	gen death_ia=1 if death==1 & id_azienda==id_azienda_madre

	gen birth_re=1 if anno==anno_costituzione & tipo_cessazione==4
	gen death_temp=1 if anno==anno_cessazione & tipo_cessazione==1
	gen death_def=1 if anno==anno_cessazione & tipo_cessazione==2
	gen death_susp=1 if anno==anno_cessazione & tipo_cessazione==3
	gen birth_ia_re=1 if anno==anno_costituzione & tipo_cessazione==4 & id_azienda==id_azienda_madre
	gen death_ia_temp=1 if anno==anno_cessazione & tipo_cessazione==1 & id_azienda==id_azienda_madre
	gen death_ia_def=1 if anno==anno_cessazione & tipo_cessazione==2 & id_azienda==id_azienda_madre
	gen death_ia_susp=1 if anno==anno_cessazione & tipo_cessazione==3 & id_azienda==id_azienda_madre
	
	gen birth_ia2=1 if birth==1 & id_azienda==id_azienda_madre_ale 
	gen death_ia2=1 if death==1 & id_azienda==id_azienda_madre_ale 
	
	gen birth_ia2_re=1 if anno==anno_costituzione & tipo_cessazione==4 & ///
		id_azienda==id_azienda_madre_ale 
	gen death_ia2_temp=1 if anno==anno_cessazione & tipo_cessazione==1 & ///
		id_azienda==id_azienda_madre_ale 
	gen death_ia2_def=1 if anno==anno_cessazione & tipo_cessazione==2 & ///
		id_azienda==id_azienda_madre_ale 
	gen death_ia2_susp=1 if anno==anno_cessazione & tipo_cessazione==3 & ///
		id_azienda==id_azienda_madre_ale 
		
	* Ateco 07
	replace ateco_07=. if ateco_07==0
	replace ateco_07=. if ateco_07>990000
	
	* drop if Ateco 07 is missing
	drop if ateco_07==.
	
	tostring ateco_07, gen(ateco_07_string)
	gen l=length(ateco_07_string)
	gen ateco07_2d=substr(ateco_07_string, 1,2) if l==6
	replace ateco07_2d=substr(ateco_07_string, 1,1) if l==5

	* Ateco 07 Aggregate
	gen ateco_07_agg=1 if ateco07_2d=="10" | ateco07_2d=="11"
	replace ateco_07_agg=2 if ateco07_2d=="12"
	replace ateco_07_agg=3 if ateco07_2d=="13" | ateco07_2d=="14" | ateco07_2d=="15"
	replace ateco_07_agg=4 if ateco07_2d=="16" | ateco07_2d=="17" | ateco07_2d=="18"
	replace ateco_07_agg=5 if ateco07_2d=="19"
	replace ateco_07_agg=6 if ateco07_2d=="20" | ateco07_2d=="21"
	replace ateco_07_agg=7 if ateco07_2d=="22" | ateco07_2d=="23"| ateco07_2d=="24"| ateco07_2d=="25"
	replace ateco_07_agg=8 if ateco07_2d=="26" | ateco07_2d=="27"| ateco07_2d=="28"| ateco07_2d=="29"| ateco07_2d=="30"
	replace ateco_07_agg=9 if ateco07_2d=="31" | ateco07_2d=="32"
	replace ateco_07_agg=10 if ateco07_2d=="33"
	replace ateco_07_agg=11 if ateco07_2d=="35" 
	replace ateco_07_agg=12 if ateco07_2d=="36" | ateco07_2d=="37"  | ateco07_2d=="38"  | ateco07_2d=="39"
	replace ateco_07_agg=13 if ateco07_2d=="41" | ateco07_2d=="42" | ateco07_2d=="43"
	replace ateco_07_agg=14 if ateco07_2d=="45"
	replace ateco_07_agg=15 if ateco07_2d=="46" 
	replace ateco_07_agg=16 if ateco07_2d=="47"
	replace ateco_07_agg=17 if ateco07_2d=="49" | ateco07_2d=="50" | ateco07_2d=="51" | ateco07_2d=="52" | ateco07_2d=="53"
	replace ateco_07_agg=18 if ateco07_2d=="55" | ateco07_2d=="56" | ateco07_2d=="79"
	replace ateco_07_agg=19 if ateco07_2d=="58" | ateco07_2d=="59" | ateco07_2d=="60" | ateco07_2d=="61" | ateco07_2d=="62" | ateco07_2d=="63"
	replace ateco_07_agg=20 if ateco07_2d=="64" | ateco07_2d=="65" | ateco07_2d=="66"
	replace ateco_07_agg=21 if ateco07_2d=="68"
	replace ateco_07_agg=22 if ateco07_2d=="69" | ateco07_2d=="70" | ateco07_2d=="70" | ateco07_2d=="71" | ateco07_2d=="72" | ateco07_2d=="73" | ateco07_2d=="74" | ateco07_2d=="75"
	replace ateco_07_agg=23 if ateco07_2d=="77" 
	replace ateco_07_agg=24 if ateco07_2d=="80" | ateco07_2d=="81" | ateco07_2d=="82"
	replace ateco_07_agg=25 if ateco07_2d=="85" 
	replace ateco_07_agg=26 if ateco07_2d=="86" | ateco07_2d=="87" | ateco07_2d=="88"
	replace ateco_07_agg=27 if ateco07_2d=="96" 
	replace ateco_07_agg=28 if ateco07_2d=="93"
	replace ateco_07_agg=29 if ateco07_2d=="94" 
	replace ateco_07_agg=30 if ateco07_2d=="95" 
	replace ateco_07_agg=31 if ateco07_2d=="1" | ateco07_2d=="2" | ateco07_2d=="3"
	replace ateco_07_agg=32 if ateco07_2d=="5" | ateco07_2d=="6" | ateco07_2d=="7" | ateco07_2d=="8" | ateco07_2d=="9"
	replace ateco_07_agg=33 if ateco_07_agg==. & ateco07_2d!=""


	label define ateco_07_agg 1 "Food and Drink" 2 "Tobacco" 3 "Textile-Garment-Leather" ///
		4 "Wood and Paper" 5 "Oil" 6 "Chemical and Pharmaceutical" 7 "Plastic and Metal" ///
		8 "Vehicles-Machines-Appliances" 9 "Other Manufacturing" 10 "Mantainance/Repair/Installation" ///
		11 "Electricity/Gas/Vapor" 12 "Waste Disposal" 13 "Construction" 14 "Car dealing" ///
		15 "Whole Sale" 16 "Retail" 17 "Transportation and Warehouse" 18 "Tourism" ///
		19 "Information and Communication" 20 "Finance and Insurance" 21 "Real Estate" ///
		22 "Scientific and Professiontal Services" 23 "Rental" 24 "Support to Firms" ///
		25 "Education" 26 "Health" 27 "Services to the Person" 28 "Sport and Entertainment" ///
		29 "Associations" 30 "Repair Home Appl. and Comp." 31 "Ag. and Fishing" ///
		32 "Mining and Extraction" 33"Other"
		
	label values ateco_07_agg ateco_07_agg

	tab ateco_07_agg, gen(ateco_07_agg_dumm)

	label var ateco_07_agg_dumm1 "Food and Drink"
	label var ateco_07_agg_dumm2 "Tobacco"
	label var ateco_07_agg_dumm3 "Textile-Garment-Leather"
	label var ateco_07_agg_dumm4 "Wood and Paper"
	label var ateco_07_agg_dumm5 "Oil"
	label var ateco_07_agg_dumm6 "Chemical and Pharmaceutical"
	label var ateco_07_agg_dumm7 "Plastic and Metal"
	label var ateco_07_agg_dumm8 "Vehicles-Machines-Appliances"
	label var ateco_07_agg_dumm9 "Other Manufacturing"
	label var ateco_07_agg_dumm10 "Mantainance/Repair/Installation"
	label var ateco_07_agg_dumm11 "Electricity/Gas/Vapor"
	label var ateco_07_agg_dumm12 "Waste Disposal"
	label var ateco_07_agg_dumm13 "Construction"
	label var ateco_07_agg_dumm14 "Car dealing"
	label var ateco_07_agg_dumm15 "Whole Sale"
	label var ateco_07_agg_dumm16 "Retail"
	label var ateco_07_agg_dumm17 "Transportation and Warehouse"
	label var ateco_07_agg_dumm18 "Tourism"
	label var ateco_07_agg_dumm19 "Information and Communication"
	label var ateco_07_agg_dumm20 "Finance and Insurance"
	label var ateco_07_agg_dumm21 "Real Estate"
	label var ateco_07_agg_dumm22 "Scientific and Professiontal Services"
	label var ateco_07_agg_dumm23 "Rental"
	label var ateco_07_agg_dumm24 "Support to Firms"
	label var ateco_07_agg_dumm25 "Education"
	label var ateco_07_agg_dumm26 "Health"
	label var ateco_07_agg_dumm27 "Services to the Person"
	label var ateco_07_agg_dumm28 "Sport and Entertainment"
	label var ateco_07_agg_dumm29 "Associations"
	label var ateco_07_agg_dumm30 "Repair Home Appl. and Comp."
	label var ateco_07_agg_dumm31 "Ag. and Fishing"
	label var ateco_07_agg_dumm32 "Mining and Extraction"
	label var ateco_07_agg_dumm33 "Other"

	* This variable identifies all the businesses which should be local
	gen local=1 if ateco07_2d=="47" /// Retail
		| ateco07_2d=="52" /// Warehouse
		| ateco07_2d=="55"  ///Tourism
		| ateco07_2d=="56"  /// Restaurants
		| ateco07_2d=="95"  /// Riparazioni beni personali and Services to the person (next line)
		| ateco07_2d=="96"  	
	replace local=0 if local==. & ateco07_2d!="."

	* This variable identifies all the businesses which should be local defined in a
	*	broader way
	gen local2=local
	replace local2=1 if ateco07_2d=="77" /// Noleggio
		| ateco07_2d=="69" ///  Consulting
		| ateco07_2d=="70" ///  Analisi tecniche a collaudi
		| ateco07_2d=="71" ///  idem + vigilanza (next line)
		| ateco07_2d=="80"  
	
	gen local_agg=1 if ateco07_2d=="47" // Retail 	
	replace local_agg=2 if ateco07_2d=="52" // Warehouse
	replace local_agg=3 if ateco07_2d=="55"  // Hotels and lodging
	replace local_agg=4 if ateco07_2d=="56"  // Restaurants
	replace local_agg=5 if ateco07_2d=="95"  // Mantainance of appliances and other goods
	replace local_agg=6 if ateco07_2d=="96"  // Services to the person
	
	tab local_agg, gen(local_agg_dum)
	label var local_agg_dum1 "Retail"
	label var local_agg_dum2 "Warehous4e"
	label var local_agg_dum3 "Hotels and lodging"
	label var local_agg_dum4 "Restaurants"
	label var local_agg_dum5 "Mantainance of appliances and other goods"
	label var local_agg_dum6 "Services to the person"
	
	gen local2_agg=local_agg
	replace local2_agg=7 if ateco07_2d=="69" //  
	replace local2_agg=8 if ateco07_2d=="70" | ateco07_2d=="71"  //  Management, Consulting and testing
	replace local2_agg=9 if  ateco07_2d=="80" // Security
	replace local2_agg=10 if  ateco07_2d=="77" // Rental
	
	tab local2_agg, gen(local2_agg_dum)
	label var local2_agg_dum1 "Retail"
	label var local2_agg_dum2 "Warehouse"
	label var local2_agg_dum3 "Hotels and lodging"
	label var local2_agg_dum4 "Restaurants"
	label var local2_agg_dum5 "Mantainance of appliances and other goods"
	label var local2_agg_dum6 "Services to the person"
	label var local2_agg_dum7 "Legal and Accounting Consulting"
	label var local2_agg_dum8 "Management, Consulting, Testing"
	label var local2_agg_dum9 "Security"
	label var local2_agg_dum10 "Rental"
	
	* a and b
	gen atrisk=1 if ateco07_2d=="38"
	* c and d
	replace atrisk=1 if ateco_07==81100
	replace atrisk=1 if ateco_07==81200
	replace atrisk=1 if ateco_07==89901
	replace atrisk=1 if ateco_07==89909
	replace atrisk=1 if ateco_07==99001
	replace atrisk=1 if ateco_07==99009
	replace atrisk=1 if ateco_07==236100
	replace atrisk=1 if ateco_07==236300
	replace atrisk=1 if ateco_07==236900
	replace atrisk=1 if ateco_07==192040
	replace atrisk=1 if ateco_07==431200
	* e and g
	replace atrisk=1 if ateco_07==771200
	replace atrisk=1 if ateco_07==773993
	replace atrisk=1 if ateco_07==773999
	replace atrisk=1 if ateco_07==439902
	* h
	replace atrisk=1 if ateco_07==494100
	* i
	replace atrisk=1 if ateco_07==801000
	replace atrisk=0 if atrisk==. & ateco_07!=.
	
	** Construct variables for collapse:
	local variables "dipendenti_gen dipendenti_feb dipendenti_mar dipendenti_apr dipendenti_mag dipendenti_giu dipendenti_lug dipendenti_ago dipendenti_set dipendenti_ott dipendenti_nov dipendenti_dic dipendenti_part_time_gen dipendenti_part_time_feb dipendenti_part_time_mar dipendenti_part_time_apr dipendenti_part_time_mag dipendenti_part_time_giu dipendenti_part_time_lug dipendenti_part_time_ago dipendenti_part_time_set dipendenti_part_time_ott dipendenti_part_time_nov dipendenti_part_time_dic forza_aziendale_gen forza_aziendale_feb forza_aziendale_mar forza_aziendale_apr forza_aziendale_mag forza_aziendale_giu forza_aziendale_lug forza_aziendale_ago forza_aziendale_set forza_aziendale_ott forza_aziendale_nov forza_aziendale_dic dipendenti retribuzione_complessiva stagionali indeterm determ media_dir media_imp media_ope media_app media_nc birth death f g dipendenti_full_time dipendenti_part_time birth_ia death_ia birth_re death_temp death_def death_susp birth_ia_re death_ia_temp death_ia_def death_ia_susp birth_ia2 death_ia2 birth_ia2_re death_ia2_temp death_ia2_def death_ia2_susp"
	foreach var of local variables {
		bys id_collapse: egen `var'_c=total(`var')
	}

	local variables dir imp app ope nc
	foreach var of local variables {
		gen retmedmens_`var'_weighted=retmedmens_`var'*media_`var'
		bys id_collapse: egen retmedmens_`var'_c=total(retmedmens_`var'_weighted)
	}
	
	gen retmedmens_tot_c=retmedmens_dir_c+ retmedmens_imp_c +retmedmens_app_c+ retmedmens_ope_c +retmedmens_nc_c

	bys id_collapse: egen n_aziende=count(id_azienda)	
	
	gen n_az=1
	gen n_imp=1 if id_azienda== id_azienda_madre
	
	bys id_collapse: egen n_imp_c=total(n_imp)
	drop n_imp
	rename n_imp_c n_imp
	
	gen n_imp2=1 if id_azienda==id_azienda_madre_ale
	bys id_collapse: egen n_imp2_c=total(n_imp2)
	drop n_imp2
	rename n_imp2_c n_imp2
	
	gen ret_comp=retribuzione_complessiva
	local variables "dipendenti_gen dipendenti_feb dipendenti_mar dipendenti_apr dipendenti_mag dipendenti_giu dipendenti_lug dipendenti_ago dipendenti_set dipendenti_ott dipendenti_nov dipendenti_dic dipendenti_part_time_gen dipendenti_part_time_feb dipendenti_part_time_mar dipendenti_part_time_apr dipendenti_part_time_mag dipendenti_part_time_giu dipendenti_part_time_lug dipendenti_part_time_ago dipendenti_part_time_set dipendenti_part_time_ott dipendenti_part_time_nov dipendenti_part_time_dic forza_aziendale_gen forza_aziendale_feb forza_aziendale_mar forza_aziendale_apr forza_aziendale_mag forza_aziendale_giu forza_aziendale_lug forza_aziendale_ago forza_aziendale_set forza_aziendale_ott forza_aziendale_nov forza_aziendale_dic dipendenti retribuzione_complessiva stagionali indeterm determ media_dir media_imp media_ope media_app media_nc birth death f g dipendenti_full_time dipendenti_part_time n_az birth_ia death_ia birth_re death_temp death_def death_susp birth_ia_re death_ia_temp death_ia_def death_ia_susp n_imp ret_comp n_imp2 birth_ia2 death_ia2 birth_ia2_re death_ia2_temp death_ia2_def death_ia2_susp"
	foreach var of local variables {
		* Waste disposal
		gen `var'_wd=`var'*ateco_07_agg_dumm12
		* Construction
		gen `var'_co=`var'*ateco_07_agg_dumm13
		* Local
		gen `var'_l=`var'*local
		gen `var'_l2=`var'*local2
		* At Risk
		gen `var'_ar=`var'*atrisk
		* Collapsed variables
		bys id_collapse: egen `var'_wd_c=total(`var'_wd)
		bys id_collapse: egen `var'_co_c=total(`var'_co)
		bys id_collapse: egen `var'_l_c=total(`var'_l)
		bys id_collapse: egen `var'_l2_c=total(`var'_l2)
		bys id_collapse: egen `var'_ar_c=total(`var'_ar)
		}

	local variables "ateco_07_agg_dumm1 ateco_07_agg_dumm2 ateco_07_agg_dumm3 ateco_07_agg_dumm4 ateco_07_agg_dumm5 ateco_07_agg_dumm6 ateco_07_agg_dumm7 ateco_07_agg_dumm8 ateco_07_agg_dumm9 ateco_07_agg_dumm10 ateco_07_agg_dumm11 ateco_07_agg_dumm12 ateco_07_agg_dumm13 ateco_07_agg_dumm14 ateco_07_agg_dumm15 ateco_07_agg_dumm16 ateco_07_agg_dumm17 ateco_07_agg_dumm18 ateco_07_agg_dumm19 ateco_07_agg_dumm20 ateco_07_agg_dumm21 ateco_07_agg_dumm22 ateco_07_agg_dumm23 ateco_07_agg_dumm24 ateco_07_agg_dumm25 ateco_07_agg_dumm26 ateco_07_agg_dumm27 ateco_07_agg_dumm28 ateco_07_agg_dumm29 ateco_07_agg_dumm30 ateco_07_agg_dumm31 ateco_07_agg_dumm32 ateco_07_agg_dumm33"
	foreach var of local variables {
		bys id_collapse: egen `var'_c=total(`var')
		}
	
	gen prova=ateco_07_agg_dumm1_c +ateco_07_agg_dumm2_c +ateco_07_agg_dumm3_c + ///
	ateco_07_agg_dumm4_c +ateco_07_agg_dumm5_c +ateco_07_agg_dumm6_c+ ///
	ateco_07_agg_dumm7_c+ ateco_07_agg_dumm8_c +ateco_07_agg_dumm9_c+ ///
	ateco_07_agg_dumm10_c+ ateco_07_agg_dumm11_c+ ateco_07_agg_dumm12_c+ ///
	ateco_07_agg_dumm13_c +ateco_07_agg_dumm14_c+ ateco_07_agg_dumm15_c + ///
	ateco_07_agg_dumm16_c+ ateco_07_agg_dumm17_c+ ateco_07_agg_dumm18_c+ ///
	ateco_07_agg_dumm19_c+ ateco_07_agg_dumm20_c +ateco_07_agg_dumm21_c + ///
	ateco_07_agg_dumm22_c +ateco_07_agg_dumm23_c+ ateco_07_agg_dumm24_c + ///
	ateco_07_agg_dumm25_c+ ateco_07_agg_dumm26_c +ateco_07_agg_dumm27_c+ ///
	ateco_07_agg_dumm28_c+ ateco_07_agg_dumm29_c+ ateco_07_agg_dumm30_c+ ///
	ateco_07_agg_dumm31_c+ ateco_07_agg_dumm32_c +ateco_07_agg_dumm33_c
	
	* Check that the number of the azienda_id actually sums up to the total number 
	*	of azienda_id in each municipality and year
	assert prova== n_aziende
	drop prova
	
	local variables "local local2 local_agg_dum1 local_agg_dum2 local_agg_dum3 local_agg_dum4 local_agg_dum5 local_agg_dum6 local2_agg_dum1 local2_agg_dum2 local2_agg_dum3 local2_agg_dum4 local2_agg_dum5 local2_agg_dum6 local2_agg_dum7 local2_agg_dum8 local2_agg_dum9 local2_agg_dum10"
		foreach var of local variables {
		bys id_collapse: egen `var'_c=total(`var')
		}
	
	gen prova_local=local_agg_dum1_c +local_agg_dum2_c+ local_agg_dum3_c+ ///
		local_agg_dum4_c +local_agg_dum5_c+ local_agg_dum6_c
	assert prova_local==local_c
	drop prova_local
	
	gen prova_local2=local2_agg_dum1_c +local2_agg_dum2_c+ local2_agg_dum3_c+ ///
		local2_agg_dum4_c +local2_agg_dum5_c+ local2_agg_dum6_c + local2_agg_dum7_c ///
		+local2_agg_dum8_c + local2_agg_dum9_c+ local2_agg_dum10_c
	assert prova_local2==local2_c
	drop prova_local2
	
	keep codice_comune anno id_collapse provincia* *_c n_aziende comune n_imp n_imp2

	* Rename variables
	local variables "d0 dipendenti_gen dipendenti_feb dipendenti_mar dipendenti_apr dipendenti_mag dipendenti_giu dipendenti_lug dipendenti_ago dipendenti_set dipendenti_ott dipendenti_nov dipendenti_dic dipendenti_part_time_gen dipendenti_part_time_feb dipendenti_part_time_mar dipendenti_part_time_apr dipendenti_part_time_mag dipendenti_part_time_giu dipendenti_part_time_lug dipendenti_part_time_ago dipendenti_part_time_set dipendenti_part_time_ott dipendenti_part_time_nov dipendenti_part_time_dic forza_aziendale_gen forza_aziendale_feb forza_aziendale_mar forza_aziendale_apr forza_aziendale_mag forza_aziendale_giu forza_aziendale_lug forza_aziendale_ago forza_aziendale_set forza_aziendale_ott forza_aziendale_nov forza_aziendale_dic dipendenti retribuzione_complessiva stagionali indeterm determ media_dir media_imp media_ope media_app media_nc birth death f g treated n_shocks retmedmens_dir retmedmens_imp retmedmens_app retmedmens_ope retmedmens_nc retmedmens_tot dipendenti_full_time dipendenti_part_time birth_ia death_ia birth_re death_temp death_def death_susp birth_ia_re death_ia_temp death_ia_def death_ia_susp birth_ia2 death_ia2 birth_ia2_re death_ia2_temp death_ia2_def death_ia2_susp"
	foreach var of local variables {
		rename `var'_c  `var'
	}
	local variables "ateco_07_agg_dumm1 ateco_07_agg_dumm2 ateco_07_agg_dumm3 ateco_07_agg_dumm4 ateco_07_agg_dumm5 ateco_07_agg_dumm6 ateco_07_agg_dumm7 ateco_07_agg_dumm8 ateco_07_agg_dumm9 ateco_07_agg_dumm10 ateco_07_agg_dumm11 ateco_07_agg_dumm12 ateco_07_agg_dumm13 ateco_07_agg_dumm14 ateco_07_agg_dumm15 ateco_07_agg_dumm16 ateco_07_agg_dumm17 ateco_07_agg_dumm18 ateco_07_agg_dumm19 ateco_07_agg_dumm20 ateco_07_agg_dumm21 ateco_07_agg_dumm22 ateco_07_agg_dumm23 ateco_07_agg_dumm24 ateco_07_agg_dumm25 ateco_07_agg_dumm26 ateco_07_agg_dumm27 ateco_07_agg_dumm28 ateco_07_agg_dumm29 ateco_07_agg_dumm30 ateco_07_agg_dumm31 ateco_07_agg_dumm32 ateco_07_agg_dumm33"
	foreach var of local variables {
		rename `var'_c  `var'
	}
	local variables "dipendenti_gen dipendenti_feb dipendenti_mar dipendenti_apr dipendenti_mag dipendenti_giu dipendenti_lug dipendenti_ago dipendenti_set dipendenti_ott dipendenti_nov dipendenti_dic dipendenti_part_time_gen dipendenti_part_time_feb dipendenti_part_time_mar dipendenti_part_time_apr dipendenti_part_time_mag dipendenti_part_time_giu dipendenti_part_time_lug dipendenti_part_time_ago dipendenti_part_time_set dipendenti_part_time_ott dipendenti_part_time_nov dipendenti_part_time_dic forza_aziendale_gen forza_aziendale_feb forza_aziendale_mar forza_aziendale_apr forza_aziendale_mag forza_aziendale_giu forza_aziendale_lug forza_aziendale_ago forza_aziendale_set forza_aziendale_ott forza_aziendale_nov forza_aziendale_dic dipendenti retribuzione_complessiva stagionali indeterm determ media_dir media_imp media_ope media_app media_nc birth death f g dipendenti_full_time dipendenti_part_time n_az birth_ia death_ia birth_re death_temp death_def death_susp birth_ia_re death_ia_temp death_ia_def death_ia_susp n_imp ret_comp n_imp2 birth_ia2 death_ia2 birth_ia2_re death_ia2_temp death_ia2_def death_ia2_susp"
	foreach var of local variables {
		rename `var'_wd_c `var'_wd
		rename `var'_co_c `var'_co
		rename `var'_l_c `var'_l
		rename `var'_l2_c `var'_l2
		rename `var'_ar_c `var'_ar
	}

	label var ateco_07_agg_dumm1 "Food and Drink"
	label var ateco_07_agg_dumm2 "Tobacco"
	label var ateco_07_agg_dumm3 "Textile-Garment-Leather"
	label var ateco_07_agg_dumm4 "Wood and Paper"
	label var ateco_07_agg_dumm5 "Oil"
	label var ateco_07_agg_dumm6 "Chemical and Pharmaceutical"
	label var ateco_07_agg_dumm7 "Plastic and Metal"
	label var ateco_07_agg_dumm8 "Vehicles-Machines-Appliances"
	label var ateco_07_agg_dumm9 "Other Manufacturing"
	label var ateco_07_agg_dumm10 "Mantainance/Repair/Installation"
	label var ateco_07_agg_dumm11 "Electricity/Gas/Vapor"
	label var ateco_07_agg_dumm12 "Waste Disposal"
	label var ateco_07_agg_dumm13 "Construction"
	label var ateco_07_agg_dumm14 "Car dealing"
	label var ateco_07_agg_dumm15 "Whole Sale"
	label var ateco_07_agg_dumm16 "Retail"
	label var ateco_07_agg_dumm17 "Transportation and Warehouse"
	label var ateco_07_agg_dumm18 "Tourism"
	label var ateco_07_agg_dumm19 "Information and Communication"
	label var ateco_07_agg_dumm20 "Finance and Insurance"
	label var ateco_07_agg_dumm21 "Real Estate"
	label var ateco_07_agg_dumm22 "Scientific and Professiontal Services"
	label var ateco_07_agg_dumm23 "Rental"
	label var ateco_07_agg_dumm24 "Support to Firms"
	label var ateco_07_agg_dumm25 "Education"
	label var ateco_07_agg_dumm26 "Health"
	label var ateco_07_agg_dumm27 "Services to the Person"
	label var ateco_07_agg_dumm28 "Sport and Entertainment"
	label var ateco_07_agg_dumm29 "Associations"
	label var ateco_07_agg_dumm30 "Repair Home Appl. and Comp."
	label var ateco_07_agg_dumm31 "Ag. and Fishing"
	label var ateco_07_agg_dumm32 "Mining and Extraction"
	label var ateco_07_agg_dumm33 "Other"
	
	foreach num of numlist 1/33 {
	rename ateco_07_agg_dumm`num' n_az_at07_`num'
	}
	
	foreach num of numlist 1/33 {
	gen fr_az_at07_`num'= n_az_at07_`num'/n_aziende
	}
	label var fr_az_at07_1 "Food and Drink"
	label var fr_az_at07_2 "Tobacco"
	label var fr_az_at07_3 "Textile-Garment-Leather"
	label var fr_az_at07_4 "Wood and Paper"
	label var fr_az_at07_5 "Oil"
	label var fr_az_at07_6 "Chemical and Pharmaceutical"
	label var fr_az_at07_7 "Plastic and Metal"
	label var fr_az_at07_8 "Vehicles-Machines-Appliances"
	label var fr_az_at07_9 "Other Manufacturing"
	label var fr_az_at07_10 "Mantainance/Repair/Installation"
	label var fr_az_at07_11 "Electricity/Gas/Vapor"
	label var fr_az_at07_12 "Waste Disposal"
	label var fr_az_at07_13 "Construction"
	label var fr_az_at07_14 "Car dealing"
	label var fr_az_at07_15 "Whole Sale"
	label var fr_az_at07_16 "Retail"
	label var fr_az_at07_17 "Transportation and Warehouse"
	label var fr_az_at07_18 "Tourism"
	label var fr_az_at07_19 "Information and Communication"
	label var fr_az_at07_20 "Finance and Insurance"
	label var fr_az_at07_21 "Real Estate"
	label var fr_az_at07_22 "Scientific and Professiontal Services"
	label var fr_az_at07_23 "Rental"
	label var fr_az_at07_24 "Support to Firms"
	label var fr_az_at07_25 "Education"
	label var fr_az_at07_26 "Health"
	label var fr_az_at07_27 "Services to the Person"
	label var fr_az_at07_28 "Sport and Entertainment"
	label var fr_az_at07_29 "Associations"
	label var fr_az_at07_30 "Repair Home Appl. and Comp."
	label var fr_az_at07_31 "Ag. and Fishing"
	label var fr_az_at07_32 "Mining and Extraction"
	label var fr_az_at07_33 "Other"
 
	gen prova2=n_az_at07_1 +n_az_at07_2 +n_az_at07_3+ n_az_at07_4+ n_az_at07_5+ ///
	n_az_at07_6+ n_az_at07_7 +n_az_at07_8+ n_az_at07_9+ n_az_at07_10+ ///
	n_az_at07_11+ n_az_at07_12+ n_az_at07_13+ n_az_at07_14+ n_az_at07_15 + ///
	n_az_at07_16 + n_az_at07_17+ n_az_at07_18+ n_az_at07_19+ ///
	n_az_at07_20+ n_az_at07_21+ n_az_at07_22+ n_az_at07_23+ n_az_at07_24 + ///
	n_az_at07_25+ n_az_at07_26+ n_az_at07_27+ n_az_at07_28+ n_az_at07_29+ ///
	n_az_at07_30 +n_az_at07_31+ n_az_at07_32 +n_az_at07_33	
	
	* Check that the number of the azienda_id actually sums up to the total number 
	*	of azienda_id in each municipality and year
	assert prova2== n_aziende
	drop prova2
	
	gen prova3=fr_az_at07_1 +fr_az_at07_2 +fr_az_at07_3+ fr_az_at07_4+ fr_az_at07_5+ ///
	fr_az_at07_6+ fr_az_at07_7 +fr_az_at07_8+ fr_az_at07_9+ fr_az_at07_10+ ///
	fr_az_at07_11+ fr_az_at07_12+ fr_az_at07_13+ fr_az_at07_14+ fr_az_at07_15 + ///
	fr_az_at07_16 + fr_az_at07_17+ fr_az_at07_18+ fr_az_at07_19+ ///
	fr_az_at07_20+ fr_az_at07_21+ fr_az_at07_22+ fr_az_at07_23+ fr_az_at07_24 + ///
	fr_az_at07_25+ fr_az_at07_26+ fr_az_at07_27+ fr_az_at07_28+ fr_az_at07_29+ ///
	fr_az_at07_30 +fr_az_at07_31+ fr_az_at07_32 +fr_az_at07_33	
	
	* Check that the sum over the aggregated ateco codes is one (up to some rounding
	*	error)
	assert prova3>=0.999

	local variables "local local2 local_agg_dum1 local_agg_dum2 local_agg_dum3 local_agg_dum4 local_agg_dum5 local_agg_dum6 local2_agg_dum1 local2_agg_dum2 local2_agg_dum3 local2_agg_dum4 local2_agg_dum5 local2_agg_dum6 local2_agg_dum7 local2_agg_dum8 local2_agg_dum9 local2_agg_dum10"
	foreach var of local variables {
		rename `var'_c  `var'
	}
	rename local n_az_local
	foreach num of numlist 1/6 {
	rename local_agg_dum`num' n_az_local_`num'
	}
	
	foreach num of numlist 1/6 {
	gen fr_az_local_`num'= n_az_local_`num'/n_az_local
	}
	
	rename local2 n_az_local2
	foreach num of numlist 1/10 {
	rename local2_agg_dum`num' n_az_local2_`num'
	}
	
	foreach num of numlist 1/10 {
	gen fr_az_local2_`num'= n_az_local2_`num'/n_az_local2
	}
	
	gen prova4=fr_az_local_1+fr_az_local_2+fr_az_local_3+fr_az_local_4+ ///
		fr_az_local_5+ fr_az_local_6
	* Check that the sum over the aggregated local codes is one (up to some rounding
	*	error)
	assert prova4>=0.999	
	drop prova4
	
	gen prova5=fr_az_local2_1+fr_az_local2_2+fr_az_local2_3+fr_az_local2_4+ ///
		fr_az_local2_5+ fr_az_local2_6+fr_az_local2_7+fr_az_local2_8+ ///
		fr_az_local2_9+fr_az_local2_10
	* Check that the sum over the aggregated local codes is one (up to some rounding
	*	error)
	assert prova5>=0.999	
	drop prova5
	
	label var fr_az_local_1 "Retail"
	label var fr_az_local_2 "Warehous4e"
	label var fr_az_local_3 "Hotels and lodging"
	label var fr_az_local_4 "Restaurants"
	label var fr_az_local_5 "Mantainance of appliances and other goods"
	label var fr_az_local_6 "Services to the person"
	

	label var fr_az_local2_1 "Retail"
	label var fr_az_local2_2 "Warehouse"
	label var fr_az_local2_3 "Hotels and lodging"
	label var fr_az_local2_4 "Restaurants"
	label var fr_az_local2_5 "Mantainance of appliances and other goods"
	label var fr_az_local2_6 "Services to the person"
	label var fr_az_local2_7 "Legal and Accounting Consulting"
	label var fr_az_local2_8 "Management, Consulting, Testing"
	label var fr_az_local2_9 "Security"
	label var fr_az_local2_10 "Rental"
	
	* Collapse 
	bys id_collapse: gen obs=_n
	keep if obs==1
	
	order codice_comune anno provincia* 
	
	* Merge regions
	rename provincia_sede provincia
	merge m:1 provincia using "data\province_region.dta"
	drop if provincia==""
	assert _merge==3
	drop _merge
	rename provincia provincia_sede

	compress
	save "data/municipality_year_1983_2004.dta", replace
	
	
	* 5) BUILD FIRM-YEAR PANEL 2016-2017 

	use "data/visitinps_aziende_annuali_2005_2016.dta", clear
	keep if anno ==2016
	append using "data/visitinps_aziende_annuali_2017.dta"

	tostring data_costituzione, replace
	tostring data_cessazione, replace
	gen anno_costituzione=substr(data_costituzione, 1, 4)
	gen anno_cessazione=substr(data_cessazione, 1, 4)
	destring anno_cessazione, replace
	destring anno_costituzione, replace
	gen birth=1 if anno==anno_costituzione
	gen death=1 if anno==anno_cessazione
	
	drop if anno_costituzione>anno_cessazione

	egen id_collapse=group(codice_comune anno)

	gen f=1 if tipo_codice=="F"
	gen g=1 if tipo_codice=="G"

	* Merge with Anagrafica Aziende
	merge m:1 id_azienda id_impresa data_costituzione using "E:\DatiVisitinps\Dati dta\Anagrafiche\visitinps_anagrafica_aziende.dta" , ///
		keepusing(forma_giuridica id_azienda_madre tipo_cessazione data_riattivazione cap comune)

	keep if _merge==3 
	
	merge m:1 id_azienda using "data/id_azienda_madre_ale.dta", gen(m_id_az)
	drop if m_id_az==2
	gen double id_azienda_madre_ale=id_azienda_madre if m_id_az==3
	
	
	format id_azienda %19.0f
	
	gen birth_ia=1 if birth==1 & id_azienda==id_azienda_madre 
	gen death_ia=1 if death==1 & id_azienda==id_azienda_madre 
	
	gen birth_re=1 if anno==anno_costituzione & tipo_cessazione==4 
	gen death_temp=1 if anno==anno_cessazione & tipo_cessazione==1 
	gen death_def=1 if anno==anno_cessazione & tipo_cessazione==2 
	gen death_susp=1 if anno==anno_cessazione & tipo_cessazione==3 
	gen birth_ia_re=1 if anno==anno_costituzione & tipo_cessazione==4 & ///
		id_azienda==id_azienda_madre 
	gen death_ia_temp=1 if anno==anno_cessazione & tipo_cessazione==1 & ///
		id_azienda==id_azienda_madre 
	gen death_ia_def=1 if anno==anno_cessazione & tipo_cessazione==2 & ///
		id_azienda==id_azienda_madre 
	gen death_ia_susp=1 if anno==anno_cessazione & tipo_cessazione==3 & ///
		id_azienda==id_azienda_madre 
	
	gen birth_ia2=1 if birth==1 & id_azienda==id_azienda_madre_ale
	gen death_ia2=1 if death==1 & id_azienda==id_azienda_madre_ale
	
	gen birth_ia2_re=1 if anno==anno_costituzione & tipo_cessazione==4 & ///
		id_azienda==id_azienda_madre_ale
	gen death_ia2_temp=1 if anno==anno_cessazione & tipo_cessazione==1 & ///
		id_azienda==id_azienda_madre_ale
	gen death_ia2_def=1 if anno==anno_cessazione & tipo_cessazione==2 & ///
		id_azienda==id_azienda_madre_ale 
	gen death_ia2_susp=1 if anno==anno_cessazione & tipo_cessazione==3 & ///
		id_azienda==id_azienda_madre_ale
		
	* Ateco 07
	replace ateco_07=. if ateco_07==0
	replace ateco_07=. if ateco_07>990000
	
	* drop if Ateco 07 is missing
	drop if ateco_07==.
	
	tostring ateco_07, gen(ateco_07_string)
	gen l=length(ateco_07_string)
	gen ateco07_2d=substr(ateco_07_string, 1,2) if l==6
	replace ateco07_2d=substr(ateco_07_string, 1,1) if l==5

	* Ateco 07 Aggregate
	gen ateco_07_agg=1 if ateco07_2d=="10" | ateco07_2d=="11"
	replace ateco_07_agg=2 if ateco07_2d=="12"
	replace ateco_07_agg=3 if ateco07_2d=="13" | ateco07_2d=="14" | ateco07_2d=="15"
	replace ateco_07_agg=4 if ateco07_2d=="16" | ateco07_2d=="17" | ateco07_2d=="18"
	replace ateco_07_agg=5 if ateco07_2d=="19"
	replace ateco_07_agg=6 if ateco07_2d=="20" | ateco07_2d=="21"
	replace ateco_07_agg=7 if ateco07_2d=="22" | ateco07_2d=="23"| ateco07_2d=="24"| ateco07_2d=="25"
	replace ateco_07_agg=8 if ateco07_2d=="26" | ateco07_2d=="27"| ateco07_2d=="28"| ateco07_2d=="29"| ateco07_2d=="30"
	replace ateco_07_agg=9 if ateco07_2d=="31" | ateco07_2d=="32"
	replace ateco_07_agg=10 if ateco07_2d=="33"
	replace ateco_07_agg=11 if ateco07_2d=="35" 
	replace ateco_07_agg=12 if ateco07_2d=="36" | ateco07_2d=="37"  | ateco07_2d=="38"  | ateco07_2d=="39"
	replace ateco_07_agg=13 if ateco07_2d=="41" | ateco07_2d=="42" | ateco07_2d=="43"
	replace ateco_07_agg=14 if ateco07_2d=="45"
	replace ateco_07_agg=15 if ateco07_2d=="46" 
	replace ateco_07_agg=16 if ateco07_2d=="47"
	replace ateco_07_agg=17 if ateco07_2d=="49" | ateco07_2d=="50" | ateco07_2d=="51" | ateco07_2d=="52" | ateco07_2d=="53"
	replace ateco_07_agg=18 if ateco07_2d=="55" | ateco07_2d=="56" | ateco07_2d=="79"
	replace ateco_07_agg=19 if ateco07_2d=="58" | ateco07_2d=="59" | ateco07_2d=="60" | ateco07_2d=="61" | ateco07_2d=="62" | ateco07_2d=="63"
	replace ateco_07_agg=20 if ateco07_2d=="64" | ateco07_2d=="65" | ateco07_2d=="66"
	replace ateco_07_agg=21 if ateco07_2d=="68"
	replace ateco_07_agg=22 if ateco07_2d=="69" | ateco07_2d=="70" | ateco07_2d=="70" | ateco07_2d=="71" | ateco07_2d=="72" | ateco07_2d=="73" | ateco07_2d=="74" | ateco07_2d=="75"
	replace ateco_07_agg=23 if ateco07_2d=="77" 
	replace ateco_07_agg=24 if ateco07_2d=="80" | ateco07_2d=="81" | ateco07_2d=="82"
	replace ateco_07_agg=25 if ateco07_2d=="85" 
	replace ateco_07_agg=26 if ateco07_2d=="86" | ateco07_2d=="87" | ateco07_2d=="88"
	replace ateco_07_agg=27 if ateco07_2d=="96" 
	replace ateco_07_agg=28 if ateco07_2d=="93"
	replace ateco_07_agg=29 if ateco07_2d=="94" 
	replace ateco_07_agg=30 if ateco07_2d=="95" 
	replace ateco_07_agg=31 if ateco07_2d=="1" | ateco07_2d=="2" | ateco07_2d=="3"
	replace ateco_07_agg=32 if ateco07_2d=="5" | ateco07_2d=="6" | ateco07_2d=="7" | ateco07_2d=="8" | ateco07_2d=="9"
	replace ateco_07_agg=33 if ateco_07_agg==. & ateco07_2d!=""


	label define ateco_07_agg 1 "Food and Drink" 2 "Tobacco" 3 "Textile-Garment-Leather" ///
		4 "Wood and Paper" 5 "Oil" 6 "Chemical and Pharmaceutical" 7 "Plastic and Metal" ///
		8 "Vehicles-Machines-Appliances" 9 "Other Manufacturing" 10 "Mantainance/Repair/Installation" ///
		11 "Electricity/Gas/Vapor" 12 "Waste Disposal" 13 "Construction" 14 "Car dealing" ///
		15 "Whole Sale" 16 "Retail" 17 "Transportation and Warehouse" 18 "Tourism" ///
		19 "Information and Communication" 20 "Finance and Insurance" 21 "Real Estate" ///
		22 "Scientific and Professiontal Services" 23 "Rental" 24 "Support to Firms" ///
		25 "Education" 26 "Health" 27 "Services to the Person" 28 "Sport and Entertainment" ///
		29 "Associations" 30 "Repair Home Appl. and Comp." 31 "Ag. and Fishing" ///
		32 "Mining and Extraction" 33"Other"
		
	label values ateco_07_agg ateco_07_agg

	tab ateco_07_agg, gen(ateco_07_agg_dumm)

	label var ateco_07_agg_dumm1 "Food and Drink"
	label var ateco_07_agg_dumm2 "Tobacco"
	label var ateco_07_agg_dumm3 "Textile-Garment-Leather"
	label var ateco_07_agg_dumm4 "Wood and Paper"
	label var ateco_07_agg_dumm5 "Oil"
	label var ateco_07_agg_dumm6 "Chemical and Pharmaceutical"
	label var ateco_07_agg_dumm7 "Plastic and Metal"
	label var ateco_07_agg_dumm8 "Vehicles-Machines-Appliances"
	label var ateco_07_agg_dumm9 "Other Manufacturing"
	label var ateco_07_agg_dumm10 "Mantainance/Repair/Installation"
	label var ateco_07_agg_dumm11 "Electricity/Gas/Vapor"
	label var ateco_07_agg_dumm12 "Waste Disposal"
	label var ateco_07_agg_dumm13 "Construction"
	label var ateco_07_agg_dumm14 "Car dealing"
	label var ateco_07_agg_dumm15 "Whole Sale"
	label var ateco_07_agg_dumm16 "Retail"
	label var ateco_07_agg_dumm17 "Transportation and Warehouse"
	label var ateco_07_agg_dumm18 "Tourism"
	label var ateco_07_agg_dumm19 "Information and Communication"
	label var ateco_07_agg_dumm20 "Finance and Insurance"
	label var ateco_07_agg_dumm21 "Real Estate"
	label var ateco_07_agg_dumm22 "Scientific and Professiontal Services"
	label var ateco_07_agg_dumm23 "Rental"
	label var ateco_07_agg_dumm24 "Support to Firms"
	label var ateco_07_agg_dumm25 "Education"
	label var ateco_07_agg_dumm26 "Health"
	label var ateco_07_agg_dumm27 "Services to the Person"
	label var ateco_07_agg_dumm28 "Sport and Entertainment"
	label var ateco_07_agg_dumm29 "Associations"
	label var ateco_07_agg_dumm30 "Repair Home Appl. and Comp."
	label var ateco_07_agg_dumm31 "Ag. and Fishing"
	label var ateco_07_agg_dumm32 "Mining and Extraction"
	label var ateco_07_agg_dumm33 "Other"

	* This variable identifies all the businesses which should be local
	gen local=1 if ateco07_2d=="47" /// Retail
		| ateco07_2d=="52" /// Warehouse
		| ateco07_2d=="55"  ///Tourism
		| ateco07_2d=="56"  /// Tourism
		| ateco07_2d=="95"  /// Riparazioni beni personali and Services to the person (next line)
		| ateco07_2d=="96"  	
	replace local=0 if local==. & ateco07_2d!="."

	* This variable identifies all the businesses which should be local defined in a
	*	broader way
	gen local2=local
	replace local2=1 if ateco07_2d=="77" /// Noleggio
		| ateco07_2d=="69" ///  Consulting
		| ateco07_2d=="70" ///  Analisi tecniche a collaudi
		| ateco07_2d=="71" ///  idem + vigilanza (next line)
		| ateco07_2d=="80"  

	gen local_agg=1 if ateco07_2d=="47" // Retail 	
	replace local_agg=2 if ateco07_2d=="52" // Warehouse
	replace local_agg=3 if ateco07_2d=="55"  // Hotels and lodging
	replace local_agg=4 if ateco07_2d=="56"  // Restaurants
	replace local_agg=5 if ateco07_2d=="95"  // Mantainance of appliances and other goods
	replace local_agg=6 if ateco07_2d=="96"  // Services to the person
	
	tab local_agg, gen(local_agg_dum)
	label var local_agg_dum1 "Retail"
	label var local_agg_dum2 "Warehous4e"
	label var local_agg_dum3 "Hotels and lodging"
	label var local_agg_dum4 "Restaurants"
	label var local_agg_dum5 "Mantainance of appliances and other goods"
	label var local_agg_dum6 "Services to the person"
	
	gen local2_agg=local_agg
	replace local2_agg=7 if ateco07_2d=="69" //  
	replace local2_agg=8 if ateco07_2d=="70" | ateco07_2d=="71"  //  Management, Consulting and testing
	replace local2_agg=9 if  ateco07_2d=="80" // Security
	replace local2_agg=10 if  ateco07_2d=="77" // Rental
	
	tab local2_agg, gen(local2_agg_dum)
	label var local2_agg_dum1 "Retail"
	label var local2_agg_dum2 "Warehouse"
	label var local2_agg_dum3 "Hotels and lodging"
	label var local2_agg_dum4 "Restaurants"
	label var local2_agg_dum5 "Mantainance of appliances and other goods"
	label var local2_agg_dum6 "Services to the person"
	label var local2_agg_dum7 "Legal and Accounting Consulting"
	label var local2_agg_dum8 "Management, Consulting, Testing"
	label var local2_agg_dum9 "Security"
	label var local2_agg_dum10 "Rental"
		
	* a and b
	gen atrisk=1 if ateco07_2d=="38"
	* c and d
	replace atrisk=1 if ateco_07==81100
	replace atrisk=1 if ateco_07==81200
	replace atrisk=1 if ateco_07==89901
	replace atrisk=1 if ateco_07==89909
	replace atrisk=1 if ateco_07==99001
	replace atrisk=1 if ateco_07==99009
	replace atrisk=1 if ateco_07==236100
	replace atrisk=1 if ateco_07==236300
	replace atrisk=1 if ateco_07==236900
	replace atrisk=1 if ateco_07==192040
	replace atrisk=1 if ateco_07==431200
	* e and g
	replace atrisk=1 if ateco_07==771200
	replace atrisk=1 if ateco_07==773993
	replace atrisk=1 if ateco_07==773999
	replace atrisk=1 if ateco_07==439902
	* h
	replace atrisk=1 if ateco_07==494100
	* i
	replace atrisk=1 if ateco_07==801000
	replace atrisk=0 if atrisk==. & ateco_07!=.
	
	** Construct variables for collapse:
	local variables "dipendenti_gen dipendenti_feb dipendenti_mar dipendenti_apr dipendenti_mag dipendenti_giu dipendenti_lug dipendenti_ago dipendenti_set dipendenti_ott dipendenti_nov dipendenti_dic dipendenti_part_time_gen dipendenti_part_time_feb dipendenti_part_time_mar dipendenti_part_time_apr dipendenti_part_time_mag dipendenti_part_time_giu dipendenti_part_time_lug dipendenti_part_time_ago dipendenti_part_time_set dipendenti_part_time_ott dipendenti_part_time_nov dipendenti_part_time_dic forza_aziendale_gen forza_aziendale_feb forza_aziendale_mar forza_aziendale_apr forza_aziendale_mag forza_aziendale_giu forza_aziendale_lug forza_aziendale_ago forza_aziendale_set forza_aziendale_ott forza_aziendale_nov forza_aziendale_dic dipendenti retribuzione_complessiva stagionali indeterm determ media_dir media_imp media_ope media_app media_nc birth death f g dipendenti_full_time dipendenti_part_time birth_ia death_ia birth_re death_temp death_def death_susp birth_ia_re death_ia_temp death_ia_def death_ia_susp birth_ia2 death_ia2 birth_ia2_re death_ia2_temp death_ia2_def death_ia2_susp"
	foreach var of local variables {
		bys id_collapse: egen `var'_c=total(`var')
	}

	local variables dir imp app ope nc
	foreach var of local variables {
		gen retmedmens_`var'_weighted=retmedmens_`var'*media_`var'
		bys id_collapse: egen retmedmens_`var'_c=total(retmedmens_`var'_weighted)
	}
	
	gen retmedmens_tot_c=retmedmens_dir_c+ retmedmens_imp_c +retmedmens_app_c+ retmedmens_ope_c +retmedmens_nc_c

	bys id_collapse: egen n_aziende=count(id_azienda)	
	
	gen n_az=1
	gen n_imp=1 if id_azienda== id_azienda_madre
	bys id_collapse: egen n_imp_c=total(n_imp)
	drop n_imp
	rename n_imp_c n_imp
	
	gen n_imp2=1 if id_azienda==id_azienda_madre_ale
	bys id_collapse: egen n_imp2_c=total(n_imp2)
	drop n_imp2
	rename n_imp2_c n_imp2
	
	gen ret_comp=retribuzione_complessiva
	local variables "dipendenti_gen dipendenti_feb dipendenti_mar dipendenti_apr dipendenti_mag dipendenti_giu dipendenti_lug dipendenti_ago dipendenti_set dipendenti_ott dipendenti_nov dipendenti_dic dipendenti_part_time_gen dipendenti_part_time_feb dipendenti_part_time_mar dipendenti_part_time_apr dipendenti_part_time_mag dipendenti_part_time_giu dipendenti_part_time_lug dipendenti_part_time_ago dipendenti_part_time_set dipendenti_part_time_ott dipendenti_part_time_nov dipendenti_part_time_dic forza_aziendale_gen forza_aziendale_feb forza_aziendale_mar forza_aziendale_apr forza_aziendale_mag forza_aziendale_giu forza_aziendale_lug forza_aziendale_ago forza_aziendale_set forza_aziendale_ott forza_aziendale_nov forza_aziendale_dic dipendenti retribuzione_complessiva stagionali indeterm determ media_dir media_imp media_ope media_app media_nc birth death f g dipendenti_full_time dipendenti_part_time n_az n_imp birth_ia death_ia birth_re death_temp death_def death_susp birth_ia_re death_ia_temp death_ia_def death_ia_susp ret_comp n_imp2 birth_ia2 death_ia2 birth_ia2_re death_ia2_temp death_ia2_def death_ia2_susp"
	foreach var of local variables {
		* Waste disposal
		gen `var'_wd=`var'*ateco_07_agg_dumm12
		* Construction
		gen `var'_co=`var'*ateco_07_agg_dumm13
		* Local
		gen `var'_l=`var'*local
		gen `var'_l2=`var'*local2
		* At Risk
		gen `var'_ar=`var'*atrisk
		* Collapsed variables
		bys id_collapse: egen `var'_wd_c=total(`var'_wd)
		bys id_collapse: egen `var'_co_c=total(`var'_co)
		bys id_collapse: egen `var'_l_c=total(`var'_l)
		bys id_collapse: egen `var'_l2_c=total(`var'_l2)
		bys id_collapse: egen `var'_ar_c=total(`var'_ar)
		}

	local variables "ateco_07_agg_dumm1 ateco_07_agg_dumm2 ateco_07_agg_dumm3 ateco_07_agg_dumm4 ateco_07_agg_dumm5 ateco_07_agg_dumm6 ateco_07_agg_dumm7 ateco_07_agg_dumm8 ateco_07_agg_dumm9 ateco_07_agg_dumm10 ateco_07_agg_dumm11 ateco_07_agg_dumm12 ateco_07_agg_dumm13 ateco_07_agg_dumm14 ateco_07_agg_dumm15 ateco_07_agg_dumm16 ateco_07_agg_dumm17 ateco_07_agg_dumm18 ateco_07_agg_dumm19 ateco_07_agg_dumm20 ateco_07_agg_dumm21 ateco_07_agg_dumm22 ateco_07_agg_dumm23 ateco_07_agg_dumm24 ateco_07_agg_dumm25 ateco_07_agg_dumm26 ateco_07_agg_dumm27 ateco_07_agg_dumm28 ateco_07_agg_dumm29 ateco_07_agg_dumm30 ateco_07_agg_dumm31 ateco_07_agg_dumm32 ateco_07_agg_dumm33"
	foreach var of local variables {
		bys id_collapse: egen `var'_c=total(`var')
		}
	
	gen prova=ateco_07_agg_dumm1_c +ateco_07_agg_dumm2_c +ateco_07_agg_dumm3_c + ///
	ateco_07_agg_dumm4_c +ateco_07_agg_dumm5_c +ateco_07_agg_dumm6_c+ ///
	ateco_07_agg_dumm7_c+ ateco_07_agg_dumm8_c +ateco_07_agg_dumm9_c+ ///
	ateco_07_agg_dumm10_c+ ateco_07_agg_dumm11_c+ ateco_07_agg_dumm12_c+ ///
	ateco_07_agg_dumm13_c +ateco_07_agg_dumm14_c+ ateco_07_agg_dumm15_c + ///
	ateco_07_agg_dumm16_c+ ateco_07_agg_dumm17_c+ ateco_07_agg_dumm18_c+ ///
	ateco_07_agg_dumm19_c+ ateco_07_agg_dumm20_c +ateco_07_agg_dumm21_c + ///
	ateco_07_agg_dumm22_c +ateco_07_agg_dumm23_c+ ateco_07_agg_dumm24_c + ///
	ateco_07_agg_dumm25_c+ ateco_07_agg_dumm26_c +ateco_07_agg_dumm27_c+ ///
	ateco_07_agg_dumm28_c+ ateco_07_agg_dumm29_c+ ateco_07_agg_dumm30_c+ ///
	ateco_07_agg_dumm31_c+ ateco_07_agg_dumm32_c +ateco_07_agg_dumm33_c
	
	* Check that the number of the azienda_id actually sums up to the total number 
	*	of azienda_id in each municipality and year
	assert prova== n_aziende
	drop prova
	
	local variables "local local2 local_agg_dum1 local_agg_dum2 local_agg_dum3 local_agg_dum4 local_agg_dum5 local_agg_dum6 local2_agg_dum1 local2_agg_dum2 local2_agg_dum3 local2_agg_dum4 local2_agg_dum5 local2_agg_dum6 local2_agg_dum7 local2_agg_dum8 local2_agg_dum9 local2_agg_dum10"
		foreach var of local variables {
		bys id_collapse: egen `var'_c=total(`var')
		}
	
	gen prova_local=local_agg_dum1_c +local_agg_dum2_c+ local_agg_dum3_c+ ///
		local_agg_dum4_c +local_agg_dum5_c+ local_agg_dum6_c
	assert prova_local==local_c
	drop prova_local
	
	gen prova_local2=local2_agg_dum1_c +local2_agg_dum2_c+ local2_agg_dum3_c+ ///
		local2_agg_dum4_c +local2_agg_dum5_c+ local2_agg_dum6_c + local2_agg_dum7_c ///
		+local2_agg_dum8_c + local2_agg_dum9_c+ local2_agg_dum10_c
	assert prova_local2==local2_c
	drop prova_local2
	
	keep codice_comune anno id_collapse provincia* *_c n_aziende comune n_imp n_imp2

	* Rename variables
	local variables "dipendenti_gen dipendenti_feb dipendenti_mar dipendenti_apr dipendenti_mag dipendenti_giu dipendenti_lug dipendenti_ago dipendenti_set dipendenti_ott dipendenti_nov dipendenti_dic dipendenti_part_time_gen dipendenti_part_time_feb dipendenti_part_time_mar dipendenti_part_time_apr dipendenti_part_time_mag dipendenti_part_time_giu dipendenti_part_time_lug dipendenti_part_time_ago dipendenti_part_time_set dipendenti_part_time_ott dipendenti_part_time_nov dipendenti_part_time_dic forza_aziendale_gen forza_aziendale_feb forza_aziendale_mar forza_aziendale_apr forza_aziendale_mag forza_aziendale_giu forza_aziendale_lug forza_aziendale_ago forza_aziendale_set forza_aziendale_ott forza_aziendale_nov forza_aziendale_dic dipendenti retribuzione_complessiva stagionali indeterm determ media_dir media_imp media_ope media_app media_nc birth death f g retmedmens_dir retmedmens_imp retmedmens_app retmedmens_ope retmedmens_nc retmedmens_tot dipendenti_full_time dipendenti_part_time birth_ia death_ia birth_re death_temp death_def death_susp birth_ia_re death_ia_temp death_ia_def death_ia_susp birth_ia2 death_ia2 birth_ia2_re death_ia2_temp death_ia2_def death_ia2_susp"
	foreach var of local variables {
		rename `var'_c  `var'
	}
	local variables "ateco_07_agg_dumm1 ateco_07_agg_dumm2 ateco_07_agg_dumm3 ateco_07_agg_dumm4 ateco_07_agg_dumm5 ateco_07_agg_dumm6 ateco_07_agg_dumm7 ateco_07_agg_dumm8 ateco_07_agg_dumm9 ateco_07_agg_dumm10 ateco_07_agg_dumm11 ateco_07_agg_dumm12 ateco_07_agg_dumm13 ateco_07_agg_dumm14 ateco_07_agg_dumm15 ateco_07_agg_dumm16 ateco_07_agg_dumm17 ateco_07_agg_dumm18 ateco_07_agg_dumm19 ateco_07_agg_dumm20 ateco_07_agg_dumm21 ateco_07_agg_dumm22 ateco_07_agg_dumm23 ateco_07_agg_dumm24 ateco_07_agg_dumm25 ateco_07_agg_dumm26 ateco_07_agg_dumm27 ateco_07_agg_dumm28 ateco_07_agg_dumm29 ateco_07_agg_dumm30 ateco_07_agg_dumm31 ateco_07_agg_dumm32 ateco_07_agg_dumm33"
	foreach var of local variables {
		rename `var'_c  `var'
	}
	local variables "dipendenti_gen dipendenti_feb dipendenti_mar dipendenti_apr dipendenti_mag dipendenti_giu dipendenti_lug dipendenti_ago dipendenti_set dipendenti_ott dipendenti_nov dipendenti_dic dipendenti_part_time_gen dipendenti_part_time_feb dipendenti_part_time_mar dipendenti_part_time_apr dipendenti_part_time_mag dipendenti_part_time_giu dipendenti_part_time_lug dipendenti_part_time_ago dipendenti_part_time_set dipendenti_part_time_ott dipendenti_part_time_nov dipendenti_part_time_dic forza_aziendale_gen forza_aziendale_feb forza_aziendale_mar forza_aziendale_apr forza_aziendale_mag forza_aziendale_giu forza_aziendale_lug forza_aziendale_ago forza_aziendale_set forza_aziendale_ott forza_aziendale_nov forza_aziendale_dic dipendenti retribuzione_complessiva stagionali indeterm determ media_dir media_imp media_ope media_app media_nc birth death f g dipendenti_full_time dipendenti_part_time n_az n_imp birth_ia death_ia birth_re death_temp death_def death_susp birth_ia_re death_ia_temp death_ia_def death_ia_susp ret_comp n_imp2 birth_ia2 death_ia2 birth_ia2_re death_ia2_temp death_ia2_def death_ia2_susp"
	foreach var of local variables {
		rename `var'_wd_c `var'_wd
		rename `var'_co_c `var'_co
		rename `var'_l_c `var'_l
		rename `var'_l2_c `var'_l2
		rename `var'_ar_c `var'_ar
	}

	label var ateco_07_agg_dumm1 "Food and Drink"
	label var ateco_07_agg_dumm2 "Tobacco"
	label var ateco_07_agg_dumm3 "Textile-Garment-Leather"
	label var ateco_07_agg_dumm4 "Wood and Paper"
	label var ateco_07_agg_dumm5 "Oil"
	label var ateco_07_agg_dumm6 "Chemical and Pharmaceutical"
	label var ateco_07_agg_dumm7 "Plastic and Metal"
	label var ateco_07_agg_dumm8 "Vehicles-Machines-Appliances"
	label var ateco_07_agg_dumm9 "Other Manufacturing"
	label var ateco_07_agg_dumm10 "Mantainance/Repair/Installation"
	label var ateco_07_agg_dumm11 "Electricity/Gas/Vapor"
	label var ateco_07_agg_dumm12 "Waste Disposal"
	label var ateco_07_agg_dumm13 "Construction"
	label var ateco_07_agg_dumm14 "Car dealing"
	label var ateco_07_agg_dumm15 "Whole Sale"
	label var ateco_07_agg_dumm16 "Retail"
	label var ateco_07_agg_dumm17 "Transportation and Warehouse"
	label var ateco_07_agg_dumm18 "Tourism"
	label var ateco_07_agg_dumm19 "Information and Communication"
	label var ateco_07_agg_dumm20 "Finance and Insurance"
	label var ateco_07_agg_dumm21 "Real Estate"
	label var ateco_07_agg_dumm22 "Scientific and Professiontal Services"
	label var ateco_07_agg_dumm23 "Rental"
	label var ateco_07_agg_dumm24 "Support to Firms"
	label var ateco_07_agg_dumm25 "Education"
	label var ateco_07_agg_dumm26 "Health"
	label var ateco_07_agg_dumm27 "Services to the Person"
	label var ateco_07_agg_dumm28 "Sport and Entertainment"
	label var ateco_07_agg_dumm29 "Associations"
	label var ateco_07_agg_dumm30 "Repair Home Appl. and Comp."
	label var ateco_07_agg_dumm31 "Ag. and Fishing"
	label var ateco_07_agg_dumm32 "Mining and Extraction"
	label var ateco_07_agg_dumm33 "Other"
	
	foreach num of numlist 1/33 {
	rename ateco_07_agg_dumm`num' n_az_at07_`num'
	}
	
	foreach num of numlist 1/33 {
	gen fr_az_at07_`num'= n_az_at07_`num'/n_aziende
	}
	label var fr_az_at07_1 "Food and Drink"
	label var fr_az_at07_2 "Tobacco"
	label var fr_az_at07_3 "Textile-Garment-Leather"
	label var fr_az_at07_4 "Wood and Paper"
	label var fr_az_at07_5 "Oil"
	label var fr_az_at07_6 "Chemical and Pharmaceutical"
	label var fr_az_at07_7 "Plastic and Metal"
	label var fr_az_at07_8 "Vehicles-Machines-Appliances"
	label var fr_az_at07_9 "Other Manufacturing"
	label var fr_az_at07_10 "Mantainance/Repair/Installation"
	label var fr_az_at07_11 "Electricity/Gas/Vapor"
	label var fr_az_at07_12 "Waste Disposal"
	label var fr_az_at07_13 "Construction"
	label var fr_az_at07_14 "Car dealing"
	label var fr_az_at07_15 "Whole Sale"
	label var fr_az_at07_16 "Retail"
	label var fr_az_at07_17 "Transportation and Warehouse"
	label var fr_az_at07_18 "Tourism"
	label var fr_az_at07_19 "Information and Communication"
	label var fr_az_at07_20 "Finance and Insurance"
	label var fr_az_at07_21 "Real Estate"
	label var fr_az_at07_22 "Scientific and Professiontal Services"
	label var fr_az_at07_23 "Rental"
	label var fr_az_at07_24 "Support to Firms"
	label var fr_az_at07_25 "Education"
	label var fr_az_at07_26 "Health"
	label var fr_az_at07_27 "Services to the Person"
	label var fr_az_at07_28 "Sport and Entertainment"
	label var fr_az_at07_29 "Associations"
	label var fr_az_at07_30 "Repair Home Appl. and Comp."
	label var fr_az_at07_31 "Ag. and Fishing"
	label var fr_az_at07_32 "Mining and Extraction"
	label var fr_az_at07_33 "Other"
 
	gen prova2=n_az_at07_1 +n_az_at07_2 +n_az_at07_3+ n_az_at07_4+ n_az_at07_5+ ///
	n_az_at07_6+ n_az_at07_7 +n_az_at07_8+ n_az_at07_9+ n_az_at07_10+ ///
	n_az_at07_11+ n_az_at07_12+ n_az_at07_13+ n_az_at07_14+ n_az_at07_15 + ///
	n_az_at07_16 + n_az_at07_17+ n_az_at07_18+ n_az_at07_19+ ///
	n_az_at07_20+ n_az_at07_21+ n_az_at07_22+ n_az_at07_23+ n_az_at07_24 + ///
	n_az_at07_25+ n_az_at07_26+ n_az_at07_27+ n_az_at07_28+ n_az_at07_29+ ///
	n_az_at07_30 +n_az_at07_31+ n_az_at07_32 +n_az_at07_33	
	
	* Check that the number of the azienda_id actually sums up to the total number 
	*	of azienda_id in each municipality and year
	assert prova2== n_aziende
	drop prova2
	
	gen prova3=fr_az_at07_1 +fr_az_at07_2 +fr_az_at07_3+ fr_az_at07_4+ fr_az_at07_5+ ///
	fr_az_at07_6+ fr_az_at07_7 +fr_az_at07_8+ fr_az_at07_9+ fr_az_at07_10+ ///
	fr_az_at07_11+ fr_az_at07_12+ fr_az_at07_13+ fr_az_at07_14+ fr_az_at07_15 + ///
	fr_az_at07_16 + fr_az_at07_17+ fr_az_at07_18+ fr_az_at07_19+ ///
	fr_az_at07_20+ fr_az_at07_21+ fr_az_at07_22+ fr_az_at07_23+ fr_az_at07_24 + ///
	fr_az_at07_25+ fr_az_at07_26+ fr_az_at07_27+ fr_az_at07_28+ fr_az_at07_29+ ///
	fr_az_at07_30 +fr_az_at07_31+ fr_az_at07_32 +fr_az_at07_33	
	
	* Check that the sum over the aggregated ateco codes is one (up to some rounding
	*	error)
	assert prova3>=0.999
	
		local variables "local local2 local_agg_dum1 local_agg_dum2 local_agg_dum3 local_agg_dum4 local_agg_dum5 local_agg_dum6 local2_agg_dum1 local2_agg_dum2 local2_agg_dum3 local2_agg_dum4 local2_agg_dum5 local2_agg_dum6 local2_agg_dum7 local2_agg_dum8 local2_agg_dum9 local2_agg_dum10"
	foreach var of local variables {
		rename `var'_c  `var'
	}
	rename local n_az_local
	foreach num of numlist 1/6 {
	rename local_agg_dum`num' n_az_local_`num'
	}
	
	foreach num of numlist 1/6 {
	gen fr_az_local_`num'= n_az_local_`num'/n_az_local
	}
	
	rename local2 n_az_local2
	foreach num of numlist 1/10 {
	rename local2_agg_dum`num' n_az_local2_`num'
	}
	
	foreach num of numlist 1/10 {
	gen fr_az_local2_`num'= n_az_local2_`num'/n_az_local2
	}
	
	gen prova4=fr_az_local_1+fr_az_local_2+fr_az_local_3+fr_az_local_4+ ///
		fr_az_local_5+ fr_az_local_6
	* Check that the sum over the aggregated local codes is one (up to some rounding
	*	error)
	assert prova4>=0.999	
	drop prova4
	
	gen prova5=fr_az_local2_1+fr_az_local2_2+fr_az_local2_3+fr_az_local2_4+ ///
		fr_az_local2_5+ fr_az_local2_6+fr_az_local2_7+fr_az_local2_8+ ///
		fr_az_local2_9+fr_az_local2_10
	* Check that the sum over the aggregated local codes is one (up to some rounding
	*	error)
	assert prova5>=0.999	
	drop prova5
	
	label var fr_az_local_1 "Retail"
	label var fr_az_local_2 "Warehous4e"
	label var fr_az_local_3 "Hotels and lodging"
	label var fr_az_local_4 "Restaurants"
	label var fr_az_local_5 "Mantainance of appliances and other goods"
	label var fr_az_local_6 "Services to the person"
	

	label var fr_az_local2_1 "Retail"
	label var fr_az_local2_2 "Warehouse"
	label var fr_az_local2_3 "Hotels and lodging"
	label var fr_az_local2_4 "Restaurants"
	label var fr_az_local2_5 "Mantainance of appliances and other goods"
	label var fr_az_local2_6 "Services to the person"
	label var fr_az_local2_7 "Legal and Accounting Consulting"
	label var fr_az_local2_8 "Management, Consulting, Testing"
	label var fr_az_local2_9 "Security"
	label var fr_az_local2_10 "Rental"
	
	* Collapse 
	bys id_collapse: gen obs=_n
	keep if obs==1

	order codice_comune anno provincia*
	
	* Merge regions
	rename provincia_sede provincia
	merge m:1 provincia using "data\province_region.dta"
	drop if provincia==""
	assert _merge!=2
	drop _merge
	rename provincia provincia_sede

	
	drop id_collapse
	
	compress
	save "data/municipality_year_2016_2017.dta", replace

end

*------------------------------------------------------------------------------*
*				BUILD ADDITIONAL VARIABLES AT THE MUNICIPALITY-LEVEL
*------------------------------------------------------------------------------*
	
capture program drop build_az_year_addendum
program define build_az_year_addendum
	syntax
	di "Begin addendum"
	
	/*
	This program creates some additional variables at the municipality-level and it is made up of the 
		following sections
		1) GENERATE THE NUMBER OF ENTRANTS AND FIRST TIME ENTRY
	*/

		* 1) GENERATE THE NUMBER OF ENTRANTS AND FIRST TIME ENTRY
	* Small dataset
	use "E:\DatiVisitinps\Dati dta\Anagrafiche\visitinps_anagrafica_aziende.dta", clear 
	keep id_azienda codice_comune
	duplicates drop
	compress
	save "data\codice_comune_id_az.dta", replace
	
	* Big dataset
	foreach num of numlist 1983/2004 {
		use "data\visitinps_rapporti_lavoro_annuali_`num'_corr.dta", clear
		keep id_lavoratore id_azienda
		duplicates drop
		
		* The info on comune lavoro is not present in the worker files before 2005.
		*	I got this info from the anagrafica aziende before 2005 and from the 
		*	workers files from 2005
		merge m:1 id_azienda using "data\codice_comune_id_az.dta"
		keep if _merge==3
		
		keep id_lavoratore codice_comune
		
		duplicates drop
		
		gen anno=`num'
		compress
		save "data\id_lav_anno_`num'.dta", replace
		
	}
	
	foreach num of numlist 2005/2017 {
		use "data\visitinps_rapporti_lavoro_annuali_`num'.dta", clear
		keep id_lavoratore comune_lavoro
		duplicates drop
		
		rename comune_lavoro  codice_comune
		
		gen anno=`num'
		compress
		save "data\id_lav_anno_`num'.dta", replace
	}
	
	** Append 
	use "data\id_lav_anno_1983.dta", clear
	
	foreach num of numlist 1984/2017 {
		append using "data\id_lav_anno_`num'.dta"
	}
	
	* Generate an indicator if the worker was employed in the previous year.
	*	In the rare cases in which a worker is not employed at t-1 and becomes 
	*	employed at t in two different municipalities, I assign a 1 to both.
	bys id_lavoratore (anno): gen prev_empl=1 if anno==anno[_n-1]+1
	bys id_lavoratore anno: egen prev_empl_final=mean(prev_empl)
	
	* Indicator for new_entrant (namely someone who was not employed in the previous
	*	period)
	gen prev_not_empl=1 if prev_empl_final==.
	
	* The way I have coded it, if the first time a worker appears in INPS has two
	*	jobs in two different municipalities, both are coded as 1
	bys id_lavoratore: egen min_anno=min(anno)
	gen first_e=1 if anno==min_anno

	
	collapse (sum) first_e prev_not_empl, by(codice_comune anno)
	
	label var prev_not_empl "N of Prev. Not Employed"
	label var first_e "N of New Entrants"
	
	compress
	save "data/counts_new_entrants.dta", replace
	
end	

*------------------------------------------------------------------------------*
*					MUNI LEVEL DATASET 
*------------------------------------------------------------------------------*

***** Build all the data into one dataset at the municipality level

capture program drop build_muni_level
program define build_muni_level
	syntax
	di "Begin Build data at the Muni Level"
	
	******************************* APPEND
	
	* Crosswalk Codici Catastali - Codici Istat
	clear
	tempfile xw_codici_catastali_istat
	save `xw_codici_catastali_istat', emptyok

	import excel "data\Elenco_comuni_italiani_30_giugno_2015.xls", sheet("COMUNI 30012015") firstrow
	keep CodiceIstatdelComunea107pr- Popolazionelegale201109102 CodiceIstatdelComuneformat
	drop Solodenominazioneintedesco
	duplicates drop
	rename CodiceCatastale codice_comune
	save  `xw_codici_catastali_istat', replace

	* SLL (Sistemi Locali di Lavoro)
	clear
	tempfile sll
	save `sll', emptyok

	import excel "data\RACCORDO COMUNI2011_SLL2011.xlsx", sheet("COM_SLL_2011") firstrow
	keep ISTAT_2011 COMUNE_2011 SLL_2011 SLL_2011_T DEN_SLL_2011
	rename ISTAT_2011 CodiceIstatdelComunea107pr
	save  `sll', replace

	* Population Census 1991
	clear
	tempfile pop_cens_1991
	save `pop_cens_1991', emptyok

	import excel "data\Popolazione totale Censim 1991.xlsx", sheet("Dati") firstrow case(lower)
	rename t3_01__pop_res_tot pop_1991
	label var pop_1991 "Population 1991 Census (Residents)"
	keep pop_1991 n_istat
	save `pop_cens_1991', replace
	
	* Popolazione attiva Censimento 1991 - In the labor force 1991 Census
	clear
	tempfile pop_att_cens_1991
	save `pop_att_cens_1991', emptyok

	import excel "data\Pop attiva per settore Censim 1991.xlsx", sheet("Dati") firstrow case(lower)
	drop comune reg regione
	foreach var of varlist t5_05a_tot__agr_ca_sil -t5_05b_tot__org_extrat {
		gen sh_`var'=`var'/t5_05b_tot__totale
	}
	gen tot_attivi_primario=t5_05a_tot__agr_ca_sil+ t5_05a_tot__pesca +t5_05a_tot__estr_min
	gen tot_attivi_secondario=t5_05a_tot__att_manuf +t5_05a_tot__prod_ener+ t5_05a_tot__costruz
	gen tot_attivi_terziario=t5_05a_tot__commercio+ t5_05a_tot__alber_rist+ ///
		t5_05a_tot__trasp_comu+ t5_05b_tot__aff_imm_ri+ t5_05b_tot__p_a_assic+ ///
		t5_05b_tot__istruz+ t5_05b_tot__sanita+ t5_05b_tot__ser_pubb+ ///
		t5_05b_tot__ser_domest+ t5_05b_tot__org_extrat + t5_05b_tot__inter_fin
	gen tot_tot=	tot_attivi_primario+tot_attivi_secondario+tot_attivi_terziario
	* These two variables should be the same but they are the same only for 7980/8101
	*	records. It really seems they computed it wrong, so I drop it.
	compare tot_tot t5_05b_tot__totale if t5_05b_tot__totale!=.
	drop t5_05b_tot__totale
	gen sh_attivi_primario=tot_attivi_primario/tot_tot
	gen sh_attivi_secondario=tot_attivi_secondario/tot_tot
	gen sh_attivi_terziario=tot_attivi_terziario/tot_tot
	gen sh_tot=sh_attivi_primario+sh_attivi_secondario+sh_attivi_terziario
	assert sh_tot>=0.999999
	drop sh_tot
	save `pop_att_cens_1991', replace
	
	* Comuni commissariati
	tempfile shocks
	save `shocks', emptyok
	use "data/Comuni_commissariati_jan2017.dta", clear
	
	rename year_shock anno
	rename Codicecatastaledelcomune codice_comune
	
	gen a=1
	bys codice_comune: egen n_shocks=total(a)
	
	keep comune anno codice_comune n_shocks
	duplicates drop
	compress
	save `shocks', replace
	
	*********************************************************

	use "data/municipality_year_1983_2004.dta", clear
	append using "data/municipality_year_2005_2015.dta"
	append using "data/municipality_year_2016_2017.dta"
	
	xtset, clear
	egen codice_comune_num=group(codice_comune)
	xtset codice_comune_num anno

	* I have to drop id_collapse because it was generated separately on the two
	*	datasets so, once I append them, it will be the case that the same id_collapse
	*	will correspond to two different combinations of codice_comune and anno 
	*	(one for the 1983-2004 and another for 2005-2015)
	drop id_collapse
	egen id_collapse=group(codice_comune anno)
	
	drop codice_comune_num
	egen codice_comune_num=group(codice_comune)
	
	* Merge in the shocks and the number of shocks per municipality 
	drop n_shocks d0 treated
	merge 1:1 codice_comune anno using `shocks'
	assert _merge!=2
	
	gen d0=1 if _merge==3
	drop _merge
	
	bys codice_comune: egen temp=total(d0)
	gen treated=(temp>0)	
	drop temp
	
	merge 1:1 codice_comune anno using "data\municipality_year_addendum_1983_2017.dta"
	drop if _merge==2
	drop _merge
	
	replace codice_comune="E552" if codice_comune=="M371"
	replace codice_comune="B508" if codice_comune=="M373"
	
	merge m:1 codice_comune using `xw_codici_catastali_istat'
	drop if _merge==2
	drop _merge
	

	* This code changes the 107-province-classification ISTAT code for the municipalities
		*	taken from the 2015 file so that I can merge in the SLL (Sistemi Locali
		*	del Lavoro). I have to recode this variable because the SLL codes were written in 2011.
	replace CodiceIstatdelComunea107pr=110009 if codice_comune=="L328"
	replace CodiceIstatdelComunea107pr=108001 if codice_comune=="A087"
	replace CodiceIstatdelComunea107pr=108002 if codice_comune=="A096"
	replace CodiceIstatdelComunea107pr=108003 if codice_comune=="A159"
	replace CodiceIstatdelComunea107pr=109001 if codice_comune=="A233"
	replace CodiceIstatdelComunea107pr=109002 if codice_comune=="A252"
	replace CodiceIstatdelComunea107pr=110001 if codice_comune=="A285"
	replace CodiceIstatdelComunea107pr=108004 if codice_comune=="A376"
	replace CodiceIstatdelComunea107pr=108005 if codice_comune=="A668"
	replace CodiceIstatdelComunea107pr=110002 if codice_comune=="A669"
	replace CodiceIstatdelComunea107pr=108006 if codice_comune=="A759"
	replace CodiceIstatdelComunea107pr=109003 if codice_comune=="A760"
	replace CodiceIstatdelComunea107pr=108007 if codice_comune=="A802"
	replace CodiceIstatdelComunea107pr=108008 if codice_comune=="A818"
	replace CodiceIstatdelComunea107pr=108009 if codice_comune=="A849"
	replace CodiceIstatdelComunea107pr=110003 if codice_comune=="A883"
	replace CodiceIstatdelComunea107pr=108010 if codice_comune=="B105"
	replace CodiceIstatdelComunea107pr=108011 if codice_comune=="B187"
	replace CodiceIstatdelComunea107pr=108012 if codice_comune=="B212"
	replace CodiceIstatdelComunea107pr=108013 if codice_comune=="B272"
	replace CodiceIstatdelComunea107pr=108051 if codice_comune=="B289"
	replace CodiceIstatdelComunea107pr=108014 if codice_comune=="B501"
	replace CodiceIstatdelComunea107pr=109004 if codice_comune=="B534"
	replace CodiceIstatdelComunea107pr=110004 if codice_comune=="B619"
	replace CodiceIstatdelComunea107pr=108052 if codice_comune=="B671"
	replace CodiceIstatdelComunea107pr=108015 if codice_comune=="B729"
	replace CodiceIstatdelComunea107pr=108016 if codice_comune=="B798"
	replace CodiceIstatdelComunea107pr=110010 if codice_comune=="B915"
	replace CodiceIstatdelComunea107pr=109038 if codice_comune=="C070"
	replace CodiceIstatdelComunea107pr=99021 if codice_comune=="C080"
	replace CodiceIstatdelComunea107pr=108017 if codice_comune=="C395"
	replace CodiceIstatdelComunea107pr=108018 if codice_comune=="C512"
	replace CodiceIstatdelComunea107pr=108019 if codice_comune=="C566"
	replace CodiceIstatdelComunea107pr=108020 if codice_comune=="C820"
	replace CodiceIstatdelComunea107pr=108021 if codice_comune=="C952"
	replace CodiceIstatdelComunea107pr=108053 if codice_comune=="D019"
	replace CodiceIstatdelComunea107pr=108022 if codice_comune=="D038"
	replace CodiceIstatdelComunea107pr=108023 if codice_comune=="D286"
	replace CodiceIstatdelComunea107pr=109005 if codice_comune=="D477"
	replace CodiceIstatdelComunea107pr=109006 if codice_comune=="D542"
	replace CodiceIstatdelComunea107pr=109007 if codice_comune=="D760"
	replace CodiceIstatdelComunea107pr=108024 if codice_comune=="E063"
	replace CodiceIstatdelComunea107pr=109008 if codice_comune=="E208"
	replace CodiceIstatdelComunea107pr=109009 if codice_comune=="E447"
	replace CodiceIstatdelComunea107pr=108025 if codice_comune=="E504"
	replace CodiceIstatdelComunea107pr=108054 if codice_comune=="E530"
	replace CodiceIstatdelComunea107pr=108026 if codice_comune=="E550"
	replace CodiceIstatdelComunea107pr=108027 if codice_comune=="E591"
	replace CodiceIstatdelComunea107pr=108028 if codice_comune=="E617"
	replace CodiceIstatdelComunea107pr=108029 if codice_comune=="E786"
	replace CodiceIstatdelComunea107pr=109010 if codice_comune=="E807"
	replace CodiceIstatdelComunea107pr=99022 if codice_comune=="E838"
	replace CodiceIstatdelComunea107pr=110005 if codice_comune=="E946"
	replace CodiceIstatdelComunea107pr=109011 if codice_comune=="F021"
	replace CodiceIstatdelComunea107pr=108030 if codice_comune=="F078"
	replace CodiceIstatdelComunea107pr=99021 if codice_comune=="F137"
	replace CodiceIstatdelComunea107pr=108031 if codice_comune=="F165"
	replace CodiceIstatdelComunea107pr=110006 if codice_comune=="F220"
	replace CodiceIstatdelComunea107pr=108032 if codice_comune=="F247"
	replace CodiceIstatdelComunea107pr=109012 if codice_comune=="F379"
	replace CodiceIstatdelComunea107pr=109013 if codice_comune=="F428"
	replace CodiceIstatdelComunea107pr=109014 if codice_comune=="F493"
	replace CodiceIstatdelComunea107pr=109015 if codice_comune=="F509"
	replace CodiceIstatdelComunea107pr=109016 if codice_comune=="F517"
	replace CodiceIstatdelComunea107pr=109017 if codice_comune=="F520"
	replace CodiceIstatdelComunea107pr=109018 if codice_comune=="F522"
	replace CodiceIstatdelComunea107pr=109019 if codice_comune=="F536"
	replace CodiceIstatdelComunea107pr=109020 if codice_comune=="F549"
	replace CodiceIstatdelComunea107pr=109021 if codice_comune=="F599"
	replace CodiceIstatdelComunea107pr=109022 if codice_comune=="F614"
	replace CodiceIstatdelComunea107pr=109023 if codice_comune=="F626"
	replace CodiceIstatdelComunea107pr=109024 if codice_comune=="F653"
	replace CodiceIstatdelComunea107pr=109025 if codice_comune=="F664"
	replace CodiceIstatdelComunea107pr=109026 if codice_comune=="F665"
	replace CodiceIstatdelComunea107pr=109027 if codice_comune=="F697"
	replace CodiceIstatdelComunea107pr=108033 if codice_comune=="F704"
	replace CodiceIstatdelComunea107pr=109028 if codice_comune=="F722"
	replace CodiceIstatdelComunea107pr=108034 if codice_comune=="F797"
	replace CodiceIstatdelComunea107pr=108035 if codice_comune=="F944"
	replace CodiceIstatdelComunea107pr=108036 if codice_comune=="G116"
	replace CodiceIstatdelComunea107pr=109029 if codice_comune=="G137"
	replace CodiceIstatdelComunea107pr=109030 if codice_comune=="G403"
	replace CodiceIstatdelComunea107pr=99024 if codice_comune=="G433"
	replace CodiceIstatdelComunea107pr=109031 if codice_comune=="G516"
	replace CodiceIstatdelComunea107pr=109032 if codice_comune=="G873"
	replace CodiceIstatdelComunea107pr=109033 if codice_comune=="G920"
	replace CodiceIstatdelComunea107pr=109034 if codice_comune=="G921"
	replace CodiceIstatdelComunea107pr=109035 if codice_comune=="H182"
	replace CodiceIstatdelComunea107pr=108037 if codice_comune=="H233"
	replace CodiceIstatdelComunea107pr=108055 if codice_comune=="H529"
	replace CodiceIstatdelComunea107pr=108038 if codice_comune=="H537"
	replace CodiceIstatdelComunea107pr=110007 if codice_comune=="H839"
	replace CodiceIstatdelComunea107pr=99025 if codice_comune=="H949"
	replace CodiceIstatdelComunea107pr=99026 if codice_comune=="I201"
	replace CodiceIstatdelComunea107pr=109036 if codice_comune=="I315"
	replace CodiceIstatdelComunea107pr=109037 if codice_comune=="I324"
	replace CodiceIstatdelComunea107pr=108039 if codice_comune=="I625"
	replace CodiceIstatdelComunea107pr=108040 if codice_comune=="I709"
	replace CodiceIstatdelComunea107pr=109039 if codice_comune=="I774"
	replace CodiceIstatdelComunea107pr=108041 if codice_comune=="I878"
	replace CodiceIstatdelComunea107pr=110008 if codice_comune=="I907"
	replace CodiceIstatdelComunea107pr=108042 if codice_comune=="I998"
	replace CodiceIstatdelComunea107pr=99027 if codice_comune=="L034"
	replace CodiceIstatdelComunea107pr=109040 if codice_comune=="L279"
	replace CodiceIstatdelComunea107pr=108043 if codice_comune=="L434"
	replace CodiceIstatdelComunea107pr=108044 if codice_comune=="L511"
	replace CodiceIstatdelComunea107pr=108045 if codice_comune=="L677"
	replace CodiceIstatdelComunea107pr=108046 if codice_comune=="L704"
	replace CodiceIstatdelComunea107pr=108047 if codice_comune=="L709"
	replace CodiceIstatdelComunea107pr=108048 if codice_comune=="L744"
	replace CodiceIstatdelComunea107pr=108049 if codice_comune=="M017"
	replace CodiceIstatdelComunea107pr=108050 if codice_comune=="M052"
	replace CodiceIstatdelComunea107pr=30096 if codice_comune=="M317"
	replace CodiceIstatdelComunea107pr=99019 if codice_comune=="M324"
	replace CodiceIstatdelComunea107pr=48016 if codice_comune=="M321"
	replace CodiceIstatdelComunea107pr=51009 if codice_comune=="M322"
	replace CodiceIstatdelComunea107pr=38013 if codice_comune=="M323"
	replace CodiceIstatdelComunea107pr=34034 if codice_comune=="M325"
	replace CodiceIstatdelComunea107pr=48042 if codice_comune=="M326"
	replace CodiceIstatdelComunea107pr=50007 if codice_comune=="M327"
	replace CodiceIstatdelComunea107pr=50013 if codice_comune=="M328"
	replace CodiceIstatdelComunea107pr=51032 if codice_comune=="M329"
	replace CodiceIstatdelComunea107pr=64061 if codice_comune=="M330"
	replace CodiceIstatdelComunea107pr=16192 if codice_comune=="M333"
	replace CodiceIstatdelComunea107pr=16039 if codice_comune=="M334"
	replace CodiceIstatdelComunea107pr=13019 if codice_comune=="M335"
	replace CodiceIstatdelComunea107pr=97087 if codice_comune=="M337"
	replace CodiceIstatdelComunea107pr=18055 if codice_comune=="M338"
	replace CodiceIstatdelComunea107pr=12094 if codice_comune=="M339"
	replace CodiceIstatdelComunea107pr=20069 if codice_comune=="M341"
	replace CodiceIstatdelComunea107pr=25031 if codice_comune=="M342"
	replace CodiceIstatdelComunea107pr=93048 if codice_comune=="M346"
	replace CodiceIstatdelComunea107pr=46029 if codice_comune=="M347"
	
	merge m:1 CodiceIstatdelComunea107pr using `sll', gen(merge_sll)

	tab codice_comune if merge_sll ==1 & treated==0
	sort codice_comune
	list codice_comune Solodenominazioneinitaliano if merge_sll ==1 & treated==0
	* Keep only obs for which I have a SLL
	keep if merge_sll==3
	drop merge_sll
	
	* Merge 1991 Population (Census) and 1991 share in the labor force by ATECO (Census)
	rename CodiceIstatdelComuneformat n_istat

	replace n_istat=16192 if n_istat==16252
	replace n_istat=13019 if n_istat==13250
	replace n_istat=50013 if n_istat==50041
	replace n_istat=25031 if n_istat==25071
	replace n_istat=51032 if n_istat==51041
	replace n_istat=25042 if n_istat==25070
	replace n_istat=30096 if n_istat==30188
	replace n_istat=46029 if n_istat==46037
	replace n_istat=34034 if n_istat==34049
	replace n_istat=93048 if n_istat==93053

	merge m:1 n_istat using `pop_cens_1991'
	drop if _merge!=3
	drop _merge
	
	merge m:1 n_istat using `pop_att_cens_1991'
	drop if _merge!=3
	drop _merge
		
	keep if region=="BAS" | region=="CAL" |  region=="CAM" |  region=="LIG" | ///
		region=="LAZ" |  region=="LOM" |  region=="PIE" | region=="PUG" | ///
		region=="SIC"
		
	rename regione regione_sede
	egen provincia_anno=group(provincia_sede anno)
	egen provincia=group(provincia_sede)
	egen regione=group(regione_sede)
	egen regione_anno=group(regione_sede anno)
	* Quartiles
	bys codice_comune: gen o=_n
	xtile quartile_2001pop= Popolazionelegale200121102 if o==1, n(4)
	bys codice_comune: egen q_2001_pop=mean(quartile_2001pop)
	drop o quartile_2001pop
	egen pop_by_anno=group(q_2001_pop anno)
	
	rename retribuzione_complessiva ret_comp
	rename dipendenti dip
	rename stagionali stag
	rename indeterm ind
	rename determ det
	rename n_aziende n_az
	
	local desinenza "_wd _co _l _l2 _ar" 
	foreach y of local desinenza { 	
			rename dipendenti`y' dip`y'
	}	
	
	local dep_var "dip n_az n_imp birth death stag ind det f g ret_comp birth_ia death_ia birth_re death_temp death_def death_susp birth_ia_re death_ia_temp death_ia_def death_ia_susp birth_ia2 death_ia2 birth_ia2_re death_ia2_temp death_ia2_def death_ia2_susp n_imp2" 
		foreach y of local dep_var { 	
			gen ln`y'=ln(`y')
			
			gen a`y'=asinh(`y')
	}	
	
	local dep_var "dip n_az n_imp ret_comp birth death birth_ia death_ia birth_re death_temp death_def death_susp birth_ia_re death_ia_temp death_ia_def death_ia_susp  birth_ia2 death_ia2 birth_ia2_re death_ia2_temp death_ia2_def death_ia2_susp n_imp2" 
		foreach y of local dep_var { 	
			gen ln`y'_wd=ln(`y'_wd)
			gen ln`y'_co=ln(`y'_co)
			gen ln`y'_l=ln(`y'_l)
			gen ln`y'_l2=ln(`y'_l2)
			gen ln`y'_ar=ln(`y'_ar)
			
			gen a`y'_wd=asinh(`y'_wd)
			gen a`y'_co=asinh(`y'_co)
			gen a`y'_l=asinh(`y'_l)
			gen a`y'_l2=asinh(`y'_l2)
			gen a`y'_ar=asinh(`y'_ar)
	}	
	
	local desinenza "_wd _co _l _l2 _ar" 
	foreach y of local desinenza { 	
		label var lndip`y' "Ln(Employees)"
		label var lnn_az`y' "Ln(# Establishments)"
		label var lnn_imp`y' "Ln(# Firms)"
		label var lnbirth`y' "Ln(# Entries)"
		label var lndeath`y' "Ln(# Exits)"
		
		label var adip`y' "Asinh(Employees)"
		label var an_az`y' "Asinh(# Establishments)"
		label var an_imp`y' "Asinh(# Firms)"
		label var abirth`y' "Asinh(# Entries)"
		label var adeath`y' "Asinh(# Exits)"
	}	
	
	label var lndip "Ln(Employees)"
	label var lnn_az "Ln(# Establishments)"
	label var lnn_imp "Ln(# Exits)"
	label var lnbirth "Ln(# Entries)"
	label var lndeath "Ln(# Deaths)"
	label var lnstag "Ln(# Seasonal)"
	label var lnind "Ln(# Indeterminate)"
	label var lndet "Ln(# Determinate)"
	label var lnf "Ln(# Pers. Fisiche)"
	label var lng "Ln(# Pers. Giuridiche)"
	label var lnret_comp "Ln(Total Wages)"

	label var adip "Asinh(Employees)"
	label var an_az "Asinh(# Establishments)"
	label var an_imp "Asinh(# Exits)"
	label var abirth "Asinh(# Entries)"
	label var adeath "Asinh(# Deaths)"
	label var astag "Asinh(# Seasonal)"
	label var aind "Asinh(# Indeterminate)"
	label var adet "Asinh(# Determinate)"
	label var af "Asinh(# Pers. Fisiche)"
	label var ag "Asinh(# Pers. Giuridiche)"
	label var aret_comp "Ln(Total Wages)"
	
	gen b_r=birth/n_az
	gen d_r=death/n_az
	
	gen b_r_re=birth_re/n_az
	gen d_r_temp=death_temp/n_az 
	gen d_r_def=death_def/n_az
	gen d_r_susp=death_susp/n_az 
	
	gen b_r_ia=birth_ia/n_imp
	gen d_r_ia=death_ia/n_imp
	
	gen b_r_ia_re=birth_ia_re/n_imp
	gen d_r_ia_temp=death_ia_temp/n_imp 
	gen d_r_ia_def=death_ia_def/n_imp
	gen d_r_ia_susp=death_ia_susp/n_imp
	
	gen b_r_ia2=birth_ia2/n_imp2
	gen d_r_ia2=death_ia2/n_imp2
	
	local desinenza "_wd _co _l _l2 _ar" 
	foreach y of local desinenza { 	
		gen b_r`y'=birth`y'/n_az`y'
		gen d_r`y'=death`y'/n_az`y'
		label var b_r`y' "Birth Rate"
		label var d_r`y' "Death Rate"
		gen b_r_ia`y'=birth_ia`y'/n_imp`y'
		gen d_r_ia`y'=death_ia`y'/n_imp`y'
		label var b_r_ia`y' "Birth Rate"
		label var d_r_ia`y' "Death Rate"
		
		gen b_r_re`y'=birth_re`y'/n_az`y'
		gen d_r_temp`y'=death_temp`y'/n_az`y' 
		gen d_r_def`y'=death_def`y'/n_az`y'
		gen d_r_susp`y'=death_susp`y'/n_az`y' 
		gen b_r_ia_re`y'=birth_ia_re`y'/n_imp`y'
		gen d_r_ia_temp`y'=death_ia_temp`y'/n_imp`y'
		gen d_r_ia_def`y'=death_ia_def`y'/n_imp`y'
		gen d_r_ia_susp`y'=death_ia_susp`y'/n_imp`y'
		
		gen b_r_ia2`y'=birth_ia2`y'/n_imp2`y'
		gen d_r_ia2`y'=death_ia2`y'/n_imp2`y'
		label var b_r_ia2`y' "Birth Rate"
		label var d_r_ia2`y' "Death Rate"
	}
	
	gen comune_montano=(ComuneMontano=="T" | ComuneMontano=="P")

	label var dip "# Employees"
	label var n_az "# Establishments"
	label var n_imp "# Firms"
	label var birth "# Entries"
	label var death "# Exits"
	label var b_r "Entry Rate"
	label var d_r "Exit Rate"
	label var stag "# Seasonal Contracts"
	label var ind "# Open Ended Contracts"
	label var det "# Fix Term Contracts"
	label var f "# Natural Persons"
	label var g "# Legal Persons"
	label var ret_comp "Total Wages"
	label var dipendenti_full_time "# Full-Time Contracts"
	label var dipendenti_part_time "# Part-Time Contracts"
	label var Superficieterritorialekmqal "Surface (sq. km)"
	label var Comunelitoraneo "Mountain Municipality"
	label var comune_montano "Costal Municipality"
	label var Popolazionelegale200121102 "Residents (2001 Census)"
	gen ret_comp_M=ret_comp/10^6
	label var ret_comp_M "Total Wages (Million)"

	gen a=1
	bys codice_comune: egen n_anni=total(a)

	drop a codice_comune_num
	egen codice_comune_num=group(codice_comune)
	compress
	
	local desinenze "co wd l ar l2"
	foreach j of local desinenze {
		replace d_r_`j'=0 if d_r_`j'==.
		replace b_r_`j'=0 if b_r_`j'==.
		
		replace b_r_ia_`j'=0 if b_r_ia_`j'==.
		replace d_r_ia_`j'=0 if d_r_ia_`j'==.
		
		replace b_r_re_`j'=0 if b_r_re_`j'==.
		replace d_r_temp_`j'=0 if d_r_temp_`j'==.
		replace d_r_def_`j'=0 if d_r_def_`j'==.
		replace d_r_susp_`j'=0 if d_r_susp_`j'==.
		
		replace b_r_ia_re_`j'=0 if b_r_ia_re_`j'==.
		replace d_r_ia_temp_`j'=0 if d_r_ia_temp_`j'==.
		replace d_r_ia_def_`j'=0 if d_r_ia_def_`j'==.
		replace d_r_ia_susp_`j'=0 if d_r_ia_susp_`j'==.
	}
	
	label var birth "# Entries (Estab.)"
	label var death "# Exits (Establ.)"
	label var birth_re "# Reactivated Establ."
	label var death_temp "# Temp. Exits (Establ.)"
	label var death_def "# Perm. Exits (Establ.)"
	label var death_susp "# Suspended Establ."
	label var birth_ia "# Entries (Firm)"
	label var death_ia "# Exits (Firm)"
	label var birth_ia_re "# Reactivated Firms"
	label var death_ia_temp "# Temp. Exits (Firm)"
	label var death_ia_def "# Perm. Exits (Firm)"
	label var death_ia_susp "# Suspended Firms"
	label var b_r "Entry Rate (Estab.)"
	label var d_r "Exit Rate (Establ.)"
	label var b_r_re "React. Rate (Establ.)"
	label var d_r_temp "Temp. Exit Rate (Establ.)"
	label var d_r_def "Perm. Exit Rate (Establ.)"
	label var d_r_susp "Susp. Rate (Establ.)"
	label var b_r_ia "Entry Rate(Firm)"
	label var d_r_ia "Exit Rate (Firm)"
	label var b_r_ia_re "React. Rate (Firms)"
	label var d_r_ia_temp "Temp. Exit Rate (Firm)"
	label var d_r_ia_def "Perm. Exit Rate (Firm)"
	label var d_r_ia_susp "Susp. Rate (Firms)"
	label var b_r_ia2 "Entry Rate(Firm)"
	label var d_r_ia2 "Exit Rate (Firm)"
	
	drop dm* dp* dt*
	
	* As these variables have been constructed in separate datasets, I am making
	*	sure that the identifiers are constructed consistently
	drop provincia provincia_anno regione regione_anno
	egen provincia=group(provincia_sede)
	egen provincia_anno=group(provincia_sede anno)
	egen regione=group(regione_sede)
	egen regione_anno=group(regione_sede anno)
	
	* Add counts on new entrants and workers previously not employed
	merge 1:1 codice_comune anno using "data/counts_new_entrants.dta"
	drop if _merge==2
	drop _merge

	compress
	save "data/municipality_year_1983_2017.dta", replace


end	

*------------------------------------------------------------------------------*
*						IMPORT PUBLIC PROCUREMENT
*------------------------------------------------------------------------------*

capture program drop import_public_procurement
program define import_public_procurement
	
	/*
	Note: we gave the two files called "aggiudicazioni_cleaned_inps.csv" and "aggiudicati_ante2008_clean_inps.csv" to INPS. INPS anonymized the data and imported it into the INPS servers. The anonymized version of the two datasets were named "visitinps_dati_aggiudicazioni_cleaned_inps.csv" and "visitinps_dati_aggiudicati_ante2008_clean_inps.csv".
	*/
	
	import delimited "data\visitinps_dati_aggiudicazioni_cleaned_inps.csv", delim("#") clear
	save "data\visitinps_dati_aggiudicazioni_cleaned_inps.dta", replace
	
	import delimited "data\visitinps_dati_aggiudicati_ante2008_clean_inps.csv", clear
	save "data\visitinps_dati_aggiudicati_ante2008_clean_inps.dta", replace
end

********************************************************************************
*								RUN MAIN PROGRAM
********************************************************************************
main
exit
