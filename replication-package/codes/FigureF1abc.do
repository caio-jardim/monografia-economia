local other_region 	 = "_otherregion"
capture log close
log using "logs/FigureF1abc.log", replace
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
	global specName "ROTATE_OFFICE_`other_region'"
	global outcomes_to_run  log_compr_midpt3 // rotate just graph on Office Real Estate	
********************************************************************************

* RUN EVENT STUDY * 	
					
********************************************************************************
	do "codes/event_studyFun"
********************************************************************************

* SAVE e(b) and e(V) * 	
					
********************************************************************************
	mat VV = e(V)
	mat export_coeff1=[_b[D1]]
	local max_bins=-$lb+$ub-1
	forval k=2/`max_bins'{
		mat export_coeff1=[export_coeff1\ _b[D`k']]
	}
	matrix SIGMA = J(`max_bins',`max_bins',.) 
	forval 	righe=1/`max_bins'{
		forval 	colonne=1/`max_bins'{
				mat SIGMA[`righe',`colonne']=VV["D`righe'","D`colonne'"]
	}
	}
	preserve
	svmat export_coeff1
	keep export_coeff1
	drop if export_coeff11==.
	export delimited using "tables/coeff_OFFICE.csv", novarnames replace
	restore
	preserve
	svmat SIGMA
	keep SIGMA*
	drop if SIGMA4 == .
	export delimited using "tables/V_OFFICE.csv", novarnames replace
	restore
********************************************************************************

* ROTATE THE EVENT STUDY COEFFICIENTS AROUND A LINEAR TREND AND PERFORM HONEST DiD * 	
					
********************************************************************************	
	global beta_path 		"tables/coeff_OFFICE.csv" // just as an example these are the coefficients from Figure 7 of Dustmann et al. (2020)---they are already rotated!
	global V_path 	 		"tables/V_OFFICE.csv" // just as an example this the vcm of coefficient estimates from Figure 7 of Dustmann et al. (2020)
	global nameSpec  		"rotate_office_honest_DiD" 
	global labellaY			"Log Selling Price----Office Real Estate"	

*tell me honest DiD options
	global N_PRE_PERIODS 	= 3
	global N_POST_PERIODS 	= 10
	global lb 				= -4
	global Mmax				= 0.10
*run function
	do "codes/honest_did_function_RAFFA"
