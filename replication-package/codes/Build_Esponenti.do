set scheme s1color
global lb = -5
global ub = 10
local random_sample = 0
if `random_sample' == 1{
	local rs_flag = "rs_flag"
}
local other_region = "_otherregion"
capture log close
log using "logs/Build_Esponenti.log", replace	
********************************************************************************

* STACK ALL THE ORIGINAL SOURCE FILES * 	
					
********************************************************************************
*load source .txt file on boards of firms
if 	1 == 1{
forval ttt=2003(1)2017{
		import delimited "data/dati_esponenti/ANNO_`ttt'/ESPONENTI_`ttt'.txt", delimiter("§") bindquote(nobind) clear 
		if `ttt' == 2017 {
		replace codice_fiscale_esponente=strtrim(codice_fiscale_esponente) // in 2017 there is an extra space for some reason?
		}
		keep if length(codice_fiscale_esponente)==16 // only keep proper ids
		rename (indirizzo cap comune regione)=_esponente
		rename (codice_fiscale_impresa)=_num
		tostring codice_fiscale_impresa_num, gen(codice_fiscale_impresa) format("%17.0f")
		replace codice_fiscale_impresa= substr("0000000000", 1, 11-length(codice_fiscale_impresa)) +	codice_fiscale_impresa if inrange(length(codice_fiscale_impresa), 1, 10) // harmonize fiscal tax identifier firms
		drop progressivo_carica
		gen year = `ttt'
		if `ttt' == 2003 {
		save "data/esponenti_stacked",replace
		}
		if `ttt' > 2003 {
		append using "data/esponenti_stacked", force
		save "data/esponenti_stacked",replace
		}
}
sum year
if `random_sample' == 1{ 
*take a 1% cut (at the firm level)
		use "data/esponenti_stacked",replace
		gen uno = 1
		collapse uno, by(codice_fiscale_impresa)
		gen u1 = runiform()
		drop uno
		keep if u1>0.99
		merge 1:m codice_fiscale_impresa using  "data/esponenti_stacked", keep(3)
		drop u1
		save "data/esponenti_stacked`rs_flag'",replace
}
}		
********************************************************************************

* NOW USE THE FILE CREATED BY ALE ON THE LIST OF POLITICIANS IN TREATED AND CONTROL MUNICIPALITIES * 	
					
********************************************************************************
if 1 == 1{	
*load source file		
		use "data/Amministratori_comunali_1986_2020_clean_matched",clear
		
*ok now apply function that creates the codice fiscale
		gen Last_name 		= cognome
		gen First_name 		= nome
		gen Date_of_birth	= data_nascita
		do "codes/codice_fiscale_crea"
		
*check for cases where same person is reported in multiple rows for a given municipality
		bys codice_cat year nome cognome data_nascita: gen N_ROWS = _N
		sum N_ROWS,d // seems pretty common, sometimes even the same carica is reported
		
*let's collapse these cases
		collapse N_ROWS, by(codice_fiscale_merge codice_cat year nome cognome data_nascita sesso descrizione_provincia sigla_provincia)
		
*what about same dude elected in different municipalities in the same year?
		bys codice_fiscale_merge year: gen MULTIPLE_JOBS = _N
		gen cariche_multiple=0
		replace  cariche_multiple=1 if MULTIPLE_JOBS>1
		sum cariche_multiple // incredibly rare (~ 0.01%) will drop these cases
		drop if cariche_multiple==1
					
*save file. note: year x codice_fiscale_merge identifies a unique row in the data.
		save "data/Amministratori_comunali_1986_2020_clean_matched_WITH_CODICE",replace
}			
********************************************************************************

* BACK TO ESPONENTI: LET'S TAKE A SUBPART OF CODICE FISCALE WHICH WILL BE USED FOR MERGING PURPOSES* 	
					
