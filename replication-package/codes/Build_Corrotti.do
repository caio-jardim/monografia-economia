set scheme s1color
global lb = -5
global ub = 10
local random_sample = 0
if `random_sample' == 1{
	local rs_flag = "rs_flag"
}
local other_region = "_otherregion"
capture log close
log using "logs/Build_Corrotti.log", replace
********************************************************************************

* NOW FIND THE CORRUPT DUDES * 	
					
********************************************************************************
if 1 == 1{
*load
		use cognome nome data_nascita year_shock year codice_cat sesso sesso descrizione_provincia sigla_provincia livello_carica descrizione_carica  using  "data/Amministratori_comunali_1986_2020_clean_matched",clear // see Build_Politicians
	
*ok now apply function that creates the codice fiscale
		gen Last_name 		= cognome
		gen First_name 		= nome
		gen Date_of_birth	= data_nascita
		do "codes/codice_fiscale_crea"
		
*keep just obs in the year prior to CCD
		keep if year == year_shock-1
		
		keep codice_cat year_shock codice_fiscale_merge descrizione_provincia sigla_provincia livello_carica descrizione_carica
		
*collapse to one row (avvolte piu' di una carica, keep the highest)
		bys codice_fiscale_merge codice_cat year_shock: egen highest_rank=min(livello_carica) // see tab descrizione_carica, min is the right thing to use here  
		keep if highest_rank==livello_carica
		drop highest_rank
		
*still some duplicates, drop those
		bys codice_fiscale_merge: gen N_ROWS = _N
		keep if N_ROWS==1
		
*sometimes the same politician in multiple events, take the earliest one in that case
		bys codice_fiscale_merge codice_cat: egen first_elect = min(year_shock)
		keep if year_shock==first_elect 
		drop first_elect
		
*sometimes the same politician in different areas (very rare, just keep the one with the earlist shock)
		bys codice_fiscale_merge: egen first_elect = min(year_shock)
		keep if year_shock==first_elect 
		drop first_elect
		distinct codice_fiscale_merge // 8308 politicians that were part a CCD (includes placebo). 
				
*save	
		keep codice_fiscale_merge codice_cat year_shock sigla_provincia livello_carica descrizione_carica
		
		gen year = year_shock + 1 //esponenti data runs into 2017
		sum year
		egen id = group(codice_fiscale_merge year)
		xtset id year
		tsfill, full
		bys id: egen codice_comune_aux=mode(codice_cat)	
		bys id: egen cf=mode(codice_fiscale_merge)
		bys id: egen PROV=mode(sigla_provincia)
		bys id: egen CARICA=mode(livello_carica)
		bys id: egen year_CCD=mean(year_shock)
		
		drop codice_cat codice_fiscale_merge sigla_provincia livello_carica year_shock
		rename codice_comune_aux  codice_cat
		rename cf codice_fiscale_merge
		rename PROV sigla_provincia_comune_rif
		rename CARICA livello_carica
		
*just keep years in which we have data on esponenti
		keep if year>=2003 & year<=2017
		keep codice_cat year codice_fiscale_merge livello_carica year_CCD
		
		save "data/corrupt_dudes",replace // we now have our panel of corrupt dudes to merge on		
}		
********************************************************************************

* NOW SEE WHETHER THE CORRUPT DUDES ARE PRESENT IN SOME BOARD * 	
					
********************************************************************************
if 1 == 1{
*load
		use codice_fiscale_merge year using "data/esponenti_stacked_short_anag`rs_flag'",replace
		
*merge the bad guys
		merge m:1 codice_fiscale_merge year using "data/corrupt_dudes", gen(corrupt_dudes)
		keep if corrupt_dudes==2 | corrupt_dudes==3
		
*export list to Ale
		preserve
		use "data/esponenti_stacked_short_anag`rs_flag'",clear
		merge m:1 codice_fiscale_merge year using "data/corrupt_dudes", gen(corrupt_dudes)
		keep if corrupt_dudes==3
		keep if year<year_CCD
		save "data/corrupt_firms",replace // this is a list of firm that had a mayor or a vice-mayor in the board in the years before the CCD
		restore
		
*gen dummies
		gen 		present_in_board 		= 0 
		replace 	present_in_board 		= 1  				if corrupt_dudes==3
		gen 		top_polit				= 0
		replace 	top_polit				= 1 				if livello_carica==10 | livello_carica==20
		gen 		present_in_board_top 	= .
		replace 	present_in_board_top	= 0					if top_polit==1
		replace 	present_in_board_top    = 1  				if corrupt_dudes==3 & top_polit==1

*collapse 
		collapse present_in_board*, by(codice_cat year)
	
*save this file that tells me for each T and C municipality the fraction of mayors/vice-mayprs that are sititng in a board
		save "data/corrupt_T_C",replace
}
********************************************************************************

* FINALIZE PANEL FOR ANALYSIS * 	
					
********************************************************************************
*now construct event study indicators
	use codice_cat year treated year_shock strata ln_imp codice_regione using "data/Amministratori_comunali_1986_2020_clean_matched",clear
	
*collapse at comune by year
	collapse treated strata ln_imp codice_regione, by(codice_cat year_shock year)
	egen id = group(codice_cat year_shock)
	xtset id year
	tsfill, full // I am doing this step because there are missing years in the files for politicians which we don't want. Here we want clearly a balanced sample.
	bys id: egen commissariamento=mean(year_shock)	
	bys id: egen codice_comune_aux=mode(codice_cat)	
	bys id: egen strata_aux=mean(strata)
	bys id: egen peso=mean(ln_imp)
	bys id: egen TRE=mean(treated)
	bys id: egen regione=mode(codice_regione)
	drop strata  codice_cat  treated 
	rename  strata_aux strata
	rename codice_comune_aux  codice_cat
	rename TRE treated 
	gen time_rel_event = year-commissariamento
	tab commissariamento
	global lb = -5
	global ub = 10
	replace time_rel_event = $lb if time_rel_event<$lb
	replace time_rel_event = $ub if time_rel_event>$ub
		forval k=$lb/$ub {
		local auxname=`k'-$lb
		gen EDD`auxname'=0
		replace EDD`auxname'=1 if time_rel_event==`k'
		gen D`auxname'=0
		replace D`auxname'=1 if time_rel_event==`k' & treated == 1
		}
	distinct strata
		
*normalization
	local aux_norm=-$lb-1
	replace D`aux_norm'=0
	replace EDD`aux_norm'=0	
	
*merge outcomes now	
	merge m:1 codice_cat year using "data/corrupt_T_C", gen(merge_corruption)
	keep if merge_corruption==3
	
*last touches
	egen TIME_FE = group(year codice_regione)
	xtset id year

*save 
	save "data/corrupt_politicians_board_analysis",replace
			
capture log close	
		
	

	
	

	
	
	
		