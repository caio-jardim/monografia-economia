capture log close
log using "logs/FigureF1def.log", replace
********************************************************************************

* READ THE FILE WITH RESULTS SAVED BY ALE FROM INPS * 	
					
********************************************************************************
*load and reshape files
forval oo=1(1)1{
	if `oo' == 1{
		local outcome_studied = "ldip"
		local LABELLA_MIA_ADORATA "Log (N of Employees)"
		global gap = 0.001
	}
	if `oo' == 2{
		local outcome_studied = "lwage"
		local LABELLA_MIA_ADORATA "Log Wage"
		global gap = 0.0001
	}
	
	use "tables/b_`outcome_studied'_munife_weights_m5_p9_inps1_otherregion_spillover_r20",replace
	drop b_`outcome_studied'dm6_T b_`outcome_studied'dp10_T
	gen b_omit = 0 
	order b_`outcome_studied'dm5_T b_`outcome_studied'dm4_T b_`outcome_studied'dm3_T b_`outcome_studied'dm2_T b_omit b_`outcome_studied'd0_T b_`outcome_studied'dp1_T b_`outcome_studied'dp2_T b_`outcome_studied'dp3_T b_`outcome_studied'dp4_T b_`outcome_studied'dp5_T b_`outcome_studied'dp6_T b_`outcome_studied'dp7_T b_`outcome_studied'dp8_T b_`outcome_studied'dp9_T
	xpose,clear
	export delimited using "tables/coeff_`outcome_studied'_spillover.csv", novarnames replace
	
	use "tables/v_`outcome_studied'_munife_weights_m5_p9_inps1_otherregion_spillover_r20",replace
	drop v_`outcome_studied'dm6_T v_`outcome_studied'dp10_T
	drop in 1
	drop in 15
	order v_`outcome_studied'dm5_T v_`outcome_studied'dm4_T v_`outcome_studied'dm3_T v_`outcome_studied'dm2_T v_`outcome_studied'd0_T v_`outcome_studied'dp1_T v_`outcome_studied'dp2_T v_`outcome_studied'dp3_T v_`outcome_studied'dp4_T v_`outcome_studied'dp5_T v_`outcome_studied'dp6_T v_`outcome_studied'dp7_T v_`outcome_studied'dp8_T v_`outcome_studied'dp9_T
	export delimited using "tables/V_`outcome_studied'_spillover.csv", novarnames replace

********************************************************************************

* ROTATE THE EVENT STUDY COEFFICIENTS AROUND A LINEAR TREND AND PERFORM HONEST DiD * 	
					
********************************************************************************	
	global beta_path 		"tables/coeff_`outcome_studied'_spillover.csv" // just as an example these are the coefficients from Figure 7 of Dustmann et al. (2020)---they are already rotated!
	global V_path 	 		"tables/V_`outcome_studied'_spillover.csv" // just as an example this the vcm of coefficient estimates from Figure 7 of Dustmann et al. (2020)
	global nameSpec  		"rotate_spillover_`outcome_studied'honest_DiD" 
	global labellaY			"`LABELLA_MIA_ADORATA'"	

*tell me honest DiD options
	global N_PRE_PERIODS 	= 4
	global N_POST_PERIODS 	= 10
	global lb 				= -5
	global Mmax				= 0.10
*run function
	do "codes/honest_did_function_RAFFA_INPS"// slightly different function because at INPS Ale did not export the omitted category + we have one extra year before event.	
	
}	

