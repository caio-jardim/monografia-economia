set scheme plotplain
********************************************************************************
/*
						*	DESCRIPTION	 *
						
This do file acts as a function that computes event study estimates 

Controls: $CONTROLS

Fixed Effect 1: $FE_1

Fixed Effect 2: $FE_2

Cluster: $CLUSTER_SE

Sample Restriction: $SAMPLE_RESTR

Outcomes to run: $outcomes_to_run

Spec name: $specName

Weighting: $WEIGHT

*/					
********************************************************************************	
*tell me what we are doing		
		local spec 				= "$SAMPLE_RESTR"
		local spec_NAME 		= "$specName"
		local controlli 		= "$CONTROLS"
		local fixedE1			= "$FE_1"
		local fixedE2			= "$FE_2"
		local stand_errs		= "$CLUSTER_SE"
		local weighting			= "$WEIGHT"
		local nota				= "$NOTA"
		local graph_type		= "$GRAPH_TYPE"
		local LB				= "$lb"
		local UB				= "$ub"
		
*create the corresponding folder to save the results
		capture mkdir "figures/`spec_NAME'"		
		capture mkdir "tables/`spec_NAME'"
		
							
		
*run the Event study Model
		local pp = 1	
		foreach var of varlist $outcomes_to_run{
			capture drop outcome_maggiore_di_zero
			gen outcome_maggiore_di_zero = 0
			replace outcome_maggiore_di_zero =1 if `var'>0
			local labelll : variable label `var'
			reghdfe `var' D* `controlli' if `spec' [aw=`weighting'], abs(`fixedE1' `fixedE2') cluster(`stand_errs')
			eststo rr_`pp'	
			sum `var' if e(sample) == 1
			local MMM = r(mean)
			estadd local mean_dep=round(`MMM',0.001),replace	
			sum `var' if time_rel_event == -1 & e(sample) == 1 & treated == 0
			local MMM = r(mean)
			estadd local mean_dep_C=`MMM',replace	
			estadd local MUNI="Yes",replace
			estadd local RT="Yes",replace	
			estadd local mean_dep_C=`MMM',replace	
			distinct  codice_comune 
			estadd local n_comuni=r(ndistinct),replace
		
			mat coeff1=[_b[D1]]
			mat se=[_se[D1]]
			mat upper=coeff1+((1.96)*se)
			mat lower=coeff1-((1.96)*se)
			mat x=$lb+1
			local max_bins=-$lb+$ub-1
		
			forval k=2/`max_bins'{
				mat coeff1=[coeff1\ _b[D`k']]
				mat se=[se\ _se[D`k']]
				mat upper=coeff1+((1.96)*se)
				mat lower=coeff1-((1.96)*se)
				mat x=[x\ $lb+`k']
			}
		
			mat ut_data=[coeff1,upper,lower,se,x]
			svmat ut_data
			rename ut_data1 coeff_ut
			rename ut_data2 upper_ut
			rename ut_data3 lower_ut
			rename ut_data4 se_ut
			rename ut_data5 x
			
	
*Graph		
			twoway (scatter coeff_ut x if x<0, mcolor(dknavy) lcolor(dknavy) msymbol(square) connect(direct)) ///
			(rcap lower_ut upper_ut x if x<0, lcolor(dknavy)) ///
			(scatter coeff_ut x if x>1, mcolor(dknavy) lcolor(dknavy) msymbol(square) connect(direct) lpattern(solid)) ///
			(rcap lower_ut upper_ut x if x>1, lcolor(dknavy)), ///
			xlabel(-4(1)9,nogrid) legend(off) xtitle("Year Relative to CCD") ytitle("Effect on `labelll'") xline(-0.5, lcolor(red) lpattern(dash))  graphregion(color(white)) bgcolor(white)
			graph export "figures/`spec_NAME'/V2_CLEAN_EVENT_STUDY_`var'_`spec_NAME'.pdf", replace
			graph save   "figures/`spec_NAME'/V2_CLEAN_EVENT_STUDY_`var'_`spec_NAME'", replace	
		
			gen 	Coeff`pp'	= coeff_ut
			gen     SE_ERR`pp'	= se_ut
			gen 	Lower`pp'	= lower_ut
			gen 	Upper`pp'	= upper_ut
			gen 	MEDIA`pp'	= `MMM'
			local   LABELLA`pp' = "`labelll'"
			gen 	OUTCOME`pp' = "`labelll'"
		
			drop coeff* upper* lower* x* se*
			local pp = `pp' + 1
		}	
		
*export table
			esttab rr_* using "tables/`spec_NAME'/table_long.csv", label long star(* 0.10 ** 0.05 *** 0.01) cells(b(star fmt(%9.4f)) se(par fmt(%9.4f))) stats(mean_dep N, fmt(%9.3f %9.0f) labels("Mean Dep. Var."  "Number of Observations")) keep(D*) replace
			esttab rr_* using "tables/`spec_NAME'/table_short.tex", label long star(* 0.10 ** 0.05 *** 0.01) cells(b(star fmt(%9.4f)) se(par fmt(%9.4f))) stats(mean_dep N MUNI RT, fmt(%9.3f %9.0f) labels("Mean Dep. Var."  "Number of Observations" "Muni FE" "Region-by-Time FE")) keep(D5 D8 D14) replace
	
*export point estimates
			preserve
			keep if Coeff1 !=.
			keep Coeff* Lower* Upper* MEDIA* OUTCOME* 
			gen x = _n - 1
			replace x = x+$lb				
			save "figures/`spec_NAME'/SRC_COEFFICIENTS",replace
			restore				
