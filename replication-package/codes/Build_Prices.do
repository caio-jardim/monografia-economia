********************************************************************************

* INITIAL STEPS * 	
					
********************************************************************************
capture log close
log using "logs/Build_Prices.log", replace
local other_region = "_otherregion"
********************************************************************************

* BUILD THE ANALYSIS FILE * 	
					
********************************************************************************
*tell me the municipalities that are treated
	use "data/data-aux/Comuni_commissariati_jan2017",clear
	keep city Codicecatastaledelcomune year_shock
	collapse year_shock (first) city, by(Codicecatastaledelcomune)
	drop year_shock
	rename Codicecatastaledelcomune codice_comune
	gen treated = 1
	save "data/treated_muni",replace
	
*load the .xls file with the matching pairs created at INPS, keep identifies of the municipalities,
	import excel "data/Muni_Pairing`other_region'.xls", sheet("Sheet1") firstrow clear
	rename codice_comune_old codice_comune
	collapse anno, by(codice_comune)
	drop anno
	merge 1:1 codice_comune using "data/treated_muni", gen(treatment_match)
	tab city if treatment_match == 2
	keep if treatment_match ==1 | treatment_match == 3
	replace treated = 0 if treated == .
	sum treated //because of units being treated more than once this is not equal to 0.5
	save "data/Muni_Pairing`other_region'",replace
	    	    
*load file with house prices, keep only T and C municipalities, only 1st semester, save file
	use "data/prezzi_case_cat_2002_2015_final",clear //created by Build_Prezzi_delle_Case_2020Apr24_updatedJan2024
	gen codice_comune=codice_cat
	merge m:1 codice_comune using "data/Muni_Pairing`other_region'", gen(merge_comuni) // no merge_comuni == 2 for within region build
	tab codice_comune if merge_comuni == 2
	keep if merge_comuni == 3
	keep if sem == 1 // only first semester in a given year
	save "data/prezzo_case_Muni_Pairing`other_region'",replace
	
*now construct event study indicators
	import excel "data/Muni_Pairing`other_region'.xls", sheet("Sheet1") firstrow clear
	gen year_event=anno
	rename anno year
	egen id = group(codice_comune year_event strata)
	xtset id year
	tsfill, full
	bys id: egen commissariamento=mean(year_event)	
	bys id: egen codice_comune=mode(codice_comune_old)	
	bys id: egen strata_aux=mean(strata)
	bys id: egen peso=mean(ln_imp)	
	drop strata
	rename  strata_aux strata
	keep id year commissariamento strata codice_comune peso
	gen time_rel_event = year-commissariamento
	tab commissariamento //looks ok?
	tab strata //ok
	save "data/event_Muni_Pairing`other_region'",replace
		
	
*now bring the event study indicators defined in the main file
	use "data/prezzo_case_Muni_Pairing`other_region'",replace
	merge 1:m codice_comune year using  "data/event_Muni_Pairing`other_region'", gen(merge_event)
	keep if merge_event == 3
		
*create the event time dummies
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
		
*normalization
	local aux_norm=-$lb-1
	replace D`aux_norm'=0
	replace EDD`aux_norm'=0	
	
*log
	forval pp=1(1)5{
	
	if `pp' == 1{
	local type_ "Residential"
	}
	
	if `pp' == 2{
	local type_ "Commercial"
	}
	
	if `pp' == 3{
	local type_ "Offices"
	}
	
	
	if `pp' == 4{
	local type_ "Productive"
	}
	
	
	if `pp' == 5{
	local type_ "Parking"
	}
	
	gen log_compr_midpt`pp'=log(compr_midpt`pp')
	gen log_loc_midpt`pp'=log(loc_midpt`pp')
	
	}	

*save for analysis
	save "data/analysis_file_prezzo_case`other_region'",replace
	

capture log close	
	 				  					