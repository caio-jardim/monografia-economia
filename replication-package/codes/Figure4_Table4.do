local other_region 	 = "_otherregion"
capture log close
log using "logs/Figure4.log", replace
********************************************************************************

* READ THE ANALYSIS FILE * 	
					
********************************************************************************
*load
	use "data/analysis_file_prezzo_case`other_region'",replace
	gen uno=1
	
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
	
	label variable  compr_midpt`pp' "Selling Price -- `type_'"
	label variable  loc_midpt`pp'  "Renting Price -- `type_'"
	label variable  log_compr_midpt`pp' "Log Selling Price -- `type_'"
	label variable  log_loc_midpt`pp'  "Log Renting Price -- `type_'"
	
	}

*summary stats
	preserve
	keep if commissariamento>=2002
	local index = 1
	mat all_mean=1
	mat N_OBS=1
	mat treated_mean=1
	mat control_mean=1
	gen label_vars=""
	global summary compr_midpt1 compr_midpt2 compr_midpt3 compr_midpt4 compr_midpt5 
	foreach var in $summary{
	local labelll : variable label `var'
	sum `var' if time_rel_event == -1  [aw=peso]
	mat all_mean =[all_mean \ r(mean)]
    mat N_OBS =[N_OBS \ r(N)]
	sum `var' if treated == 1 & time_rel_event == -1 [aw=peso]
	mat treated_mean =[treated_mean \ r(mean)]
	sum `var' if treated == 0 & time_rel_event == -1 [aw=peso]
	mat control_mean =[control_mean \ r(mean)]
	replace label_vars="`labelll'" if   _n==`index'+1
	local index = `index' + 1
	}
	keep label_vars
	gen ccc=_n
	keep if ccc<= `index'
	svmat all_mean
	svmat N_OBS
	svmat treated_mean
	svmat control_mean
	drop if ccc==1
	drop ccc
	order label_vars all_mean treated_mean control_mean N_OBS
	save "tables/summary_price",replace
	restore
		
	
*create region by year fixed effects
	egen TIME_FE = group(year regione)	 	
********************************************************************************

* SET OPTIONS * 	
					
********************************************************************************
*set event study	
	global CONTROLS "EDD*"
	global FE_1 "id"
	global FE_2 "TIME_FE"
	global CLUSTER_SE "codice_comune"	 
	global NOTA ""   
	global WEIGHT "peso"	
	global SAMPLE_RESTR "commissariamento>=2002"
	global specName "BASE_Logs_`other_region'"
	global outcomes_to_run log_compr_midpt4 log_compr_midpt3  log_compr_midpt1 	
********************************************************************************

* RUN EVENT STUDY * 	
					
********************************************************************************
	do "codes/event_studyFun"					
********************************************************************************

* FINISH WITH POPULATION (panel d) * 	
					
********************************************************************************
	use if commissariamento>=1998 using "data/analysis_gov_Region`other_region'",replace
	gen uno=1
	egen TIME_FE = group(year regione)	
	egen TIME_FE_PROV = group(year provincia)	
	egen COMUNELLO = group(codice_comune)
	tostring pop_resid, replace
	replace pop_resid  = subinstr(pop_resid, ".", "",.) 
	destring pop_resid,replace
	drop log_*
	replace pop_resid = log(pop_resid)
	sum pop_resid,d
	replace pop_resid = r(p1)  if pop_resid<=r(p1)
	replace pop_resid = r(p99) if pop_resid>=r(p99) & pop_resid!=.
	label variable pop_resid "Log Population"
	
*run
	estimates clear
	global CONTROLS "EDD*"
	global FE_1 "id"
	global FE_2 "TIME_FE"
	global CLUSTER_SE "codice_comune"	 
	global NOTA ""   
	global WEIGHT "peso"	
	global SAMPLE_RESTR "uno==1"
	global specName "BASE_Logs_POP_`other_region'"
	global outcomes_to_run pop_resid
	do "codes/event_studyFun"
	
capture log close	