********************************************************************************
if 1 == 1{			
*load 
		use "data/esponenti_stacked`rs_flag'",replace
		
*create 
		gen codice_fiscale_merge = substr(codice_fiscale_esponente,1,11)
		
*let's check for duplicates
		bys codice_fiscale_esponente codice_fiscale_impresa year: gen contami = _N // seem like dudes with multiple positions within the firm will create a ranking and retain highest positions

		gen codice_carica=1 if descrizione_carica=="AMMINISTRATORE UNICO"
		replace codice_carica=2 if descrizione_carica=="AMMINISTRATORE DELEGATO"
		replace codice_carica=3 if descrizione_carica=="CONSIGLIERE DELEGATO"
		replace codice_carica=4 if descrizione_carica=="SOCIO UNICO"
		replace codice_carica=5 if descrizione_carica=="PRESIDENTE"
		replace codice_carica=6 if descrizione_carica=="PRESIDENTE CONSIGLIO AMMINISTRAZIONE"
		replace codice_carica=7 if descrizione_carica=="PRESIDENTE CONSIGLIO DIRETTIVO"
		replace codice_carica=8 if descrizione_carica=="PRESIDENTE DEL CONSIGLIO DI GESTIONE"
		replace codice_carica=9 if descrizione_carica=="PRESIDENTE COMITATO DIRETTIVO"
		
		bys codice_fiscale_esponente codice_fiscale_impresa year: egen max_carica = max(codice_carica)
		keep if max_carica==codice_carica
		
*some few cases still have multiple rows, will keep one at random
		set seed 1211
		gen yy = runiform()
		bys codice_fiscale_esponente codice_fiscale_impresa year: egen max_draw = max(yy)
		keep if max_draw == yy
		drop max_draw yy
		
		
*keep only what we need
		keep codice_fiscale_esponente codice_fiscale_impresa year codice_carica descrizione_carica codice_fiscale_merge
		
		save "data/esponenti_stacked_short`rs_flag'",replace
}	
********************************************************************************

* WANT TO BRING INFORMATION ON LOCATION OF FIRMS, THIS IS STORED IN ANAGRAFICA* 	
					
********************************************************************************
if 1 == 1{
*read anagrafica files and merge demographic info into the esponenti file
	forval ttt=2003(1)2017{
	import delimited "data/dati_esponenti/ANNO_`ttt'/ANAG_`ttt'.txt", delimiter("§") bindquote(nobind) clear 
	keep codice_fiscale provincia comune denominazione 
	gen year = `ttt'
	tostring codice_fiscale, gen(codice_fiscale_impresa) format("%17.0f")
	replace codice_fiscale_impresa= substr("0000000000", 1, 11-length(codice_fiscale_impresa)) +codice_fiscale_impresa if inrange(length(codice_fiscale_impresa), 1, 10) // harmonize fiscal tax
	drop codice_fiscale
	rename provincia provincia_impresa
	rename comune 	 comune_impresa
	rename denominazione denominazione_impresa
	if `ttt' == 2003{
	save "data/anagrafica_stacked",replace
	}
	if `ttt' > 2003{
	append using "data/anagrafica_stacked"
	}
	}
	

*collapse to observation in the first year of the firm
	bys codice_fiscale_impresa: egen min_year = min(year)
	keep if year == min_year
	drop min_year year
	
*check if there are duplicates
	bys codice_fiscale_impresa: gen CONTAMI = _N
	sum CONTAMI,d
	set seed 1213
	gen yy = runiform()
	bys codice_fiscale_impresa: egen max_draw = max(yy)
	keep if max_draw == yy
	drop yy max_draw CONTAMI
	save "data/anagrafica_stacked",replace
	

*merge back to main file on esponenti and save file
	use "data/anagrafica_stacked",replace
	merge 1:m codice_fiscale_impresa using "data/esponenti_stacked_short`rs_flag'", gen(merge_anagrafica)
	keep if merge_anagrafica==3
	drop merge_anagrafica
	replace provincia_impresa  = subinstr(provincia_impresa, " ", "", .) // some provinces have some extra space, this fixes it
	tab provincia_impresa
	save "data/esponenti_stacked_short_anag`rs_flag'",replace	
}	
********************************************************************************

* WE ARE READY FOR THE BIG MERGE AND THUS CALCULATE THE MEASURE OF CONNECTION* 	
					
