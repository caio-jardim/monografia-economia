local other_region = "_otherregion"
capture log close
log using "logs/TableG1.log", replace
********************************************************************************

* SUMMARIZE MEANS ACROSS T/C * 	
					
********************************************************************************
*load
forval which_year=0(1)0{
	forval which_summary_stats=1(1)2{
	if `which_summary_stats' == 1 {
	use if commissariamento>=2002 using "data/analysis_file_prezzo_case`other_region'",replace
		
	
	
*time-out for labels
	forval pp=1(1)5{
	
	if `pp' == 1{
	local type_ "Housing"
	}
	
	if `pp' == 2{
	local type_ "Commercial Real Estate"
	}
	
	if `pp' == 3{
	local type_ "Office Real Estate"
	}
	
	
	if `pp' == 4{
	local type_ "Industrial Real Estate"
	}
	
	
	if `pp' == 5{
	local type_ "Parking"
	}
	
	label variable  compr_midpt`pp' "Sale Price -- `type_'"
	label variable  loc_midpt`pp'  "Renting Price -- `type_'"
	}

*summarize
	global vars_to_sum compr_midpt1 compr_midpt2 compr_midpt3 compr_midpt4 compr_midpt5 
}

	if `which_summary_stats' == 2 {
	use if commissariamento>=1998 using "data/analysis_gov_Region`other_region'",replace

*summarize
	global vars_to_sum 	pop_resid tot_revenues taxes_rev exp_rev
	global voci_di_spesa admin justice police educ culture sport turism roads envir dev prod social 
	
	foreach var of global voci_di_spesa {
		local labelll : variable label `var'_sc
		gen somma_`var' = `var'_sc  + `var'_inv 
		label variable somma_`var' "Total Expenditure on `labelll'"
	}
	label variable tot_revenues "Revenues (in Thousands of Euros)"
	label variable tot_exp "Total Expenditures"
	label variable taxes "Taxes Collected"
	label variable somma_admin "Expenditures on Administration"
	label variable somma_roads "Expenditures on Roads and Infrastructure"
	label variable somma_envir "Expenditures on Environment"
	label variable tot_revenues "Total Revenues"
	
	replace tot_revenues = tot_revenues/1000000
	replace tot_exp = tot_exp/1000000
	replace taxes = taxes/1000000
	replace somma_admin = somma_admin/1000000
	replace somma_roads = somma_roads/1000000
	replace somma_envir = somma_envir/1000000	
	
	gen taxes_rev = taxes/tot_revenues
	gen exp_rev = tot_exp/tot_revenues
	
	label variable taxes_rev "Taxes/Revenue"
	label variable exp_rev "Expenditure/Revenue"
	
}	

*when do we want summary stats
	if `which_year' == 0 {
	keep if time_rel_event == -1
	}	
	
	if `which_year' == 1 {
	keep if time_rel_event > -5 & time_rel_event <= -1
	}
	
	mat results_mean=1
	mat results_T=1
	mat results_C=1
	mat results_N=1
	mat results_NT=1
	mat results_NC=1
	mat results_P=1
	gen label_vars=""
	local counT = 1
	foreach var of varlist $vars_to_sum{
	local labelll : variable label `var'
	qui sum `var'
	
	mat results_mean=[results_mean\r(mean)]
	mat results_N=[results_N\r(N)]
	
	qui sum `var' if treated == 1
	mat results_T=[results_T\r(mean)]
	mat results_NT=[results_NT\r(N)]

	
	qui sum `var' if treated == 0	
	mat results_C=[results_C\r(mean)]
	mat results_NC=[results_NC\r(N)]
	
	reg `var' treated,r 
	local t = _b[treated]/_se[treated]
	mat results_P=[results_P\2*ttail(e(df_r),abs(`t'))]
	
	
	replace label_vars="`labelll'" if   _n==`counT'+1
	local counT = `counT' + 1

	}
	mat results_diff = results_T-results_C
	gen ccc=_n
	keep if ccc<= `counT'
	svmat results_mean 
	svmat results_N	
	svmat results_T
	svmat results_NT
	svmat results_C
	svmat results_NC
	svmat results_diff
	svmat results_P
	drop in 1
	drop ccc
	rename results_mean1 Mean
	rename results_N1  Nall
	rename results_T1  Treatment
	rename results_NT1  Ntreatment
	rename results_C1  Control
	rename results_NC1  NControl
	rename results_diff1 Difference
	rename results_P1 pvalue

	keep label_vars Mean Treatment Control Difference pvalue Nall 
	order label_vars Mean Treatment Control Difference pvalue Nall
	list
	
if `which_summary_stats' == 1 {
	save "tables/summary_prices",replace
}
if `which_summary_stats' == 2 {
	save "tables/summary_revenues",replace
}
}
*append and export results as .csv
	use "tables/summary_prices",replace
	append using "tables/summary_revenues"
	
*round numbers
	global usami Mean Treatment Control Difference pvalue Nall
	
	foreach var of global usami {
		replace `var' = round(`var', 0.01)
	}
	if `which_year' == 0 {
	export delimited using "tables/summary_year_before_treatment", novarnames replace
	texsave * using "tables/summary_year_before_treatment.tex",replace
	}
	if `which_year' == 1 {
	export delimited using "tables/summary_all_years_before_treatment", novarnames replace
	texsave * using "tables/summary_all_years_before_treatment.tex",replace
	}
}	
