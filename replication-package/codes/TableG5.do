capture log close
log using "logs/TableG5.log", replace
local other_region 	 = "_otherregion"
global baseline_vars tot_exp taxes transf services sell_transf credit oth_services tot_revenues  admin_sc justice_sc police_sc educ_sc culture_sc sport_sc turism_sc roads_sc envir_sc social_sc dev_sc prod_sc tot_sc tot_sc2 admin_inv justice_inv police_inv educ_inv culture_inv sport_inv turism_inv roads_inv envir_inv social_inv dev_inv tot_inv tot_inv2 somma_admin  somma_justice  somma_police   somma_educ    somma_culture  somma_sport  somma_turism  somma_roads  somma_social somma_envir  somma_dev  somma_prod  somma_otheR somma_order somma_trasf somma_alien somma_econon somma_OTHER_rev 
global voci_di_spesa admin justice police educ culture sport turism roads envir dev prod social
forval it = 1(1)1{ 
********************************************************************************

* READ THE ANALYSIS FILE * 	
					
********************************************************************************
*load
	use if commissariamento>=1998 using "data/analysis_gov_Region`other_region'",replace
	gen uno=1
	distinct codice_comune if treated == 1
	distinct id if treated == 1
	distinct codice_comune if treated == 0
	distinct id if treated == 0
	
		
*create region by year fixed effects
	egen TIME_FE = group(year regione)	
	egen TIME_FE_PROV = group(year provincia)	
	egen COMUNELLO = group(codice_comune)	 
********************************************************************************

* SET OPTIONS * 	
					
********************************************************************************
*set event study
if `it' ==  1 {	
	local denominatore = tot_revenues
	global CONTROLS "EDD*"
	global FE_1 "id"
	global FE_2 "TIME_FE"
	global CLUSTER_SE "codice_comune"	 
	global NOTA ""   
	global WEIGHT "peso"	
	global SAMPLE_RESTR "uno==1"
	global specName "BASE_Rev_LogPerRevenueCollected_Voci_Entrata`other_region'_Livelli__NEW"
	global outcomes_to_run log_tot_budget per_revenue_taxes per_revenue_somma_trasf per_revenue_credit per_revenue_somma_OTHER_rev
}


if `it' ==  2 {	
	local denominatore = tot_revenues
	global CONTROLS "EDD*"
	global FE_1 "id"
	global FE_2 "TIME_FE"
	global CLUSTER_SE "codice_comune"	 
	global NOTA ""   
	global WEIGHT "peso"	
	global SAMPLE_RESTR "uno==1"
	global specName "BASE_Rev_LogPerRevenueCollected_Voci_Uscita`other_region'_Livelli__NEW"
	global outcomes_to_run per_revenue_tot_exp per_revenue_somma_admin per_revenue_somma_justice per_revenue_somma_police per_revenue_somma_educ per_revenue_somma_culture per_revenue_somma_sport per_revenue_somma_turism per_revenue_somma_roads per_revenue_somma_envir per_revenue_somma_econon
	}
	
if `it' ==  3 {	
	local chiamami = "at t-1"
	global CONTROLS "EDD*"
	global FE_1 "id"
	global FE_2 "TIME_FE"
	global CLUSTER_SE "codice_comune"	 
	global NOTA ""   
	global WEIGHT "peso"	
	global SAMPLE_RESTR "uno==1"
	global specName "BASE_Rev_LogPerRevenueCollected_Voci_Entrata`other_region'_Livelli_t_meno_1__NEW"
	global outcomes_to_run log_tot_budget per_revenue_taxes per_revenue_somma_trasf per_revenue_credit per_revenue_somma_OTHER_rev
}	

if `it' ==  4 {	
	local chiamami = "at t-1"
	global CONTROLS "EDD*"
	global FE_1 "id"
	global FE_2 "TIME_FE"
	global CLUSTER_SE "codice_comune"	 
	global NOTA ""   
	global WEIGHT "peso"	
	global SAMPLE_RESTR "uno==1"
	global specName "BASE_Rev_LogPerRevenueCollected_Voci_Spesa`other_region'_Livelli_t_meno_1__NEW"
	global outcomes_to_run per_revenue_tot_exp per_revenue_somma_admin per_revenue_somma_justice per_revenue_somma_police per_revenue_somma_educ per_revenue_somma_culture per_revenue_somma_sport per_revenue_somma_turism per_revenue_somma_roads per_revenue_somma_envir per_revenue_somma_econon
}	
	



********************************************************************************

* DESCRIPTIVE PLOT * 	
					
********************************************************************************
	preserve
	collapse log_tot_inv log_tot_inv2 [aw=peso], by(time_rel_event treated)
	twoway (connected log_tot_inv2 time_rel_event if treated == 1, msymbol(square) mcolor(cranberry) lstyle(solid) lcolor(cranberry) legend(label(1 "Treated")))  (connected log_tot_inv2 time_rel_event if treated == 0, msymbol(square) mcolor(dknavy) lstyle(solid) lcolor(dknavy) legend(label(2 "Control"))), legend(ring(2) position(6) rows(1)) xtitle("Year Since CCD Event")
	graph export    "figures/spese.pdf", replace
	restore
