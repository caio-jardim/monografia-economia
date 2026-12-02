if $opt == 2{
local other_region = "_otherregion"
}
global outcomes_to_run taxes transf services sell_transf credit oth_services tot_revenues  admin_sc justice_sc police_sc educ_sc culture_sc sport_sc turism_sc roads_sc envir_sc social_sc dev_sc prod_sc tot_sc tot_sc2 admin_inv justice_inv police_inv educ_inv culture_inv sport_inv turism_inv roads_inv envir_inv social_inv dev_inv tot_inv tot_inv2 tot_exp
********************************************************************************

* BUILD THE ANALYSIS FILE * 	
					
********************************************************************************
*load file with gov. revenues, merge the file with matched pairs of T and C constructed in "build.do".
	use "$dirTMP/CCOU_1998_2005",clear
	drop treated
	gen codice_comune=codicecatastale
	rename anno year
	merge m:1 codice_comune using "$dirTMP/Muni_Pairing`other_region'", gen(merge_comuni)
	list codice_comune descrizione year if codice_comune == "A064"
	keep if merge_comuni == 3
	
*now bring the event study indicators also constructed in "build.do"
	merge 1:m codice_comune year using  "$dirTMP/event_Muni_Pairing`other_region'", gen(merge_event)
	tab year if merge_event == 2 // data on revenues runs only from 1998-2015
	keep if merge_event == 3
	sum year
	sum time_rel_event
	xtset id year
	list codice_comune descrizione year time_rel_event if codice_comune == "A064"
		
*create the event time dummies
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
	
*take logs
foreach var in $outcomes_to_run {
	local labelll : variable label `var'
	gen log_`var'=log(`var')
	label variable log_`var' "Log `labelll'"
}	

*save for analysis
	save "$dirTMP/analysis_gov_Region`other_region'",replace
	

		
	 				  					