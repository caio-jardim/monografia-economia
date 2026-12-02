set scheme s1color
global lb = -5
global ub = 10
local random_sample = 0
if `random_sample' == 1{
	local rs_flag = "rs_flag"
}
local other_region = "_otherregion"
capture log close
log using "logs/Build_Esponenti_Placebo.log", replace
********************************************************************************

* NOW USE THE FILE CREATED BY ALE ON THE LIST OF POLITICIANS IN TREATED AND CONTROL PLACEBO MUNICIPALITIES * 	
					
********************************************************************************
if 1 == 1{	
*cross-walk file with placebo municipalities	
		use "data/Amministratori_comunali_1986_2020_comm_clean_matched",clear
		gen codice_cat=Codicecatastaleattualedelcom
		save "data/Amministratori_comunali_1986_2020_comm_clean_matched_PLACEBO_RAFFA",replace		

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
		sum cariche_multiple // incredibly rare (~ 0.02%) will drop these cases
		drop if cariche_multiple==1
					
*save file. note: year x codice_fiscale_merge identifies a unique row in the data.
		save "data/Amministratori_comunali_1986_2020_clean_matched_WITH_CODICE_PLACEBO",replace
}			
********************************************************************************

* WE ARE READY FOR THE BIG MERGE AND THUS CALCULATE THE MEASURE OF CONNECTION* 	
					
********************************************************************************
if 1 == 1{
*call file with politicians
	use "data/Amministratori_comunali_1986_2020_clean_matched_WITH_CODICE_PLACEBO"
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
	save "data/connessioni_esponenti_micro_PLACEBO",replace
}
********************************************************************************

* MERGE THIS INFORMATION NOW INTO THE ORIGINAL FILE AND COLLAPSE IT AT MUNICIPALITY LEVEL* 	
					
********************************************************************************
if 1 == 1{	
*load 
	use "data/connessioni_esponenti_micro_PLACEBO",replace
	collapse connesso connesso_same_prov, by(codice_cat year)
	merge 1:m codice_cat year using "data/Amministratori_comunali_1986_2020_comm_clean_matched_PLACEBO_RAFFA", keep(3)
	
*create dataset for analysis
	collapse connesso connesso_same_prov ln_imp, by(codice_cat year year_shock treated strata codice_regione)
	rename ln_imp peso
	label variable connesso 				"Share of Politicians Present in the Board of Firms"
	label variable connesso_same_prov 	    "Share of Politicians Present in the Board of Firms in the Same Province"
		
*save 
	save "data/connessioni_esponenti_PLACEBO",replace
}
********************************************************************************

* FINALIZE* 	
					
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
	save "data/connessioni_esponenti_ready_for_analysis_PLACEBO",replace		

	
capture log close	
	
		