********************************************************************************

* WINSORIZED AND FIX POPULATION * 	
					
********************************************************************************

tostring pop_resid, replace
replace pop_resid  = subinstr(pop_resid, ".", "",.) 
destring pop_resid,replace
drop log_*

*put together le diverse voci di spesa
foreach var of global voci_di_spesa {
		local labelll : variable label `var'_sc
		gen somma_`var' = `var'_sc  + `var'_inv 
		label variable somma_`var' "Total Expenditure on `labelll'"
}

*put together some voci
	 gen somma_otheR = somma_sport + somma_culture + somma_turism 
	 gen somma_order = somma_police + somma_justice 
	 gen somma_trasf=transf
	 gen somma_alien=sell_transf
	 gen somma_OTHER_rev = oth_services+ services +sell_transf
	 gen somma_econon= somma_dev+ somma_prod + somma_social
	 gen log_tot_budget=log(tot_revenues)



*labels	 
	 label variable somma_otheR "Total Expenditures on Other Activities (Sport, Tourism and Culture)"
	 label variable somma_order "Total Expenditures on Law and Order (Police + Judicial System)"
	 label variable somma_trasf "Revenues: Transfers from Central Goverment"
	 label variable somma_alien "Revenues from Alienations"
	 label variable somma_econon "Other Expenditures"
	 label variable somma_OTHER_rev "Proceedings from Alienations and Other Revenues"
	 label variable log_tot_budget "Log Total Revenues"
	 

	 gen aux = tot_revenues if time_rel_event == -1
	 bys id: egen tot_revenues_t_1 = mean(aux) 
		 
	 
*create per capita o per revenue
foreach var of varlist $baseline_vars {
	  local labelll : variable label `var'
	  gen per_capita_`var' = `var'/pop_resid
	  
	  if `it' <3 {
 	  gen per_revenue_`var' = `var'/tot_revenues
 	  }
	  
	  if `it' >=3 {
 	  gen per_revenue_`var' = `var'/tot_revenues_t_1
 	  }
	  label variable per_capita_`var' "`labelll' per-capita"
	  label variable per_revenue_`var' "`labelll' / Total Budget of Municipality `chiamami'"
	  }	  


*logs and winsorize
		foreach var of varlist $baseline_vars {
		local labelll : variable label `var'
		sum per_capita_`var',d
		replace per_capita_`var' = r(p1)  if  per_capita_`var'<=r(p1)
		replace per_capita_`var' = r(p99) if  per_capita_`var'>=r(p99) & per_capita_`var'!=.

		gen    log_`var'                 = log(`var')   
		gen log_per_capita_`var' = log(per_capita_`var')
		gen log_per_revenue_`var' = log(per_revenue_`var')
		label variable log_per_capita_`var' "Log `labelll' per-capita"
		label variable log_per_revenue_`var' "Log `labelll' / Total Budget of Municipality `chiamami'"
		label variable log_`var' "Log `labelll'"
}




replace pop_resid = log(pop_resid)
local var pop_resid
sum pop_resid,d
replace pop_resid = r(p1)  if pop_resid<=r(p1)
replace pop_resid = r(p99) if pop_resid>=r(p99) & pop_resid!=.
label variable pop_resid "Log Population"
label variable log_per_revenue_somma_roads "Log Total Expenditure on Road and Transportation per Revenue"
label variable log_per_revenue_somma_justice "Log Total Expenditure on Judicial System per Revenue"
label variable log_per_revenue_somma_police "Log Total Expenditure on Police per Revenue"
label variable log_per_revenue_somma_educ "Log Total Expenditure on Education per Revenue"
label variable log_per_revenue_somma_sport "Log Total Expenditure on Sports per Revenue"
label variable log_per_revenue_somma_culture "Log Total Expenditure on Cultural Activities per Revenue"
label variable per_revenue_credit "Loans / Total Budget of Municipality"
label variable per_revenue_tot_exp "Total Expenditures / Total Budget"
label variable per_revenue_somma_admin "Total Expenditures on Admin / Total Budget"
label variable per_revenue_somma_roads "Total Expenditures on Roads / Total Budget"
label variable per_revenue_somma_envir "Total Expenditures on Envir. / Total Budget"
********************************************************************************

* SUMMARY STATS * 	

********************************************************************************
	preserve
	label variable tot_revenues "Revenues"
	label variable per_revenue_taxes "Taxes / Revenues"
	label variable pop_resid "Population"
	label variable per_revenue_tot_exp "Expenditure / Revenues"
	local index = 1
	mat all_mean=1
	mat N_OBS=1
	mat treated_mean=1
	mat control_mean=1
	gen label_vars=""
	global summary pop_resid tot_revenues per_revenue_taxes per_revenue_tot_exp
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
	save "tables/summary_PF",replace
	restore
********************************************************************************

* RUN EVENT STUDY * 	
					
********************************************************************************
	do "codes/event_studyFun"
} 					