********************************************************************************
if 1 == 1{
*call file with politicians
	use "data/Amministratori_comunali_1986_2020_clean_matched_WITH_CODICE"
	rename descrizione_provincia provincia_name_comune_rif
	rename sigla_provincia sigla_provincia_comune_rif
	
*merge on boards
	merge 1:m codice_fiscale_merge year using "data/esponenti_stacked_short_anag`rs_flag'", gen(merge_esponente)
	keep if merge_esponente==1 | merge_esponente==3
	
*keep just years for which we have data on connections
	keep if year >=2003 & year<=2017
	
*calculate measure of connection	
	gen 		connesso = 0 
	replace 	connesso = 1  				if merge_esponente==3
	gen 		connesso_same_prov = 0 
	replace 	connesso_same_prov = 1  	if merge_esponente==3 & provincia_impresa==sigla_provincia_comune_rif // this means that the politician is on the board of some firm in the same province of the municipality where they are elected.
	drop merge_esponente
	save "data/connessioni_esponenti_micro",replace
}
********************************************************************************

* MERGE THIS INFORMATION NOW INTO THE ORIGINAL FILE AND COLLAPSE IT AT MUNICIPALITY LEVEL* 	
					
********************************************************************************
if 1 == 1{	
*load 
	use "data/connessioni_esponenti_micro",replace
	collapse connesso connesso_same_prov, by(codice_cat year)
	merge 1:m codice_cat year using "data/Amministratori_comunali_1986_2020_clean_matched", keep(3)
	
*create dataset for analysis
	collapse connesso connesso_same_prov ln_imp, by(codice_cat year year_shock treated strata codice_regione)
	rename ln_imp peso
	label variable connesso 				"Share of Politicians Present in the Board of Firms"
	label variable connesso_same_prov 	    "Share of Politicians Present in the Board of Firms in the Same Province"
		
*save 
	save "data/connessioni_esponenti",replace
}

********************************************************************************

* MERGE WEIGHTS* 	
					
********************************************************************************	
*construct evennt-time now 
	gen time_rel_event = year-year_shock
	global lb = -5
	global ub = 10
	replace time_rel_event = $lb if time_rel_event<$lb
	replace time_rel_event = $ub if time_rel_event>$ub & time_rel_event!=.
		forval k=$lb/$ub {
		local auxname=`k'-$lb
		gen EDD`auxname'=0
		replace EDD`auxname'=1 if time_rel_event==`k'
		gen D`auxname'=0
		replace D`auxname'=1 if time_rel_event==`k' & treated == 1
		}
*normalization
	local aux_norm=-$lb-1
	replace D`aux_norm'=0
	replace EDD`aux_norm'=0	
	
*just keep obs where outcomes are not missing
	sum year
	
*summarize 
	distinct strata
	tab year_shock 
	distinct codice_cat
	
*generate region by year
	egen TIME_FE = group(year codice_regione)
	egen id 	 = group(codice_cat year_shock)
	
*save file for analysis	
	save "data/connessioni_esponenti_ready_for_analysis",replace			
********************************************************************************

* SUMMARIZE MEASURE OF CONNECTION AT MUNICIPALITY LEVEL * 	
					
********************************************************************************		
	sum connesso,d		
	sum connesso_same_prov,d
	collapse connesso connesso_same_prov [aw=peso], by(treated time_rel_event)
	save "figures/grafico_base_esponenti",replace
	drop if time_rel_event == 0 
	drop if time_rel_event == 1
	twoway (connected connesso time_rel_event if treated == 1, mcolor(dknavy) lcolor(dknavy) msymbol(square) legend(label(1 "Municipalities that experienced a City Council Dismissal"))) (connected connesso time_rel_event if treated == 0, lcolor(cranberry) mcolor(cranberry) msymbol(square) legend(label(2 "Control Municipalities"))), xline(-0.5) xlabel(-5(1)9) xtitle("Year Relative to CCD ") legend(ring(1) position(6) rows(1)) plotregion(margin(zero)) ytitle("Share of Local Politicians Present in the Board of Some Firm") 
	graph export "figures/grafico_base_esponenti.pdf",replace
	
	twoway (connected connesso_same_prov time_rel_event if treated == 1, mcolor(dknavy) lcolor(dknavy) msymbol(square) legend(label(1 "Municipalities that experienced a City Council Dismissal"))) (connected connesso_same_prov time_rel_event if treated == 0, lcolor(cranberry) mcolor(cranberry) msymbol(square) legend(label(2 "Control Municipalities"))), xline(-0.5) xlabel(-5(1)9) xtitle("Year Relative to CCD ") legend(ring(1) position(6) rows(1)) plotregion(margin(zero)) ytitle("Share of Local Politicians" " Present in the Board of a Local Firm") 
	graph export "figures/grafico_base_esponenti.pdf",replace
	

	
capture log close	
	
		