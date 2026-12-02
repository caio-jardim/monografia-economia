clear all
set seed 1234

********************************************************************************
*								MAIN PROGRAM
********************************************************************************

capture program drop main
program define main
		
	**** Build final datasets for main analysis
	*	options:
	*	- one_shock_overall: yes/no (this option selectes the municipalities which experienced at most 1 CCDs)
	*	- select_bal: yes/no (this option selects the balanced sample)
	*	- one_shock_per_muni: yes/no (This option selects the last CCD if a municipality experienced multiple ones)
	*	- l_window and u_window: these options select the time window. Notice that the lower bound has to be entered as a positive 
	*		number (e.g. 5)
	*	- same_region: 1/0. 1 if matching was done in the same region, 0 otherwise
	build_final, one_shock_overall(no) one_shock_per_muni(no) select_bal(no) ///
		l_window(5) u_window(9)	same_region(0)
	
	**** Build final dataset excluding municipalities in a radius of X km from treated
	*	options:
	*	- one_shock_overall: yes/no (this option selectes the municipalities which experienced at most 1 CCDs)
	*	- select_bal: yes/no (this option selects the balanced sample)
	*	- one_shock_per_muni: yes/no (This option selects the last CCD if a municipality experienced multiple ones)
	*	- l_window and u_window: these options select the time window. Notice that the lower bound has to be entered as a positive 
	*		number (e.g. 5)
	*	- same_region: 1/0. 1 if matching was done in the same region, 0 otherwise
	*	- km: radius
	build_final_dropkm, one_shock_overall(no) one_shock_per_muni(no) select_bal(no) ///
		l_window(5) u_window(9)	same_region(0) km(20)
		
	*** Build final dataset relaxing the out of region restriction (out of a 20 km radius)
	*	- one_shock_overall: yes/no (this option selectes the municipalities which experienced at most 1 CCDs)
	*	- select_bal: yes/no (this option selects the balanced sample)
	*	- one_shock_per_muni: yes/no (This option selects the last CCD if a municipality experienced multiple ones)
	*	- l_window and u_window: these options select the time window. Notice that the lower bound has to be entered as a positive 
	*		number (e.g. 5)
	*	- km: radius
	build_final_km, one_shock_overall(no) one_shock_per_muni(no) select_bal(no) ///
		l_window(5) u_window(9) km(20)
	
	*** Build Final Dataset : Political variables (mafia index Dugato et al.) 
	*	- one_shock_overall: yes/no (this option selectes the municipalities which experienced at most 1 CCDs)
	*	- select_bal: yes/no (this option selects the balanced sample)
	*	- one_shock_per_muni: yes/no (This option selects the last CCD if a municipality experienced multiple ones)
	*	- l_window and u_window: these options select the time window. Notice that the lower bound has to be entered as a positive 
	*		number (e.g. 5)
	*	- same_region: 1/0. 1 if matching was done in the same region, 0 otherwise
	build_final_polvar_d, one_shock_overall(no) one_shock_per_muni(no) select_bal(no) ///
		l_window(5) u_window(9)	same_region(0)
	
	*** Build Final Dataset : Political variables - L (mafia index Dugato et al.) 
	*	- one_shock_overall: yes/no (this option selectes the municipalities which experienced at most 1 CCDs)
	*	- select_bal: yes/no (this option selects the balanced sample)
	*	- one_shock_per_muni: yes/no (This option selects the last CCD if a municipality experienced multiple ones)
	*	- l_window and u_window: these options select the time window. Notice that the lower bound has to be entered as a positive 
	*		number (e.g. 5)
	*	- same_region: 1/0. 1 if matching was done in the same region, 0 otherwise
	build_final_polvar_dL, one_shock_overall(no) one_shock_per_muni(no) select_bal(no) ///
		l_window(5) u_window(9)	same_region(0)
	
	*** Build Final Dataset : Political variables (mafia index Calderoni) 
	*	- one_shock_overall: yes/no (this option selectes the municipalities which experienced at most 1 CCDs)
	*	- select_bal: yes/no (this option selects the balanced sample)
	*	- one_shock_per_muni: yes/no (This option selects the last CCD if a municipality experienced multiple ones)
	*	- l_window and u_window: these options select the time window. Notice that the lower bound has to be entered as a positive 
	*		number (e.g. 5)
	*	- same_region: 1/0. 1 if matching was done in the same region, 0 otherwise
	build_final_polvar_c, one_shock_overall(no) one_shock_per_muni(no) select_bal(no) ///
		l_window(5) u_window(9)	same_region(0)
	
	*** Build Final Dataset : Political variables (mafia index Uni ME) 
	*	- one_shock_overall: yes/no (this option selectes the municipalities which experienced at most 1 CCDs)
	*	- select_bal: yes/no (this option selects the balanced sample)
	*	- one_shock_per_muni: yes/no (This option selects the last CCD if a municipality experienced multiple ones)
	*	- l_window and u_window: these options select the time window. Notice that the lower bound has to be entered as a positive 
	*		number (e.g. 5)
	*	- same_region: 1/0. 1 if matching was done in the same region, 0 otherwise
	build_final_polvar_u, one_shock_overall(no) one_shock_per_muni(no) select_bal(no) ///
		l_window(5) u_window(9)	same_region(0)
	
	*** Build Final Dataset : Political variables (mafia index Carabinieri) 
	*	- one_shock_overall: yes/no (this option selectes the municipalities which experienced at most 1 CCDs)
	*	- select_bal: yes/no (this option selects the balanced sample)
	*	- one_shock_per_muni: yes/no (This option selects the last CCD if a municipality experienced multiple ones)
	*	- l_window and u_window: these options select the time window. Notice that the lower bound has to be entered as a positive 
	*		number (e.g. 5)
	*	- same_region: 1/0. 1 if matching was done in the same region, 0 otherwise
	build_final_polvar_ca, one_shock_overall(no) one_shock_per_muni(no) select_bal(no) ///
		l_window(5) u_window(9)	same_region(0)
	
	*** Build Final Dataset : Mafia-Unrelated CCDs 
	*	- one_shock_overall: yes/no (this option selectes the municipalities which experienced at most 1 CCDs)
	*	- select_bal: yes/no (this option selects the balanced sample)
	*	- one_shock_per_muni: yes/no (This option selects the last CCD if a municipality experienced multiple ones)
	*	- l_window and u_window: these options select the time window. Notice that the lower bound has to be entered as a positive 
	*		number (e.g. 5)
	*	- same_region: 1/0. 1 if matching was done in the same region, 0 otherwise
	build_final_comm, one_shock_overall(no) one_shock_per_muni(no) select_bal(no) ///
		l_window(5) u_window(9)	same_region(0)
		
	*** Build Final Dataset : Spillovers
	*	- same_region: 1 if matching was done in the same region, 0 otherwise
	*	- l_window and u_window: these options select the time window. Notice that the lower bound has to be entered as a positive 
	*		number (e.g. 5)
	*	- radius: radius
	build_final_spil, l_window(5) u_window(9) same_region(0) radius(20)
	
end

********************************************************************************
*								SUB PROGRAMS
********************************************************************************

*------------------------------------------------------------------------------*
*						Build Final Datasets
*------------------------------------------------------------------------------*
/*
THIS PROGRAM PROCEEDS IN TWO STEPS
	1) PREPARE SMALL DATASETS TO BE MERGED
	2) OPEN MAIN DATASET AND MERGE IN THE SMALL DATASETS
*/


capture program drop build_final
program define build_final
	syntax, one_shock_overall(string) one_shock_per_muni(string) select_bal(string) l_window(integer) ///
		u_window(integer) same_region(integer)
	
	if `same_region'!=1 & `same_region'!=0 {
		ERROR IN REGION
	}
	
	*** Globals
	global L_event_time=`l_window'-2
	global U_event_time=`u_window'+2
	
	* Define the set of dummies to be included in the regression	
	if `l_window'==5 & `u_window'==9 {
		di "M5 P9"
		global event_study_dummies "dm6 dm5 dm4 dm3 dm2 d0 dp1 dp2 dp3 dp4 dp5 dp6 dp7 dp8 dp9 dp10"
		global event_study_dummies_T "dm6_T dm5_T dm4_T dm3_T dm2_T d0_T dp1_T dp2_T dp3_T dp4_T dp5_T dp6_T dp7_T dp8_T dp9_T dp10_T"
		global event_study_dummies_T_table "dm5_T dm4_T dm3_T dm2_T d0_T dp1_T dp2_T dp3_T dp4_T dp5_T dp6_T dp7_T dp8_T dp9_T"
		global event_study_dummies_h "dm6_h dm5_h dm4_h dm3_h dm2_h d0_h dp1_h dp2_h dp3_h dp4_h dp5_h dp6_h dp7_h dp8_h dp9_h dp10_h"
		global event_study_dummies_T_h "dm6_T_h dm5_T_h dm4_T_h dm3_T_h dm2_T_h d0_T_h dp1_T_h dp2_T_h dp3_T_h dp4_T_h dp5_T_h dp6_T_h dp7_T_h dp8_T_h dp9_T_h dp10_T_h" 
		global event_study_dummies_T_table_h "dm5_T_h dm4_T_h dm3_T_h dm2_T_h d0_T_h dp1_T_h dp2_T_h dp3_T_h dp4_T_h dp5_T_h dp6_T_h dp7_T_h dp8_T_h dp9_T_h"
	}
	
	if !((`l_window'==5 & `u_window'==9)) {
		di "ERROR SET UP EVENT TIME DUMMIES"
		ERROR

	}
	
	* Globals for file names
	if `same_region'==1 {
		global d ""
	
	}
	
	if `same_region'==0 {
		global d "_otherregion"
	
	}
	
	**** 1) PREPARE SMALL DATASETS TO BE MERGED
	
	if `same_region'==0 {
		*** Prepare small dataset for heterogeneity length of commissariamento
		use "data/dataset_base_all_shocks_only_matched_muni${d}.dta", clear
		keep if d0==1 & treated==1
		keep codice_comune_old strata anno_shock_strata
		save "data/list_treated_matched_muni${d}.dta", replace
		
		use "data\Length_commissariamento_matched.dta", clear
		sum length_months, d
		gen long_comm=(length_months>=`r(p50)')
		gen long24m=(length_months>=24)
		
		rename codice_cat codice_comune_old
		rename year_shock anno_shock_strata 
		merge 1:1 codice_comune_old anno_shock_strata using "data/list_treated_matched_muni${d}.dta"
		assert _merge==3
		drop _merge
		
		keep strata long24m long_comm length_months length anno_shock_strata
		
		compress
		save "data\Length_commissariamento_matched.dta", replace
	}
	
	*** Prepare small dataset for heterogeneity analysis
	use "data\variables_for_heterogeneity.dta", clear
	rename codice_cat codice_comune_old
	rename year_shock anno_shock_strata
	foreach var of varlist h_sh_not_prev_gov_1 {
		xtile d`var'= `var', n(2)
		recode d`var' (1=0) (2=1)
		xtile q`var'= `var', n(4)
		xtile t`var'= `var', n(3)
		drop `var'
		
	}
	save "data\variables_for_heterogeneity_clean.dta", replace
	
	*** Select the shocks
	use "data\Comuni_commissariati_jan2017.dta", clear
	
	gen a=1
	rename Codicecatastaledelcomune codice_comune
	bys codice_comune: egen n_shocks=total(a)
	rename year_shock anno
	gen d0=1
	
	
	* Select only muni which have at most 1 shock
	if "`one_shock_overall'"!="yes" & "`one_shock_overall'"!="no" {
		di "ERROR option one_shock_overall"
		error
	}
	
	if "`one_shock_overall'"=="yes" {
	* I drop municipalities which received more than one shock
	di "only one"
	drop if n_shocks==3 | n_shocks==2
	}
	
	if "`select_bal'"=="no" {
		di "Not balanced"
		
	}
	* Select balanced sample
	if "`select_bal'"!="yes" & "`select_bal'"!="no" {
		di "ERROR option select_bal"
		error
	}
	if "`select_bal'"=="yes" {
		di "SELECT BALANCED SAMPLE"
		if `l_window'<0 {
			di "ERROR: lower bound on the event time has to be entered as a positive number"
			error
		}
		
		tab anno if d0==1
		
		di "Lower bound event time: `l_window' AND upper bound event time: `u_window'"
		
		replace d0=0 if anno >2017-`u_window' | anno <1983+`l_window'
		drop if d0==0
		tab anno if d0==1
		}
		
	* Select only one shock per municipality
	if "`one_shock_per_muni'"!="yes" & "`one_shock_per_muni'"!="no" {
		di "ERROR option one_shock_per_muni"
		error
	}
	if "`one_shock_per_muni'"=="yes" {
		di "SELECT ONE SHOCK PER MUNI"
		
		bys codice_comune: egen n_shock_afterdrop=sum(d0)
		bys codice_comune (anno): gen order_shock_afterdrop=sum(d0)
		bys codice_comune: egen max_shock=max(order_shock_afterdrop)
		drop if n_shock_afterdrop>1 & n_shock_afterdrop!=. & order_shock_afterdrop<max_shock
	
		tab anno if d0==1			
	}
	
	save "data/shocks_to_merge.dta", replace
	
	* Dataset containing additional variables
	use "data\governi_elezioni_1986_2020_expanded.dta", clear
	drop if cod_catastale_comune==""
	xtset cod_catastale_comune_num anno
	rename cod_catastale_comune codice_comune
	drop counter*

	compress
	save "data/governi_elezioni_1986_2020_expanded_fixed.dta", replace

	* This file contains MI rate for all provinces
	keep sigla_provincia MI_rate donation daily_newsp
	duplicates drop
	rename sigla_provincia provincia_sede
	rename MI_rate MI_rate_v2
	rename donation donation_v2
	rename daily_newsp daily_newsp_v2
	save "data/MI_rate_province.dta", replace
	
	*
	use "data/MI_muni.dta", clear
	rename codice_comune codice_comune_old
	compress
	save "data/MI_muni_comune_old.dta", replace
	
	**** 2) OPEN MAIN DATASET AND MERGE IN THE SMALL DATASETS
	use "data/dataset_base_all_shocks_only_matched_muni${d}.dta", clear
	
	replace codice_comune_old=strtrim(codice_comune_old)
	drop if codice_comune_old==""
	
	egen codice_comune_final_num=group(codice_comune_final)
	
	gen above5_temp=(pop_1991>5000 & treated==1)
	replace above5_temp=. if (pop_1991==. & treated==1) | (treated==0)
	bys strata: egen above5=mean(above5_temp)
	
	xtile qpop_1991_temp =pop_1991 if treated==1, n(2)
	bys strata: egen qpop_1991=mean(qpop_1991_temp)
	recode qpop_1991 (1=0) (2=1)
	
	if `same_region'==0 {
		* Merge in variables for heterogeneity
		merge m:1 codice_comune_old anno_shock_strata strata using  "data\variables_for_heterogeneity_clean.dta"
		assert _merge==3
		drop _merge
		
		merge m:1 strata anno_shock_strata using "data\Length_commissariamento_matched.dta"
		assert _merge==3
		drop _merge
		
		merge 1:1 codice_comune_final anno using "data\inc_muni_otherregion.dta", keepusing(inc ret_inc ret_av_inc wage_inc gg_inc gg_av_inc)
		assert _merge!=1
		drop if _merge==2
		drop _merge
		
		merge 1:1 codice_comune_final anno using "data\inc_muni_otherregion_away.dta", keepusing(inc ret_inc ret_av_inc wage_inc_aw gg_inc_aw gg_av_inc_aw)
		assert _merge!=1
		drop if _merge==2
		drop _merge
		
		merge 1:1 codice_comune_final anno using  "data\inc_strict_muni_otherregion_away.dta", keepusing(inc_aws ret_inc_aws wage_inc_aws ret_av_inc_aws)
		drop if _merge==2 
		drop _merge
		
		merge m:1 codice_comune_final anno using "data\inc_muni_otherregion_away_filled.dta", keepusing(ret_av_inc_awf wage_inc_awf gg_av_inc_awf)
		drop if _merge==2 
		drop _merge
		
		merge m:1 codice_comune_old anno_shock_strata anno using "data/outcomes_appaltatori_connected.dta"
		assert _merge!=2
		drop _merge
	}
	
	gen codice_comune=codice_comune_old
	drop *first_e* *prev_not_empl*
	
	merge m:1 codice_comune anno using "data/counts_new_entrants_vJ2021.dta"
	drop if _merge==2
	drop _merge 
	rename wage wage_v2
	
	merge m:1 codice_comune anno using "data\new_entrants_new_firm_1983_2020.dta"
	drop if _m==2
	drop _merge
	
	merge m:1 codice_comune anno using "data\dip_conn_1983_2020.dta"
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data/percentili_wage_1983_2020.dta"
	drop if _merge==2
	drop _merge
	
	merge m:1 codice_comune anno using "data\dip_ret_new_old.dta"
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data/daily_wage_1983_2020.dta"
	drop if _merge==2
	drop _merge 

	merge m:1 codice_comune anno anno_shock using "data/daily_wage_tr_1983_2020_anno.dta" 
	assert _merge==1 if treated==0
	drop if _merge==2

	gen cpi=.
	replace cpi=32.57902 if anno==1983
	replace cpi=36.09576 if anno==1984
	replace cpi=39.41873 if anno==1985
	replace cpi=41.7143 if anno==1986
	replace cpi=43.6946 if anno==1987
	replace cpi=45.90478 if anno==1988
	replace cpi=48.77834 if anno==1989

	replace cpi=51.92776 if anno==1990
	replace cpi=55.17325 if anno==1991
	replace cpi=58.08121 if anno==1992
	replace cpi=60.76847 if anno==1993
	replace cpi=63.23071 if anno==1994
	replace cpi=66.54111 if anno==1995
	replace cpi=69.2074 if anno==1996
	replace cpi=70.62138 if anno==1997
	replace cpi=72.00208 if anno==1998
	replace cpi=73.19981 if anno==1999

	replace cpi=75.05739 if anno==2000
	replace cpi=77.14787 if anno==2001
	replace cpi=79.0498 if anno==2002
	replace cpi=81.16246 if anno==2003
	replace cpi=82.9535 if anno==2004
	replace cpi=84.60037 if anno==2005
	replace cpi=86.36923 if anno==2006
	replace cpi=87.94956 if anno==2007
	replace cpi=90.89397 if anno==2008
	replace cpi=91.59818 if anno==2009

	replace cpi=92.99553 if anno==2010
	replace cpi=95.5814 if anno==2011
	replace cpi=98.48837 if anno==2012
	replace cpi=99.68993 if anno==2013
	replace cpi=99.93023 if anno==2014
	replace cpi=99.96899 if anno==2015
	replace cpi=99.875 if anno==2016
	replace cpi=101.1 if anno==2017
	replace cpi=102.25 if anno==2018
	replace cpi=102.875 if anno==2019
	replace cpi=102.7333 if anno==2020
	assert cpi!=.

	* real earngings
	foreach var of varlist wage {
		replace `var'=`var'*100/cpi
	}
	
	* check
	compare wage wage_check
	compare wage wage_tr
	
	drop _merge
	replace wage_tr=wage if treated==0
	replace wage_tr=wage if treated==1 & wage_tr==. & anno<anno_shock
	
	replace ret_av_tr=ret_av if treated==0
	replace ret_av_tr=ret_av if treated==1 & ret_av_tr==. & anno<anno_shock
	compare wage wage_tr
	
	merge m:1 codice_comune anno using "data/giorni_retribuiti.dta"
	drop if _merge==2
	drop _merge 
	gen giorni_dip=giorni_retribuiti/dip
	label var giorni_dip "Days Worked Per Worker"
	
	drop ind indeterm* det determ* *part_time *full_time
	
	merge m:1 codice_comune anno using "data\dip_ret_subgroups_1983_2020.dta"
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data\counts_exits.dta"
	drop if _merge==2
	drop _merge
	
	rename dip_F dip_Fem
	
	merge m:1 codice_comune anno using "data\sectors_1983_2020.dta"
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data\outcome_appaltatori.dta" // these outcomes are defined only when there is a tender and only between 2000 and 2016	
	drop if _merge==2
	gen report=(_merge==3)
	replace report=. if anno<2000 | anno>2016
	drop _merge 	
	
	merge m:1 codice_comune anno using "data/daily_wage_sector_1983_2020.dta", keepusing(wage_AB wage_C wage_DE wage_F wage_G wage_H wage_JKLMN wage_OPQ wage_RSTU wage_Miss)
	drop if _merge==2
	drop _merge codice_comune
	
	foreach var of varlist dip_conn dip_notconn dip_conn_m n_imp_conn n_imp_notconn n_imp_conn_m ret_comp_conn ret_comp_notconn ret_comp_conn_m first_e first_e30 first_e3140 first_e4150 first_e51 first_e30M first_e3140M first_e4150M first_e51M prev_not_empl prev_not_empl30 prev_not_empl3140 prev_not_empl4150 prev_not_empl51 prev_not_empl30M prev_not_empl3140M prev_not_empl4150M prev_not_empl51M dip_connt1 dip_connt2 dip_connt3 dip_connq1 dip_connq2 dip_connq3 dip_connq4 first_eI prev_notemplI dip_m0_n dip_m0_o dip_m1_n dip_m1_o dip_m2_n dip_m2_o dip_m3_n dip_m3_o dip_m4_n dip_m4_o dip_m5_n dip_m5_o dip_m9_n dip_m9_o ret_tot_m0_n ret_tot_m0_o ret_tot_m1_n ret_tot_m1_o ret_tot_m2_n ret_tot_m2_o ret_tot_m3_n ret_tot_m3_o ret_tot_m4_n ret_tot_m4_o ret_tot_m5_n ret_tot_m5_o ret_tot_m9_n ret_tot_m9_o dip_lav dip_M dip_Fem dip_native dip_imm dip_30 dip_3140 dip_4150 dip_51 dip_pt dip_ft dip_ind dip_d_s ret_M ret_F ret_native ret_imm ret_30 ret_3140 ret_4150 ret_51 ret_pt ret_ft ret_ind ret_d_s ret_av_M ret_av_F ret_av_native ret_av_imm ret_av_pt ret_av_ft ret_av_30 ret_av_3140 ret_av_4150 ret_av_51 ret_av_ind ret_av_d_s prev_not_empl prev_empl dip_micro ret_prev_not ret_prev ret_micro giorni_retribuiti giorni_dip last_e last_e30 last_e3140 last_e4150 last_e51 last_eM last_e30M last_e3140M last_e4150M last_e51M dip_AB dip_C dip_DE dip_F dip_G dip_H dip_JKLMN dip_OPQ dip_RSTU dip_Miss dip_mafia dip_nomafia ///
n_imp_AB n_imp_C n_imp_DE n_imp_F n_imp_G n_imp_H n_imp_JKLMN n_imp_OPQ n_imp_RSTU n_imp_Miss n_imp_mafia n_imp_nomafia ///
ret_comp_AB ret_comp_C ret_comp_DE ret_comp_F ret_comp_G ret_comp_H ret_comp_JKLMN ret_comp_OPQ ret_comp_RSTU ret_comp_Miss ret_comp_mafia ret_comp_nomafia n_imp_tot_shares {
	    replace `var'=0 if `var'==.
	}
	
	if `same_region'==0 {
		foreach var of varlist inc ret_inc inc_aw ret_inc_aw gg_inc gg_av_inc gg_inc_aw gg_av_inc_aw   ret_av_inc_awf wage_inc_awf gg_av_inc_awf {
			replace `var'=0 if `var'==.
		}
	}
	
	* the info for these variables exists only from 1998 onwards
	foreach var of varlist dip_ind ret_ind ret_av_ind dip_d_s ret_d_s ret_av_d_s {
		replace `var'=. if anno<1998
	}
	
	* these variables exist only between 2000 and 2016
	foreach var of varlist Nappaltatori n_contracts win_T_muni win_M_muni win_NM_muni lsf_l lsf_s lsf_f lsf_m sh_appalt_Cerved report {
	    replace `var'=0 if `var'==. & anno>=2000 & anno<=2016
	}
	
	
	
	* real earngings
	foreach var of varlist ret_comp retmedmens_dir retmedmens_imp retmedmens_app retmedmens_ope retmedmens_nc retmedmens_tot retribuzione_complessiva_wd retribuzione_complessiva_co retribuzione_complessiva_l retribuzione_complessiva_l2 retribuzione_complessiva_ar ret_comp_wd ret_comp_co ret_comp_l ret_comp_l2 ret_comp_ar ret_comp_M ret_av ret_comp_conn ret_comp_notconn ret_comp_conn_m ret_av_conn ret_av_notconn ret_av_conn_m ret_p10 ret_p25 ret_p50 ret_p75 ret_p90 ret_tot_m0_n ret_tot_m0_o ret_tot_m1_n ret_tot_m1_o ret_tot_m2_n ret_tot_m2_o ret_tot_m3_n ret_tot_m3_o ret_tot_m4_n ret_tot_m4_o ret_tot_m5_n ret_tot_m5_o ret_tot_m9_n ret_tot_m9_o ret_av_m0_n ret_av_m0_o ret_av_m1_n ret_av_m1_o ret_av_m2_n ret_av_m2_o ret_av_m3_n ret_av_m3_o ret_av_m4_n ret_av_m4_o ret_av_m5_n ret_av_m5_o ret_av_m9_n ret_av_m9_o ret_M ret_F ret_native ret_imm ret_30 ret_3140 ret_4150 ret_51 ret_pt ret_ft ret_ind ret_d_s ret_av_M ret_av_F ret_av_native ret_av_imm ret_av_pt ret_av_ft ret_av_30 ret_av_3140 ret_av_4150 ret_av_51 ret_av_ind ret_av_d_s ret_prev_not ret_prev ret_micro ret_av_prev_not ret_av_prev ret_av_micro wage_v2 wage_prev_not wage_prev ret_last ret_not_last wage_last wage_not_last ret_comp_AB ret_comp_C ret_comp_DE ret_comp_F ret_comp_G ret_comp_H ret_comp_JKLMN ret_comp_OPQ ret_comp_RSTU ret_comp_Miss ret_comp_mafia ret_comp_nomafia ret_av_AB ret_av_C ret_av_DE ret_av_G ret_av_H ret_av_JKLMN ret_av_OPQ ret_av_RSTU ret_av_Miss ret_av_mafia ret_av_nomafia wage_AB wage_C wage_DE wage_F wage_G wage_H wage_JKLMN wage_OPQ wage_RSTU wage_Miss ret_av_inc_awf wage_inc_awf {
	    cap drop l`var'
		cap drop ln`var'
		cap drop a`var'
		replace `var'=`var'*100/cpi
	}
	
	if `same_region'==0 {
		* real earngings
		foreach var of varlist ret_inc ret_av_inc ret_inc_aw ret_av_inc_aw wage_inc_aw wage_inc ret_inc_aws wage_inc_aws ret_av_inc_aws profits_nc_sum ricavi_nc_sum va_pw_nc_sum profits_c_sum ricavi_c_sum va_pw_c_sum profits_nc ricavi_nc va_pw_nc profits_c ricavi_c va_pw_c ret_comp_app_nc_sum ret_comp_app_c_sum ret_comp_app_nc ret_comp_app_c va_c profit_pw_c profit_lm1_c profit_margin_c profit_mar_pw_c profit_mar_lm1_c profit_mar_vam1_c va_sum_c profit_pw_sum_c profit_lm1_sum_c profit_margin_sum_c profit_mar_pw_sum_c profit_mar_lm1_sum_c profit_mar_vam1_sum_c va_nc profit_pw_nc profit_lm1_nc profit_margin_nc profit_mar_pw_nc profit_mar_lm1_nc profit_mar_vam1_nc va_sum_nc profit_pw_sum_nc profit_lm1_sum_nc profit_margin_sum_nc profit_mar_pw_sum_nc profit_mar_lm1_sum_nc profit_mar_vam1_sum_nc {
			cap drop l`var'
			cap drop ln`var'
			cap drop a`var'
			replace `var'=`var'*100/cpi
		}
	}
	
	gen wage_v3=ret_comp/giorni_retribuiti
	
	* Winzorize at 1 and 99th pct
	if `same_region'==0 {
		local var_list "residenti media_dir media_imp media_ope media_app media_nc ret_comp retmedmens_nc retmedmens_app retmedmens_ope retmedmens_imp retmedmens_dir n_az n_imp dip ret_av birth death birth_re death_def death_temp death_susp birth_ia death_ia birth_ia_re death_ia_def death_ia_temp death_ia_susp dipendenti_gen dipendenti_feb dipendenti_mar dipendenti_apr dipendenti_mag dipendenti_giu dipendenti_lug dipendenti_ago dipendenti_set dipendenti_ott dipendenti_nov dipendenti_dic first_e first_e30 first_e3140 first_e4150 first_e51 first_e30M first_e3140M first_e4150M first_e51M prev_not_empl prev_not_empl30 prev_not_empl3140 prev_not_empl4150 prev_not_empl51 prev_not_empl30M prev_not_empl3140M prev_not_empl4150M prev_not_empl51M dip_conn dip_notconn dip_conn_m dip_connt1 dip_connt2 dip_connt3 dip_connq1 dip_connq2 dip_connq3 dip_connq4 n_imp_conn n_imp_notconn n_imp_conn_m ret_comp_conn ret_comp_notconn ret_comp_conn_m ret_av_conn ret_av_notconn ret_av_conn_m ldip_conn ldip_conn_m ldip_notconn ln_imp_conn ln_imp_notconn ln_imp_conn_m ldip_connt1 ldip_connt2 ldip_connt3 ldip_connq1 ldip_connq2 ldip_connq3 ldip_connq4 ret_p10 ret_p25 ret_p50 ret_p75 ret_p90 first_eI prev_notemplI dip2 dip_m0_n dip_m0_o dip_m1_n dip_m1_o dip_m2_n dip_m2_o dip_m3_n dip_m3_o dip_m4_n dip_m4_o dip_m5_n dip_m5_o dip_m9_n dip_m9_o ret_tot_m0_n ret_tot_m0_o ret_tot_m1_n ret_tot_m1_o ret_tot_m2_n ret_tot_m2_o ret_tot_m3_n ret_tot_m3_o ret_tot_m4_n ret_tot_m4_o ret_tot_m5_n ret_tot_m5_o ret_tot_m9_n ret_tot_m9_o ret_av_m0_n ret_av_m0_o ret_av_m1_n ret_av_m1_o ret_av_m2_n ret_av_m2_o ret_av_m3_n ret_av_m3_o ret_av_m4_n ret_av_m4_o ret_av_m5_n ret_av_m5_o ret_av_m9_n ret_av_m9_o dip_lav dip_M dip_Fem dip_native dip_imm dip_30 dip_3140 dip_4150 dip_51 dip_pt dip_ft  ret_M ret_F ret_native ret_imm ret_30 ret_3140 ret_4150 ret_51 ret_pt ret_ft ret_av_M ret_av_F ret_av_native ret_av_imm ret_av_pt ret_av_ft ret_av_30 ret_av_3140 ret_av_4150 ret_av_51 inc ret_inc ret_av_inc inc_aw ret_inc_aw ret_av_inc_aw ret_micro prev_empl dip_micro ret_prev_not ret_prev ret_micro ret_av_prev_not ret_av_micro wage wage_v2 wage_v3 wage_prev_not giorni_retribuiti giorni_dip wage_inc_aw wage_inc gg_inc gg_av_inc gg_inc_aw gg_av_inc_aw last_e last_e30 last_e3140 last_e4150 last_e51 last_eM last_e30M last_e3140M last_e4150M last_e51M ret_last ret_not_last wage_last wage_not_last age_last age_not_last male_last male_not_last ret_av_last wage_tr ret_av_tr ret_av_inc_awf wage_inc_awf gg_av_inc_awf"
	}
	if `same_region'==1 {
		local var_list "residenti media_dir media_imp media_ope media_app media_nc ret_comp retmedmens_nc retmedmens_app retmedmens_ope retmedmens_imp retmedmens_dir n_az n_imp dip ret_av birth death birth_re death_def death_temp death_susp birth_ia death_ia birth_ia_re death_ia_def death_ia_temp death_ia_susp dipendenti_gen dipendenti_feb dipendenti_mar dipendenti_apr dipendenti_mag dipendenti_giu dipendenti_lug dipendenti_ago dipendenti_set dipendenti_ott dipendenti_nov dipendenti_dic first_e first_e30 first_e3140 first_e4150 first_e51 first_e30M first_e3140M first_e4150M first_e51M prev_not_empl prev_not_empl30 prev_not_empl3140 prev_not_empl4150 prev_not_empl51 prev_not_empl30M prev_not_empl3140M prev_not_empl4150M prev_not_empl51M dip_conn dip_notconn dip_conn_m dip_connt1 dip_connt2 dip_connt3 dip_connq1 dip_connq2 dip_connq3 dip_connq4 n_imp_conn n_imp_notconn n_imp_conn_m ret_comp_conn ret_comp_notconn ret_comp_conn_m ret_av_conn ret_av_notconn ret_av_conn_m ldip_conn ldip_conn_m ldip_notconn ln_imp_conn ln_imp_notconn ln_imp_conn_m ldip_connt1 ldip_connt2 ldip_connt3 ldip_connq1 ldip_connq2 ldip_connq3 ldip_connq4 ret_p10 ret_p25 ret_p50 ret_p75 ret_p90 first_eI prev_notemplI dip2 dip_m0_n dip_m0_o dip_m1_n dip_m1_o dip_m2_n dip_m2_o dip_m3_n dip_m3_o dip_m4_n dip_m4_o dip_m5_n dip_m5_o dip_m9_n dip_m9_o ret_tot_m0_n ret_tot_m0_o ret_tot_m1_n ret_tot_m1_o ret_tot_m2_n ret_tot_m2_o ret_tot_m3_n ret_tot_m3_o ret_tot_m4_n ret_tot_m4_o ret_tot_m5_n ret_tot_m5_o ret_tot_m9_n ret_tot_m9_o ret_av_m0_n ret_av_m0_o ret_av_m1_n ret_av_m1_o ret_av_m2_n ret_av_m2_o ret_av_m3_n ret_av_m3_o ret_av_m4_n ret_av_m4_o ret_av_m5_n ret_av_m5_o ret_av_m9_n ret_av_m9_o dip_lav dip_M dip_Fem dip_native dip_imm dip_30 dip_3140 dip_4150 dip_51 dip_pt dip_ft  ret_M ret_F ret_native ret_imm ret_30 ret_3140 ret_4150 ret_51 ret_pt ret_ft ret_av_M ret_av_F ret_av_native ret_av_imm ret_av_pt ret_av_ft ret_av_30 ret_av_3140 ret_av_4150 ret_av_51 ret_micro prev_empl dip_micro ret_prev_not ret_prev ret_micro ret_av_prev_not ret_av_micro wage wage_v2 wage_v3 wage_prev_not giorni_retribuiti giorni_dip last_e last_e30 last_e3140 last_e4150 last_e51 last_eM last_e30M last_e3140M last_e4150M last_e51M ret_last ret_not_last wage_last wage_not_last age_last age_not_last male_last male_not_last ret_av_last n_app_connected"
	}
	
	foreach num of numlist 1983/2017 {
		foreach var of local var_list {
			sum `var' if anno==`num', d
			cap replace `var'=`r(p1)' if `var'<`r(p1)' & anno==`num'
			cap replace `var'=`r(p99)' if `var'>`r(p99)' & anno==`num'
		}
	}
cap replace ret_av_inc=. if inc==0
	
	* These variables are defined starting from 1984
	local var_list "ret_av_prev wage_prev"
	foreach num of numlist 1984/2017 {
		foreach var of local var_list {
			sum `var' if anno==`num', d
			replace `var'=`r(p1)' if `var'<`r(p1)' & anno==`num'
			replace `var'=`r(p99)' if `var'>`r(p99)' & anno==`num'
		}
	}
	
	* These variables are defined starting from 1998
	local var_list "dip_ind dip_d_s	ret_ind ret_d_s ret_av_ind ret_av_d_s"
	foreach num of numlist 1998/2017 {
		foreach var of local var_list {
			sum `var' if anno==`num', d
			replace `var'=`r(p1)' if `var'<`r(p1)' & anno==`num'
			replace `var'=`r(p99)' if `var'>`r(p99)' & anno==`num'
		}
	}

		local var_list "dip_AB dip_C dip_DE dip_F dip_G dip_H dip_JKLMN dip_OPQ dip_RSTU dip_Miss dip_mafia dip_nomafia n_imp_AB n_imp_C n_imp_DE n_imp_F n_imp_G n_imp_H n_imp_JKLMN n_imp_OPQ n_imp_RSTU n_imp_Miss n_imp_mafia n_imp_nomafia ret_comp_AB ret_comp_C ret_comp_DE ret_comp_F ret_comp_G ret_comp_H ret_comp_JKLMN ret_comp_OPQ ret_comp_RSTU ret_comp_Miss ret_comp_mafia ret_comp_nomafia ret_av_AB ret_av_C ret_av_DE ret_av_G ret_av_H ret_av_JKLMN ret_av_OPQ ret_av_RSTU ret_av_Miss ret_av_mafia ret_av_nomafia dip_tot_shares n_imp_tot_shares wage_AB wage_C wage_DE wage_F wage_G wage_H wage_JKLMN wage_OPQ wage_RSTU wage_Miss"
		foreach num of numlist 1983/2017 {
		foreach var of local var_list {
			sum `var' if anno==`num', d
			cap replace `var'=`r(p1)' if `var'<`r(p1)' & anno==`num'
			cap replace `var'=`r(p99)' if `var'>`r(p99)' & `var'!=. & anno==`num'
		}
	}

	gen sh_dir=media_dir/dip
	gen sh_ope=media_ope/dip
	gen sh_imp=media_imp/dip
	gen sh_app=media_app/dip
	gen sh_nc=media_nc/dip
	
	gen lresidenti=ln(residenti)
	
	gen codice_comune=codice_comune_old
	merge m:1 codice_comune anno using "data/governi_elezioni_1986_2020_expanded_fixed.dta"

	drop if _merge==2
	drop _merge codice_comune

	merge m:1 provincia_sede using "data/MI_rate_province.dta", gen(m1)
	assert m1!=1 
	drop if m1==2
	drop m1
	
	merge m:1 codice_comune_old using "data/MI_muni_comune_old.dta", gen(m2) keepusing(mafia_index_dugato)
	assert m2!=1
	drop if m2==2
	drop m2
	
	
	gen high_mafia=(mafia_index_dugato>27)
	
	replace MI_rate=MI_rate_v2 if MI_rate==. 
	assert MI_rate!=.
	drop MI_rate_v2
	
	replace donation=donation_v2 if donation==.
	bys regione anno: egen donation_mean=mean(donation)
	replace donation=donation_mean if donation==.
	assert donation!=.
	drop donation_mean donation_v2
	
	replace daily_newsp=daily_newsp_v2 if daily_newsp==. 
	
	xtile qMI_rate=MI_rate, n(2)
	xtile qturnout1=turnout1 , n(3)
	replace qturnout1=999 if qturnout1==.
	assert qturnout1!=. 
	tab qturnout1, gen(d_turn)
	bys regione anno: egen turnout1_mean=mean(turnout1)
	replace turnout1=turnout1_mean if turnout1==.
	
	replace spectrum=8 if spectrum==.
	assert spectrum!=.
	
	gen spectrum_agg=1 if spectrum==1 | spectrum==2
	replace spectrum_agg=2 if spectrum==3
	replace spectrum_agg=3 if spectrum==4 | spectrum==5
	replace spectrum_agg=4 if spectrum==6
	replace spectrum_agg=5 if spectrum==8
	
	gen spectrum_cont=-1 if spectrum_agg==1
	replace spectrum_cont=1 if spectrum_agg==3
	replace spectrum_cont=0 if spectrum_cont==.
	
	bys regione anno: egen educ_dg_mean=mean(educ_dg)
	replace educ_dg= educ_dg_mean if educ_dg==.
	

	*** Merge in shocks
	gen codice_comune = codice_comune_old
	merge m:1 codice_comune d0 anno using "data/shocks_to_merge.dta",keepusing(d0)	
	drop if _merge==2
	drop codice_comune
	* If i select a subset of shocks, I drop the muni which belong to shocks that 
	*	where not selected
	gen b=1 if _merge==3
	bys strata: egen bb=total(b)
	assert bb==0 | bb==1
	
	drop if bb==0
	drop bb b _merge
	
	* Bin up end points
	local lower_bin=`l_window'+1
	local upper_bin=`u_window'+1
	
	foreach num of numlist `upper_bin'/34 {
		replace dp`upper_bin'=1 if dp`num'==1
	}

	foreach num of numlist `lower_bin'/34 {
		replace dm`lower_bin'=1 if dm`num'==1
	}
	
	* Balanced Sample
	gen balanced_temp=1 if d0==1
	foreach num of numlist 1/`u_window' {
		replace balanced_temp=1 if dp`num'==1
	}
	foreach num of numlist 1/`l_window' {
		replace balanced_temp=1 if dm`num'==1
	}
	
	bys codice_comune_final: egen balanced=total(balanced_temp)
	
	gen check=`u_window'+`l_window'+1
	
	gen event_time=0 if d0==1
	foreach num of numlist 1/34 {
	replace event_time=-`num' if dm`num'==1 
	replace event_time=`num' if dp`num'==1
	}
	
	* Interactions between event time dummies and treatment
	gen d0_T=d0*treated
	foreach num of numlist 1/34 {
	gen dp`num'_T= dp`num'*treated
	gen dm`num'_T= dm`num'*treated
	}	

	* Generate cumulative outcomes
	local var_list "birth_ia birth_ia_re death_ia death_ia_susp death_ia_def death_ia_temp prev_not_empl first_e"
	foreach var of local var_list {
		
		bys codice_comune_final (anno): gen `var'c=sum(`var')
		gen l`var'c=ln(`var'c)
	}
	
	* Gen shares
	local var_list "birth_ia birth_ia_re death_ia death_ia_susp death_ia_def death_ia_temp"
	foreach var of local var_list {
		gen temp=n_imp if event_time==-1
		bys codice_comune_final: egen n_imp_tm1=mean(temp)
		gen s`var'=`var'/n_imp_tm1
		drop temp n_imp_tm1
	}
	
	foreach var of varlist first_e prev_not_empl first_e30 first_e3140 first_e4150 first_e51 first_e30M first_e3140M first_e4150M first_e51M prev_not_empl30 prev_not_empl3140 prev_not_empl4150 prev_not_empl51 prev_not_empl30M prev_not_empl3140M prev_not_empl4150M prev_not_empl51M first_eI prev_notemplI dip2 dip_m0_n dip_m0_o dip_m1_n dip_m1_o dip_m2_n dip_m2_o dip_m3_n dip_m3_o dip_m4_n dip_m4_o dip_m5_n dip_m5_o dip_m9_n dip_m9_o ret_tot_m0_n ret_tot_m0_o ret_tot_m1_n ret_tot_m1_o ret_tot_m2_n ret_tot_m2_o ret_tot_m3_n ret_tot_m3_o ret_tot_m4_n ret_tot_m4_o ret_tot_m5_n ret_tot_m5_o ret_tot_m9_n ret_tot_m9_o ret_av_m0_n ret_av_m0_o ret_av_m1_n ret_av_m1_o ret_av_m2_n ret_av_m2_o ret_av_m3_n ret_av_m3_o ret_av_m4_n ret_av_m4_o ret_av_m5_n ret_av_m5_o ret_av_m9_n ret_av_m9_o dip_lav dip_M dip_Fem dip_native dip_imm dip_30 dip_3140 dip_4150 dip_51 dip_pt dip_ft dip_conn dip_notconn dip_conn_m last_e last_e30 last_e3140 last_e4150 last_e51 last_eM last_e30M last_e3140M last_e4150M last_e51M {
	    local l`var': variable label `var'
		replace `var'=0 if `var'==.
		gen temp=dip if event_time==-1
		bys codice_comune_final: egen n_dip_tm1=mean(temp)
		gen s`var'=`var'/n_dip_tm1
		drop temp n_dip_tm1
		label var s`var' "Share `l`var''"
		
		gen s2`var'=`var'/dip
	}

	foreach var of varlist dip_AB dip_C dip_DE dip_F dip_G dip_H dip_JKLMN dip_OPQ dip_RSTU dip_Miss dip_mafia dip_nomafia {
	    local l`var': variable label `var'
		replace `var'=0 if `var'==.
		gen temp=dip_tot_shares if event_time==-1
		bys codice_comune_final: egen n_dip_tm1=mean(temp)
		gen s`var'=`var'/n_dip_tm1
		drop temp n_dip_tm1
		label var s`var' "Share `l`var''"
		
		gen s2`var'=`var'/dip_tot_shares
	}
	
	foreach var of varlist n_imp_AB n_imp_C n_imp_DE n_imp_F n_imp_G n_imp_H n_imp_JKLMN n_imp_OPQ n_imp_RSTU n_imp_Miss n_imp_mafia n_imp_nomafia {
	    local l`var': variable label `var'
		replace `var'=0 if `var'==.
		gen temp=n_imp_tot_shares if event_time==-1
		bys codice_comune_final: egen n_dip_tm1=mean(temp)
		gen s`var'=`var'/n_dip_tm1
		drop temp n_dip_tm1
		label var s`var' "Share `l`var''"
		
		gen s2`var'=`var'/n_imp_tot_shares
	}
	
	foreach var of varlist dip_ind dip_d_s {
		local l`var': variable label `var'
		gen temp=dip if event_time==-1
		bys codice_comune_final: egen n_dip_tm1=mean(temp)
		gen s`var'=`var'/n_dip_tm1
		drop temp n_dip_tm1
		label var s`var' "Share `l`var''"
		
		gen s2`var'=`var'/dip
	}
	
	if `same_region'==0 {
		foreach var of varlist inc_aw inc_aws { 
			local l`var': variable label `var'
			gen temp=`var' if event_time==-1
			bys codice_comune_final: egen denom=mean(temp)
			gen s`var'=`var'/denom
			drop temp denom
			label var s`var' "Share `l`var''"
		}
	}
	
	gen n_app_connected_pre=n_app_connected if event_time<0
	bys codice_comune_final : egen denom=max(n_app_connected_pre)
	gen sh_app_surv=n_app_connected/denom 
	replace sh_app_surv=1 if sh_app_surv>1
	drop denom
	
	* Weights
	gen temp=n_imp if event_time==-1
	bys codice_comune_final: egen n_imp_tm1=mean(temp)
	gen ln_imp_tm1=ln(n_imp_tm1)
		
	* Aggregate for diff-in-diff
	gen d_agg=1 if event_time>=0 & event_time!=.
	replace d_agg=0 if d_agg==.
	label var d_agg "Post"
	gen d_agg_T=d_agg*treated
	label var d_agg_T "Post*T"

	gen dip_media=(dipendenti_gen+dipendenti_feb +dipendenti_mar +dipendenti_apr+dipendenti_mag+dipendenti_giu + ///
		dipendenti_lug+dipendenti_ago+dipendenti_set+dipendenti_ott+dipendenti_nov+dipendenti_dic)/12
	gen adip_media=asinh(dip_media)
	gen aret_av=asinh(ret_av)
	gen sfirst_eM=sfirst_e30M +sfirst_e3140M +sfirst_e4150M +sfirst_e51M
	gen first_eM=first_e30M +first_e3140M +first_e4150M +first_e51M
	gen sprev_not_emplM=sprev_not_empl30M+ sprev_not_empl3140M +sprev_not_empl4150M+ sprev_not_empl51M
	gen prev_not_emplM=prev_not_empl30M+ prev_not_empl3140M +prev_not_empl4150M+ prev_not_empl51M
	
	if `same_region'==0 {
		drop temp
		gen temp=inc_aw if event_time==-1
		bys codice_comune_final: egen inc_aw_tm1=mean(temp)
		gen ret_av_inc_aw_2=ret_inc_aw/inc_aw_tm1
		drop inc_aw_tm1 temp
		
		gen temp=inc if event_time==-1
		bys codice_comune_final: egen inc_tm1=mean(temp)
		gen ret_av_inc_2=ret_inc/inc_tm1
		drop inc_tm1 temp
	}
	
	local var_list "dip_AB dip_C dip_DE dip_F dip_G dip_H dip_JKLMN dip_OPQ dip_RSTU dip_Miss dip_mafia dip_nomafia n_imp_AB n_imp_C n_imp_DE n_imp_F n_imp_G n_imp_H n_imp_JKLMN n_imp_OPQ n_imp_RSTU n_imp_Miss n_imp_mafia n_imp_nomafia" 
	foreach var of local var_list {
		drop l`var'
	}
	
	local var_list "n_az n_imp dip ret_comp ret_av dip_media   birth_ia death_ia ret_comp_conn ret_comp_notconn ret_comp_conn_m ret_av_conn ret_av_notconn ret_av_conn_m ret_p10 ret_p25 ret_p50 ret_p75 ret_p90 dip2 dip_m0_n dip_m0_o dip_m1_n dip_m1_o dip_m2_n dip_m2_o dip_m3_n dip_m3_o dip_m4_n dip_m4_o dip_m5_n dip_m5_o dip_m9_n dip_m9_o ret_tot_m0_n ret_tot_m0_o ret_tot_m1_n ret_tot_m1_o ret_tot_m2_n ret_tot_m2_o ret_tot_m3_n ret_tot_m3_o ret_tot_m4_n ret_tot_m4_o ret_tot_m5_n ret_tot_m5_o ret_tot_m9_n ret_tot_m9_o ret_av_m0_n ret_av_m0_o ret_av_m1_n ret_av_m1_o ret_av_m2_n ret_av_m2_o ret_av_m3_n ret_av_m3_o ret_av_m4_n ret_av_m4_o ret_av_m5_n ret_av_m5_o ret_av_m9_n ret_av_m9_o dip_lav dip_M dip_Fem dip_native dip_imm dip_30 dip_3140 dip_4150 dip_51 dip_pt dip_ft dip_ind dip_d_s ret_M ret_F ret_native ret_imm ret_30 ret_3140 ret_4150 ret_51 ret_pt ret_ft ret_ind ret_d_s ret_av_M ret_av_F ret_av_native ret_av_imm ret_av_pt ret_av_ft ret_av_30 ret_av_3140 ret_av_4150 ret_av_51 ret_av_ind ret_av_d_s  prev_not_empl prev_empl dip_micro ret_prev_not ret_prev ret_micro ret_av_prev_not ret_av_prev ret_av_micro  wage wage_v2 wage_v3 wage_prev_not wage_prev giorni_retribuiti giorni_dip last_e last_e30 last_e3140 last_e4150 last_e51 last_eM last_e30M last_e3140M last_e4150M last_e51M ret_last ret_not_last wage_last wage_not_last dip_AB dip_C dip_DE dip_F dip_G dip_H dip_JKLMN dip_OPQ dip_RSTU dip_Miss dip_mafia dip_nomafia n_imp_AB n_imp_C n_imp_DE n_imp_F n_imp_G n_imp_H n_imp_JKLMN n_imp_OPQ n_imp_RSTU n_imp_Miss n_imp_mafia n_imp_nomafia ret_comp_AB ret_comp_C ret_comp_DE ret_comp_F ret_comp_G ret_comp_H ret_comp_JKLMN ret_comp_OPQ ret_comp_RSTU ret_comp_Miss ret_comp_mafia ret_comp_nomafia ret_av_AB ret_av_C ret_av_DE ret_av_G ret_av_H ret_av_JKLMN ret_av_OPQ ret_av_RSTU ret_av_Miss ret_av_mafia ret_av_nomafia wage_AB wage_C wage_DE wage_F wage_G wage_H wage_JKLMN wage_OPQ wage_RSTU wage_Miss" 
	foreach var of local var_list {
	    local l`var': variable label `var'
		gen l`var'=log(`var')
		label var l`var' "Log `l`var''"
	}

	if `same_region'==0 {
		local var_list "inc ret_inc ret_av_inc inc_aw ret_inc_aw ret_av_inc_aw ret_av_inc_2 ret_av_inc_aw_2 wage_inc_aw wage_inc inc_aws ret_inc_aws wage_inc_aws ret_av_inc_aws gg_inc gg_av_inc gg_inc_aw gg_av_inc_aw wage_tr ret_av_tr wage_check ret_av_inc_awf wage_inc_awf gg_av_inc_awf dip_app_c dip_app_nc ret_comp_app_c ret_comp_app_nc dip_app_c_sum dip_app_nc_sum ret_comp_app_c_sum ret_comp_app_nc_sum va_pw_c ricavi_c profits_c va_pw_nc ricavi_nc profits_nc va_pw_c_sum ricavi_c_sum profits_c_sum va_pw_nc_sum ricavi_nc_sum profits_nc_sum va_pw_lm1_c va_pw_lm1_nc va_pw_lm1_c_sum va_pw_lm1_nc_sum va_c profit_pw_c profit_lm1_c profit_margin_c profit_mar_pw_c profit_mar_lm1_c profit_mar_vam1_c va_sum_c profit_pw_sum_c profit_lm1_sum_c profit_margin_sum_c profit_mar_pw_sum_c profit_mar_lm1_sum_c profit_mar_vam1_sum_c va_nc profit_pw_nc profit_lm1_nc profit_margin_nc profit_mar_pw_nc profit_mar_lm1_nc profit_mar_vam1_nc va_sum_nc profit_pw_sum_nc profit_lm1_sum_nc profit_margin_sum_nc profit_mar_pw_sum_nc profit_mar_lm1_sum_nc profit_mar_vam1_sum_nc " 
		foreach var of local var_list {
			local l`var': variable label `var'
			gen l`var'=log(`var')
			label var l`var' "Log `l`var''"
		}
		
		local names "win win_matched_muni win_same_prov" 
		foreach var of local names {
			gen sh`var'_c=`var'_c_sum/Nappaltatori
			gen sh`var'_nc=`var'_nc_sum/Nappaltatori
		}
		
		label var shwin_c "Share contracts won by connected"
		label var shwin_nc "Share contracts won by non connected"
		label var shwin_matched_muni_c "Share contracts won in muni by connected"
		label var shwin_matched_muni_nc "Share contracts won in muni by non connected"
		label var shwin_same_prov_c "Share contracts won in province by connected"
		label var shwin_same_prov_nc "Share contracts won in province by non connected"
	}
	
	* Generate file for pairing
	preserve
		keep if d0==1
		keep anno codice_comune_old strata d0 ln_imp_tm1
		sort strata
		export excel using "data\Muni_Pairing${d}.xls", firstrow(variables) replace
	restore
	
	label var dip_media "Av. N Empl"	
	label var fr_az_1d_at_1 "1d-Ateco 1"
	label var fr_az_1d_at_2 "1d-Ateco 2"
	label var fr_az_1d_at_3 "1d-Ateco 3"
	label var fr_az_1d_at_4 "1d-Ateco 4"
	label var fr_az_1d_at_5 "1d-Ateco 5"
	label var fr_az_1d_at_6 "1d-Ateco 6"
	label var fr_az_1d_at_7 "1d-Ateco 7"
	label var fr_az_1d_at_8 "1d-Ateco 8"
	label var fr_az_1d_at_9 "1d-Ateco 9"
	label var fr_az_1d_at_10 "1d-Ateco 10"	
	label var media_dir "Av. N of Managers"
	label var media_imp "Av. N of White C. Workers"
	label var media_ope "Av. N of Blue C. Workers"
	label var media_app "Av. N of Apprentices"
	label var media_nc "Av. N of Other Workers."
	label var ret_comp "Wage Bill"
	label var ret_av "Av. Earnings"
	label var retmedmens_dir "Wage Bill - Managers"
	label var retmedmens_imp "Wage Bill - White C."
	label var retmedmens_ope "Wage Bill - Blue C."
	label var retmedmens_app "Wage Bill - Apprent."
	label var retmedmens_nc "Wage Bill - Others"	
	label var dip "N of Employees"
	label var stag "N of Seasonal Workers"
	label var f "Natural Person"
	label var residenti "Residents"
	label var dip_media "Av. N of Workers"
	label var media_dir "Av. N of Managers"
	label var media_imp "Av. N of White C. Workers"
	label var media_ope "Av. N of Blue C. Workers"
	label var media_app "Av. N of Apprentices"
	label var media_nc "Av. N of Other Workers"
	label var ret_comp "Wage Bill"
	label var ret_av "Av. Earnings"	
	label var dip "N of Employees"
	label var adip_media "Asinh(Av. N of Workers)"
	label var dip_media "Av. N of Workers"
	label var media_dir "Av. N of Managers"
	label var media_imp "Av. N of White C. Workers"
	label var media_ope "Av. N of Blue C. Workers"
	label var media_app "Av. N of Apprentices"
	label var media_nc "Av. N of Other Workers."
	label var ret_comp "Wage Bill"
	label var ret_av "Av. Earnings"	
	label var ldip_media "Log N of Employees"
	label var dip "N of Employees"
	label var dip "N of Employees"
	label var stag "N of Seasonal Workers"
	label var ldip_media "Log(Av. N Empl)"
	label var ldip "Log(N Empl)"
	label var ldip_media "Log(Av. N Empl)"
	label var sh_dir "Share Manager" 
	label var sh_ope "Share Blue C."
	label var sh_imp "Share White C."
	label var sh_app "Share Apprent."
	label var sh_nc "Share Other"
	label var n_az "N Establishments"
	label var n_imp "N Firms"
	label var ln_az "Log(N Establishments)"
	label var ln_imp "Log(N Firms)"
	label var lret_comp "Log(Wage Bill)"
	label var lret_av "Log(Av. Earnings)"
	label var birth "# Entries"
	label var death "# Exits"
	label var birth_re "# Reactivated Establ."
	label var death_temp "# Temp. Exits"
	label var death_def "# Perm. Exits"
	label var death_susp "# Suspended Eastabl."
	label var birth_ia "# Entries (Firms)"
	label var death_ia "# Exits (Firms)"
	label var birth_ia_re "# Reactivated Firms"
	label var death_ia_temp "# Temp. Exits  (Firms)"
	label var death_ia_def "# Perm. Exits (Firms)"
	label var death_ia_susp "# Suspended Firms"
	label var abirth "A(# Entries)"
	label var adeath "A(# Exits)"
	label var abirth_re "A(# React. Establ.)"
	label var adeath_temp "A(# Temp. Exits)"
	label var adeath_def "A(# Perm. Exits)"
	label var adeath_susp "A(# Susp. Eastabl.)"
	label var abirth_ia "A(# Entries) - Firms"
	label var adeath_ia "A(# Exits) - Firms"
	label var abirth_ia_re "A(# React.) - Firms"
	label var adeath_ia_temp "A(# Temp. Exits) - Firms"
	label var adeath_ia_def "A(# Perm. Exits) - Firms"
	label var adeath_ia_susp "A(# Susp.) - Firms"
	label var lresidenti "Log (Residents)"
	label var lbirth_iac "Log(Entries Cum.)"
	label var ldeath_iac "Log(Exits Cum.)"
	label var lbirth_ia_rec "Log(React. Cum)" 
	label var ldeath_ia_defc "Log(Perm. Exits Cum.)"
	label var ldeath_ia_tempc "Log(Temp. Exits Cum.)"
	label var ldeath_ia_suspc "Log(Susp. Cum)"
	label var sfirst_e "Share New Entrants"
	label var sprev_not_empl "Share Prev. Not Employed" 
	label var lfirst_ec "Log(New Entrants Cum.)"
	label var lprev_not_emplc "Log(Prev. Not Employed Cum.)" 
	label var sbirth_ia "Share Entries"
	label var sdeath_ia "Share Exists"
	label var sbirth_ia_re "Share Reactivation" 
	label var sdeath_ia_def "Share Perm. Exits"
	label var sdeath_ia_temp "Share Temp. Exists"
	label var sdeath_ia_susp "Share Susp."
	label var residenti "Residents"
	label var birth_iac "Entries Cum."
	label var death_iac "Deaths Cum."
	label var birth_ia_rec "React. Cum." 
	label var death_ia_defc "Perm. Exits Cum."
	label var death_ia_tempc "Temp. Exits Cum."
	label var death_ia_suspc "Susp. Cum."
	label var first_ec "New Entrants Cum."
	label var prev_not_emplc "Prev. Not Empl. Cum."
	label var sfirst_eM "Share Male New Entrants"
	label var sfirst_e30M "Share Male New Entrants <=30"
	label var sfirst_e3140M "Share Male New Entrants 31-40"
	label var sfirst_e4150M "Share Male New Entrants 41-50"
	label var sfirst_e51M "Share Male New Entrants >=51"
	label var first_eM "N Male New Entrants"
	label var first_e30M "N Male New Entrants <=30"
	label var first_e3140M "N Male New Entrants 31-40"
	label var first_e4150M "N Male New Entrants 41-50"
	label var first_e51M "N Male New Entrants >=51"
	label var sfirst_e30 "Share New Entrants <=30"
	label var sfirst_e3140 "Share New Entrants 31-40"
	label var sfirst_e4150 "Share New Entrants 41-50"
	label var sfirst_e51 "Share New Entrants >=51"
	label var first_e30 "N New Entrants <=30"
	label var first_e3140 "N New Entrants 31-40"
	label var first_e4150 "N New Entrants 41-50"
	label var first_e51 "N New Entrants >=51"
	label var sprev_not_emplM "Share Male Prev. Not Employed"
	label var sprev_not_empl30M "Share Male Prev. Not Employed <=30"
	label var sprev_not_empl3140M "Share Male Prev. Not Employed 31-40"
	label var sprev_not_empl4150M "Share Male Prev. Not Employed 41-50"
	label var sprev_not_empl51M "Share Male Prev. Not Employed >=51"
	label var prev_not_emplM "N Male Prev. Not Employed"
	label var prev_not_empl30M "N Male Prev. Not Employed <=30"
	label var prev_not_empl3140M "N Male Prev. Not Employed 31-40"
	label var prev_not_empl4150M "N Male Prev. Not Employed 41-50"
	label var prev_not_empl51M "N Male Prev. Not Employed >=51"
	label var sprev_not_empl30 "Share Prev. Not Employed <=30"
	label var sprev_not_empl3140 "Share Prev. Not Employed 31-40"
	label var sprev_not_empl4150 "Share Prev. Not Employed 41-50"
	label var sprev_not_empl51 "Share Prev. Not Employed >=51"
	label var prev_not_empl30 "N Prev. Not Employed <=30"
	label var prev_not_empl3140 "N Prev. Not Employed 31-40"
	label var prev_not_empl4150 "N Prev. Not Employed 41-50"
	label var prev_not_empl51 "N Prev. Not Employed >=51"
	label variable ret_p10 "10th pct Earnings"
	label variable ret_p25 "25th pct Earnings"
	label variable ret_p50 "50th pct Earnings"
	label variable ret_p75 "75th pct Earnings"
	label variable ret_p90 "90th pct Earnings"
	label var slast_e "Share Workers' Exits"
	label var slast_e30 "Share Workers' Exits <=30"
	label var slast_e3140 "Share Workers' Exits 31-40"
	label var slast_e4150 "Share Workers' Exits 41-50"
	label var slast_e51 "Share Workers' Exits >=51"
	label var slast_e30M "Share Male Workers' Exits <=30"
	label var slast_e3140M "Share Male Workers' Exits 31-40"
	label var slast_e4150M "Share Male Workers' Exits 41-50"
	label var slast_e51M "Share Male Workers' Exits >=51"
	
	gen qMI_d=(qMI_rate==2)
	label var qMI_d "Share Above Mediam MI"
	
	foreach var of varlist ret_comp_M retmedmens_app retmedmens_dir	retmedmens_imp	retmedmens_nc	retmedmens_ope ret_prev_not ret_prev ret_micro ret_comp_conn ret_comp_notconn ret_comp_conn_m ret_tot_m0_n ret_tot_m0_o ret_tot_m1_n ret_tot_m1_o ret_tot_m2_n ret_tot_m2_o ret_tot_m3_n ret_tot_m3_o ret_tot_m4_n ret_tot_m4_o ret_tot_m5_n ret_tot_m5_o ret_tot_m9_n ret_tot_m9_o ret_M ret_F ret_native ret_imm ret_30 ret_3140 ret_4150 ret_51 ret_pt ret_ft ret_ind ret_d_s  {
	    local l`var': variable label `var'
	    gen `var'_M=`var'/1000000
		label var `var'_M "`l`var'' - Million"
	}
	
	foreach var of varlist imp_lotto imp_lotto_N ret_comp_app ret_av_app  {
	    local l`var': variable label `var'
	    replace `var'=`var'/1000000
		label var `var' "`l`var'' - Million"
	}

	
	if `same_region'==0 {
	    foreach var of varlist ret_inc ret_inc_aw ret_inc_aws {
	    local l`var': variable label `var'
	    gen `var'_M=`var'/1000000
		label var `var'_M "`l`var'' - Million"
		}
	}	
	
	gen ldip_tm2=L.ldip
	
	*** Save final datasets
	* Baseline
	if "`one_shock_overall'"=="no" & "`one_shock_per_muni'"=="no" & "`select_bal'"=="no" & `same_region'==0 & `l_window'==5 & `u_window'==9 {
		di "Baseline_INPS"
		save "data/Basline_INPS.dta", replace
	}
	* One Shock
	if "`one_shock_overall'"=="yes" & "`one_shock_per_muni'"=="no" & "`select_bal'"=="no" & `same_region'==0 & `l_window'==5 & `u_window'==9 {
		di "One_Shock_INPS"
		save "data/One_Shock_INPS.dta", replace
	}
	* Balanced
	if "`one_shock_overall'"=="no" & "`one_shock_per_muni'"=="no" & "`select_bal'"=="yes" & `same_region'==0 & `l_window'==5 & `u_window'==9 {
		di "Balanced_INPS"
		save "data/Balanced_INPS.dta", replace
	}
	* Matching within Region
	if "`one_shock_overall'"=="no" & "`one_shock_per_muni'"=="no" & "`select_bal'"=="no" & `same_region'==1 & `l_window'==5 & `u_window'==9 {
		di "Baseline_INPS"
		save "data/WithinRegion_INPS.dta", replace
	}
	
end

*------------------------------------------------------------------------------*
*	Build Final Dataset Excluding Municipalities in a radius of X km from all Treated 
*------------------------------------------------------------------------------*

capture program drop build_final_dropkm
program define build_final_dropkm
	syntax, one_shock_overall(string) one_shock_per_muni(string) select_bal(string) l_window(integer) ///
		u_window(integer) same_region(integer) km(integer)
	

	if `same_region'!=1 & `same_region'!=0 {
		ERROR IN REGION
	}
	
	*** Globals
	global L_event_time=`l_window'-2
	global U_event_time=`u_window'+2
	
	* Define the set of dummies to be included in the regression
	if `l_window'==5 & `u_window'==9 {
		di "M5 P9"
		global event_study_dummies "dm6 dm5 dm4 dm3 dm2 d0 dp1 dp2 dp3 dp4 dp5 dp6 dp7 dp8 dp9 dp10"
		global event_study_dummies_T "dm6_T dm5_T dm4_T dm3_T dm2_T d0_T dp1_T dp2_T dp3_T dp4_T dp5_T dp6_T dp7_T dp8_T dp9_T dp10_T"
		global event_study_dummies_T_table "dm5_T dm4_T dm3_T dm2_T d0_T dp1_T dp2_T dp3_T dp4_T dp5_T dp6_T dp7_T dp8_T dp9_T"
		global event_study_dummies_h "dm6_h dm5_h dm4_h dm3_h dm2_h d0_h dp1_h dp2_h dp3_h dp4_h dp5_h dp6_h dp7_h dp8_h dp9_h dp10_h"
		global event_study_dummies_T_h "dm6_T_h dm5_T_h dm4_T_h dm3_T_h dm2_T_h d0_T_h dp1_T_h dp2_T_h dp3_T_h dp4_T_h dp5_T_h dp6_T_h dp7_T_h dp8_T_h dp9_T_h dp10_T_h" 
		global event_study_dummies_T_table_h "dm5_T_h dm4_T_h dm3_T_h dm2_T_h d0_T_h dp1_T_h dp2_T_h dp3_T_h dp4_T_h dp5_T_h dp6_T_h dp7_T_h dp8_T_h dp9_T_h"
	}
	
	if !((`l_window'==5 & `u_window'==9)) {
		di "ERROR SET UP EVENT TIME DUMMIES"
		ERROR

	}
	
	* Desinenze for naming files correctly
	if `same_region'==1 {
		global d "_r`km'"
	
	}
	
	if `same_region'==0 {
		global d "_otherregion_r`km'"
	
	}
	
	
	*** Select the shocks
	use "data\Comuni_commissariati_jan2017.dta", clear
	
	gen a=1
	rename Codicecatastaledelcomune codice_comune
	bys codice_comune: egen n_shocks=total(a)
	rename year_shock anno
	gen d0=1
	
	
	if "`one_shock_overall'"!="yes" & "`one_shock_overall'"!="no" {
		di "ERROR option one_shock_overall"
		error
	}
	
	if "`one_shock_overall'"=="yes" {
	di "only one"
	drop if n_shocks==3 | n_shocks==2
	}
	
	if "`select_bal'"=="no" {
		di "Not balanced"
		
	}
	* Select balanced sample
	if "`select_bal'"!="yes" & "`select_bal'"!="no" {
		di "ERROR option select_bal"
		error
	}
	if "`select_bal'"=="yes" {
		di "SELECT BALANCED SAMPLE"
		if `l_window'<0 {
			di "ERROR: lower bound on the event time has to be entered as a positive number"
			error
		}
		
		tab anno if d0==1
		di "Lower bound event time: `l_window' AND upper bound event time: `u_window'"
		
		replace d0=0 if anno >2017-`u_window' | anno <1983+`l_window'
		drop if d0==0
		tab anno if d0==1
		}
		
	if "`one_shock_per_muni'"!="yes" & "`one_shock_per_muni'"!="no" {
		di "ERROR option one_shock_per_muni"
		error
	}
	if "`one_shock_per_muni'"=="yes" {
		di "SELECT ONE SHOCK PER MUNI"
		
		bys codice_comune: egen n_shock_afterdrop=sum(d0)
		bys codice_comune (anno): gen order_shock_afterdrop=sum(d0) 
		bys codice_comune: egen max_shock=max(order_shock_afterdrop)
		drop if n_shock_afterdrop>1 & n_shock_afterdrop!=. & order_shock_afterdrop<max_shock
	
		tab anno if d0==1			
	}
	
	save "data/shocks_to_merge.dta", replace
	
	
	use "data\governi_elezioni_1986_2020_expanded.dta", clear
	drop if cod_catastale_comune==""
	xtset cod_catastale_comune_num anno
	rename cod_catastale_comune codice_comune
	drop counter*

	compress
	save "data/governi_elezioni_1986_2020_expanded_fixed.dta", replace

	keep sigla_provincia MI_rate donation daily_newsp
	duplicates drop
	rename sigla_provincia provincia_sede
	rename MI_rate MI_rate_v2
	rename donation donation_v2
	rename daily_newsp daily_newsp_v2
	save "data/MI_rate_province.dta", replace
	
	
	*
	use "data/MI_muni.dta", clear
	rename codice_comune codice_comune_old
	compress
	save "data/MI_muni_comune_old.dta", replace
	
	
	use "data/dataset_base_all_shocks_only_matched_muni${d}.dta", clear
	
	egen codice_comune_final_num=group(codice_comune_final)
	
	gen above5_temp=(pop_1991>5000 & treated==1)
	replace above5_temp=. if (pop_1991==. & treated==1) | (treated==0)
	bys strata: egen above5=mean(above5_temp)
	
	xtile qpop_1991_temp =pop_1991 if treated==1, n(2)
	bys strata: egen qpop_1991=mean(qpop_1991_temp)
	recode qpop_1991 (1=0) (2=1)
	
	
	* merge in additional variables
	gen codice_comune=codice_comune_old
	drop *first_e* *prev_not_empl* 
	
	merge m:1 codice_comune anno using "data/counts_new_entrants_vJ2021.dta"
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data\new_entrants_new_firm_1983_2020.dta"
	drop if _m==2
	drop _merge
	
	merge m:1 codice_comune anno using "data\dip_conn_1983_2020.dta"
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data/percentili_wage_1983_2020.dta"
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data/daily_wage_1983_2020.dta" 
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data/giorni_retribuiti.dta"
	drop if _merge==2
	drop _merge codice_comune
	gen giorni_dip=giorni_retribuiti/dip
	label var giorni_dip "Days Worked Per Worker"
	
	foreach var of varlist dip_conn dip_notconn dip_conn_m n_imp_conn n_imp_notconn n_imp_conn_m ret_comp_conn ret_comp_notconn ret_comp_conn_m first_e first_e30 first_e3140 first_e4150 first_e51 first_e30M first_e3140M first_e4150M first_e51M prev_not_empl prev_not_empl30 prev_not_empl3140 prev_not_empl4150 prev_not_empl51 prev_not_empl30M prev_not_empl3140M prev_not_empl4150M prev_not_empl51M dip_connt1 dip_connt2 dip_connt3 dip_connq1 dip_connq2 dip_connq3 dip_connq4 first_eI prev_notemplI wage giorni_retribuiti giorni_dip {
	    replace `var'=0 if `var'==.
	}
	
	gen cpi=.
	replace cpi=32.57902 if anno==1983
	replace cpi=36.09576 if anno==1984
	replace cpi=39.41873 if anno==1985
	replace cpi=41.7143 if anno==1986
	replace cpi=43.6946 if anno==1987
	replace cpi=45.90478 if anno==1988
	replace cpi=48.77834 if anno==1989

	replace cpi=51.92776 if anno==1990
	replace cpi=55.17325 if anno==1991
	replace cpi=58.08121 if anno==1992
	replace cpi=60.76847 if anno==1993
	replace cpi=63.23071 if anno==1994
	replace cpi=66.54111 if anno==1995
	replace cpi=69.2074 if anno==1996
	replace cpi=70.62138 if anno==1997
	replace cpi=72.00208 if anno==1998
	replace cpi=73.19981 if anno==1999

	replace cpi=75.05739 if anno==2000
	replace cpi=77.14787 if anno==2001
	replace cpi=79.0498 if anno==2002
	replace cpi=81.16246 if anno==2003
	replace cpi=82.9535 if anno==2004
	replace cpi=84.60037 if anno==2005
	replace cpi=86.36923 if anno==2006
	replace cpi=87.94956 if anno==2007
	replace cpi=90.89397 if anno==2008
	replace cpi=91.59818 if anno==2009

	replace cpi=92.99553 if anno==2010
	replace cpi=95.5814 if anno==2011
	replace cpi=98.48837 if anno==2012
	replace cpi=99.68993 if anno==2013
	replace cpi=99.93023 if anno==2014
	replace cpi=99.96899 if anno==2015
	replace cpi=99.875 if anno==2016
	replace cpi=101.1 if anno==2017
	replace cpi=102.25 if anno==2018
	replace cpi=102.875 if anno==2019
	replace cpi=102.7333 if anno==2020
	assert cpi!=.
	
	* real earngings
	foreach var of varlist ret_comp retmedmens_dir retmedmens_imp retmedmens_app retmedmens_ope retmedmens_nc retmedmens_tot retribuzione_complessiva_wd retribuzione_complessiva_co retribuzione_complessiva_l retribuzione_complessiva_l2 retribuzione_complessiva_ar ret_comp_wd ret_comp_co ret_comp_l ret_comp_l2 ret_comp_ar ret_comp_M ret_av ret_comp_conn ret_comp_notconn ret_comp_conn_m ret_av_conn ret_av_notconn ret_av_conn_m ret_p10 ret_p25 ret_p50 ret_p75 ret_p90 wage {
	    cap drop l`var'
		cap drop ln`var'
		cap drop a`var'
		replace `var'=`var'*100/cpi
	}
	
	* Winzorize at 1 and 99th pct. and generate asinh
	local var_list "residenti media_dir media_imp media_ope media_app media_nc ret_comp retmedmens_nc retmedmens_app retmedmens_ope retmedmens_imp retmedmens_dir dipendenti_full_time dipendenti_part_time stag ind det n_az n_imp dip ret_av birth death birth_re death_def death_temp death_susp birth_ia death_ia birth_ia_re death_ia_def death_ia_temp death_ia_susp dipendenti_gen dipendenti_feb dipendenti_mar dipendenti_apr dipendenti_mag dipendenti_giu dipendenti_lug dipendenti_ago dipendenti_set dipendenti_ott dipendenti_nov dipendenti_dic first_e first_e30 first_e3140 first_e4150 first_e51 first_e30M first_e3140M first_e4150M first_e51M prev_not_empl prev_not_empl30 prev_not_empl3140 prev_not_empl4150 prev_not_empl51 prev_not_empl30M prev_not_empl3140M prev_not_empl4150M prev_not_empl51M dip_conn dip_notconn dip_conn_m dip_connt1 dip_connt2 dip_connt3 dip_connq1 dip_connq2 dip_connq3 dip_connq4 n_imp_conn n_imp_notconn n_imp_conn_m ret_comp_conn ret_comp_notconn ret_comp_conn_m ret_av_conn ret_av_notconn ret_av_conn_m ldip_conn ldip_conn_m ldip_notconn ln_imp_conn ln_imp_notconn ln_imp_conn_m ldip_connt1 ldip_connt2 ldip_connt3 ldip_connq1 ldip_connq2 ldip_connq3 ldip_connq4 ret_p10 ret_p25 ret_p50 ret_p75 ret_p90 first_eI prev_notemplI wage giorni_retribuiti giorni_dip"
	foreach num of numlist 1983/2017 {
		foreach var of local var_list {
			sum `var' if anno==`num', d
			replace `var'=`r(p1)' if `var'<`r(p1)' & anno==`num'
			replace `var'=`r(p99)' if `var'>`r(p99)' & anno==`num'
		}
	}
	
	* Share of FT and PT workers 
	gen sh_ft=dipendenti_full_time/dip
	gen sh_pt=dipendenti_part_time/dip
	gen sh_det=det/dip
	gen sh_ind=ind/dip
	gen sh_stag=stag/dip
	gen sh_dir=media_dir/dip
	gen sh_ope=media_ope/dip
	gen sh_imp=media_imp/dip
	gen sh_app=media_app/dip
	gen sh_nc=media_nc/dip
	
	gen lresidenti=ln(residenti)
	
	**** Merge dataset containing political variables
	gen codice_comune=codice_comune_old
	merge m:1 codice_comune anno using "data/governi_elezioni_1986_2020_expanded_fixed.dta"

	drop if _merge==2
	drop _merge codice_comune

	merge m:1 provincia_sede using "data/MI_rate_province.dta", gen(m1)
	assert m1!=1 
	drop if m1==2
	drop m1
	
	merge m:1 codice_comune_old using "data/MI_muni_comune_old.dta", gen(m2) keepusing(mafia_index_dugato)
	assert m2!=1
	drop if m2==2
	drop m2
	
	
	gen high_mafia=(mafia_index_dugato>27)
	
	replace MI_rate=MI_rate_v2 if MI_rate==. 
	assert MI_rate!=.
	drop MI_rate_v2
	
	replace donation=donation_v2 if donation==. 
	bys regione anno: egen donation_mean=mean(donation)
	replace donation=donation_mean if donation==.
	assert donation!=.
	drop donation_mean donation_v2
	
	replace daily_newsp=daily_newsp_v2 if daily_newsp==.  
	
	xtile qMI_rate=MI_rate, n(2)
	xtile qturnout1=turnout1 , n(3)
	replace qturnout1=999 if qturnout1==. 
	assert qturnout1!=. 
	tab qturnout1, gen(d_turn)
	bys regione anno: egen turnout1_mean=mean(turnout1)
	replace turnout1=turnout1_mean if turnout1==.
	
	replace spectrum=8 if spectrum==. 
	assert spectrum!=.
	
	gen spectrum_agg=1 if spectrum==1 | spectrum==2
	replace spectrum_agg=2 if spectrum==3
	replace spectrum_agg=3 if spectrum==4 | spectrum==5
	replace spectrum_agg=4 if spectrum==6
	replace spectrum_agg=5 if spectrum==8
	
	gen spectrum_cont=-1 if spectrum_agg==1
	replace spectrum_cont=1 if spectrum_agg==3
	replace spectrum_cont=0 if spectrum_cont==.
	
	bys regione anno: egen educ_dg_mean=mean(educ_dg)
	replace educ_dg= educ_dg_mean if educ_dg==.
	
	
	*** Merge in shocks
	gen codice_comune = codice_comune_old
	merge m:1 codice_comune d0 anno using "data/shocks_to_merge.dta",keepusing(d0)
	drop if _merge==2
	drop codice_comune
	gen b=1 if _merge==3
	bys strata: egen bb=total(b)
	assert bb==0 | bb==1
	
	drop if bb==0
	drop bb b _merge
	
	* Bin up end points
	local lower_bin=`l_window'+1
	local upper_bin=`u_window'+1
	
	foreach num of numlist `upper_bin'/34 {
		replace dp`upper_bin'=1 if dp`num'==1
	}

	foreach num of numlist `lower_bin'/34 {
		replace dm`lower_bin'=1 if dm`num'==1
	}
	
	* Balanced Sample
	gen balanced_temp=1 if d0==1
	foreach num of numlist 1/`u_window' {
		replace balanced_temp=1 if dp`num'==1
	}
	foreach num of numlist 1/`l_window' {
		replace balanced_temp=1 if dm`num'==1
	}
	
	bys codice_comune_final: egen balanced=total(balanced_temp)
	
	gen check=`u_window'+`l_window'+1
	
	gen event_time=0 if d0==1
	foreach num of numlist 1/34 {
	replace event_time=-`num' if dm`num'==1 
	replace event_time=`num' if dp`num'==1
	}
	
	* Interactions between event time dummies and treatment
	gen d0_T=d0*treated
	foreach num of numlist 1/34 {
	gen dp`num'_T= dp`num'*treated
	gen dm`num'_T= dm`num'*treated
	}	
	
	
	* Generate cumulative outcomes
	local var_list "birth_ia birth_ia_re death_ia death_ia_susp death_ia_def death_ia_temp prev_not_empl first_e"
	foreach var of local var_list {
		
		bys codice_comune_final (anno): gen `var'c=sum(`var')
		gen l`var'c=ln(`var'c)
	}
	
	* Gen shares
	local var_list "birth_ia birth_ia_re death_ia death_ia_susp death_ia_def death_ia_temp"
	foreach var of local var_list {
		gen temp=n_imp if event_time==-1
		bys codice_comune_final: egen n_imp_tm1=mean(temp)
		gen s`var'=`var'/n_imp_tm1
		drop temp n_imp_tm1
	}
	
	*Gen shares
	foreach var of varlist first_e prev_not_empl first_e30 first_e3140 first_e4150 first_e51 first_e30M first_e3140M first_e4150M first_e51M prev_not_empl30 prev_not_empl3140 prev_not_empl4150 prev_not_empl51 prev_not_empl30M prev_not_empl3140M prev_not_empl4150M prev_not_empl51M first_eI prev_notemplI {
		replace `var'=0 if `var'==.
		gen temp=dip if event_time==-1
		bys codice_comune_final: egen n_dip_tm1=mean(temp)
		gen s`var'=`var'/n_dip_tm1
		drop temp n_dip_tm1
		
		gen s2`var'=`var'/dip
	}
	
	* Weights
	gen temp=n_imp if event_time==-1
	bys codice_comune_final: egen n_imp_tm1=mean(temp)
	gen ln_imp_tm1=ln(n_imp_tm1)
		
	* Aggregate for diff-in-diff
	gen d_agg=1 if event_time>=0 & event_time!=.
	replace d_agg=0 if d_agg==.
	label var d_agg "Post"
	gen d_agg_T=d_agg*treated
	label var d_agg_T "Post*T"

	gen dip_media=(dipendenti_gen+dipendenti_feb +dipendenti_mar +dipendenti_apr+dipendenti_mag+dipendenti_giu + ///
		dipendenti_lug+dipendenti_ago+dipendenti_set+dipendenti_ott+dipendenti_nov+dipendenti_dic)/12
	gen adip_media=asinh(dip_media)
	gen aret_av=asinh(ret_av)
	gen sfirst_eM=sfirst_e30M +sfirst_e3140M +sfirst_e4150M +sfirst_e51M
	gen first_eM=first_e30M +first_e3140M +first_e4150M +first_e51M
	gen sprev_not_emplM=sprev_not_empl30M+ sprev_not_empl3140M +sprev_not_empl4150M+ sprev_not_empl51M
	gen prev_not_emplM=prev_not_empl30M+ prev_not_empl3140M +prev_not_empl4150M+ prev_not_empl51M
	
	local var_list "n_az n_imp dip ret_comp ret_av dip_media dipendenti_full_time dipendenti_part_time birth_ia death_ia ret_comp_conn ret_comp_notconn ret_comp_conn_m ret_av_conn ret_av_notconn ret_av_conn_m ret_p10 ret_p25 ret_p50 ret_p75 ret_p90 wage giorni_retribuiti giorni_dip"
	foreach var of local var_list {
		gen l`var'=log(`var')
	}	
	
	label var dip_media "Av. N Empl"	
	label var fr_az_1d_at_1 "1d-Ateco 1"
	label var fr_az_1d_at_2 "1d-Ateco 2"
	label var fr_az_1d_at_3 "1d-Ateco 3"
	label var fr_az_1d_at_4 "1d-Ateco 4"
	label var fr_az_1d_at_5 "1d-Ateco 5"
	label var fr_az_1d_at_6 "1d-Ateco 6"
	label var fr_az_1d_at_7 "1d-Ateco 7"
	label var fr_az_1d_at_8 "1d-Ateco 8"
	label var fr_az_1d_at_9 "1d-Ateco 9"
	label var fr_az_1d_at_10 "1d-Ateco 10"	
	label var media_dir "Av. N of Managers"
	label var media_imp "Av. N of White C. Workers"
	label var media_ope "Av. N of Blue C. Workers"
	label var media_app "Av. N of Apprentices"
	label var media_nc "Av. N of Other Workers."
	label var ret_comp "Wage Bill"
	label var ret_av "Av. Earnings"
	label var retmedmens_dir "Wage Bill - Managers"
	label var retmedmens_imp "Wage Bill - White C."
	label var retmedmens_ope "Wage Bill - Blue C."
	label var retmedmens_app "Wage Bill - Apprent."
	label var retmedmens_nc "Wage Bill - Others"	
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var stag "N of Seasonal Workers"
	label var ind "N of Perm. Workers"
	label var det "N of Temp. Workers"
	label var f "Natural Person"
	label var residenti "Residents"
	label var dip_media "Av. N of Workers"
	label var media_dir "Av. N of Managers"
	label var media_imp "Av. N of White C. Workers"
	label var media_ope "Av. N of Blue C. Workers"
	label var media_app "Av. N of Apprentices"
	label var media_nc "Av. N of Other Workers"
	label var ret_comp "Wage Bill"
	label var ret_av "Av. Earnings"
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var adip_media "Asinh(Av. N of Workers)"
	label var dip_media "Av. N of Workers"
	label var media_dir "Av. N of Managers"
	label var media_imp "Av. N of White C. Workers"
	label var media_ope "Av. N of Blue C. Workers"
	label var media_app "Av. N of Apprentices"
	label var media_nc "Av. N of Other Workers."
	label var ret_comp "Wage Bill"
	label var ret_av "Av. Earnings"
	label var ldip_media "Log N of Employees"
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var det "N of Temp. Workers"
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var stag "N of Seasonal Workers"
	label var ind "N of Perm. Workers"
	label var det "N of Temp. Workers"
	label var ldip_media "Log(Av. N Empl)"
	label var ldip "Log(N Empl)"
	label var ldip_media "Log(Av. N Empl)"
	label var sh_ft "Share FT"
	label var sh_pt "Share PT"
	label var sh_det "Share Temp."
	label var sh_ind "Share Perm."
	label var sh_stag "Share Seasonal"
	label var sh_dir "Share Manager" 
	label var sh_ope "Share Blue C."
	label var sh_imp "Share White C."
	label var sh_app "Share Apprent."
	label var sh_nc "Share Other"
	label var n_az "N Establishments"
	label var n_imp "N Firms"
	label var ln_az "Log(N Establishments)"
	label var ln_imp "Log(N Firms)"
	label var lret_comp "Log(Wage Bill)"
	label var lret_av "Log(Av. Earnings)"
	label var birth "# Entries"
	label var death "# Exits"
	label var birth_re "# Reactivated Establ."
	label var death_temp "# Temp. Exits"
	label var death_def "# Perm. Exits"
	label var death_susp "# Suspended Eastabl."
	label var birth_ia "# Entries (Firms)"
	label var death_ia "# Exits (Firms)"
	label var birth_ia_re "# Reactivated Firms"
	label var death_ia_temp "# Temp. Exits  (Firms)"
	label var death_ia_def "# Perm. Exits (Firms)"
	label var death_ia_susp "# Suspended Firms"
	label var abirth "A(# Entries)"
	label var adeath "A(# Exits)"
	label var abirth_re "A(# React. Establ.)"
	label var adeath_temp "A(# Temp. Exits)"
	label var adeath_def "A(# Perm. Exits)"
	label var adeath_susp "A(# Susp. Eastabl.)"
	label var abirth_ia "A(# Entries) - Firms"
	label var adeath_ia "A(# Exits) - Firms"
	label var abirth_ia_re "A(# React.) - Firms"
	label var adeath_ia_temp "A(# Temp. Exits) - Firms"
	label var adeath_ia_def "A(# Perm. Exits) - Firms"
	label var adeath_ia_susp "A(# Susp.) - Firms"
	label var lresidenti "Log (Residents)"
	label var lbirth_iac "Log(Entries Cum.)"
	label var ldeath_iac "Log(Exits Cum.)"
	label var lbirth_ia_rec "Log(React. Cum)" 
	label var ldeath_ia_defc "Log(Perm. Exits Cum.)"
	label var ldeath_ia_tempc "Log(Temp. Exits Cum.)"
	label var ldeath_ia_suspc "Log(Susp. Cum)"
	label var sfirst_e "Share New Entrants"
	label var sprev_not_empl "Share Prev. Not Employed" 
	label var lfirst_ec "Log(New Entrants Cum.)"
	label var lprev_not_emplc "Log(Prev. Not Employed Cum.)" 
	label var sbirth_ia "Share Entries"
	label var sdeath_ia "Share Exists"
	label var sbirth_ia_re "Share Reactivation" 
	label var sdeath_ia_def "Share Perm. Exits"
	label var sdeath_ia_temp "Share Temp. Exists"
	label var sdeath_ia_susp "Share Susp."
	label var residenti "Residents"
	label var birth_iac "Entries Cum."
	label var death_iac "Deaths Cum."
	label var birth_ia_rec "React. Cum." 
	label var death_ia_defc "Perm. Exits Cum."
	label var death_ia_tempc "Temp. Exits Cum."
	label var death_ia_suspc "Susp. Cum."
	label var first_ec "New Entrants Cum."
	label var prev_not_emplc "Prev. Not Empl. Cum."
	label var sfirst_eM "Share Male New Entrants"
	label var sfirst_e30M "Share Male New Entrants <=30"
	label var sfirst_e3140M "Share Male New Entrants 31-40"
	label var sfirst_e4150M "Share Male New Entrants 41-50"
	label var sfirst_e51M "Share Male New Entrants >=51"
	label var first_eM "N Male New Entrants"
	label var first_e30M "N Male New Entrants <=30"
	label var first_e3140M "N Male New Entrants 31-40"
	label var first_e4150M "N Male New Entrants 41-50"
	label var first_e51M "N Male New Entrants >=51"
	label var sfirst_e30 "Share New Entrants <=30"
	label var sfirst_e3140 "Share New Entrants 31-40"
	label var sfirst_e4150 "Share New Entrants 41-50"
	label var sfirst_e51 "Share New Entrants >=51"
	label var first_e30 "N New Entrants <=30"
	label var first_e3140 "N New Entrants 31-40"
	label var first_e4150 "N New Entrants 41-50"
	label var first_e51 "N New Entrants >=51"
	label var sprev_not_emplM "Share Male Prev. Not Employed"
	label var sprev_not_empl30M "Share Male Prev. Not Employed <=30"
	label var sprev_not_empl3140M "Share Male Prev. Not Employed 31-40"
	label var sprev_not_empl4150M "Share Male Prev. Not Employed 41-50"
	label var sprev_not_empl51M "Share Male Prev. Not Employed >=51"
	label var prev_not_emplM "N Male Prev. Not Employed"
	label var prev_not_empl30M "N Male Prev. Not Employed <=30"
	label var prev_not_empl3140M "N Male Prev. Not Employed 31-40"
	label var prev_not_empl4150M "N Male Prev. Not Employed 41-50"
	label var prev_not_empl51M "N Male Prev. Not Employed >=51"
	label var sprev_not_empl30 "Share Prev. Not Employed <=30"
	label var sprev_not_empl3140 "Share Prev. Not Employed 31-40"
	label var sprev_not_empl4150 "Share Prev. Not Employed 41-50"
	label var sprev_not_empl51 "Share Prev. Not Employed >=51"
	label var prev_not_empl30 "N Prev. Not Employed <=30"
	label var prev_not_empl3140 "N Prev. Not Employed 31-40"
	label var prev_not_empl4150 "N Prev. Not Employed 41-50"
	label var prev_not_empl51 "N Prev. Not Employed >=51"
	label variable ret_p10 "10th pct Earnings"
	label variable ret_p25 "25th pct Earnings"
	label variable ret_p50 "50th pct Earnings"
	label variable ret_p75 "75th pct Earnings"
	label variable ret_p90 "90th pct Earnings"
	
	gen qMI_d=(qMI_rate==2)
	label var qMI_d "Share Above Mediam MI"
	
	foreach var of varlist ret_comp_M retmedmens_app	retmedmens_dir	retmedmens_imp	retmedmens_nc	retmedmens_ope {
	    local l`var': variable label `var'
	    gen `var'_M=`var'/1000000
		label var `var'_M "`l`var'' - Million"
	}
	
	*** Save final dataset
	if "`one_shock_overall'"=="no" & "`one_shock_per_muni'"=="no" & "`select_bal'"=="no" & `same_region'==0 & `km'==20 & `l_window'==5 & `u_window'==9 {
		save "data/Drop20_INPS.dta", replace
	}
	
end	

*------------------------------------------------------------------------------*
*	Build Final Dataset Relaxing the out of region restriction (out of a 20 km radius)
*------------------------------------------------------------------------------*

capture program drop build_final_km
program define build_final_km
	syntax, one_shock_overall(string) one_shock_per_muni(string) select_bal(string) l_window(integer) ///
		u_window(integer) km(integer)
	
	
	*** Globals
	global L_event_time=`l_window'-2
	global U_event_time=`u_window'+2
	
	* Define the set of dummies to be included in the regression
	if `l_window'==5 & `u_window'==9 {
		di "M5 P9"
		global event_study_dummies "dm6 dm5 dm4 dm3 dm2 d0 dp1 dp2 dp3 dp4 dp5 dp6 dp7 dp8 dp9 dp10"
		global event_study_dummies_T "dm6_T dm5_T dm4_T dm3_T dm2_T d0_T dp1_T dp2_T dp3_T dp4_T dp5_T dp6_T dp7_T dp8_T dp9_T dp10_T"
		global event_study_dummies_T_table "dm5_T dm4_T dm3_T dm2_T d0_T dp1_T dp2_T dp3_T dp4_T dp5_T dp6_T dp7_T dp8_T dp9_T"
		global event_study_dummies_h "dm6_h dm5_h dm4_h dm3_h dm2_h d0_h dp1_h dp2_h dp3_h dp4_h dp5_h dp6_h dp7_h dp8_h dp9_h dp10_h"
		global event_study_dummies_T_h "dm6_T_h dm5_T_h dm4_T_h dm3_T_h dm2_T_h d0_T_h dp1_T_h dp2_T_h dp3_T_h dp4_T_h dp5_T_h dp6_T_h dp7_T_h dp8_T_h dp9_T_h dp10_T_h" 
		global event_study_dummies_T_table_h "dm5_T_h dm4_T_h dm3_T_h dm2_T_h d0_T_h dp1_T_h dp2_T_h dp3_T_h dp4_T_h dp5_T_h dp6_T_h dp7_T_h dp8_T_h dp9_T_h"
	}
	
	if !((`l_window'==5 & `u_window'==9)) {
		di "ERROR SET UP EVENT TIME DUMMIES"
		ERROR

	}
	
	* Desinenze for naming files correctly
	global d "_r`km'_noregion"
	
	
	*** Select the shocks
	use "data\Comuni_commissariati_jan2017.dta", clear
	
	gen a=1
	rename Codicecatastaledelcomune codice_comune
	bys codice_comune: egen n_shocks=total(a)
	rename year_shock anno
	gen d0=1
	
	
	* Select only muni which have at most 1 shock in the whole 1983-2015 period
	if "`one_shock_overall'"!="yes" & "`one_shock_overall'"!="no" {
		di "ERROR option one_shock_overall"
		error
	}
	
	if "`one_shock_overall'"=="yes" {
	* I drop municipalities which received more than one shock
	di "only one"
	drop if n_shocks==3 | n_shocks==2
	}
	
	if "`select_bal'"=="no" {
		di "Not balanced"
		
	}
	* Select balanced sample
	if "`select_bal'"!="yes" & "`select_bal'"!="no" {
		di "ERROR option select_bal"
		error
	}
	if "`select_bal'"=="yes" {
		di "SELECT BALANCED SAMPLE"
		if `l_window'<0 {
			di "ERROR: lower bound on the event time has to be entered as a positive number"
			error
		}
		
		tab anno if d0==1
		di "Lower bound event time: `l_window' AND upper bound event time: `u_window'"
		
		replace d0=0 if anno >2017-`u_window' | anno <1983+`l_window'
		drop if d0==0
		tab anno if d0==1
		}
		
	* Select only one shock per municipality
	if "`one_shock_per_muni'"!="yes" & "`one_shock_per_muni'"!="no" {
		di "ERROR option one_shock_per_muni"
		error
	}
	if "`one_shock_per_muni'"=="yes" {
		di "SELECT ONE SHOCK PER MUNI"
		
		bys codice_comune: egen n_shock_afterdrop=sum(d0)
		bys codice_comune (anno): gen order_shock_afterdrop=sum(d0) 
		bys codice_comune: egen max_shock=max(order_shock_afterdrop)
		drop if n_shock_afterdrop>1 & n_shock_afterdrop!=. & order_shock_afterdrop<max_shock
	
		tab anno if d0==1			
	}
	
	save "data/shocks_to_merge.dta", replace
	
	
	use "data\governi_elezioni_1986_2020_expanded.dta", clear
	drop if cod_catastale_comune==""
	xtset cod_catastale_comune_num anno
	rename cod_catastale_comune codice_comune
	drop counter*

	compress
	save "data/governi_elezioni_1986_2020_expanded_fixed.dta", replace

	keep sigla_provincia MI_rate donation daily_newsp
	duplicates drop
	rename sigla_provincia provincia_sede
	rename MI_rate MI_rate_v2
	rename donation donation_v2
	rename daily_newsp daily_newsp_v2
	save "data/MI_rate_province.dta", replace
	
	
	*
	use "data/MI_muni.dta", clear
	rename codice_comune codice_comune_old
	compress
	save "data/MI_muni_comune_old.dta", replace
	
	***************************************************************************
	
	use "data/dataset_base_all_shocks_only_matched_muni${d}.dta", clear
	
	egen codice_comune_final_num=group(codice_comune_final)
	
	gen above5_temp=(pop_1991>5000 & treated==1)
	replace above5_temp=. if (pop_1991==. & treated==1) | (treated==0)
	bys strata: egen above5=mean(above5_temp)
	
	xtile qpop_1991_temp =pop_1991 if treated==1, n(2)
	bys strata: egen qpop_1991=mean(qpop_1991_temp)
	recode qpop_1991 (1=0) (2=1)
	
	
	* merge in additional variables
	gen codice_comune=codice_comune_old
	drop *first_e* *prev_not_empl* 
	
	merge m:1 codice_comune anno using "data/counts_new_entrants_vJ2021.dta"
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data\new_entrants_new_firm_1983_2020.dta"
	drop if _m==2
	drop _merge
	
	merge m:1 codice_comune anno using "data\dip_conn_1983_2020.dta"
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data/percentili_wage_1983_2020.dta"
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data/daily_wage_1983_2020.dta" 
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data/giorni_retribuiti.dta"
	drop if _merge==2
	drop _merge codice_comune
	gen giorni_dip=giorni_retribuiti/dip
	label var giorni_dip "Days Worked Per Worker"
	
	foreach var of varlist dip_conn dip_notconn dip_conn_m n_imp_conn n_imp_notconn n_imp_conn_m ret_comp_conn ret_comp_notconn ret_comp_conn_m first_e first_e30 first_e3140 first_e4150 first_e51 first_e30M first_e3140M first_e4150M first_e51M prev_not_empl prev_not_empl30 prev_not_empl3140 prev_not_empl4150 prev_not_empl51 prev_not_empl30M prev_not_empl3140M prev_not_empl4150M prev_not_empl51M dip_connt1 dip_connt2 dip_connt3 dip_connq1 dip_connq2 dip_connq3 dip_connq4 first_eI prev_notemplI wage giorni_retribuiti giorni_dip {
	    replace `var'=0 if `var'==.
	}
	
	gen cpi=.
	replace cpi=32.57902 if anno==1983
	replace cpi=36.09576 if anno==1984
	replace cpi=39.41873 if anno==1985
	replace cpi=41.7143 if anno==1986
	replace cpi=43.6946 if anno==1987
	replace cpi=45.90478 if anno==1988
	replace cpi=48.77834 if anno==1989

	replace cpi=51.92776 if anno==1990
	replace cpi=55.17325 if anno==1991
	replace cpi=58.08121 if anno==1992
	replace cpi=60.76847 if anno==1993
	replace cpi=63.23071 if anno==1994
	replace cpi=66.54111 if anno==1995
	replace cpi=69.2074 if anno==1996
	replace cpi=70.62138 if anno==1997
	replace cpi=72.00208 if anno==1998
	replace cpi=73.19981 if anno==1999

	replace cpi=75.05739 if anno==2000
	replace cpi=77.14787 if anno==2001
	replace cpi=79.0498 if anno==2002
	replace cpi=81.16246 if anno==2003
	replace cpi=82.9535 if anno==2004
	replace cpi=84.60037 if anno==2005
	replace cpi=86.36923 if anno==2006
	replace cpi=87.94956 if anno==2007
	replace cpi=90.89397 if anno==2008
	replace cpi=91.59818 if anno==2009

	replace cpi=92.99553 if anno==2010
	replace cpi=95.5814 if anno==2011
	replace cpi=98.48837 if anno==2012
	replace cpi=99.68993 if anno==2013
	replace cpi=99.93023 if anno==2014
	replace cpi=99.96899 if anno==2015
	replace cpi=99.875 if anno==2016
	replace cpi=101.1 if anno==2017
	replace cpi=102.25 if anno==2018
	replace cpi=102.875 if anno==2019
	replace cpi=102.7333 if anno==2020
	assert cpi!=.
	
	* real earngings
	foreach var of varlist ret_comp retmedmens_dir retmedmens_imp retmedmens_app retmedmens_ope retmedmens_nc retmedmens_tot retribuzione_complessiva_wd retribuzione_complessiva_co retribuzione_complessiva_l retribuzione_complessiva_l2 retribuzione_complessiva_ar ret_comp_wd ret_comp_co ret_comp_l ret_comp_l2 ret_comp_ar ret_comp_M ret_av ret_comp_conn ret_comp_notconn ret_comp_conn_m ret_av_conn ret_av_notconn ret_av_conn_m ret_p10 ret_p25 ret_p50 ret_p75 ret_p90 wage {
	    cap drop l`var'
		cap drop ln`var'
		cap drop a`var'
		replace `var'=`var'*100/cpi
	}
	
	* Winzorize at 1 and 99th pct. and generate asinh
	local var_list "residenti media_dir media_imp media_ope media_app media_nc ret_comp retmedmens_nc retmedmens_app retmedmens_ope retmedmens_imp retmedmens_dir dipendenti_full_time dipendenti_part_time stag ind det n_az n_imp dip ret_av birth death birth_re death_def death_temp death_susp birth_ia death_ia birth_ia_re death_ia_def death_ia_temp death_ia_susp dipendenti_gen dipendenti_feb dipendenti_mar dipendenti_apr dipendenti_mag dipendenti_giu dipendenti_lug dipendenti_ago dipendenti_set dipendenti_ott dipendenti_nov dipendenti_dic first_e first_e30 first_e3140 first_e4150 first_e51 first_e30M first_e3140M first_e4150M first_e51M prev_not_empl prev_not_empl30 prev_not_empl3140 prev_not_empl4150 prev_not_empl51 prev_not_empl30M prev_not_empl3140M prev_not_empl4150M prev_not_empl51M dip_conn dip_notconn dip_conn_m dip_connt1 dip_connt2 dip_connt3 dip_connq1 dip_connq2 dip_connq3 dip_connq4 n_imp_conn n_imp_notconn n_imp_conn_m ret_comp_conn ret_comp_notconn ret_comp_conn_m ret_av_conn ret_av_notconn ret_av_conn_m ldip_conn ldip_conn_m ldip_notconn ln_imp_conn ln_imp_notconn ln_imp_conn_m ldip_connt1 ldip_connt2 ldip_connt3 ldip_connq1 ldip_connq2 ldip_connq3 ldip_connq4 ret_p10 ret_p25 ret_p50 ret_p75 ret_p90 first_eI prev_notemplI wage giorni_retribuiti giorni_dip"
	foreach num of numlist 1983/2017 {
		foreach var of local var_list {
			sum `var' if anno==`num', d
			replace `var'=`r(p1)' if `var'<`r(p1)' & anno==`num'
			replace `var'=`r(p99)' if `var'>`r(p99)' & anno==`num'
		}
	}
	
	* Share of FT and PT workers 
	gen sh_ft=dipendenti_full_time/dip
	gen sh_pt=dipendenti_part_time/dip
	gen sh_det=det/dip
	gen sh_ind=ind/dip
	gen sh_stag=stag/dip
	gen sh_dir=media_dir/dip
	gen sh_ope=media_ope/dip
	gen sh_imp=media_imp/dip
	gen sh_app=media_app/dip
	gen sh_nc=media_nc/dip
	
	gen lresidenti=ln(residenti)
	
	gen codice_comune=codice_comune_old
	merge m:1 codice_comune anno using "data/governi_elezioni_1986_2020_expanded_fixed.dta"

	drop if _merge==2
	drop _merge codice_comune

	merge m:1 provincia_sede using "data/MI_rate_province.dta", gen(m1)
	assert m1!=1 
	drop if m1==2
	drop m1
	
	merge m:1 codice_comune_old using "data/MI_muni_comune_old.dta", gen(m2) keepusing(mafia_index_dugato)
	assert m2!=1
	drop if m2==2
	drop m2
	
	
	gen high_mafia=(mafia_index_dugato>27)
	
	replace MI_rate=MI_rate_v2 if MI_rate==. 
	assert MI_rate!=.
	drop MI_rate_v2
	
	replace donation=donation_v2 if donation==. 
	bys regione anno: egen donation_mean=mean(donation)
	replace donation=donation_mean if donation==.
	assert donation!=.
	drop donation_mean donation_v2
	
	replace daily_newsp=daily_newsp_v2 if daily_newsp==.  
	
	xtile qMI_rate=MI_rate, n(2)
	xtile qturnout1=turnout1 , n(3)
	replace qturnout1=999 if qturnout1==. 
	assert qturnout1!=. 
	tab qturnout1, gen(d_turn)
	bys regione anno: egen turnout1_mean=mean(turnout1)
	replace turnout1=turnout1_mean if turnout1==.
	
	replace spectrum=8 if spectrum==. 
	assert spectrum!=.
	
	gen spectrum_agg=1 if spectrum==1 | spectrum==2
	replace spectrum_agg=2 if spectrum==3
	replace spectrum_agg=3 if spectrum==4 | spectrum==5
	replace spectrum_agg=4 if spectrum==6
	replace spectrum_agg=5 if spectrum==8
	
	gen spectrum_cont=-1 if spectrum_agg==1
	replace spectrum_cont=1 if spectrum_agg==3
	replace spectrum_cont=0 if spectrum_cont==.
	
	bys regione anno: egen educ_dg_mean=mean(educ_dg)
	replace educ_dg= educ_dg_mean if educ_dg==.
	
	
	*** Merge in shocks

	gen codice_comune = codice_comune_old
	merge m:1 codice_comune d0 anno using "data/shocks_to_merge.dta",keepusing(d0)	
	drop if _merge==2
	drop codice_comune
	gen b=1 if _merge==3
	bys strata: egen bb=total(b)
	assert bb==0 | bb==1
	
	drop if bb==0
	drop bb b _merge
	
	* Bin up end points
	local lower_bin=`l_window'+1
	local upper_bin=`u_window'+1
	
	foreach num of numlist `upper_bin'/34 {
		replace dp`upper_bin'=1 if dp`num'==1
	}

	foreach num of numlist `lower_bin'/34 {
		replace dm`lower_bin'=1 if dm`num'==1
	}
	
	gen balanced_temp=1 if d0==1
	foreach num of numlist 1/`u_window' {
		replace balanced_temp=1 if dp`num'==1
	}
	foreach num of numlist 1/`l_window' {
		replace balanced_temp=1 if dm`num'==1
	}
	
	bys codice_comune_final: egen balanced=total(balanced_temp)
	
	gen check=`u_window'+`l_window'+1
	
	gen event_time=0 if d0==1
	foreach num of numlist 1/34 {
	replace event_time=-`num' if dm`num'==1 
	replace event_time=`num' if dp`num'==1
	}
	
	gen d0_T=d0*treated
	foreach num of numlist 1/34 {
	gen dp`num'_T= dp`num'*treated
	gen dm`num'_T= dm`num'*treated
	}	
	
	
	* Generate cumulative outcomes
	local var_list "birth_ia birth_ia_re death_ia death_ia_susp death_ia_def death_ia_temp prev_not_empl first_e"
	foreach var of local var_list {
		
		bys codice_comune_final (anno): gen `var'c=sum(`var')
		gen l`var'c=ln(`var'c)
	}
	
	* Gen shares
	local var_list "birth_ia birth_ia_re death_ia death_ia_susp death_ia_def death_ia_temp"
	foreach var of local var_list {
		gen temp=n_imp if event_time==-1
		bys codice_comune_final: egen n_imp_tm1=mean(temp)
		gen s`var'=`var'/n_imp_tm1
		drop temp n_imp_tm1
	}
	
	foreach var of varlist first_e prev_not_empl first_e30 first_e3140 first_e4150 first_e51 first_e30M first_e3140M first_e4150M first_e51M prev_not_empl30 prev_not_empl3140 prev_not_empl4150 prev_not_empl51 prev_not_empl30M prev_not_empl3140M prev_not_empl4150M prev_not_empl51M first_eI prev_notemplI {
		replace `var'=0 if `var'==.
		gen temp=dip if event_time==-1
		bys codice_comune_final: egen n_dip_tm1=mean(temp)
		gen s`var'=`var'/n_dip_tm1
		drop temp n_dip_tm1
		
		gen s2`var'=`var'/dip
	}
	
	* Weights
	gen temp=n_imp if event_time==-1
	bys codice_comune_final: egen n_imp_tm1=mean(temp)
	gen ln_imp_tm1=ln(n_imp_tm1)
		
	* Aggregate for diff-in-diff
	gen d_agg=1 if event_time>=0 & event_time!=.
	replace d_agg=0 if d_agg==.
	label var d_agg "Post"
	gen d_agg_T=d_agg*treated
	label var d_agg_T "Post*T"

	gen dip_media=(dipendenti_gen+dipendenti_feb +dipendenti_mar +dipendenti_apr+dipendenti_mag+dipendenti_giu + ///
		dipendenti_lug+dipendenti_ago+dipendenti_set+dipendenti_ott+dipendenti_nov+dipendenti_dic)/12
	gen adip_media=asinh(dip_media)
	gen aret_av=asinh(ret_av)
	gen sfirst_eM=sfirst_e30M +sfirst_e3140M +sfirst_e4150M +sfirst_e51M
	gen first_eM=first_e30M +first_e3140M +first_e4150M +first_e51M
	gen sprev_not_emplM=sprev_not_empl30M+ sprev_not_empl3140M +sprev_not_empl4150M+ sprev_not_empl51M
	gen prev_not_emplM=prev_not_empl30M+ prev_not_empl3140M +prev_not_empl4150M+ prev_not_empl51M
	
	local var_list "n_az n_imp dip ret_comp ret_av dip_media dipendenti_full_time dipendenti_part_time birth_ia death_ia ret_comp_conn ret_comp_notconn ret_comp_conn_m ret_av_conn ret_av_notconn ret_av_conn_m ret_p10 ret_p25 ret_p50 ret_p75 ret_p90 wage giorni_retribuiti giorni_dip"
	foreach var of local var_list {
		gen l`var'=log(`var')
	}	
	
	label var dip_media "Av. N Empl"	
	label var fr_az_1d_at_1 "1d-Ateco 1"
	label var fr_az_1d_at_2 "1d-Ateco 2"
	label var fr_az_1d_at_3 "1d-Ateco 3"
	label var fr_az_1d_at_4 "1d-Ateco 4"
	label var fr_az_1d_at_5 "1d-Ateco 5"
	label var fr_az_1d_at_6 "1d-Ateco 6"
	label var fr_az_1d_at_7 "1d-Ateco 7"
	label var fr_az_1d_at_8 "1d-Ateco 8"
	label var fr_az_1d_at_9 "1d-Ateco 9"
	label var fr_az_1d_at_10 "1d-Ateco 10"	
	label var media_dir "Av. N of Managers"
	label var media_imp "Av. N of White C. Workers"
	label var media_ope "Av. N of Blue C. Workers"
	label var media_app "Av. N of Apprentices"
	label var media_nc "Av. N of Other Workers."
	label var ret_comp "Wage Bill"
	label var ret_av "Av. Earnings"
	label var retmedmens_dir "Wage Bill - Managers"
	label var retmedmens_imp "Wage Bill - White C."
	label var retmedmens_ope "Wage Bill - Blue C."
	label var retmedmens_app "Wage Bill - Apprent."
	label var retmedmens_nc "Wage Bill - Others"	
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var stag "N of Seasonal Workers"
	label var ind "N of Perm. Workers"
	label var det "N of Temp. Workers"
	label var f "Natural Person"
	label var residenti "Residents"
	label var dip_media "Av. N of Workers"
	label var media_dir "Av. N of Managers"
	label var media_imp "Av. N of White C. Workers"
	label var media_ope "Av. N of Blue C. Workers"
	label var media_app "Av. N of Apprentices"
	label var media_nc "Av. N of Other Workers"
	label var ret_comp "Wage Bill"
	label var ret_av "Av. Earnings"
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var adip_media "Asinh(Av. N of Workers)"
	label var dip_media "Av. N of Workers"
	label var media_dir "Av. N of Managers"
	label var media_imp "Av. N of White C. Workers"
	label var media_ope "Av. N of Blue C. Workers"
	label var media_app "Av. N of Apprentices"
	label var media_nc "Av. N of Other Workers."
	label var ret_comp "Wage Bill"
	label var ret_av "Av. Earnings"
	label var ldip_media "Log N of Employees"
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var det "N of Temp. Workers"
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var stag "N of Seasonal Workers"
	label var ind "N of Perm. Workers"
	label var det "N of Temp. Workers"
	label var ldip_media "Log(Av. N Empl)"
	label var ldip "Log(N Empl)"
	label var ldip_media "Log(Av. N Empl)"
	label var sh_ft "Share FT"
	label var sh_pt "Share PT"
	label var sh_det "Share Temp."
	label var sh_ind "Share Perm."
	label var sh_stag "Share Seasonal"
	label var sh_dir "Share Manager" 
	label var sh_ope "Share Blue C."
	label var sh_imp "Share White C."
	label var sh_app "Share Apprent."
	label var sh_nc "Share Other"
	label var n_az "N Establishments"
	label var n_imp "N Firms"
	label var ln_az "Log(N Establishments)"
	label var ln_imp "Log(N Firms)"
	label var lret_comp "Log(Wage Bill)"
	label var lret_av "Log(Av. Earnings)"
	label var birth "# Entries"
	label var death "# Exits"
	label var birth_re "# Reactivated Establ."
	label var death_temp "# Temp. Exits"
	label var death_def "# Perm. Exits"
	label var death_susp "# Suspended Eastabl."
	label var birth_ia "# Entries (Firms)"
	label var death_ia "# Exits (Firms)"
	label var birth_ia_re "# Reactivated Firms"
	label var death_ia_temp "# Temp. Exits  (Firms)"
	label var death_ia_def "# Perm. Exits (Firms)"
	label var death_ia_susp "# Suspended Firms"
	label var abirth "A(# Entries)"
	label var adeath "A(# Exits)"
	label var abirth_re "A(# React. Establ.)"
	label var adeath_temp "A(# Temp. Exits)"
	label var adeath_def "A(# Perm. Exits)"
	label var adeath_susp "A(# Susp. Eastabl.)"
	label var abirth_ia "A(# Entries) - Firms"
	label var adeath_ia "A(# Exits) - Firms"
	label var abirth_ia_re "A(# React.) - Firms"
	label var adeath_ia_temp "A(# Temp. Exits) - Firms"
	label var adeath_ia_def "A(# Perm. Exits) - Firms"
	label var adeath_ia_susp "A(# Susp.) - Firms"
	label var lresidenti "Log (Residents)"
	label var lbirth_iac "Log(Entries Cum.)"
	label var ldeath_iac "Log(Exits Cum.)"
	label var lbirth_ia_rec "Log(React. Cum)" 
	label var ldeath_ia_defc "Log(Perm. Exits Cum.)"
	label var ldeath_ia_tempc "Log(Temp. Exits Cum.)"
	label var ldeath_ia_suspc "Log(Susp. Cum)"
	label var sfirst_e "Share New Entrants"
	label var sprev_not_empl "Share Prev. Not Employed" 
	label var lfirst_ec "Log(New Entrants Cum.)"
	label var lprev_not_emplc "Log(Prev. Not Employed Cum.)" 
	label var sbirth_ia "Share Entries"
	label var sdeath_ia "Share Exists"
	label var sbirth_ia_re "Share Reactivation" 
	label var sdeath_ia_def "Share Perm. Exits"
	label var sdeath_ia_temp "Share Temp. Exists"
	label var sdeath_ia_susp "Share Susp."
	label var residenti "Residents"
	label var birth_iac "Entries Cum."
	label var death_iac "Deaths Cum."
	label var birth_ia_rec "React. Cum." 
	label var death_ia_defc "Perm. Exits Cum."
	label var death_ia_tempc "Temp. Exits Cum."
	label var death_ia_suspc "Susp. Cum."
	label var first_ec "New Entrants Cum."
	label var prev_not_emplc "Prev. Not Empl. Cum."
	label var sfirst_eM "Share Male New Entrants"
	label var sfirst_e30M "Share Male New Entrants <=30"
	label var sfirst_e3140M "Share Male New Entrants 31-40"
	label var sfirst_e4150M "Share Male New Entrants 41-50"
	label var sfirst_e51M "Share Male New Entrants >=51"
	label var first_eM "N Male New Entrants"
	label var first_e30M "N Male New Entrants <=30"
	label var first_e3140M "N Male New Entrants 31-40"
	label var first_e4150M "N Male New Entrants 41-50"
	label var first_e51M "N Male New Entrants >=51"
	label var sfirst_e30 "Share New Entrants <=30"
	label var sfirst_e3140 "Share New Entrants 31-40"
	label var sfirst_e4150 "Share New Entrants 41-50"
	label var sfirst_e51 "Share New Entrants >=51"
	label var first_e30 "N New Entrants <=30"
	label var first_e3140 "N New Entrants 31-40"
	label var first_e4150 "N New Entrants 41-50"
	label var first_e51 "N New Entrants >=51"
	label var sprev_not_emplM "Share Male Prev. Not Employed"
	label var sprev_not_empl30M "Share Male Prev. Not Employed <=30"
	label var sprev_not_empl3140M "Share Male Prev. Not Employed 31-40"
	label var sprev_not_empl4150M "Share Male Prev. Not Employed 41-50"
	label var sprev_not_empl51M "Share Male Prev. Not Employed >=51"
	label var prev_not_emplM "N Male Prev. Not Employed"
	label var prev_not_empl30M "N Male Prev. Not Employed <=30"
	label var prev_not_empl3140M "N Male Prev. Not Employed 31-40"
	label var prev_not_empl4150M "N Male Prev. Not Employed 41-50"
	label var prev_not_empl51M "N Male Prev. Not Employed >=51"
	label var sprev_not_empl30 "Share Prev. Not Employed <=30"
	label var sprev_not_empl3140 "Share Prev. Not Employed 31-40"
	label var sprev_not_empl4150 "Share Prev. Not Employed 41-50"
	label var sprev_not_empl51 "Share Prev. Not Employed >=51"
	label var prev_not_empl30 "N Prev. Not Employed <=30"
	label var prev_not_empl3140 "N Prev. Not Employed 31-40"
	label var prev_not_empl4150 "N Prev. Not Employed 41-50"
	label var prev_not_empl51 "N Prev. Not Employed >=51"
	label variable ret_p10 "10th pct Earnings"
	label variable ret_p25 "25th pct Earnings"
	label variable ret_p50 "50th pct Earnings"
	label variable ret_p75 "75th pct Earnings"
	label variable ret_p90 "90th pct Earnings"
	
	gen qMI_d=(qMI_rate==2)
	label var qMI_d "Share Above Mediam MI"
	
	foreach var of varlist ret_comp_M retmedmens_app	retmedmens_dir	retmedmens_imp	retmedmens_nc	retmedmens_ope {
	    local l`var': variable label `var'
	    gen `var'_M=`var'/1000000
		label var `var'_M "`l`var'' - Million"
	}
	
	*** Save final dataset
	if "`one_shock_overall'"=="no" & "`one_shock_per_muni'"=="no" & "`select_bal'"=="no" & `km'==20 & `l_window'==5 & `u_window'==9 {
		save "data/NoRegion_INPS.dta", replace
	}
	
end	

*------------------------------------------------------------------------------*
*	Build Final Dataset : Political variables (mafia index Dugato et al.) 
*------------------------------------------------------------------------------*
						
capture program drop build_final_polvar_d
program define build_final_polvar_d
	syntax, one_shock_overall(string) one_shock_per_muni(string) select_bal(string) l_window(integer) ///
		u_window(integer) same_region(integer)
	
		if `same_region'!=1 & `same_region'!=0 {
		ERROR IN REGION
	}
	
	*** Globals
	global L_event_time=`l_window'-2
	global U_event_time=`u_window'+2
	
	* Define the set of dummies to be included in the regression
	if `l_window'==5 & `u_window'==9 {
		di "M5 P9"
		global event_study_dummies "dm6 dm5 dm4 dm3 dm2 d0 dp1 dp2 dp3 dp4 dp5 dp6 dp7 dp8 dp9 dp10"
		global event_study_dummies_T "dm6_T dm5_T dm4_T dm3_T dm2_T d0_T dp1_T dp2_T dp3_T dp4_T dp5_T dp6_T dp7_T dp8_T dp9_T dp10_T"
		global event_study_dummies_T_table "dm5_T dm4_T dm3_T dm2_T d0_T dp1_T dp2_T dp3_T dp4_T dp5_T dp6_T dp7_T dp8_T dp9_T"
		global event_study_dummies_h "dm6_h dm5_h dm4_h dm3_h dm2_h d0_h dp1_h dp2_h dp3_h dp4_h dp5_h dp6_h dp7_h dp8_h dp9_h dp10_h"
		global event_study_dummies_T_h "dm6_T_h dm5_T_h dm4_T_h dm3_T_h dm2_T_h d0_T_h dp1_T_h dp2_T_h dp3_T_h dp4_T_h dp5_T_h dp6_T_h dp7_T_h dp8_T_h dp9_T_h dp10_T_h" 
		global event_study_dummies_T_table_h "dm5_T_h dm4_T_h dm3_T_h dm2_T_h d0_T_h dp1_T_h dp2_T_h dp3_T_h dp4_T_h dp5_T_h dp6_T_h dp7_T_h dp8_T_h dp9_T_h"
	}
	
	if !((`l_window'==5 & `u_window'==9)) {
		di "ERROR SET UP EVENT TIME DUMMIES"
		ERROR

	}
	
	* Desinenze for naming files correctly
	if `same_region'==1 {
		global d ""
	
	}
	
	if `same_region'==0 {
		global d "_otherregion"
	
	}
	
	
	*** Select the shocks
	use "data\Comuni_commissariati_jan2017.dta", clear
	
	gen a=1
	rename Codicecatastaledelcomune codice_comune
	bys codice_comune: egen n_shocks=total(a)
	rename year_shock anno
	gen d0=1
	
	
	* Select only muni which have at most 1 shock in the whole 1983-2015 period
	if "`one_shock_overall'"!="yes" & "`one_shock_overall'"!="no" {
		di "ERROR option one_shock_overall"
		error
	}
	
	if "`one_shock_overall'"=="yes" {
	* I drop municipalities which received more than one shock
	di "only one"
	drop if n_shocks==3 | n_shocks==2
	}
	
	if "`select_bal'"=="no" {
		di "Not balanced"
		
	}
	* Select balanced sample
	if "`select_bal'"!="yes" & "`select_bal'"!="no" {
		di "ERROR option select_bal"
		error
	}
	if "`select_bal'"=="yes" {
		di "SELECT BALANCED SAMPLE"
		if `l_window'<0 {
			di "ERROR: lower bound on the event time has to be entered as a positive number"
			error
		}
		
		tab anno if d0==1
		di "Lower bound event time: `l_window' AND upper bound event time: `u_window'"
		
		replace d0=0 if anno >2017-`u_window' | anno <1983+`l_window'
		drop if d0==0
		tab anno if d0==1
		}
		
	* Select only one shock per municipality
	if "`one_shock_per_muni'"!="yes" & "`one_shock_per_muni'"!="no" {
		di "ERROR option one_shock_per_muni"
		error
	}
	if "`one_shock_per_muni'"=="yes" {
		di "SELECT ONE SHOCK PER MUNI"
		
		bys codice_comune: egen n_shock_afterdrop=sum(d0)
		bys codice_comune (anno): gen order_shock_afterdrop=sum(d0) 
		bys codice_comune: egen max_shock=max(order_shock_afterdrop)
		drop if n_shock_afterdrop>1 & n_shock_afterdrop!=. & order_shock_afterdrop<max_shock
	
		tab anno if d0==1			
	}
	
	save "data/shocks_to_merge.dta", replace
	
	
	use "data\governi_elezioni_1986_2020_expanded.dta", clear
	drop if cod_catastale_comune==""
	xtset cod_catastale_comune_num anno
	rename cod_catastale_comune codice_comune
	drop counter*

	compress
	save "data/governi_elezioni_1986_2020_expanded_fixed.dta", replace

	* This file contains MI rate for all provinces
	keep sigla_provincia MI_rate donation daily_newsp
	duplicates drop
	rename sigla_provincia provincia_sede
	rename MI_rate MI_rate_v2
	rename donation donation_v2
	rename daily_newsp daily_newsp_v2
	save "data/MI_rate_province.dta", replace
	
	
	*
	use "data/MI_muni.dta", clear
	rename codice_comune codice_comune_old
	compress
	save "data/MI_muni_comune_old.dta", replace
	
	***************************************************************************

	
	use "data/dataset_base_all_shocks_only_matched_muni${d}_dugato.dta", clear
	
	egen codice_comune_final_num=group(codice_comune_final)
	
	gen above5_temp=(pop_1991>5000 & treated==1)
	replace above5_temp=. if (pop_1991==. & treated==1) | (treated==0)
	bys strata: egen above5=mean(above5_temp)
	
	xtile qpop_1991_temp =pop_1991 if treated==1, n(2)
	bys strata: egen qpop_1991=mean(qpop_1991_temp)
	recode qpop_1991 (1=0) (2=1)
	
	
	* merge in additional variables
	gen codice_comune=codice_comune_old
	drop *first_e* *prev_not_empl* 
	
	merge m:1 codice_comune anno using "data/counts_new_entrants_vJ2021.dta"
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data\new_entrants_new_firm_1983_2020.dta"
	drop if _m==2
	drop _merge
	
	merge m:1 codice_comune anno using "data\dip_conn_1983_2020.dta"
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data/percentili_wage_1983_2020.dta"
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data/daily_wage_1983_2020.dta" 
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data/giorni_retribuiti.dta"
	drop if _merge==2
	drop _merge codice_comune
	gen giorni_dip=giorni_retribuiti/dip
	label var giorni_dip "Days Worked Per Worker"
	
	foreach var of varlist dip_conn dip_notconn dip_conn_m n_imp_conn n_imp_notconn n_imp_conn_m ret_comp_conn ret_comp_notconn ret_comp_conn_m first_e first_e30 first_e3140 first_e4150 first_e51 first_e30M first_e3140M first_e4150M first_e51M prev_not_empl prev_not_empl30 prev_not_empl3140 prev_not_empl4150 prev_not_empl51 prev_not_empl30M prev_not_empl3140M prev_not_empl4150M prev_not_empl51M dip_connt1 dip_connt2 dip_connt3 dip_connq1 dip_connq2 dip_connq3 dip_connq4 first_eI prev_notemplI wage giorni_retribuiti giorni_dip {
	    replace `var'=0 if `var'==.
	}
	
	gen cpi=.
	replace cpi=32.57902 if anno==1983
	replace cpi=36.09576 if anno==1984
	replace cpi=39.41873 if anno==1985
	replace cpi=41.7143 if anno==1986
	replace cpi=43.6946 if anno==1987
	replace cpi=45.90478 if anno==1988
	replace cpi=48.77834 if anno==1989

	replace cpi=51.92776 if anno==1990
	replace cpi=55.17325 if anno==1991
	replace cpi=58.08121 if anno==1992
	replace cpi=60.76847 if anno==1993
	replace cpi=63.23071 if anno==1994
	replace cpi=66.54111 if anno==1995
	replace cpi=69.2074 if anno==1996
	replace cpi=70.62138 if anno==1997
	replace cpi=72.00208 if anno==1998
	replace cpi=73.19981 if anno==1999

	replace cpi=75.05739 if anno==2000
	replace cpi=77.14787 if anno==2001
	replace cpi=79.0498 if anno==2002
	replace cpi=81.16246 if anno==2003
	replace cpi=82.9535 if anno==2004
	replace cpi=84.60037 if anno==2005
	replace cpi=86.36923 if anno==2006
	replace cpi=87.94956 if anno==2007
	replace cpi=90.89397 if anno==2008
	replace cpi=91.59818 if anno==2009

	replace cpi=92.99553 if anno==2010
	replace cpi=95.5814 if anno==2011
	replace cpi=98.48837 if anno==2012
	replace cpi=99.68993 if anno==2013
	replace cpi=99.93023 if anno==2014
	replace cpi=99.96899 if anno==2015
	replace cpi=99.875 if anno==2016
	replace cpi=101.1 if anno==2017
	replace cpi=102.25 if anno==2018
	replace cpi=102.875 if anno==2019
	replace cpi=102.7333 if anno==2020
	assert cpi!=.
	
	* real earngings
	foreach var of varlist ret_comp retmedmens_dir retmedmens_imp retmedmens_app retmedmens_ope retmedmens_nc retmedmens_tot retribuzione_complessiva_wd retribuzione_complessiva_co retribuzione_complessiva_l retribuzione_complessiva_l2 retribuzione_complessiva_ar ret_comp_wd ret_comp_co ret_comp_l ret_comp_l2 ret_comp_ar ret_comp_M ret_av ret_comp_conn ret_comp_notconn ret_comp_conn_m ret_av_conn ret_av_notconn ret_av_conn_m ret_p10 ret_p25 ret_p50 ret_p75 ret_p90 wage {
	    cap drop l`var'
		cap drop ln`var'
		cap drop a`var'
		replace `var'=`var'*100/cpi
	}
	
	* Winzorize at 1 and 99th pct. and generate asinh
	local var_list "residenti media_dir media_imp media_ope media_app media_nc ret_comp retmedmens_nc retmedmens_app retmedmens_ope retmedmens_imp retmedmens_dir dipendenti_full_time dipendenti_part_time stag ind det n_az n_imp dip ret_av birth death birth_re death_def death_temp death_susp birth_ia death_ia birth_ia_re death_ia_def death_ia_temp death_ia_susp dipendenti_gen dipendenti_feb dipendenti_mar dipendenti_apr dipendenti_mag dipendenti_giu dipendenti_lug dipendenti_ago dipendenti_set dipendenti_ott dipendenti_nov dipendenti_dic first_e first_e30 first_e3140 first_e4150 first_e51 first_e30M first_e3140M first_e4150M first_e51M prev_not_empl prev_not_empl30 prev_not_empl3140 prev_not_empl4150 prev_not_empl51 prev_not_empl30M prev_not_empl3140M prev_not_empl4150M prev_not_empl51M dip_conn dip_notconn dip_conn_m dip_connt1 dip_connt2 dip_connt3 dip_connq1 dip_connq2 dip_connq3 dip_connq4 n_imp_conn n_imp_notconn n_imp_conn_m ret_comp_conn ret_comp_notconn ret_comp_conn_m ret_av_conn ret_av_notconn ret_av_conn_m ldip_conn ldip_conn_m ldip_notconn ln_imp_conn ln_imp_notconn ln_imp_conn_m ldip_connt1 ldip_connt2 ldip_connt3 ldip_connq1 ldip_connq2 ldip_connq3 ldip_connq4 ret_p10 ret_p25 ret_p50 ret_p75 ret_p90 first_eI prev_notemplI wage giorni_retribuiti giorni_dip"
	foreach num of numlist 1983/2017 {
		foreach var of local var_list {
			sum `var' if anno==`num', d
			replace `var'=`r(p1)' if `var'<`r(p1)' & anno==`num'
			replace `var'=`r(p99)' if `var'>`r(p99)' & anno==`num'
		}
	}
	
	* Share of FT and PT workers 
	gen sh_ft=dipendenti_full_time/dip
	gen sh_pt=dipendenti_part_time/dip
	gen sh_det=det/dip
	gen sh_ind=ind/dip
	gen sh_stag=stag/dip
	gen sh_dir=media_dir/dip
	gen sh_ope=media_ope/dip
	gen sh_imp=media_imp/dip
	gen sh_app=media_app/dip
	gen sh_nc=media_nc/dip
	
	gen lresidenti=ln(residenti)
	
	gen codice_comune=codice_comune_old
	merge m:1 codice_comune anno using "data/governi_elezioni_1986_2020_expanded_fixed.dta"

	drop if _merge==2
	drop _merge codice_comune

	merge m:1 provincia_sede using "data/MI_rate_province.dta", gen(m1)
	assert m1!=1 
	drop if m1==2
	drop m1
	
	merge m:1 codice_comune_old using "data/MI_muni_comune_old.dta", gen(m2) keepusing(mafia_index_dugato)
	assert m2!=1
	drop if m2==2
	drop m2
	
	
	gen high_mafia=(mafia_index_dugato>27)
	
	replace MI_rate=MI_rate_v2 if MI_rate==. 
	assert MI_rate!=.
	drop MI_rate_v2
	
	replace donation=donation_v2 if donation==. 
	bys regione anno: egen donation_mean=mean(donation)
	replace donation=donation_mean if donation==.
	assert donation!=.
	drop donation_mean donation_v2
	
	replace daily_newsp=daily_newsp_v2 if daily_newsp==.  
	
	xtile qMI_rate=MI_rate, n(2)
	xtile qturnout1=turnout1 , n(3)
	replace qturnout1=999 if qturnout1==. 
	assert qturnout1!=. 
	tab qturnout1, gen(d_turn)
	bys regione anno: egen turnout1_mean=mean(turnout1)
	replace turnout1=turnout1_mean if turnout1==.
	
	replace spectrum=8 if spectrum==. 
	assert spectrum!=.
	
	gen spectrum_agg=1 if spectrum==1 | spectrum==2
	replace spectrum_agg=2 if spectrum==3
	replace spectrum_agg=3 if spectrum==4 | spectrum==5
	replace spectrum_agg=4 if spectrum==6
	replace spectrum_agg=5 if spectrum==8
	
	gen spectrum_cont=-1 if spectrum_agg==1
	replace spectrum_cont=1 if spectrum_agg==3
	replace spectrum_cont=0 if spectrum_cont==.
	
	bys regione anno: egen educ_dg_mean=mean(educ_dg)
	replace educ_dg= educ_dg_mean if educ_dg==.
	
	
	*** Merge in shocks
	gen codice_comune = codice_comune_old
	merge m:1 codice_comune d0 anno using "data/shocks_to_merge.dta",keepusing(d0)
	drop if _merge==2
	drop codice_comune
	gen b=1 if _merge==3
	bys strata: egen bb=total(b)
	assert bb==0 | bb==1
	
	drop if bb==0
	drop bb b _merge
	
	* Bin up end points
	local lower_bin=`l_window'+1
	local upper_bin=`u_window'+1
	
	foreach num of numlist `upper_bin'/34 {
		replace dp`upper_bin'=1 if dp`num'==1
	}

	foreach num of numlist `lower_bin'/34 {
		replace dm`lower_bin'=1 if dm`num'==1
	}
	
	* Balanced Sample
	gen balanced_temp=1 if d0==1
	foreach num of numlist 1/`u_window' {
		replace balanced_temp=1 if dp`num'==1
	}
	foreach num of numlist 1/`l_window' {
		replace balanced_temp=1 if dm`num'==1
	}
	
	bys codice_comune_final: egen balanced=total(balanced_temp)
	
	gen check=`u_window'+`l_window'+1
	
	gen event_time=0 if d0==1
	foreach num of numlist 1/34 {
	replace event_time=-`num' if dm`num'==1 
	replace event_time=`num' if dp`num'==1
	}
	
	* Interactions between event time dummies and treatment
	gen d0_T=d0*treated
	foreach num of numlist 1/34 {
	gen dp`num'_T= dp`num'*treated
	gen dm`num'_T= dm`num'*treated
	}	
	
	
	* Generate cumulative outcomes
	local var_list "birth_ia birth_ia_re death_ia death_ia_susp death_ia_def death_ia_temp prev_not_empl first_e"
	foreach var of local var_list {
		
		bys codice_comune_final (anno): gen `var'c=sum(`var')
		gen l`var'c=ln(`var'c)
	}
	
	* Gen shares
	local var_list "birth_ia birth_ia_re death_ia death_ia_susp death_ia_def death_ia_temp"
	foreach var of local var_list {
		gen temp=n_imp if event_time==-1
		bys codice_comune_final: egen n_imp_tm1=mean(temp)
		gen s`var'=`var'/n_imp_tm1
		drop temp n_imp_tm1
	}
	
	*Gen shares
	foreach var of varlist first_e prev_not_empl first_e30 first_e3140 first_e4150 first_e51 first_e30M first_e3140M first_e4150M first_e51M prev_not_empl30 prev_not_empl3140 prev_not_empl4150 prev_not_empl51 prev_not_empl30M prev_not_empl3140M prev_not_empl4150M prev_not_empl51M first_eI prev_notemplI {
		replace `var'=0 if `var'==.
		gen temp=dip if event_time==-1
		bys codice_comune_final: egen n_dip_tm1=mean(temp)
		gen s`var'=`var'/n_dip_tm1
		drop temp n_dip_tm1
		
		gen s2`var'=`var'/dip
	}
	
	* Weights
	gen temp=n_imp if event_time==-1
	bys codice_comune_final: egen n_imp_tm1=mean(temp)
	gen ln_imp_tm1=ln(n_imp_tm1)
		
	* Aggregate for diff-in-diff
	gen d_agg=1 if event_time>=0 & event_time!=.
	replace d_agg=0 if d_agg==.
	label var d_agg "Post"
	gen d_agg_T=d_agg*treated
	label var d_agg_T "Post*T"

	gen dip_media=(dipendenti_gen+dipendenti_feb +dipendenti_mar +dipendenti_apr+dipendenti_mag+dipendenti_giu + ///
		dipendenti_lug+dipendenti_ago+dipendenti_set+dipendenti_ott+dipendenti_nov+dipendenti_dic)/12
	gen adip_media=asinh(dip_media)
	gen aret_av=asinh(ret_av)
	gen sfirst_eM=sfirst_e30M +sfirst_e3140M +sfirst_e4150M +sfirst_e51M
	gen first_eM=first_e30M +first_e3140M +first_e4150M +first_e51M
	gen sprev_not_emplM=sprev_not_empl30M+ sprev_not_empl3140M +sprev_not_empl4150M+ sprev_not_empl51M
	gen prev_not_emplM=prev_not_empl30M+ prev_not_empl3140M +prev_not_empl4150M+ prev_not_empl51M
	
	local var_list "n_az n_imp dip ret_comp ret_av dip_media dipendenti_full_time dipendenti_part_time birth_ia death_ia ret_comp_conn ret_comp_notconn ret_comp_conn_m ret_av_conn ret_av_notconn ret_av_conn_m ret_p10 ret_p25 ret_p50 ret_p75 ret_p90 wage giorni_retribuiti giorni_dip"
	foreach var of local var_list {
		gen l`var'=log(`var')
	}		
	
	* Generate file for pairing
	preserve
		keep if d0==1
		keep anno codice_comune_old strata d0 ln_imp_tm1
		sort strata
		export excel using "data\Muni_Pairing${d}_dugato.xls", firstrow(variables) replace
	restore
	
	label var dip_media "Av. N Empl"	
	label var fr_az_1d_at_1 "1d-Ateco 1"
	label var fr_az_1d_at_2 "1d-Ateco 2"
	label var fr_az_1d_at_3 "1d-Ateco 3"
	label var fr_az_1d_at_4 "1d-Ateco 4"
	label var fr_az_1d_at_5 "1d-Ateco 5"
	label var fr_az_1d_at_6 "1d-Ateco 6"
	label var fr_az_1d_at_7 "1d-Ateco 7"
	label var fr_az_1d_at_8 "1d-Ateco 8"
	label var fr_az_1d_at_9 "1d-Ateco 9"
	label var fr_az_1d_at_10 "1d-Ateco 10"	
	label var media_dir "Av. N of Managers"
	label var media_imp "Av. N of White C. Workers"
	label var media_ope "Av. N of Blue C. Workers"
	label var media_app "Av. N of Apprentices"
	label var media_nc "Av. N of Other Workers."
	label var ret_comp "Wage Bill"
	label var ret_av "Av. Earnings"
	label var retmedmens_dir "Wage Bill - Managers"
	label var retmedmens_imp "Wage Bill - White C."
	label var retmedmens_ope "Wage Bill - Blue C."
	label var retmedmens_app "Wage Bill - Apprent."
	label var retmedmens_nc "Wage Bill - Others"	
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var stag "N of Seasonal Workers"
	label var ind "N of Perm. Workers"
	label var det "N of Temp. Workers"
	label var f "Natural Person"
	label var residenti "Residents"
	label var dip_media "Av. N of Workers"
	label var media_dir "Av. N of Managers"
	label var media_imp "Av. N of White C. Workers"
	label var media_ope "Av. N of Blue C. Workers"
	label var media_app "Av. N of Apprentices"
	label var media_nc "Av. N of Other Workers"
	label var ret_comp "Wage Bill"
	label var ret_av "Av. Earnings"	
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var adip_media "Asinh(Av. N of Workers)"
	label var dip_media "Av. N of Workers"
	label var media_dir "Av. N of Managers"
	label var media_imp "Av. N of White C. Workers"
	label var media_ope "Av. N of Blue C. Workers"
	label var media_app "Av. N of Apprentices"
	label var media_nc "Av. N of Other Workers."
	label var ret_comp "Wage Bill"
	label var ret_av "Av. Earnings"
	label var ldip_media "Log N of Employees"
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var det "N of Temp. Workers"
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var stag "N of Seasonal Workers"
	label var ind "N of Perm. Workers"
	label var det "N of Temp. Workers"
	label var ldip_media "Log(Av. N Empl)"
	label var ldip "Log(N Empl)"
	label var ldip_media "Log(Av. N Empl)"
	label var sh_ft "Share FT"
	label var sh_pt "Share PT"
	label var sh_det "Share Temp."
	label var sh_ind "Share Perm."
	label var sh_stag "Share Seasonal"
	label var sh_dir "Share Manager" 
	label var sh_ope "Share Blue C."
	label var sh_imp "Share White C."
	label var sh_app "Share Apprent."
	label var sh_nc "Share Other"
	label var n_az "N Establishments"
	label var n_imp "N Firms"
	label var ln_az "Log(N Establishments)"
	label var ln_imp "Log(N Firms)"
	label var lret_comp "Log(Wage Bill)"
	label var lret_av "Log(Av. Earnings)"
	label var birth "# Entries"
	label var death "# Exits"
	label var birth_re "# Reactivated Establ."
	label var death_temp "# Temp. Exits"
	label var death_def "# Perm. Exits"
	label var death_susp "# Suspended Eastabl."
	label var birth_ia "# Entries (Firms)"
	label var death_ia "# Exits (Firms)"
	label var birth_ia_re "# Reactivated Firms"
	label var death_ia_temp "# Temp. Exits  (Firms)"
	label var death_ia_def "# Perm. Exits (Firms)"
	label var death_ia_susp "# Suspended Firms"
	label var abirth "A(# Entries)"
	label var adeath "A(# Exits)"
	label var abirth_re "A(# React. Establ.)"
	label var adeath_temp "A(# Temp. Exits)"
	label var adeath_def "A(# Perm. Exits)"
	label var adeath_susp "A(# Susp. Eastabl.)"
	label var abirth_ia "A(# Entries) - Firms"
	label var adeath_ia "A(# Exits) - Firms"
	label var abirth_ia_re "A(# React.) - Firms"
	label var adeath_ia_temp "A(# Temp. Exits) - Firms"
	label var adeath_ia_def "A(# Perm. Exits) - Firms"
	label var adeath_ia_susp "A(# Susp.) - Firms"
	label var lresidenti "Log (Residents)"
	label var lbirth_iac "Log(Entries Cum.)"
	label var ldeath_iac "Log(Exits Cum.)"
	label var lbirth_ia_rec "Log(React. Cum)" 
	label var ldeath_ia_defc "Log(Perm. Exits Cum.)"
	label var ldeath_ia_tempc "Log(Temp. Exits Cum.)"
	label var ldeath_ia_suspc "Log(Susp. Cum)"
	label var sfirst_e "Share New Entrants"
	label var sprev_not_empl "Share Prev. Not Employed" 
	label var lfirst_ec "Log(New Entrants Cum.)"
	label var lprev_not_emplc "Log(Prev. Not Employed Cum.)" 
	label var sbirth_ia "Share Entries"
	label var sdeath_ia "Share Exists"
	label var sbirth_ia_re "Share Reactivation" 
	label var sdeath_ia_def "Share Perm. Exits"
	label var sdeath_ia_temp "Share Temp. Exists"
	label var sdeath_ia_susp "Share Susp."
	label var residenti "Residents"
	label var birth_iac "Entries Cum."
	label var death_iac "Deaths Cum."
	label var birth_ia_rec "React. Cum." 
	label var death_ia_defc "Perm. Exits Cum."
	label var death_ia_tempc "Temp. Exits Cum."
	label var death_ia_suspc "Susp. Cum."
	label var first_ec "New Entrants Cum."
	label var prev_not_emplc "Prev. Not Empl. Cum."
	label var sfirst_eM "Share Male New Entrants"
	label var sfirst_e30M "Share Male New Entrants <=30"
	label var sfirst_e3140M "Share Male New Entrants 31-40"
	label var sfirst_e4150M "Share Male New Entrants 41-50"
	label var sfirst_e51M "Share Male New Entrants >=51"
	label var first_eM "N Male New Entrants"
	label var first_e30M "N Male New Entrants <=30"
	label var first_e3140M "N Male New Entrants 31-40"
	label var first_e4150M "N Male New Entrants 41-50"
	label var first_e51M "N Male New Entrants >=51"
	label var sfirst_e30 "Share New Entrants <=30"
	label var sfirst_e3140 "Share New Entrants 31-40"
	label var sfirst_e4150 "Share New Entrants 41-50"
	label var sfirst_e51 "Share New Entrants >=51"
	label var first_e30 "N New Entrants <=30"
	label var first_e3140 "N New Entrants 31-40"
	label var first_e4150 "N New Entrants 41-50"
	label var first_e51 "N New Entrants >=51"
	label var sprev_not_emplM "Share Male Prev. Not Employed"
	label var sprev_not_empl30M "Share Male Prev. Not Employed <=30"
	label var sprev_not_empl3140M "Share Male Prev. Not Employed 31-40"
	label var sprev_not_empl4150M "Share Male Prev. Not Employed 41-50"
	label var sprev_not_empl51M "Share Male Prev. Not Employed >=51"
	label var prev_not_emplM "N Male Prev. Not Employed"
	label var prev_not_empl30M "N Male Prev. Not Employed <=30"
	label var prev_not_empl3140M "N Male Prev. Not Employed 31-40"
	label var prev_not_empl4150M "N Male Prev. Not Employed 41-50"
	label var prev_not_empl51M "N Male Prev. Not Employed >=51"
	label var sprev_not_empl30 "Share Prev. Not Employed <=30"
	label var sprev_not_empl3140 "Share Prev. Not Employed 31-40"
	label var sprev_not_empl4150 "Share Prev. Not Employed 41-50"
	label var sprev_not_empl51 "Share Prev. Not Employed >=51"
	label var prev_not_empl30 "N Prev. Not Employed <=30"
	label var prev_not_empl3140 "N Prev. Not Employed 31-40"
	label var prev_not_empl4150 "N Prev. Not Employed 41-50"
	label var prev_not_empl51 "N Prev. Not Employed >=51"
	label variable ret_p10 "10th pct Earnings"
	label variable ret_p25 "25th pct Earnings"
	label variable ret_p50 "50th pct Earnings"
	label variable ret_p75 "75th pct Earnings"
	label variable ret_p90 "90th pct Earnings"
	
	gen qMI_d=(qMI_rate==2)
	label var qMI_d "Share Above Mediam MI"
	
	foreach var of varlist ret_comp_M retmedmens_app	retmedmens_dir	retmedmens_imp	retmedmens_nc	retmedmens_ope {
	    local l`var': variable label `var'
	    gen `var'_M=`var'/1000000
		label var `var'_M "`l`var'' - Million"
	}
	
	*** Save final dataset
	if "`one_shock_overall'"=="no" & "`one_shock_per_muni'"=="no" & "`select_bal'"=="no" & `same_region'==0 & `l_window'==5 & `u_window'==9 {
		save "data/Dugato_INPS.dta", replace
	}
	
end	

*------------------------------------------------------------------------------*
*	Build Final Dataset : Political variables - L (mafia index Dugato et al.) 
*------------------------------------------------------------------------------*
						
capture program drop build_final_polvar_dL
program define build_final_polvar_dL
	syntax, one_shock_overall(string) one_shock_per_muni(string) select_bal(string) l_window(integer) ///
		u_window(integer) same_region(integer)
	
	if `same_region'!=1 & `same_region'!=0 {
		ERROR IN REGION
	}
	
	*** Globals
	global L_event_time=`l_window'-2
	global U_event_time=`u_window'+2
	
	* Define the set of dummies to be included in the regression
	
	if `l_window'==5 & `u_window'==9 {
		di "M5 P9"
		global event_study_dummies "dm6 dm5 dm4 dm3 dm2 d0 dp1 dp2 dp3 dp4 dp5 dp6 dp7 dp8 dp9 dp10"
		global event_study_dummies_T "dm6_T dm5_T dm4_T dm3_T dm2_T d0_T dp1_T dp2_T dp3_T dp4_T dp5_T dp6_T dp7_T dp8_T dp9_T dp10_T"
		global event_study_dummies_T_table "dm5_T dm4_T dm3_T dm2_T d0_T dp1_T dp2_T dp3_T dp4_T dp5_T dp6_T dp7_T dp8_T dp9_T"
		global event_study_dummies_h "dm6_h dm5_h dm4_h dm3_h dm2_h d0_h dp1_h dp2_h dp3_h dp4_h dp5_h dp6_h dp7_h dp8_h dp9_h dp10_h"
		global event_study_dummies_T_h "dm6_T_h dm5_T_h dm4_T_h dm3_T_h dm2_T_h d0_T_h dp1_T_h dp2_T_h dp3_T_h dp4_T_h dp5_T_h dp6_T_h dp7_T_h dp8_T_h dp9_T_h dp10_T_h" 
		global event_study_dummies_T_table_h "dm5_T_h dm4_T_h dm3_T_h dm2_T_h d0_T_h dp1_T_h dp2_T_h dp3_T_h dp4_T_h dp5_T_h dp6_T_h dp7_T_h dp8_T_h dp9_T_h"
	}
	
	if !((`l_window'==5 & `u_window'==9)) {
		di "ERROR SET UP EVENT TIME DUMMIES"
		ERROR

	}
	
	* Desinenze for naming files correctly
	if `same_region'==1 {
		global d ""
	
	}
	
	if `same_region'==0 {
		global d "_otherregion"
	
	}
	
	
	*** Select the shocks
	use "data\Comuni_commissariati_jan2017.dta", clear
	
	gen a=1
	rename Codicecatastaledelcomune codice_comune
	bys codice_comune: egen n_shocks=total(a)
	rename year_shock anno
	gen d0=1
	
	
	* Select only muni which have at most 1 shock in the whole 1983-2015 period
	if "`one_shock_overall'"!="yes" & "`one_shock_overall'"!="no" {
		di "ERROR option one_shock_overall"
		error
	}
	
	if "`one_shock_overall'"=="yes" {
	di "only one"
	drop if n_shocks==3 | n_shocks==2
	}

	if "`select_bal'"=="no" {
		di "Not balanced"
		
	}
	* Select balanced sample
	if "`select_bal'"!="yes" & "`select_bal'"!="no" {
		di "ERROR option select_bal"
		error
	}
	if "`select_bal'"=="yes" {
		di "SELECT BALANCED SAMPLE"
		if `l_window'<0 {
			di "ERROR: lower bound on the event time has to be entered as a positive number"
			error
		}
		
		tab anno if d0==1
		di "Lower bound event time: `l_window' AND upper bound event time: `u_window'"
		
		replace d0=0 if anno >2017-`u_window' | anno <1983+`l_window'
		drop if d0==0
		tab anno if d0==1
		}
		
	* Select only one shock per municipality
	if "`one_shock_per_muni'"!="yes" & "`one_shock_per_muni'"!="no" {
		di "ERROR option one_shock_per_muni"
		error
	}
	if "`one_shock_per_muni'"=="yes" {
		di "SELECT ONE SHOCK PER MUNI"
		
		bys codice_comune: egen n_shock_afterdrop=sum(d0)
		bys codice_comune (anno): gen order_shock_afterdrop=sum(d0) 
		bys codice_comune: egen max_shock=max(order_shock_afterdrop)
		drop if n_shock_afterdrop>1 & n_shock_afterdrop!=. & order_shock_afterdrop<max_shock
	
		tab anno if d0==1			
	}
	
	save "data/shocks_to_merge.dta", replace
	
	
	use "data\governi_elezioni_1986_2020_expanded.dta", clear
	drop if cod_catastale_comune==""
	xtset cod_catastale_comune_num anno
	rename cod_catastale_comune codice_comune
	drop counter*

	compress
	save "data/governi_elezioni_1986_2020_expanded_fixed.dta", replace

	* This file contains MI rate for all provinces
	keep sigla_provincia MI_rate donation daily_newsp
	duplicates drop
	rename sigla_provincia provincia_sede
	rename MI_rate MI_rate_v2
	rename donation donation_v2
	rename daily_newsp daily_newsp_v2
	save "data/MI_rate_province.dta", replace
	
	
	*
	use "data/MI_muni.dta", clear
	rename codice_comune codice_comune_old
	compress
	save "data/MI_muni_comune_old.dta", replace
	
	***************************************************************************

	
	use "data/dataset_base_all_shocks_only_matched_muni${d}_dugatol.dta", clear
	
	egen codice_comune_final_num=group(codice_comune_final)
	
	gen above5_temp=(pop_1991>5000 & treated==1)
	replace above5_temp=. if (pop_1991==. & treated==1) | (treated==0)
	bys strata: egen above5=mean(above5_temp)
	
	xtile qpop_1991_temp =pop_1991 if treated==1, n(2)
	bys strata: egen qpop_1991=mean(qpop_1991_temp)
	recode qpop_1991 (1=0) (2=1)
	
	
	* merge in additional variables
	gen codice_comune=codice_comune_old
	drop *first_e* *prev_not_empl* 
	
	merge m:1 codice_comune anno using "data/counts_new_entrants_vJ2021.dta"
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data\new_entrants_new_firm_1983_2020.dta"
	drop if _m==2
	drop _merge
	
	merge m:1 codice_comune anno using "data\dip_conn_1983_2020.dta"
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data/percentili_wage_1983_2020.dta"
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data/daily_wage_1983_2020.dta" 
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data/giorni_retribuiti.dta"
	drop if _merge==2
	drop _merge codice_comune
	gen giorni_dip=giorni_retribuiti/dip
	label var giorni_dip "Days Worked Per Worker"
	
	foreach var of varlist dip_conn dip_notconn dip_conn_m n_imp_conn n_imp_notconn n_imp_conn_m ret_comp_conn ret_comp_notconn ret_comp_conn_m first_e first_e30 first_e3140 first_e4150 first_e51 first_e30M first_e3140M first_e4150M first_e51M prev_not_empl prev_not_empl30 prev_not_empl3140 prev_not_empl4150 prev_not_empl51 prev_not_empl30M prev_not_empl3140M prev_not_empl4150M prev_not_empl51M dip_connt1 dip_connt2 dip_connt3 dip_connq1 dip_connq2 dip_connq3 dip_connq4 first_eI prev_notemplI wage giorni_retribuiti giorni_dip {
	    replace `var'=0 if `var'==.
	}
	
	gen cpi=.
	replace cpi=32.57902 if anno==1983
	replace cpi=36.09576 if anno==1984
	replace cpi=39.41873 if anno==1985
	replace cpi=41.7143 if anno==1986
	replace cpi=43.6946 if anno==1987
	replace cpi=45.90478 if anno==1988
	replace cpi=48.77834 if anno==1989

	replace cpi=51.92776 if anno==1990
	replace cpi=55.17325 if anno==1991
	replace cpi=58.08121 if anno==1992
	replace cpi=60.76847 if anno==1993
	replace cpi=63.23071 if anno==1994
	replace cpi=66.54111 if anno==1995
	replace cpi=69.2074 if anno==1996
	replace cpi=70.62138 if anno==1997
	replace cpi=72.00208 if anno==1998
	replace cpi=73.19981 if anno==1999

	replace cpi=75.05739 if anno==2000
	replace cpi=77.14787 if anno==2001
	replace cpi=79.0498 if anno==2002
	replace cpi=81.16246 if anno==2003
	replace cpi=82.9535 if anno==2004
	replace cpi=84.60037 if anno==2005
	replace cpi=86.36923 if anno==2006
	replace cpi=87.94956 if anno==2007
	replace cpi=90.89397 if anno==2008
	replace cpi=91.59818 if anno==2009

	replace cpi=92.99553 if anno==2010
	replace cpi=95.5814 if anno==2011
	replace cpi=98.48837 if anno==2012
	replace cpi=99.68993 if anno==2013
	replace cpi=99.93023 if anno==2014
	replace cpi=99.96899 if anno==2015
	replace cpi=99.875 if anno==2016
	replace cpi=101.1 if anno==2017
	replace cpi=102.25 if anno==2018
	replace cpi=102.875 if anno==2019
	replace cpi=102.7333 if anno==2020
	assert cpi!=.
	
	* real earngings
	foreach var of varlist ret_comp retmedmens_dir retmedmens_imp retmedmens_app retmedmens_ope retmedmens_nc retmedmens_tot retribuzione_complessiva_wd retribuzione_complessiva_co retribuzione_complessiva_l retribuzione_complessiva_l2 retribuzione_complessiva_ar ret_comp_wd ret_comp_co ret_comp_l ret_comp_l2 ret_comp_ar ret_comp_M ret_av ret_comp_conn ret_comp_notconn ret_comp_conn_m ret_av_conn ret_av_notconn ret_av_conn_m ret_p10 ret_p25 ret_p50 ret_p75 ret_p90 wage {
	    cap drop l`var'
		cap drop ln`var'
		cap drop a`var'
		replace `var'=`var'*100/cpi
	}
	
	* Winzorize at 1 and 99th pct. and generate asinh
	local var_list "residenti media_dir media_imp media_ope media_app media_nc ret_comp retmedmens_nc retmedmens_app retmedmens_ope retmedmens_imp retmedmens_dir dipendenti_full_time dipendenti_part_time stag ind det n_az n_imp dip ret_av birth death birth_re death_def death_temp death_susp birth_ia death_ia birth_ia_re death_ia_def death_ia_temp death_ia_susp dipendenti_gen dipendenti_feb dipendenti_mar dipendenti_apr dipendenti_mag dipendenti_giu dipendenti_lug dipendenti_ago dipendenti_set dipendenti_ott dipendenti_nov dipendenti_dic first_e first_e30 first_e3140 first_e4150 first_e51 first_e30M first_e3140M first_e4150M first_e51M prev_not_empl prev_not_empl30 prev_not_empl3140 prev_not_empl4150 prev_not_empl51 prev_not_empl30M prev_not_empl3140M prev_not_empl4150M prev_not_empl51M dip_conn dip_notconn dip_conn_m dip_connt1 dip_connt2 dip_connt3 dip_connq1 dip_connq2 dip_connq3 dip_connq4 n_imp_conn n_imp_notconn n_imp_conn_m ret_comp_conn ret_comp_notconn ret_comp_conn_m ret_av_conn ret_av_notconn ret_av_conn_m ldip_conn ldip_conn_m ldip_notconn ln_imp_conn ln_imp_notconn ln_imp_conn_m ldip_connt1 ldip_connt2 ldip_connt3 ldip_connq1 ldip_connq2 ldip_connq3 ldip_connq4 ret_p10 ret_p25 ret_p50 ret_p75 ret_p90 first_eI prev_notemplI wage giorni_retribuiti giorni_dip"
	foreach num of numlist 1983/2017 {
		foreach var of local var_list {
			sum `var' if anno==`num', d
			replace `var'=`r(p1)' if `var'<`r(p1)' & anno==`num'
			replace `var'=`r(p99)' if `var'>`r(p99)' & anno==`num'
		}
	}
	
	* Share of FT and PT workers 
	gen sh_ft=dipendenti_full_time/dip
	gen sh_pt=dipendenti_part_time/dip
	gen sh_det=det/dip
	gen sh_ind=ind/dip
	gen sh_stag=stag/dip
	gen sh_dir=media_dir/dip
	gen sh_ope=media_ope/dip
	gen sh_imp=media_imp/dip
	gen sh_app=media_app/dip
	gen sh_nc=media_nc/dip
	
	gen lresidenti=ln(residenti)
	
	gen codice_comune=codice_comune_old
	merge m:1 codice_comune anno using "data/governi_elezioni_1986_2020_expanded_fixed.dta"

	drop if _merge==2
	drop _merge codice_comune

	merge m:1 provincia_sede using "data/MI_rate_province.dta", gen(m1)
	assert m1!=1 
	drop if m1==2
	drop m1
	
	merge m:1 codice_comune_old using "data/MI_muni_comune_old.dta", gen(m2) keepusing(mafia_index_dugato)
	assert m2!=1
	drop if m2==2
	drop m2
	
	
	gen high_mafia=(mafia_index_dugato>27)
	
	replace MI_rate=MI_rate_v2 if MI_rate==. 
	assert MI_rate!=.
	drop MI_rate_v2
	
	replace donation=donation_v2 if donation==. 
	bys regione anno: egen donation_mean=mean(donation)
	replace donation=donation_mean if donation==.
	assert donation!=.
	drop donation_mean donation_v2
	
	replace daily_newsp=daily_newsp_v2 if daily_newsp==.  
	
	xtile qMI_rate=MI_rate, n(2)
	xtile qturnout1=turnout1 , n(3)
	replace qturnout1=999 if qturnout1==. 
	assert qturnout1!=. 
	tab qturnout1, gen(d_turn)
	bys regione anno: egen turnout1_mean=mean(turnout1)
	replace turnout1=turnout1_mean if turnout1==.
	
	replace spectrum=8 if spectrum==. 
	assert spectrum!=.
	
	gen spectrum_agg=1 if spectrum==1 | spectrum==2
	replace spectrum_agg=2 if spectrum==3
	replace spectrum_agg=3 if spectrum==4 | spectrum==5
	replace spectrum_agg=4 if spectrum==6
	replace spectrum_agg=5 if spectrum==8
	
	gen spectrum_cont=-1 if spectrum_agg==1
	replace spectrum_cont=1 if spectrum_agg==3
	replace spectrum_cont=0 if spectrum_cont==.
	
	bys regione anno: egen educ_dg_mean=mean(educ_dg)
	replace educ_dg= educ_dg_mean if educ_dg==.
	
	
	*** Merge in shocks
	gen codice_comune = codice_comune_old
	merge m:1 codice_comune d0 anno using "data/shocks_to_merge.dta",keepusing(d0)
	drop if _merge==2
	drop codice_comune
	gen b=1 if _merge==3
	bys strata: egen bb=total(b)
	assert bb==0 | bb==1
	
	drop if bb==0
	drop bb b _merge
	
	* Bin up end points
	local lower_bin=`l_window'+1
	local upper_bin=`u_window'+1
	
	foreach num of numlist `upper_bin'/34 {
		replace dp`upper_bin'=1 if dp`num'==1
	}

	foreach num of numlist `lower_bin'/34 {
		replace dm`lower_bin'=1 if dm`num'==1
	}
	
	* Balanced Sample
	gen balanced_temp=1 if d0==1
	foreach num of numlist 1/`u_window' {
		replace balanced_temp=1 if dp`num'==1
	}
	foreach num of numlist 1/`l_window' {
		replace balanced_temp=1 if dm`num'==1
	}
	
	bys codice_comune_final: egen balanced=total(balanced_temp)
	
	gen check=`u_window'+`l_window'+1
	
	gen event_time=0 if d0==1
	foreach num of numlist 1/34 {
	replace event_time=-`num' if dm`num'==1 
	replace event_time=`num' if dp`num'==1
	}
	
	* Interactions between event time dummies and treatment
	gen d0_T=d0*treated
	foreach num of numlist 1/34 {
	gen dp`num'_T= dp`num'*treated
	gen dm`num'_T= dm`num'*treated
	}	
	
	
	* Generate cumulative outcomes
	local var_list "birth_ia birth_ia_re death_ia death_ia_susp death_ia_def death_ia_temp prev_not_empl first_e"
	foreach var of local var_list {
		
		bys codice_comune_final (anno): gen `var'c=sum(`var')
		gen l`var'c=ln(`var'c)
	}
	
	* Gen shares
	local var_list "birth_ia birth_ia_re death_ia death_ia_susp death_ia_def death_ia_temp"
	foreach var of local var_list {
		gen temp=n_imp if event_time==-1
		bys codice_comune_final: egen n_imp_tm1=mean(temp)
		gen s`var'=`var'/n_imp_tm1
		drop temp n_imp_tm1
	}
	
	*Gen shares
	foreach var of varlist first_e prev_not_empl first_e30 first_e3140 first_e4150 first_e51 first_e30M first_e3140M first_e4150M first_e51M prev_not_empl30 prev_not_empl3140 prev_not_empl4150 prev_not_empl51 prev_not_empl30M prev_not_empl3140M prev_not_empl4150M prev_not_empl51M first_eI prev_notemplI {
		replace `var'=0 if `var'==.
		gen temp=dip if event_time==-1
		bys codice_comune_final: egen n_dip_tm1=mean(temp)
		gen s`var'=`var'/n_dip_tm1
		drop temp n_dip_tm1
		
		gen s2`var'=`var'/dip
	}
	
	* Weights
	gen temp=n_imp if event_time==-1
	bys codice_comune_final: egen n_imp_tm1=mean(temp)
	gen ln_imp_tm1=ln(n_imp_tm1)
		
	* Aggregate for diff-in-diff
	gen d_agg=1 if event_time>=0 & event_time!=.
	replace d_agg=0 if d_agg==.
	label var d_agg "Post"
	gen d_agg_T=d_agg*treated
	label var d_agg_T "Post*T"

	gen dip_media=(dipendenti_gen+dipendenti_feb +dipendenti_mar +dipendenti_apr+dipendenti_mag+dipendenti_giu + ///
		dipendenti_lug+dipendenti_ago+dipendenti_set+dipendenti_ott+dipendenti_nov+dipendenti_dic)/12
	gen adip_media=asinh(dip_media)
	gen aret_av=asinh(ret_av)
	gen sfirst_eM=sfirst_e30M +sfirst_e3140M +sfirst_e4150M +sfirst_e51M
	gen first_eM=first_e30M +first_e3140M +first_e4150M +first_e51M
	gen sprev_not_emplM=sprev_not_empl30M+ sprev_not_empl3140M +sprev_not_empl4150M+ sprev_not_empl51M
	gen prev_not_emplM=prev_not_empl30M+ prev_not_empl3140M +prev_not_empl4150M+ prev_not_empl51M
	
	local var_list "n_az n_imp dip ret_comp ret_av dip_media dipendenti_full_time dipendenti_part_time birth_ia death_ia ret_comp_conn ret_comp_notconn ret_comp_conn_m ret_av_conn ret_av_notconn ret_av_conn_m ret_p10 ret_p25 ret_p50 ret_p75 ret_p90 wage giorni_retribuiti giorni_dip"
	foreach var of local var_list {
		gen l`var'=log(`var')
	}	
	
	
	label var dip_media "Av. N Empl"	
	label var fr_az_1d_at_1 "1d-Ateco 1"
	label var fr_az_1d_at_2 "1d-Ateco 2"
	label var fr_az_1d_at_3 "1d-Ateco 3"
	label var fr_az_1d_at_4 "1d-Ateco 4"
	label var fr_az_1d_at_5 "1d-Ateco 5"
	label var fr_az_1d_at_6 "1d-Ateco 6"
	label var fr_az_1d_at_7 "1d-Ateco 7"
	label var fr_az_1d_at_8 "1d-Ateco 8"
	label var fr_az_1d_at_9 "1d-Ateco 9"
	label var fr_az_1d_at_10 "1d-Ateco 10"	
	label var media_dir "Av. N of Managers"
	label var media_imp "Av. N of White C. Workers"
	label var media_ope "Av. N of Blue C. Workers"
	label var media_app "Av. N of Apprentices"
	label var media_nc "Av. N of Other Workers."
	label var ret_comp "Wage Bill"
	label var ret_av "Av. Earnings"
	label var retmedmens_dir "Wage Bill - Managers"
	label var retmedmens_imp "Wage Bill - White C."
	label var retmedmens_ope "Wage Bill - Blue C."
	label var retmedmens_app "Wage Bill - Apprent."
	label var retmedmens_nc "Wage Bill - Others"	
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var stag "N of Seasonal Workers"
	label var ind "N of Perm. Workers"
	label var det "N of Temp. Workers"
	label var f "Natural Person"
	label var residenti "Residents"
	label var dip_media "Av. N of Workers"
	label var media_dir "Av. N of Managers"
	label var media_imp "Av. N of White C. Workers"
	label var media_ope "Av. N of Blue C. Workers"
	label var media_app "Av. N of Apprentices"
	label var media_nc "Av. N of Other Workers"
	label var ret_comp "Wage Bill"
	label var ret_av "Av. Earnings"	
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var adip_media "Asinh(Av. N of Workers)"
	label var dip_media "Av. N of Workers"
	label var media_dir "Av. N of Managers"
	label var media_imp "Av. N of White C. Workers"
	label var media_ope "Av. N of Blue C. Workers"
	label var media_app "Av. N of Apprentices"
	label var media_nc "Av. N of Other Workers."
	label var ret_comp "Wage Bill"
	label var ret_av "Av. Earnings"	
	label var ldip_media "Log N of Employees"
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var det "N of Temp. Workers"
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var stag "N of Seasonal Workers"
	label var ind "N of Perm. Workers"
	label var det "N of Temp. Workers"
	label var ldip_media "Log(Av. N Empl)"
	label var ldip "Log(N Empl)"
	label var ldip_media "Log(Av. N Empl)"
	label var sh_ft "Share FT"
	label var sh_pt "Share PT"
	label var sh_det "Share Temp."
	label var sh_ind "Share Perm."
	label var sh_stag "Share Seasonal"
	label var sh_dir "Share Manager" 
	label var sh_ope "Share Blue C."
	label var sh_imp "Share White C."
	label var sh_app "Share Apprent."
	label var sh_nc "Share Other"
	label var n_az "N Establishments"
	label var n_imp "N Firms"
	label var ln_az "Log(N Establishments)"
	label var ln_imp "Log(N Firms)"
	label var lret_comp "Log(Wage Bill)"
	label var lret_av "Log(Av. Earnings)"
	label var birth "# Entries"
	label var death "# Exits"
	label var birth_re "# Reactivated Establ."
	label var death_temp "# Temp. Exits"
	label var death_def "# Perm. Exits"
	label var death_susp "# Suspended Eastabl."
	label var birth_ia "# Entries (Firms)"
	label var death_ia "# Exits (Firms)"
	label var birth_ia_re "# Reactivated Firms"
	label var death_ia_temp "# Temp. Exits  (Firms)"
	label var death_ia_def "# Perm. Exits (Firms)"
	label var death_ia_susp "# Suspended Firms"
	label var abirth "A(# Entries)"
	label var adeath "A(# Exits)"
	label var abirth_re "A(# React. Establ.)"
	label var adeath_temp "A(# Temp. Exits)"
	label var adeath_def "A(# Perm. Exits)"
	label var adeath_susp "A(# Susp. Eastabl.)"
	label var abirth_ia "A(# Entries) - Firms"
	label var adeath_ia "A(# Exits) - Firms"
	label var abirth_ia_re "A(# React.) - Firms"
	label var adeath_ia_temp "A(# Temp. Exits) - Firms"
	label var adeath_ia_def "A(# Perm. Exits) - Firms"
	label var adeath_ia_susp "A(# Susp.) - Firms"
	label var lresidenti "Log (Residents)"
	label var lbirth_iac "Log(Entries Cum.)"
	label var ldeath_iac "Log(Exits Cum.)"
	label var lbirth_ia_rec "Log(React. Cum)" 
	label var ldeath_ia_defc "Log(Perm. Exits Cum.)"
	label var ldeath_ia_tempc "Log(Temp. Exits Cum.)"
	label var ldeath_ia_suspc "Log(Susp. Cum)"
	label var sfirst_e "Share New Entrants"
	label var sprev_not_empl "Share Prev. Not Employed" 
	label var lfirst_ec "Log(New Entrants Cum.)"
	label var lprev_not_emplc "Log(Prev. Not Employed Cum.)" 
	label var sbirth_ia "Share Entries"
	label var sdeath_ia "Share Exists"
	label var sbirth_ia_re "Share Reactivation" 
	label var sdeath_ia_def "Share Perm. Exits"
	label var sdeath_ia_temp "Share Temp. Exists"
	label var sdeath_ia_susp "Share Susp."
	label var residenti "Residents"
	label var birth_iac "Entries Cum."
	label var death_iac "Deaths Cum."
	label var birth_ia_rec "React. Cum." 
	label var death_ia_defc "Perm. Exits Cum."
	label var death_ia_tempc "Temp. Exits Cum."
	label var death_ia_suspc "Susp. Cum."
	label var first_ec "New Entrants Cum."
	label var prev_not_emplc "Prev. Not Empl. Cum."
	label var sfirst_eM "Share Male New Entrants"
	label var sfirst_e30M "Share Male New Entrants <=30"
	label var sfirst_e3140M "Share Male New Entrants 31-40"
	label var sfirst_e4150M "Share Male New Entrants 41-50"
	label var sfirst_e51M "Share Male New Entrants >=51"
	label var first_eM "N Male New Entrants"
	label var first_e30M "N Male New Entrants <=30"
	label var first_e3140M "N Male New Entrants 31-40"
	label var first_e4150M "N Male New Entrants 41-50"
	label var first_e51M "N Male New Entrants >=51"
	label var sfirst_e30 "Share New Entrants <=30"
	label var sfirst_e3140 "Share New Entrants 31-40"
	label var sfirst_e4150 "Share New Entrants 41-50"
	label var sfirst_e51 "Share New Entrants >=51"
	label var first_e30 "N New Entrants <=30"
	label var first_e3140 "N New Entrants 31-40"
	label var first_e4150 "N New Entrants 41-50"
	label var first_e51 "N New Entrants >=51"
	label var sprev_not_emplM "Share Male Prev. Not Employed"
	label var sprev_not_empl30M "Share Male Prev. Not Employed <=30"
	label var sprev_not_empl3140M "Share Male Prev. Not Employed 31-40"
	label var sprev_not_empl4150M "Share Male Prev. Not Employed 41-50"
	label var sprev_not_empl51M "Share Male Prev. Not Employed >=51"
	label var prev_not_emplM "N Male Prev. Not Employed"
	label var prev_not_empl30M "N Male Prev. Not Employed <=30"
	label var prev_not_empl3140M "N Male Prev. Not Employed 31-40"
	label var prev_not_empl4150M "N Male Prev. Not Employed 41-50"
	label var prev_not_empl51M "N Male Prev. Not Employed >=51"
	label var sprev_not_empl30 "Share Prev. Not Employed <=30"
	label var sprev_not_empl3140 "Share Prev. Not Employed 31-40"
	label var sprev_not_empl4150 "Share Prev. Not Employed 41-50"
	label var sprev_not_empl51 "Share Prev. Not Employed >=51"
	label var prev_not_empl30 "N Prev. Not Employed <=30"
	label var prev_not_empl3140 "N Prev. Not Employed 31-40"
	label var prev_not_empl4150 "N Prev. Not Employed 41-50"
	label var prev_not_empl51 "N Prev. Not Employed >=51"
	label variable ret_p10 "10th pct Earnings"
	label variable ret_p25 "25th pct Earnings"
	label variable ret_p50 "50th pct Earnings"
	label variable ret_p75 "75th pct Earnings"
	label variable ret_p90 "90th pct Earnings"
	
	gen qMI_d=(qMI_rate==2)
	label var qMI_d "Share Above Mediam MI"
	
	foreach var of varlist ret_comp_M retmedmens_app	retmedmens_dir	retmedmens_imp	retmedmens_nc	retmedmens_ope {
	    local l`var': variable label `var'
	    gen `var'_M=`var'/1000000
		label var `var'_M "`l`var'' - Million"
	}
	
	*** Save final dataset
	if "`one_shock_overall'"=="no" & "`one_shock_per_muni'"=="no" & "`select_bal'"=="no" & `same_region'==0 & `l_window'==5 & `u_window'==9 {
		save "data/Dugato_L_INPS.dta", replace
	}
	
end	

*------------------------------------------------------------------------------*
*	Build Final Dataset : Political variables (mafia index Calderoni) 
*------------------------------------------------------------------------------*
						
capture program drop build_final_polvar_c
program define build_final_polvar_c
	syntax, one_shock_overall(string) one_shock_per_muni(string) select_bal(string) l_window(integer) ///
		u_window(integer) same_region(integer)
	
	if `same_region'!=1 & `same_region'!=0 {
		ERROR IN REGION
	}
	
	*** Globals
	global L_event_time=`l_window'-2
	global U_event_time=`u_window'+2
	
	* Define the set of dummies to be included in the regression
	if `l_window'==5 & `u_window'==9 {
		di "M5 P9"
		global event_study_dummies "dm6 dm5 dm4 dm3 dm2 d0 dp1 dp2 dp3 dp4 dp5 dp6 dp7 dp8 dp9 dp10"
		global event_study_dummies_T "dm6_T dm5_T dm4_T dm3_T dm2_T d0_T dp1_T dp2_T dp3_T dp4_T dp5_T dp6_T dp7_T dp8_T dp9_T dp10_T"
		global event_study_dummies_T_table "dm5_T dm4_T dm3_T dm2_T d0_T dp1_T dp2_T dp3_T dp4_T dp5_T dp6_T dp7_T dp8_T dp9_T"
		global event_study_dummies_h "dm6_h dm5_h dm4_h dm3_h dm2_h d0_h dp1_h dp2_h dp3_h dp4_h dp5_h dp6_h dp7_h dp8_h dp9_h dp10_h"
		global event_study_dummies_T_h "dm6_T_h dm5_T_h dm4_T_h dm3_T_h dm2_T_h d0_T_h dp1_T_h dp2_T_h dp3_T_h dp4_T_h dp5_T_h dp6_T_h dp7_T_h dp8_T_h dp9_T_h dp10_T_h" 
		global event_study_dummies_T_table_h "dm5_T_h dm4_T_h dm3_T_h dm2_T_h d0_T_h dp1_T_h dp2_T_h dp3_T_h dp4_T_h dp5_T_h dp6_T_h dp7_T_h dp8_T_h dp9_T_h"
	}
	
	if !((`l_window'==5 & `u_window'==9)) {
		di "ERROR SET UP EVENT TIME DUMMIES"
		ERROR

	}
	
	* Desinenze for naming files correctly
	if `same_region'==1 {
		global d ""
	
	}
	
	if `same_region'==0 {
		global d "_otherregion"
	
	}
	
	
	*** Select the shocks
	use "data\Comuni_commissariati_jan2017.dta", clear
	
	gen a=1
	rename Codicecatastaledelcomune codice_comune
	bys codice_comune: egen n_shocks=total(a)
	rename year_shock anno
	gen d0=1
	
	
	* Select only muni which have at most 1 shock in the whole 1983-2015 period
	if "`one_shock_overall'"!="yes" & "`one_shock_overall'"!="no" {
		di "ERROR option one_shock_overall"
		error
	}
	
	if "`one_shock_overall'"=="yes" {
	* I drop municipalities which received more than one shock
	di "only one"
	drop if n_shocks==3 | n_shocks==2
	}
	
	if "`select_bal'"=="no" {
		di "Not balanced"
		
	}
	* Select balanced sample
	if "`select_bal'"!="yes" & "`select_bal'"!="no" {
		di "ERROR option select_bal"
		error
	}
	if "`select_bal'"=="yes" {
		di "SELECT BALANCED SAMPLE"
		if `l_window'<0 {
			di "ERROR: lower bound on the event time has to be entered as a positive number"
			error
		}
		
		tab anno if d0==1
		di "Lower bound event time: `l_window' AND upper bound event time: `u_window'"
		
		replace d0=0 if anno >2017-`u_window' | anno <1983+`l_window'
		drop if d0==0
		tab anno if d0==1
		}
		
	* Select only one shock per municipality (the last one if there are multiple ones)
	if "`one_shock_per_muni'"!="yes" & "`one_shock_per_muni'"!="no" {
		di "ERROR option one_shock_per_muni"
		error
	}
	if "`one_shock_per_muni'"=="yes" {
		di "SELECT ONE SHOCK PER MUNI"
		
		bys codice_comune: egen n_shock_afterdrop=sum(d0)
		bys codice_comune (anno): gen order_shock_afterdrop=sum(d0) 
		bys codice_comune: egen max_shock=max(order_shock_afterdrop)
		drop if n_shock_afterdrop>1 & n_shock_afterdrop!=. & order_shock_afterdrop<max_shock
	
		tab anno if d0==1			
	}
	
	save "data/shocks_to_merge.dta", replace
	
	
	use "data\governi_elezioni_1986_2020_expanded.dta", clear
	drop if cod_catastale_comune==""
	xtset cod_catastale_comune_num anno
	rename cod_catastale_comune codice_comune
	drop counter*

	compress
	save "data/governi_elezioni_1986_2020_expanded_fixed.dta", replace

	* This file contains MI rate for all provinces
	keep sigla_provincia MI_rate donation daily_newsp
	duplicates drop
	rename sigla_provincia provincia_sede
	rename MI_rate MI_rate_v2
	rename donation donation_v2
	rename daily_newsp daily_newsp_v2
	save "data/MI_rate_province.dta", replace

	
	use "data/dataset_base_all_shocks_only_matched_muni${d}_vJ2021.dta", clear
	
	egen codice_comune_final_num=group(codice_comune_final)
	
	gen above5_temp=(pop_1991>5000 & treated==1)
	replace above5_temp=. if (pop_1991==. & treated==1) | (treated==0)
	bys strata: egen above5=mean(above5_temp)
	
	xtile qpop_1991_temp =pop_1991 if treated==1, n(2)
	bys strata: egen qpop_1991=mean(qpop_1991_temp)
	recode qpop_1991 (1=0) (2=1)
	
	
	* merge in additional variables
	gen codice_comune=codice_comune_old
	drop *first_e* *prev_not_empl* 
	
	merge m:1 codice_comune anno using "data/counts_new_entrants_vJ2021.dta"
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data\new_entrants_new_firm_1983_2020.dta"
	drop if _m==2
	drop _merge
	
	merge m:1 codice_comune anno using "data\dip_conn_1983_2020.dta"
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data/percentili_wage_1983_2020.dta"
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data/daily_wage_1983_2020.dta" 
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data/giorni_retribuiti.dta"
	drop if _merge==2
	drop _merge codice_comune
	gen giorni_dip=giorni_retribuiti/dip
	label var giorni_dip "Days Worked Per Worker"
	
	
	foreach var of varlist dip_conn dip_notconn dip_conn_m n_imp_conn n_imp_notconn n_imp_conn_m ret_comp_conn ret_comp_notconn ret_comp_conn_m first_e first_e30 first_e3140 first_e4150 first_e51 first_e30M first_e3140M first_e4150M first_e51M prev_not_empl prev_not_empl30 prev_not_empl3140 prev_not_empl4150 prev_not_empl51 prev_not_empl30M prev_not_empl3140M prev_not_empl4150M prev_not_empl51M dip_connt1 dip_connt2 dip_connt3 dip_connq1 dip_connq2 dip_connq3 dip_connq4 first_eI prev_notemplI wage giorni_retribuiti giorni_dip {
	    replace `var'=0 if `var'==.
	}
	
	gen cpi=.
	replace cpi=32.57902 if anno==1983
	replace cpi=36.09576 if anno==1984
	replace cpi=39.41873 if anno==1985
	replace cpi=41.7143 if anno==1986
	replace cpi=43.6946 if anno==1987
	replace cpi=45.90478 if anno==1988
	replace cpi=48.77834 if anno==1989

	replace cpi=51.92776 if anno==1990
	replace cpi=55.17325 if anno==1991
	replace cpi=58.08121 if anno==1992
	replace cpi=60.76847 if anno==1993
	replace cpi=63.23071 if anno==1994
	replace cpi=66.54111 if anno==1995
	replace cpi=69.2074 if anno==1996
	replace cpi=70.62138 if anno==1997
	replace cpi=72.00208 if anno==1998
	replace cpi=73.19981 if anno==1999

	replace cpi=75.05739 if anno==2000
	replace cpi=77.14787 if anno==2001
	replace cpi=79.0498 if anno==2002
	replace cpi=81.16246 if anno==2003
	replace cpi=82.9535 if anno==2004
	replace cpi=84.60037 if anno==2005
	replace cpi=86.36923 if anno==2006
	replace cpi=87.94956 if anno==2007
	replace cpi=90.89397 if anno==2008
	replace cpi=91.59818 if anno==2009

	replace cpi=92.99553 if anno==2010
	replace cpi=95.5814 if anno==2011
	replace cpi=98.48837 if anno==2012
	replace cpi=99.68993 if anno==2013
	replace cpi=99.93023 if anno==2014
	replace cpi=99.96899 if anno==2015
	replace cpi=99.875 if anno==2016
	replace cpi=101.1 if anno==2017
	replace cpi=102.25 if anno==2018
	replace cpi=102.875 if anno==2019
	replace cpi=102.7333 if anno==2020
	assert cpi!=.
	
	* real earngings
	foreach var of varlist ret_comp retmedmens_dir retmedmens_imp retmedmens_app retmedmens_ope retmedmens_nc retmedmens_tot retribuzione_complessiva_wd retribuzione_complessiva_co retribuzione_complessiva_l retribuzione_complessiva_l2 retribuzione_complessiva_ar ret_comp_wd ret_comp_co ret_comp_l ret_comp_l2 ret_comp_ar ret_comp_M ret_av ret_comp_conn ret_comp_notconn ret_comp_conn_m ret_av_conn ret_av_notconn ret_av_conn_m ret_p10 ret_p25 ret_p50 ret_p75 ret_p90 wage {
	    cap drop l`var'
		cap drop ln`var'
		cap drop a`var'
		replace `var'=`var'*100/cpi
	}
	
	* Winzorize at 1 and 99th pct. and generate asinh
	local var_list "residenti media_dir media_imp media_ope media_app media_nc ret_comp retmedmens_nc retmedmens_app retmedmens_ope retmedmens_imp retmedmens_dir dipendenti_full_time dipendenti_part_time stag ind det n_az n_imp dip ret_av birth death birth_re death_def death_temp death_susp birth_ia death_ia birth_ia_re death_ia_def death_ia_temp death_ia_susp dipendenti_gen dipendenti_feb dipendenti_mar dipendenti_apr dipendenti_mag dipendenti_giu dipendenti_lug dipendenti_ago dipendenti_set dipendenti_ott dipendenti_nov dipendenti_dic first_e first_e30 first_e3140 first_e4150 first_e51 first_e30M first_e3140M first_e4150M first_e51M prev_not_empl prev_not_empl30 prev_not_empl3140 prev_not_empl4150 prev_not_empl51 prev_not_empl30M prev_not_empl3140M prev_not_empl4150M prev_not_empl51M dip_conn dip_notconn dip_conn_m dip_connt1 dip_connt2 dip_connt3 dip_connq1 dip_connq2 dip_connq3 dip_connq4 n_imp_conn n_imp_notconn n_imp_conn_m ret_comp_conn ret_comp_notconn ret_comp_conn_m ret_av_conn ret_av_notconn ret_av_conn_m ldip_conn ldip_conn_m ldip_notconn ln_imp_conn ln_imp_notconn ln_imp_conn_m ldip_connt1 ldip_connt2 ldip_connt3 ldip_connq1 ldip_connq2 ldip_connq3 ldip_connq4 ret_p10 ret_p25 ret_p50 ret_p75 ret_p90 first_eI prev_notemplI wage giorni_retribuiti giorni_dip"
	foreach num of numlist 1983/2017 {
		foreach var of local var_list {
			sum `var' if anno==`num', d
			replace `var'=`r(p1)' if `var'<`r(p1)' & anno==`num'
			replace `var'=`r(p99)' if `var'>`r(p99)' & anno==`num'
		}
	}
	
	* Share of FT and PT workers 
	gen sh_ft=dipendenti_full_time/dip
	gen sh_pt=dipendenti_part_time/dip
	gen sh_det=det/dip
	gen sh_ind=ind/dip
	gen sh_stag=stag/dip
	gen sh_dir=media_dir/dip
	gen sh_ope=media_ope/dip
	gen sh_imp=media_imp/dip
	gen sh_app=media_app/dip
	gen sh_nc=media_nc/dip
	
	gen lresidenti=ln(residenti)
	
	gen codice_comune=codice_comune_old
	merge m:1 codice_comune anno using "data/governi_elezioni_1986_2020_expanded_fixed.dta"

	drop if _merge==2
	drop _merge codice_comune

	merge m:1 provincia_sede using "data/MI_rate_province.dta", gen(m1)
	assert m1!=1 
	drop if m1==2
	drop m1

	replace MI_rate=MI_rate_v2 if MI_rate==. 
	assert MI_rate!=.
	drop MI_rate_v2
	
	replace donation=donation_v2 if donation==. 
	bys regione anno: egen donation_mean=mean(donation)
	replace donation=donation_mean if donation==.
	assert donation!=.
	drop donation_mean donation_v2
	
	replace daily_newsp=daily_newsp_v2 if daily_newsp==.  
	
	xtile qMI_rate=MI_rate, n(2)
	xtile qturnout1=turnout1 , n(3)
	replace qturnout1=999 if qturnout1==. 
	assert qturnout1!=. 
	tab qturnout1, gen(d_turn)
	bys regione anno: egen turnout1_mean=mean(turnout1)
	replace turnout1=turnout1_mean if turnout1==.
	
	replace spectrum=8 if spectrum==. 
	assert spectrum!=.
	
	gen spectrum_agg=1 if spectrum==1 | spectrum==2
	replace spectrum_agg=2 if spectrum==3
	replace spectrum_agg=3 if spectrum==4 | spectrum==5
	replace spectrum_agg=4 if spectrum==6
	replace spectrum_agg=5 if spectrum==8
	
	gen spectrum_cont=-1 if spectrum_agg==1
	replace spectrum_cont=1 if spectrum_agg==3
	replace spectrum_cont=0 if spectrum_cont==.
	
	bys regione anno: egen educ_dg_mean=mean(educ_dg)
	replace educ_dg= educ_dg_mean if educ_dg==.
	
	
	*** Merge in shocks
	gen codice_comune = codice_comune_old
	merge m:1 codice_comune d0 anno using "data/shocks_to_merge.dta",keepusing(d0)
	drop if _merge==2
	drop codice_comune
	gen b=1 if _merge==3
	bys strata: egen bb=total(b)
	assert bb==0 | bb==1
	
	drop if bb==0
	drop bb b _merge
	
	* Bin up end points
	local lower_bin=`l_window'+1
	local upper_bin=`u_window'+1
	
	foreach num of numlist `upper_bin'/34 {
		replace dp`upper_bin'=1 if dp`num'==1
	}

	foreach num of numlist `lower_bin'/34 {
		replace dm`lower_bin'=1 if dm`num'==1
	}
	
	* Balanced Sample
	gen balanced_temp=1 if d0==1
	foreach num of numlist 1/`u_window' {
		replace balanced_temp=1 if dp`num'==1
	}
	foreach num of numlist 1/`l_window' {
		replace balanced_temp=1 if dm`num'==1
	}
	
	bys codice_comune_final: egen balanced=total(balanced_temp)
	
	gen check=`u_window'+`l_window'+1
	
	gen event_time=0 if d0==1
	foreach num of numlist 1/34 {
	replace event_time=-`num' if dm`num'==1 
	replace event_time=`num' if dp`num'==1
	}
	
	* Interactions between event time dummies and treatment
	gen d0_T=d0*treated
	foreach num of numlist 1/34 {
	gen dp`num'_T= dp`num'*treated
	gen dm`num'_T= dm`num'*treated
	}	
	
	
	* Generate cumulative outcomes
	local var_list "birth_ia birth_ia_re death_ia death_ia_susp death_ia_def death_ia_temp prev_not_empl first_e"
	foreach var of local var_list {
		
		bys codice_comune_final (anno): gen `var'c=sum(`var')
		gen l`var'c=ln(`var'c)
	}
	
	* Gen shares
	local var_list "birth_ia birth_ia_re death_ia death_ia_susp death_ia_def death_ia_temp"
	foreach var of local var_list {
		gen temp=n_imp if event_time==-1
		bys codice_comune_final: egen n_imp_tm1=mean(temp)
		gen s`var'=`var'/n_imp_tm1
		drop temp n_imp_tm1
	}
	
	*Gen shares
	foreach var of varlist first_e prev_not_empl first_e30 first_e3140 first_e4150 first_e51 first_e30M first_e3140M first_e4150M first_e51M prev_not_empl30 prev_not_empl3140 prev_not_empl4150 prev_not_empl51 prev_not_empl30M prev_not_empl3140M prev_not_empl4150M prev_not_empl51M first_eI prev_notemplI {
		replace `var'=0 if `var'==.
		gen temp=dip if event_time==-1
		bys codice_comune_final: egen n_dip_tm1=mean(temp)
		gen s`var'=`var'/n_dip_tm1
		drop temp n_dip_tm1
		
		gen s2`var'=`var'/dip
	}
	
	* Weights
	gen temp=n_imp if event_time==-1
	bys codice_comune_final: egen n_imp_tm1=mean(temp)
	gen ln_imp_tm1=ln(n_imp_tm1)
		
	* Aggregate for diff-in-diff
	gen d_agg=1 if event_time>=0 & event_time!=.
	replace d_agg=0 if d_agg==.
	label var d_agg "Post"
	gen d_agg_T=d_agg*treated
	label var d_agg_T "Post*T"

	gen dip_media=(dipendenti_gen+dipendenti_feb +dipendenti_mar +dipendenti_apr+dipendenti_mag+dipendenti_giu + ///
		dipendenti_lug+dipendenti_ago+dipendenti_set+dipendenti_ott+dipendenti_nov+dipendenti_dic)/12
	gen adip_media=asinh(dip_media)
	gen aret_av=asinh(ret_av)
	gen sfirst_eM=sfirst_e30M +sfirst_e3140M +sfirst_e4150M +sfirst_e51M
	gen first_eM=first_e30M +first_e3140M +first_e4150M +first_e51M
	gen sprev_not_emplM=sprev_not_empl30M+ sprev_not_empl3140M +sprev_not_empl4150M+ sprev_not_empl51M
	gen prev_not_emplM=prev_not_empl30M+ prev_not_empl3140M +prev_not_empl4150M+ prev_not_empl51M
	
	local var_list "n_az n_imp dip ret_comp ret_av dip_media dipendenti_full_time dipendenti_part_time birth_ia death_ia ret_comp_conn ret_comp_notconn ret_comp_conn_m ret_av_conn ret_av_notconn ret_av_conn_m ret_p10 ret_p25 ret_p50 ret_p75 ret_p90 wage giorni_retribuiti giorni_dip"
	foreach var of local var_list {
		gen l`var'=log(`var')
	}	
	
	label var dip_media "Av. N Empl"	
	label var fr_az_1d_at_1 "1d-Ateco 1"
	label var fr_az_1d_at_2 "1d-Ateco 2"
	label var fr_az_1d_at_3 "1d-Ateco 3"
	label var fr_az_1d_at_4 "1d-Ateco 4"
	label var fr_az_1d_at_5 "1d-Ateco 5"
	label var fr_az_1d_at_6 "1d-Ateco 6"
	label var fr_az_1d_at_7 "1d-Ateco 7"
	label var fr_az_1d_at_8 "1d-Ateco 8"
	label var fr_az_1d_at_9 "1d-Ateco 9"
	label var fr_az_1d_at_10 "1d-Ateco 10"	
	label var media_dir "Av. N of Managers"
	label var media_imp "Av. N of White C. Workers"
	label var media_ope "Av. N of Blue C. Workers"
	label var media_app "Av. N of Apprentices"
	label var media_nc "Av. N of Other Workers."
	label var ret_comp "Wage Bill"
	label var ret_av "Av. Earnings"
	label var retmedmens_dir "Wage Bill - Managers"
	label var retmedmens_imp "Wage Bill - White C."
	label var retmedmens_ope "Wage Bill - Blue C."
	label var retmedmens_app "Wage Bill - Apprent."
	label var retmedmens_nc "Wage Bill - Others"	
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var stag "N of Seasonal Workers"
	label var ind "N of Perm. Workers"
	label var det "N of Temp. Workers"
	label var f "Natural Person"
	label var residenti "Residents"
	label var dip_media "Av. N of Workers"
	label var media_dir "Av. N of Managers"
	label var media_imp "Av. N of White C. Workers"
	label var media_ope "Av. N of Blue C. Workers"
	label var media_app "Av. N of Apprentices"
	label var media_nc "Av. N of Other Workers"
	label var ret_comp "Wage Bill"
	label var ret_av "Av. Earnings"	
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var adip_media "Asinh(Av. N of Workers)"
	label var dip_media "Av. N of Workers"
	label var media_dir "Av. N of Managers"
	label var media_imp "Av. N of White C. Workers"
	label var media_ope "Av. N of Blue C. Workers"
	label var media_app "Av. N of Apprentices"
	label var media_nc "Av. N of Other Workers."
	label var ret_comp "Wage Bill"
	label var ret_av "Av. Earnings"	
	label var ldip_media "Log N of Employees"
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var det "N of Temp. Workers"
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var stag "N of Seasonal Workers"
	label var ind "N of Perm. Workers"
	label var det "N of Temp. Workers"
	label var ldip_media "Log(Av. N Empl)"
	label var ldip "Log(N Empl)"
	label var ldip_media "Log(Av. N Empl)"
	label var sh_ft "Share FT"
	label var sh_pt "Share PT"
	label var sh_det "Share Temp."
	label var sh_ind "Share Perm."
	label var sh_stag "Share Seasonal"
	label var sh_dir "Share Manager" 
	label var sh_ope "Share Blue C."
	label var sh_imp "Share White C."
	label var sh_app "Share Apprent."
	label var sh_nc "Share Other"
	label var n_az "N Establishments"
	label var n_imp "N Firms"
	label var ln_az "Log(N Establishments)"
	label var ln_imp "Log(N Firms)"
	label var lret_comp "Log(Wage Bill)"
	label var lret_av "Log(Av. Earnings)"
	label var birth "# Entries"
	label var death "# Exits"
	label var birth_re "# Reactivated Establ."
	label var death_temp "# Temp. Exits"
	label var death_def "# Perm. Exits"
	label var death_susp "# Suspended Eastabl."
	label var birth_ia "# Entries (Firms)"
	label var death_ia "# Exits (Firms)"
	label var birth_ia_re "# Reactivated Firms"
	label var death_ia_temp "# Temp. Exits  (Firms)"
	label var death_ia_def "# Perm. Exits (Firms)"
	label var death_ia_susp "# Suspended Firms"
	label var abirth "A(# Entries)"
	label var adeath "A(# Exits)"
	label var abirth_re "A(# React. Establ.)"
	label var adeath_temp "A(# Temp. Exits)"
	label var adeath_def "A(# Perm. Exits)"
	label var adeath_susp "A(# Susp. Eastabl.)"
	label var abirth_ia "A(# Entries) - Firms"
	label var adeath_ia "A(# Exits) - Firms"
	label var abirth_ia_re "A(# React.) - Firms"
	label var adeath_ia_temp "A(# Temp. Exits) - Firms"
	label var adeath_ia_def "A(# Perm. Exits) - Firms"
	label var adeath_ia_susp "A(# Susp.) - Firms"
	label var lresidenti "Log (Residents)"
	label var lbirth_iac "Log(Entries Cum.)"
	label var ldeath_iac "Log(Exits Cum.)"
	label var lbirth_ia_rec "Log(React. Cum)" 
	label var ldeath_ia_defc "Log(Perm. Exits Cum.)"
	label var ldeath_ia_tempc "Log(Temp. Exits Cum.)"
	label var ldeath_ia_suspc "Log(Susp. Cum)"
	label var sfirst_e "Share New Entrants"
	label var sprev_not_empl "Share Prev. Not Employed" 
	label var lfirst_ec "Log(New Entrants Cum.)"
	label var lprev_not_emplc "Log(Prev. Not Employed Cum.)" 
	label var sbirth_ia "Share Entries"
	label var sdeath_ia "Share Exists"
	label var sbirth_ia_re "Share Reactivation" 
	label var sdeath_ia_def "Share Perm. Exits"
	label var sdeath_ia_temp "Share Temp. Exists"
	label var sdeath_ia_susp "Share Susp."
	label var residenti "Residents"
	label var birth_iac "Entries Cum."
	label var death_iac "Deaths Cum."
	label var birth_ia_rec "React. Cum." 
	label var death_ia_defc "Perm. Exits Cum."
	label var death_ia_tempc "Temp. Exits Cum."
	label var death_ia_suspc "Susp. Cum."
	label var first_ec "New Entrants Cum."
	label var prev_not_emplc "Prev. Not Empl. Cum."
	label var sfirst_eM "Share Male New Entrants"
	label var sfirst_e30M "Share Male New Entrants <=30"
	label var sfirst_e3140M "Share Male New Entrants 31-40"
	label var sfirst_e4150M "Share Male New Entrants 41-50"
	label var sfirst_e51M "Share Male New Entrants >=51"
	label var first_eM "N Male New Entrants"
	label var first_e30M "N Male New Entrants <=30"
	label var first_e3140M "N Male New Entrants 31-40"
	label var first_e4150M "N Male New Entrants 41-50"
	label var first_e51M "N Male New Entrants >=51"
	label var sfirst_e30 "Share New Entrants <=30"
	label var sfirst_e3140 "Share New Entrants 31-40"
	label var sfirst_e4150 "Share New Entrants 41-50"
	label var sfirst_e51 "Share New Entrants >=51"
	label var first_e30 "N New Entrants <=30"
	label var first_e3140 "N New Entrants 31-40"
	label var first_e4150 "N New Entrants 41-50"
	label var first_e51 "N New Entrants >=51"
	label var sprev_not_emplM "Share Male Prev. Not Employed"
	label var sprev_not_empl30M "Share Male Prev. Not Employed <=30"
	label var sprev_not_empl3140M "Share Male Prev. Not Employed 31-40"
	label var sprev_not_empl4150M "Share Male Prev. Not Employed 41-50"
	label var sprev_not_empl51M "Share Male Prev. Not Employed >=51"
	label var prev_not_emplM "N Male Prev. Not Employed"
	label var prev_not_empl30M "N Male Prev. Not Employed <=30"
	label var prev_not_empl3140M "N Male Prev. Not Employed 31-40"
	label var prev_not_empl4150M "N Male Prev. Not Employed 41-50"
	label var prev_not_empl51M "N Male Prev. Not Employed >=51"
	label var sprev_not_empl30 "Share Prev. Not Employed <=30"
	label var sprev_not_empl3140 "Share Prev. Not Employed 31-40"
	label var sprev_not_empl4150 "Share Prev. Not Employed 41-50"
	label var sprev_not_empl51 "Share Prev. Not Employed >=51"
	label var prev_not_empl30 "N Prev. Not Employed <=30"
	label var prev_not_empl3140 "N Prev. Not Employed 31-40"
	label var prev_not_empl4150 "N Prev. Not Employed 41-50"
	label var prev_not_empl51 "N Prev. Not Employed >=51"
	label variable ret_p10 "10th pct Earnings"
	label variable ret_p25 "25th pct Earnings"
	label variable ret_p50 "50th pct Earnings"
	label variable ret_p75 "75th pct Earnings"
	label variable ret_p90 "90th pct Earnings"
	
	gen qMI_d=(qMI_rate==2)
	label var qMI_d "Share Above Mediam MI"
	
	foreach var of varlist ret_comp_M retmedmens_app	retmedmens_dir	retmedmens_imp	retmedmens_nc	retmedmens_ope {
	    local l`var': variable label `var'
	    gen `var'_M=`var'/1000000
		label var `var'_M "`l`var'' - Million"
	}

*** Save final dataset
	if "`one_shock_overall'"=="no" & "`one_shock_per_muni'"=="no" & "`select_bal'"=="no" & `same_region'==0 & `l_window'==5 & `u_window'==9 {
		save "data/Calderoni_INPS.dta", replace
	}
	
end	

*------------------------------------------------------------------------------*
*	Build Final Dataset : Political variables (mafia index Uni ME) 
*------------------------------------------------------------------------------*
						
capture program drop build_final_polvar_u
program define build_final_polvar_u
	syntax, one_shock_overall(string) one_shock_per_muni(string) select_bal(string) l_window(integer) ///
		u_window(integer) same_region(integer)
	
	if `same_region'!=1 & `same_region'!=0 {
		ERROR IN REGION
	}
	
	*** Globals
	global L_event_time=`l_window'-2
	global U_event_time=`u_window'+2
	
	* Define the set of dummies to be included in the regression
	if `l_window'==5 & `u_window'==9 {
		di "M5 P9"
		global event_study_dummies "dm6 dm5 dm4 dm3 dm2 d0 dp1 dp2 dp3 dp4 dp5 dp6 dp7 dp8 dp9 dp10"
		global event_study_dummies_T "dm6_T dm5_T dm4_T dm3_T dm2_T d0_T dp1_T dp2_T dp3_T dp4_T dp5_T dp6_T dp7_T dp8_T dp9_T dp10_T"
		global event_study_dummies_T_table "dm5_T dm4_T dm3_T dm2_T d0_T dp1_T dp2_T dp3_T dp4_T dp5_T dp6_T dp7_T dp8_T dp9_T"
		global event_study_dummies_h "dm6_h dm5_h dm4_h dm3_h dm2_h d0_h dp1_h dp2_h dp3_h dp4_h dp5_h dp6_h dp7_h dp8_h dp9_h dp10_h"
		global event_study_dummies_T_h "dm6_T_h dm5_T_h dm4_T_h dm3_T_h dm2_T_h d0_T_h dp1_T_h dp2_T_h dp3_T_h dp4_T_h dp5_T_h dp6_T_h dp7_T_h dp8_T_h dp9_T_h dp10_T_h" 
		global event_study_dummies_T_table_h "dm5_T_h dm4_T_h dm3_T_h dm2_T_h d0_T_h dp1_T_h dp2_T_h dp3_T_h dp4_T_h dp5_T_h dp6_T_h dp7_T_h dp8_T_h dp9_T_h"
	}
	
	if !((`l_window'==5 & `u_window'==9)) {
		di "ERROR SET UP EVENT TIME DUMMIES"
		ERROR

	}
	
	* Desinenze for naming files correctly
	if `same_region'==1 {
		global d ""
	
	}
	
	if `same_region'==0 {
		global d "_otherregion"
	
	}
	
	
	*** Select the shocks
	use "data\Comuni_commissariati_jan2017.dta", clear
	
	gen a=1
	rename Codicecatastaledelcomune codice_comune
	bys codice_comune: egen n_shocks=total(a)
	rename year_shock anno
	gen d0=1
	
	
	* Select only muni which have at most 1 shock in the whole 1983-2015 period
	if "`one_shock_overall'"!="yes" & "`one_shock_overall'"!="no" {
		di "ERROR option one_shock_overall"
		error
	}
	
	if "`one_shock_overall'"=="yes" {
	* I drop municipalities which received more than one shock
	di "only one"
	drop if n_shocks==3 | n_shocks==2
	}
	
	if "`select_bal'"=="no" {
		di "Not balanced"
		
	}
	* Select balanced sample
	if "`select_bal'"!="yes" & "`select_bal'"!="no" {
		di "ERROR option select_bal"
		error
	}
	if "`select_bal'"=="yes" {
		di "SELECT BALANCED SAMPLE"
		if `l_window'<0 {
			di "ERROR: lower bound on the event time has to be entered as a positive number"
			error
		}
		
		tab anno if d0==1
		di "Lower bound event time: `l_window' AND upper bound event time: `u_window'"
		
		replace d0=0 if anno >2017-`u_window' | anno <1983+`l_window'
		drop if d0==0
		tab anno if d0==1
		}
		
	* Select only one shock per municipality (the last one if there are multiple ones)
	if "`one_shock_per_muni'"!="yes" & "`one_shock_per_muni'"!="no" {
		di "ERROR option one_shock_per_muni"
		error
	}
	if "`one_shock_per_muni'"=="yes" {
		di "SELECT ONE SHOCK PER MUNI"
		
		bys codice_comune: egen n_shock_afterdrop=sum(d0)
		bys codice_comune (anno): gen order_shock_afterdrop=sum(d0) 
		bys codice_comune: egen max_shock=max(order_shock_afterdrop)
		drop if n_shock_afterdrop>1 & n_shock_afterdrop!=. & order_shock_afterdrop<max_shock
	
		tab anno if d0==1			
	}
	
	save "data/shocks_to_merge.dta", replace
	
	
	use "data\governi_elezioni_1986_2020_expanded.dta", clear
	drop if cod_catastale_comune==""
	xtset cod_catastale_comune_num anno
	rename cod_catastale_comune codice_comune
	drop counter*

	compress
	save "data/governi_elezioni_1986_2020_expanded_fixed.dta", replace

	* This file contains MI rate for all provinces
	keep sigla_provincia MI_rate donation daily_newsp
	duplicates drop
	rename sigla_provincia provincia_sede
	rename MI_rate MI_rate_v2
	rename donation donation_v2
	rename daily_newsp daily_newsp_v2
	save "data/MI_rate_province.dta", replace
	
	
	*
	use "data/MI_muni.dta", clear
	rename codice_comune codice_comune_old
	compress
	save "data/MI_muni_comune_old.dta", replace
	
	
	use "data/dataset_base_all_shocks_only_matched_muni${d}_accardo_v2.dta", clear
	
	egen codice_comune_final_num=group(codice_comune_final)
	
	gen above5_temp=(pop_1991>5000 & treated==1)
	replace above5_temp=. if (pop_1991==. & treated==1) | (treated==0)
	bys strata: egen above5=mean(above5_temp)
	
	xtile qpop_1991_temp =pop_1991 if treated==1, n(2)
	bys strata: egen qpop_1991=mean(qpop_1991_temp)
	recode qpop_1991 (1=0) (2=1)
	
	
	* merge in additional variables
	gen codice_comune=codice_comune_old
	drop *first_e* *prev_not_empl* 
	
	merge m:1 codice_comune anno using "data/counts_new_entrants_vJ2021.dta"
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data\new_entrants_new_firm_1983_2020.dta"
	drop if _m==2
	drop _merge
	
	merge m:1 codice_comune anno using "data\dip_conn_1983_2020.dta"
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data/percentili_wage_1983_2020.dta"
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data/daily_wage_1983_2020.dta" 
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data/giorni_retribuiti.dta"
	drop if _merge==2
	drop _merge codice_comune
	gen giorni_dip=giorni_retribuiti/dip
	label var giorni_dip "Days Worked Per Worker"
	
	foreach var of varlist dip_conn dip_notconn dip_conn_m n_imp_conn n_imp_notconn n_imp_conn_m ret_comp_conn ret_comp_notconn ret_comp_conn_m first_e first_e30 first_e3140 first_e4150 first_e51 first_e30M first_e3140M first_e4150M first_e51M prev_not_empl prev_not_empl30 prev_not_empl3140 prev_not_empl4150 prev_not_empl51 prev_not_empl30M prev_not_empl3140M prev_not_empl4150M prev_not_empl51M dip_connt1 dip_connt2 dip_connt3 dip_connq1 dip_connq2 dip_connq3 dip_connq4 first_eI prev_notemplI wage giorni_retribuiti giorni_dip {
	    replace `var'=0 if `var'==.
	}
	
	gen cpi=.
	replace cpi=32.57902 if anno==1983
	replace cpi=36.09576 if anno==1984
	replace cpi=39.41873 if anno==1985
	replace cpi=41.7143 if anno==1986
	replace cpi=43.6946 if anno==1987
	replace cpi=45.90478 if anno==1988
	replace cpi=48.77834 if anno==1989

	replace cpi=51.92776 if anno==1990
	replace cpi=55.17325 if anno==1991
	replace cpi=58.08121 if anno==1992
	replace cpi=60.76847 if anno==1993
	replace cpi=63.23071 if anno==1994
	replace cpi=66.54111 if anno==1995
	replace cpi=69.2074 if anno==1996
	replace cpi=70.62138 if anno==1997
	replace cpi=72.00208 if anno==1998
	replace cpi=73.19981 if anno==1999

	replace cpi=75.05739 if anno==2000
	replace cpi=77.14787 if anno==2001
	replace cpi=79.0498 if anno==2002
	replace cpi=81.16246 if anno==2003
	replace cpi=82.9535 if anno==2004
	replace cpi=84.60037 if anno==2005
	replace cpi=86.36923 if anno==2006
	replace cpi=87.94956 if anno==2007
	replace cpi=90.89397 if anno==2008
	replace cpi=91.59818 if anno==2009

	replace cpi=92.99553 if anno==2010
	replace cpi=95.5814 if anno==2011
	replace cpi=98.48837 if anno==2012
	replace cpi=99.68993 if anno==2013
	replace cpi=99.93023 if anno==2014
	replace cpi=99.96899 if anno==2015
	replace cpi=99.875 if anno==2016
	replace cpi=101.1 if anno==2017
	replace cpi=102.25 if anno==2018
	replace cpi=102.875 if anno==2019
	replace cpi=102.7333 if anno==2020
	assert cpi!=.
	
	* real earngings
	foreach var of varlist ret_comp retmedmens_dir retmedmens_imp retmedmens_app retmedmens_ope retmedmens_nc retmedmens_tot retribuzione_complessiva_wd retribuzione_complessiva_co retribuzione_complessiva_l retribuzione_complessiva_l2 retribuzione_complessiva_ar ret_comp_wd ret_comp_co ret_comp_l ret_comp_l2 ret_comp_ar ret_comp_M ret_av ret_comp_conn ret_comp_notconn ret_comp_conn_m ret_av_conn ret_av_notconn ret_av_conn_m ret_p10 ret_p25 ret_p50 ret_p75 ret_p90 wage {
	    cap drop l`var'
		cap drop ln`var'
		cap drop a`var'
		replace `var'=`var'*100/cpi
	}
	
	* Winzorize at 1 and 99th pct. and generate asinh
	local var_list "residenti media_dir media_imp media_ope media_app media_nc ret_comp retmedmens_nc retmedmens_app retmedmens_ope retmedmens_imp retmedmens_dir dipendenti_full_time dipendenti_part_time stag ind det n_az n_imp dip ret_av birth death birth_re death_def death_temp death_susp birth_ia death_ia birth_ia_re death_ia_def death_ia_temp death_ia_susp dipendenti_gen dipendenti_feb dipendenti_mar dipendenti_apr dipendenti_mag dipendenti_giu dipendenti_lug dipendenti_ago dipendenti_set dipendenti_ott dipendenti_nov dipendenti_dic first_e first_e30 first_e3140 first_e4150 first_e51 first_e30M first_e3140M first_e4150M first_e51M prev_not_empl prev_not_empl30 prev_not_empl3140 prev_not_empl4150 prev_not_empl51 prev_not_empl30M prev_not_empl3140M prev_not_empl4150M prev_not_empl51M dip_conn dip_notconn dip_conn_m dip_connt1 dip_connt2 dip_connt3 dip_connq1 dip_connq2 dip_connq3 dip_connq4 n_imp_conn n_imp_notconn n_imp_conn_m ret_comp_conn ret_comp_notconn ret_comp_conn_m ret_av_conn ret_av_notconn ret_av_conn_m ldip_conn ldip_conn_m ldip_notconn ln_imp_conn ln_imp_notconn ln_imp_conn_m ldip_connt1 ldip_connt2 ldip_connt3 ldip_connq1 ldip_connq2 ldip_connq3 ldip_connq4 ret_p10 ret_p25 ret_p50 ret_p75 ret_p90 first_eI prev_notemplI wage giorni_retribuiti giorni_dip"
	foreach num of numlist 1983/2017 {
		foreach var of local var_list {
			sum `var' if anno==`num', d
			replace `var'=`r(p1)' if `var'<`r(p1)' & anno==`num'
			replace `var'=`r(p99)' if `var'>`r(p99)' & anno==`num'
		}
	}
	
	* Share of FT and PT workers 
	gen sh_ft=dipendenti_full_time/dip
	gen sh_pt=dipendenti_part_time/dip
	gen sh_det=det/dip
	gen sh_ind=ind/dip
	gen sh_stag=stag/dip
	gen sh_dir=media_dir/dip
	gen sh_ope=media_ope/dip
	gen sh_imp=media_imp/dip
	gen sh_app=media_app/dip
	gen sh_nc=media_nc/dip
	
	gen lresidenti=ln(residenti)
	
	gen codice_comune=codice_comune_old
	merge m:1 codice_comune anno using "data/governi_elezioni_1986_2020_expanded_fixed.dta"

	drop if _merge==2
	drop _merge codice_comune

	merge m:1 provincia_sede using "data/MI_rate_province.dta", gen(m1)
	assert m1!=1 
	drop if m1==2
	drop m1
	
	merge m:1 codice_comune_old using "data/MI_muni_comune_old.dta", gen(m2) keepusing(mafia_index_dugato)
	assert m2!=1
	drop if m2==2
	drop m2
	
	rename codice_comune_old codice_comune
	merge m:1 codice_comune using "data/Accardo_muni.dta", gen(m3) 
	drop if m3==2 
	drop m3
	
	rename codice_comune codice_comune_old
	
	gen high_mafia=(mafia_index_dugato>27)
	
	replace MI_rate=MI_rate_v2 if MI_rate==. 
	assert MI_rate!=.
	drop MI_rate_v2
	
	replace donation=donation_v2 if donation==. 
	bys regione anno: egen donation_mean=mean(donation)
	replace donation=donation_mean if donation==.
	assert donation!=.
	drop donation_mean donation_v2
	
	replace daily_newsp=daily_newsp_v2 if daily_newsp==.  
	
	xtile qMI_rate=MI_rate, n(2)
	xtile qturnout1=turnout1 , n(3)
	replace qturnout1=999 if qturnout1==. 
	assert qturnout1!=. 
	tab qturnout1, gen(d_turn)
	bys regione anno: egen turnout1_mean=mean(turnout1)
	replace turnout1=turnout1_mean if turnout1==.
	
	replace spectrum=8 if spectrum==. 
	assert spectrum!=.
	
	gen spectrum_agg=1 if spectrum==1 | spectrum==2
	replace spectrum_agg=2 if spectrum==3
	replace spectrum_agg=3 if spectrum==4 | spectrum==5
	replace spectrum_agg=4 if spectrum==6
	replace spectrum_agg=5 if spectrum==8
	
	gen spectrum_cont=-1 if spectrum_agg==1
	replace spectrum_cont=1 if spectrum_agg==3
	replace spectrum_cont=0 if spectrum_cont==.
	
	bys regione anno: egen educ_dg_mean=mean(educ_dg)
	replace educ_dg= educ_dg_mean if educ_dg==.
	
	replace mafia_unime=0 if mafia_unime==.
	replace mafia_cgc=0 if mafia_cgc==.
	gen mafia_acc=(mafia_unime==1 | mafia_cgc==1)
	
	*** Merge in shocks
	gen codice_comune = codice_comune_old
	merge m:1 codice_comune d0 anno using "data/shocks_to_merge.dta",keepusing(d0)
	drop if _merge==2
	drop codice_comune
	gen b=1 if _merge==3
	bys strata: egen bb=total(b)
	assert bb==0 | bb==1
	
	drop if bb==0
	drop bb b _merge
	
	* Bin up end points
	local lower_bin=`l_window'+1
	local upper_bin=`u_window'+1
	
	foreach num of numlist `upper_bin'/34 {
		replace dp`upper_bin'=1 if dp`num'==1
	}

	foreach num of numlist `lower_bin'/34 {
		replace dm`lower_bin'=1 if dm`num'==1
	}
	
	* Balanced Sample
	gen balanced_temp=1 if d0==1
	foreach num of numlist 1/`u_window' {
		replace balanced_temp=1 if dp`num'==1
	}
	foreach num of numlist 1/`l_window' {
		replace balanced_temp=1 if dm`num'==1
	}
	
	bys codice_comune_final: egen balanced=total(balanced_temp)
	
	gen check=`u_window'+`l_window'+1
	
	gen event_time=0 if d0==1
	foreach num of numlist 1/34 {
	replace event_time=-`num' if dm`num'==1 
	replace event_time=`num' if dp`num'==1
	}
	
	* Interactions between event time dummies and treatment
	gen d0_T=d0*treated
	foreach num of numlist 1/34 {
	gen dp`num'_T= dp`num'*treated
	gen dm`num'_T= dm`num'*treated
	}	
	
	
	* Generate cumulative outcomes
	local var_list "birth_ia birth_ia_re death_ia death_ia_susp death_ia_def death_ia_temp prev_not_empl first_e"
	foreach var of local var_list {
		
		bys codice_comune_final (anno): gen `var'c=sum(`var')
		gen l`var'c=ln(`var'c)
	}
	
	* Gen shares
	local var_list "birth_ia birth_ia_re death_ia death_ia_susp death_ia_def death_ia_temp"
	foreach var of local var_list {
		gen temp=n_imp if event_time==-1
		bys codice_comune_final: egen n_imp_tm1=mean(temp)
		gen s`var'=`var'/n_imp_tm1
		drop temp n_imp_tm1
	}
	
	*Gen shares
	foreach var of varlist first_e prev_not_empl first_e30 first_e3140 first_e4150 first_e51 first_e30M first_e3140M first_e4150M first_e51M prev_not_empl30 prev_not_empl3140 prev_not_empl4150 prev_not_empl51 prev_not_empl30M prev_not_empl3140M prev_not_empl4150M prev_not_empl51M first_eI prev_notemplI {
		replace `var'=0 if `var'==.
		gen temp=dip if event_time==-1
		bys codice_comune_final: egen n_dip_tm1=mean(temp)
		gen s`var'=`var'/n_dip_tm1
		drop temp n_dip_tm1
		
		gen s2`var'=`var'/dip
	}
	
	* Weights
	gen temp=n_imp if event_time==-1
	bys codice_comune_final: egen n_imp_tm1=mean(temp)
	gen ln_imp_tm1=ln(n_imp_tm1)
		
	* Aggregate for diff-in-diff
	gen d_agg=1 if event_time>=0 & event_time!=.
	replace d_agg=0 if d_agg==.
	label var d_agg "Post"
	gen d_agg_T=d_agg*treated
	label var d_agg_T "Post*T"

	gen dip_media=(dipendenti_gen+dipendenti_feb +dipendenti_mar +dipendenti_apr+dipendenti_mag+dipendenti_giu + ///
		dipendenti_lug+dipendenti_ago+dipendenti_set+dipendenti_ott+dipendenti_nov+dipendenti_dic)/12
	gen adip_media=asinh(dip_media)
	gen aret_av=asinh(ret_av)
	gen sfirst_eM=sfirst_e30M +sfirst_e3140M +sfirst_e4150M +sfirst_e51M
	gen first_eM=first_e30M +first_e3140M +first_e4150M +first_e51M
	gen sprev_not_emplM=sprev_not_empl30M+ sprev_not_empl3140M +sprev_not_empl4150M+ sprev_not_empl51M
	gen prev_not_emplM=prev_not_empl30M+ prev_not_empl3140M +prev_not_empl4150M+ prev_not_empl51M
	
	local var_list "n_az n_imp dip ret_comp ret_av dip_media dipendenti_full_time dipendenti_part_time birth_ia death_ia ret_comp_conn ret_comp_notconn ret_comp_conn_m ret_av_conn ret_av_notconn ret_av_conn_m ret_p10 ret_p25 ret_p50 ret_p75 ret_p90 wage giorni_retribuiti giorni_dip"
	foreach var of local var_list {
		gen l`var'=log(`var')
	}	
	
	label var dip_media "Av. N Empl"	
	label var fr_az_1d_at_1 "1d-Ateco 1"
	label var fr_az_1d_at_2 "1d-Ateco 2"
	label var fr_az_1d_at_3 "1d-Ateco 3"
	label var fr_az_1d_at_4 "1d-Ateco 4"
	label var fr_az_1d_at_5 "1d-Ateco 5"
	label var fr_az_1d_at_6 "1d-Ateco 6"
	label var fr_az_1d_at_7 "1d-Ateco 7"
	label var fr_az_1d_at_8 "1d-Ateco 8"
	label var fr_az_1d_at_9 "1d-Ateco 9"
	label var fr_az_1d_at_10 "1d-Ateco 10"	
	label var media_dir "Av. N of Managers"
	label var media_imp "Av. N of White C. Workers"
	label var media_ope "Av. N of Blue C. Workers"
	label var media_app "Av. N of Apprentices"
	label var media_nc "Av. N of Other Workers."
	label var ret_comp "Wage Bill"
	label var ret_av "Av. Earnings"
	label var retmedmens_dir "Wage Bill - Managers"
	label var retmedmens_imp "Wage Bill - White C."
	label var retmedmens_ope "Wage Bill - Blue C."
	label var retmedmens_app "Wage Bill - Apprent."
	label var retmedmens_nc "Wage Bill - Others"	
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var stag "N of Seasonal Workers"
	label var ind "N of Perm. Workers"
	label var det "N of Temp. Workers"
	label var f "Natural Person"
	label var residenti "Residents"
	label var dip_media "Av. N of Workers"
	label var media_dir "Av. N of Managers"
	label var media_imp "Av. N of White C. Workers"
	label var media_ope "Av. N of Blue C. Workers"
	label var media_app "Av. N of Apprentices"
	label var media_nc "Av. N of Other Workers"
	label var ret_comp "Wage Bill"
	label var ret_av "Av. Earnings"	
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var adip_media "Asinh(Av. N of Workers)"
	label var dip_media "Av. N of Workers"
	label var media_dir "Av. N of Managers"
	label var media_imp "Av. N of White C. Workers"
	label var media_ope "Av. N of Blue C. Workers"
	label var media_app "Av. N of Apprentices"
	label var media_nc "Av. N of Other Workers."
	label var ret_comp "Wage Bill"
	label var ret_av "Av. Earnings"
	label var ldip_media "Log N of Employees"
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var det "N of Temp. Workers"
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var stag "N of Seasonal Workers"
	label var ind "N of Perm. Workers"
	label var det "N of Temp. Workers"
	label var ldip_media "Log(Av. N Empl)"
	label var ldip "Log(N Empl)"
	label var ldip_media "Log(Av. N Empl)"
	label var sh_ft "Share FT"
	label var sh_pt "Share PT"
	label var sh_det "Share Temp."
	label var sh_ind "Share Perm."
	label var sh_stag "Share Seasonal"
	label var sh_dir "Share Manager" 
	label var sh_ope "Share Blue C."
	label var sh_imp "Share White C."
	label var sh_app "Share Apprent."
	label var sh_nc "Share Other"
	label var n_az "N Establishments"
	label var n_imp "N Firms"
	label var ln_az "Log(N Establishments)"
	label var ln_imp "Log(N Firms)"
	label var lret_comp "Log(Wage Bill)"
	label var lret_av "Log(Av. Earnings)"
	label var birth "# Entries"
	label var death "# Exits"
	label var birth_re "# Reactivated Establ."
	label var death_temp "# Temp. Exits"
	label var death_def "# Perm. Exits"
	label var death_susp "# Suspended Eastabl."
	label var birth_ia "# Entries (Firms)"
	label var death_ia "# Exits (Firms)"
	label var birth_ia_re "# Reactivated Firms"
	label var death_ia_temp "# Temp. Exits  (Firms)"
	label var death_ia_def "# Perm. Exits (Firms)"
	label var death_ia_susp "# Suspended Firms"
	label var abirth "A(# Entries)"
	label var adeath "A(# Exits)"
	label var abirth_re "A(# React. Establ.)"
	label var adeath_temp "A(# Temp. Exits)"
	label var adeath_def "A(# Perm. Exits)"
	label var adeath_susp "A(# Susp. Eastabl.)"
	label var abirth_ia "A(# Entries) - Firms"
	label var adeath_ia "A(# Exits) - Firms"
	label var abirth_ia_re "A(# React.) - Firms"
	label var adeath_ia_temp "A(# Temp. Exits) - Firms"
	label var adeath_ia_def "A(# Perm. Exits) - Firms"
	label var adeath_ia_susp "A(# Susp.) - Firms"
	label var lresidenti "Log (Residents)"
	label var lbirth_iac "Log(Entries Cum.)"
	label var ldeath_iac "Log(Exits Cum.)"
	label var lbirth_ia_rec "Log(React. Cum)" 
	label var ldeath_ia_defc "Log(Perm. Exits Cum.)"
	label var ldeath_ia_tempc "Log(Temp. Exits Cum.)"
	label var ldeath_ia_suspc "Log(Susp. Cum)"
	label var sfirst_e "Share New Entrants"
	label var sprev_not_empl "Share Prev. Not Employed" 
	label var lfirst_ec "Log(New Entrants Cum.)"
	label var lprev_not_emplc "Log(Prev. Not Employed Cum.)" 
	label var sbirth_ia "Share Entries"
	label var sdeath_ia "Share Exists"
	label var sbirth_ia_re "Share Reactivation" 
	label var sdeath_ia_def "Share Perm. Exits"
	label var sdeath_ia_temp "Share Temp. Exists"
	label var sdeath_ia_susp "Share Susp."
	label var residenti "Residents"
	label var birth_iac "Entries Cum."
	label var death_iac "Deaths Cum."
	label var birth_ia_rec "React. Cum." 
	label var death_ia_defc "Perm. Exits Cum."
	label var death_ia_tempc "Temp. Exits Cum."
	label var death_ia_suspc "Susp. Cum."
	label var first_ec "New Entrants Cum."
	label var prev_not_emplc "Prev. Not Empl. Cum."
	label var sfirst_eM "Share Male New Entrants"
	label var sfirst_e30M "Share Male New Entrants <=30"
	label var sfirst_e3140M "Share Male New Entrants 31-40"
	label var sfirst_e4150M "Share Male New Entrants 41-50"
	label var sfirst_e51M "Share Male New Entrants >=51"
	label var first_eM "N Male New Entrants"
	label var first_e30M "N Male New Entrants <=30"
	label var first_e3140M "N Male New Entrants 31-40"
	label var first_e4150M "N Male New Entrants 41-50"
	label var first_e51M "N Male New Entrants >=51"
	label var sfirst_e30 "Share New Entrants <=30"
	label var sfirst_e3140 "Share New Entrants 31-40"
	label var sfirst_e4150 "Share New Entrants 41-50"
	label var sfirst_e51 "Share New Entrants >=51"
	label var first_e30 "N New Entrants <=30"
	label var first_e3140 "N New Entrants 31-40"
	label var first_e4150 "N New Entrants 41-50"
	label var first_e51 "N New Entrants >=51"
	label var sprev_not_emplM "Share Male Prev. Not Employed"
	label var sprev_not_empl30M "Share Male Prev. Not Employed <=30"
	label var sprev_not_empl3140M "Share Male Prev. Not Employed 31-40"
	label var sprev_not_empl4150M "Share Male Prev. Not Employed 41-50"
	label var sprev_not_empl51M "Share Male Prev. Not Employed >=51"
	label var prev_not_emplM "N Male Prev. Not Employed"
	label var prev_not_empl30M "N Male Prev. Not Employed <=30"
	label var prev_not_empl3140M "N Male Prev. Not Employed 31-40"
	label var prev_not_empl4150M "N Male Prev. Not Employed 41-50"
	label var prev_not_empl51M "N Male Prev. Not Employed >=51"
	label var sprev_not_empl30 "Share Prev. Not Employed <=30"
	label var sprev_not_empl3140 "Share Prev. Not Employed 31-40"
	label var sprev_not_empl4150 "Share Prev. Not Employed 41-50"
	label var sprev_not_empl51 "Share Prev. Not Employed >=51"
	label var prev_not_empl30 "N Prev. Not Employed <=30"
	label var prev_not_empl3140 "N Prev. Not Employed 31-40"
	label var prev_not_empl4150 "N Prev. Not Employed 41-50"
	label var prev_not_empl51 "N Prev. Not Employed >=51"
	label variable ret_p10 "10th pct Earnings"
	label variable ret_p25 "25th pct Earnings"
	label variable ret_p50 "50th pct Earnings"
	label variable ret_p75 "75th pct Earnings"
	label variable ret_p90 "90th pct Earnings"
	
	gen qMI_d=(qMI_rate==2)
	label var qMI_d "Share Above Mediam MI"
	
	foreach var of varlist ret_comp_M retmedmens_app	retmedmens_dir	retmedmens_imp	retmedmens_nc	retmedmens_ope {
	    local l`var': variable label `var'
	    gen `var'_M=`var'/1000000
		label var `var'_M "`l`var'' - Million"
	}
		
*** Save final dataset
	if "`one_shock_overall'"=="no" & "`one_shock_per_muni'"=="no" & "`select_bal'"=="no" & `same_region'==0 & `l_window'==5 & `u_window'==9 {
		save "data/UniME_INPS.dta", replace
	}
	
end	

*------------------------------------------------------------------------------*
*	Build Final Dataset : Political variables (mafia index Carabinieri) 
*------------------------------------------------------------------------------*
						
capture program drop build_final_polvar_ca
program define build_final_polvar_ca
	syntax, one_shock_overall(string) one_shock_per_muni(string) select_bal(string) l_window(integer) ///
		u_window(integer) same_region(integer)
	
	if `same_region'!=1 & `same_region'!=0 {
		ERROR IN REGION
	}
	
	*** Globals
	global L_event_time=`l_window'-2
	global U_event_time=`u_window'+2
	
	* Define the set of dummies to be included in the regression
	
	if `l_window'==5 & `u_window'==9 {
		di "M5 P9"
		global event_study_dummies "dm6 dm5 dm4 dm3 dm2 d0 dp1 dp2 dp3 dp4 dp5 dp6 dp7 dp8 dp9 dp10"
		global event_study_dummies_T "dm6_T dm5_T dm4_T dm3_T dm2_T d0_T dp1_T dp2_T dp3_T dp4_T dp5_T dp6_T dp7_T dp8_T dp9_T dp10_T"
		global event_study_dummies_T_table "dm5_T dm4_T dm3_T dm2_T d0_T dp1_T dp2_T dp3_T dp4_T dp5_T dp6_T dp7_T dp8_T dp9_T"
		global event_study_dummies_h "dm6_h dm5_h dm4_h dm3_h dm2_h d0_h dp1_h dp2_h dp3_h dp4_h dp5_h dp6_h dp7_h dp8_h dp9_h dp10_h"
		global event_study_dummies_T_h "dm6_T_h dm5_T_h dm4_T_h dm3_T_h dm2_T_h d0_T_h dp1_T_h dp2_T_h dp3_T_h dp4_T_h dp5_T_h dp6_T_h dp7_T_h dp8_T_h dp9_T_h dp10_T_h" 
		global event_study_dummies_T_table_h "dm5_T_h dm4_T_h dm3_T_h dm2_T_h d0_T_h dp1_T_h dp2_T_h dp3_T_h dp4_T_h dp5_T_h dp6_T_h dp7_T_h dp8_T_h dp9_T_h"
	}
	
	if !((`l_window'==5 & `u_window'==9)) {
		di "ERROR SET UP EVENT TIME DUMMIES"
		ERROR

	}
	
	* Desinenze for naming files correctly
	if `same_region'==1 {
		global d ""
	
	}
	
	if `same_region'==0 {
		global d "_otherregion"
	
	}
	
	
	*** Select the shocks
	use "data\Comuni_commissariati_jan2017.dta", clear
	
	gen a=1
	rename Codicecatastaledelcomune codice_comune
	bys codice_comune: egen n_shocks=total(a)
	rename year_shock anno
	gen d0=1
	
	
	* Select only muni which have at most 1 shock in the whole 1983-2015 period
	if "`one_shock_overall'"!="yes" & "`one_shock_overall'"!="no" {
		di "ERROR option one_shock_overall"
		error
	}
	
	if "`one_shock_overall'"=="yes" {
	* I drop municipalities which received more than one shock
	di "only one"
	drop if n_shocks==3 | n_shocks==2
	}
	
	if "`select_bal'"=="no" {
		di "Not balanced"
		
	}
	* Select balanced sample
	if "`select_bal'"!="yes" & "`select_bal'"!="no" {
		di "ERROR option select_bal"
		error
	}
	if "`select_bal'"=="yes" {
		di "SELECT BALANCED SAMPLE"
		if `l_window'<0 {
			di "ERROR: lower bound on the event time has to be entered as a positive number"
			error
		}
		
		tab anno if d0==1
		di "Lower bound event time: `l_window' AND upper bound event time: `u_window'"
		
		replace d0=0 if anno >2017-`u_window' | anno <1983+`l_window'
		drop if d0==0
		tab anno if d0==1
		}
		
	* Select only one shock per municipality (the last one if there are multiple ones)
	if "`one_shock_per_muni'"!="yes" & "`one_shock_per_muni'"!="no" {
		di "ERROR option one_shock_per_muni"
		error
	}
	if "`one_shock_per_muni'"=="yes" {
		di "SELECT ONE SHOCK PER MUNI"
		
		bys codice_comune: egen n_shock_afterdrop=sum(d0)
		bys codice_comune (anno): gen order_shock_afterdrop=sum(d0) 
		bys codice_comune: egen max_shock=max(order_shock_afterdrop)
		drop if n_shock_afterdrop>1 & n_shock_afterdrop!=. & order_shock_afterdrop<max_shock
	
		tab anno if d0==1			
	}
	
	save "data/shocks_to_merge.dta", replace
	
	
	use "data\governi_elezioni_1986_2020_expanded.dta", clear
	drop if cod_catastale_comune==""
	xtset cod_catastale_comune_num anno
	rename cod_catastale_comune codice_comune
	drop counter*

	compress
	save "data/governi_elezioni_1986_2020_expanded_fixed.dta", replace

	* This file contains MI rate for all provinces
	keep sigla_provincia MI_rate donation daily_newsp
	duplicates drop
	rename sigla_provincia provincia_sede
	rename MI_rate MI_rate_v2
	rename donation donation_v2
	rename daily_newsp daily_newsp_v2
	save "data/MI_rate_province.dta", replace
	
	
	*
	use "data/MI_muni.dta", clear
	rename codice_comune codice_comune_old
	compress
	save "data/MI_muni_comune_old.dta", replace

	
	use "data/dataset_base_all_shocks_only_matched_muni${d}_accardo_v3.dta", clear
	
	egen codice_comune_final_num=group(codice_comune_final)
	
	gen above5_temp=(pop_1991>5000 & treated==1)
	replace above5_temp=. if (pop_1991==. & treated==1) | (treated==0)
	bys strata: egen above5=mean(above5_temp)
	
	xtile qpop_1991_temp =pop_1991 if treated==1, n(2)
	bys strata: egen qpop_1991=mean(qpop_1991_temp)
	recode qpop_1991 (1=0) (2=1)
	
	
	* merge in additional variables
	gen codice_comune=codice_comune_old
	drop *first_e* *prev_not_empl* 
	
	merge m:1 codice_comune anno using "data/counts_new_entrants_vJ2021.dta"
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data\new_entrants_new_firm_1983_2020.dta"
	drop if _m==2
	drop _merge
	
	merge m:1 codice_comune anno using "data\dip_conn_1983_2020.dta"
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data/percentili_wage_1983_2020.dta"
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data/daily_wage_1983_2020.dta"
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data/giorni_retribuiti.dta"
	drop if _merge==2
	drop _merge codice_comune
	gen giorni_dip=giorni_retribuiti/dip
	label var giorni_dip "Days Worked Per Worker"
	
	foreach var of varlist dip_conn dip_notconn dip_conn_m n_imp_conn n_imp_notconn n_imp_conn_m ret_comp_conn ret_comp_notconn ret_comp_conn_m first_e first_e30 first_e3140 first_e4150 first_e51 first_e30M first_e3140M first_e4150M first_e51M prev_not_empl prev_not_empl30 prev_not_empl3140 prev_not_empl4150 prev_not_empl51 prev_not_empl30M prev_not_empl3140M prev_not_empl4150M prev_not_empl51M dip_connt1 dip_connt2 dip_connt3 dip_connq1 dip_connq2 dip_connq3 dip_connq4 first_eI prev_notemplI wage giorni_retribuiti giorni_dip {
	    replace `var'=0 if `var'==.
	}
	
	gen cpi=.
	replace cpi=32.57902 if anno==1983
	replace cpi=36.09576 if anno==1984
	replace cpi=39.41873 if anno==1985
	replace cpi=41.7143 if anno==1986
	replace cpi=43.6946 if anno==1987
	replace cpi=45.90478 if anno==1988
	replace cpi=48.77834 if anno==1989

	replace cpi=51.92776 if anno==1990
	replace cpi=55.17325 if anno==1991
	replace cpi=58.08121 if anno==1992
	replace cpi=60.76847 if anno==1993
	replace cpi=63.23071 if anno==1994
	replace cpi=66.54111 if anno==1995
	replace cpi=69.2074 if anno==1996
	replace cpi=70.62138 if anno==1997
	replace cpi=72.00208 if anno==1998
	replace cpi=73.19981 if anno==1999

	replace cpi=75.05739 if anno==2000
	replace cpi=77.14787 if anno==2001
	replace cpi=79.0498 if anno==2002
	replace cpi=81.16246 if anno==2003
	replace cpi=82.9535 if anno==2004
	replace cpi=84.60037 if anno==2005
	replace cpi=86.36923 if anno==2006
	replace cpi=87.94956 if anno==2007
	replace cpi=90.89397 if anno==2008
	replace cpi=91.59818 if anno==2009

	replace cpi=92.99553 if anno==2010
	replace cpi=95.5814 if anno==2011
	replace cpi=98.48837 if anno==2012
	replace cpi=99.68993 if anno==2013
	replace cpi=99.93023 if anno==2014
	replace cpi=99.96899 if anno==2015
	replace cpi=99.875 if anno==2016
	replace cpi=101.1 if anno==2017
	replace cpi=102.25 if anno==2018
	replace cpi=102.875 if anno==2019
	replace cpi=102.7333 if anno==2020
	assert cpi!=.
	
	* real earngings
	foreach var of varlist ret_comp retmedmens_dir retmedmens_imp retmedmens_app retmedmens_ope retmedmens_nc retmedmens_tot retribuzione_complessiva_wd retribuzione_complessiva_co retribuzione_complessiva_l retribuzione_complessiva_l2 retribuzione_complessiva_ar ret_comp_wd ret_comp_co ret_comp_l ret_comp_l2 ret_comp_ar ret_comp_M ret_av ret_comp_conn ret_comp_notconn ret_comp_conn_m ret_av_conn ret_av_notconn ret_av_conn_m ret_p10 ret_p25 ret_p50 ret_p75 ret_p90 wage {
	    cap drop l`var'
		cap drop ln`var'
		cap drop a`var'
		replace `var'=`var'*100/cpi
	}
	
	* Winzorize at 1 and 99th pct. and generate asinh
	local var_list "residenti media_dir media_imp media_ope media_app media_nc ret_comp retmedmens_nc retmedmens_app retmedmens_ope retmedmens_imp retmedmens_dir dipendenti_full_time dipendenti_part_time stag ind det n_az n_imp dip ret_av birth death birth_re death_def death_temp death_susp birth_ia death_ia birth_ia_re death_ia_def death_ia_temp death_ia_susp dipendenti_gen dipendenti_feb dipendenti_mar dipendenti_apr dipendenti_mag dipendenti_giu dipendenti_lug dipendenti_ago dipendenti_set dipendenti_ott dipendenti_nov dipendenti_dic first_e first_e30 first_e3140 first_e4150 first_e51 first_e30M first_e3140M first_e4150M first_e51M prev_not_empl prev_not_empl30 prev_not_empl3140 prev_not_empl4150 prev_not_empl51 prev_not_empl30M prev_not_empl3140M prev_not_empl4150M prev_not_empl51M dip_conn dip_notconn dip_conn_m dip_connt1 dip_connt2 dip_connt3 dip_connq1 dip_connq2 dip_connq3 dip_connq4 n_imp_conn n_imp_notconn n_imp_conn_m ret_comp_conn ret_comp_notconn ret_comp_conn_m ret_av_conn ret_av_notconn ret_av_conn_m ldip_conn ldip_conn_m ldip_notconn ln_imp_conn ln_imp_notconn ln_imp_conn_m ldip_connt1 ldip_connt2 ldip_connt3 ldip_connq1 ldip_connq2 ldip_connq3 ldip_connq4 ret_p10 ret_p25 ret_p50 ret_p75 ret_p90 first_eI prev_notemplI wage giorni_retribuiti giorni_dip"
	foreach num of numlist 1983/2017 {
		foreach var of local var_list {
			sum `var' if anno==`num', d
			replace `var'=`r(p1)' if `var'<`r(p1)' & anno==`num'
			replace `var'=`r(p99)' if `var'>`r(p99)' & anno==`num'
		}
	}
	
	* Share of FT and PT workers 
	gen sh_ft=dipendenti_full_time/dip
	gen sh_pt=dipendenti_part_time/dip
	gen sh_det=det/dip
	gen sh_ind=ind/dip
	gen sh_stag=stag/dip
	gen sh_dir=media_dir/dip
	gen sh_ope=media_ope/dip
	gen sh_imp=media_imp/dip
	gen sh_app=media_app/dip
	gen sh_nc=media_nc/dip
	
	gen lresidenti=ln(residenti)
	
	gen codice_comune=codice_comune_old
	merge m:1 codice_comune anno using "data/governi_elezioni_1986_2020_expanded_fixed.dta"

	drop if _merge==2
	drop _merge codice_comune

	merge m:1 provincia_sede using "data/MI_rate_province.dta", gen(m1)
	assert m1!=1 
	drop if m1==2
	drop m1
	
	merge m:1 codice_comune_old using "data/MI_muni_comune_old.dta", gen(m2) keepusing(mafia_index_dugato)
	assert m2!=1
	drop if m2==2
	drop m2
	
	rename codice_comune_old codice_comune
	merge m:1 codice_comune using "data/Accardo_muni.dta", gen(m3) 
	drop if m3==2 
	drop m3
	
	rename codice_comune codice_comune_old
	
	gen high_mafia=(mafia_index_dugato>27)
	
	replace MI_rate=MI_rate_v2 if MI_rate==. 
	assert MI_rate!=.
	drop MI_rate_v2
	
	replace donation=donation_v2 if donation==. 
	bys regione anno: egen donation_mean=mean(donation)
	replace donation=donation_mean if donation==.
	assert donation!=.
	drop donation_mean donation_v2
	
	replace daily_newsp=daily_newsp_v2 if daily_newsp==.  
	
	xtile qMI_rate=MI_rate, n(2)
	xtile qturnout1=turnout1 , n(3)
	replace qturnout1=999 if qturnout1==. 
	assert qturnout1!=. 
	tab qturnout1, gen(d_turn)
	bys regione anno: egen turnout1_mean=mean(turnout1)
	replace turnout1=turnout1_mean if turnout1==.
	
	replace spectrum=8 if spectrum==. 
	assert spectrum!=.
	
	gen spectrum_agg=1 if spectrum==1 | spectrum==2
	replace spectrum_agg=2 if spectrum==3
	replace spectrum_agg=3 if spectrum==4 | spectrum==5
	replace spectrum_agg=4 if spectrum==6
	replace spectrum_agg=5 if spectrum==8
	
	gen spectrum_cont=-1 if spectrum_agg==1
	replace spectrum_cont=1 if spectrum_agg==3
	replace spectrum_cont=0 if spectrum_cont==.
	
	bys regione anno: egen educ_dg_mean=mean(educ_dg)
	replace educ_dg= educ_dg_mean if educ_dg==.
	
	replace mafia_unime=0 if mafia_unime==.
	replace mafia_cgc=0 if mafia_cgc==.
	gen mafia_acc=(mafia_unime==1 | mafia_cgc==1)
	
	*** Merge in shocks
	gen codice_comune = codice_comune_old
	merge m:1 codice_comune d0 anno using "data/shocks_to_merge.dta",keepusing(d0)
	drop if _merge==2
	drop codice_comune
	gen b=1 if _merge==3
	bys strata: egen bb=total(b)
	assert bb==0 | bb==1
	
	drop if bb==0
	drop bb b _merge
	
	* Bin up end points
	local lower_bin=`l_window'+1
	local upper_bin=`u_window'+1
	
	foreach num of numlist `upper_bin'/34 {
		replace dp`upper_bin'=1 if dp`num'==1
	}

	foreach num of numlist `lower_bin'/34 {
		replace dm`lower_bin'=1 if dm`num'==1
	}
	
	* Balanced Sample
	gen balanced_temp=1 if d0==1
	foreach num of numlist 1/`u_window' {
		replace balanced_temp=1 if dp`num'==1
	}
	foreach num of numlist 1/`l_window' {
		replace balanced_temp=1 if dm`num'==1
	}
	
	bys codice_comune_final: egen balanced=total(balanced_temp)
	
	gen check=`u_window'+`l_window'+1
	
	gen event_time=0 if d0==1
	foreach num of numlist 1/34 {
	replace event_time=-`num' if dm`num'==1 
	replace event_time=`num' if dp`num'==1
	}
	
	* Interactions between event time dummies and treatment
	gen d0_T=d0*treated
	foreach num of numlist 1/34 {
	gen dp`num'_T= dp`num'*treated
	gen dm`num'_T= dm`num'*treated
	}	
	
	
	* Generate cumulative outcomes
	local var_list "birth_ia birth_ia_re death_ia death_ia_susp death_ia_def death_ia_temp prev_not_empl first_e"
	foreach var of local var_list {
		
		bys codice_comune_final (anno): gen `var'c=sum(`var')
		gen l`var'c=ln(`var'c)
	}
	
	* Gen shares
	local var_list "birth_ia birth_ia_re death_ia death_ia_susp death_ia_def death_ia_temp"
	foreach var of local var_list {
		gen temp=n_imp if event_time==-1
		bys codice_comune_final: egen n_imp_tm1=mean(temp)
		gen s`var'=`var'/n_imp_tm1
		drop temp n_imp_tm1
	}
	
	*Gen shares
	foreach var of varlist first_e prev_not_empl first_e30 first_e3140 first_e4150 first_e51 first_e30M first_e3140M first_e4150M first_e51M prev_not_empl30 prev_not_empl3140 prev_not_empl4150 prev_not_empl51 prev_not_empl30M prev_not_empl3140M prev_not_empl4150M prev_not_empl51M first_eI prev_notemplI {
		replace `var'=0 if `var'==.
		gen temp=dip if event_time==-1
		bys codice_comune_final: egen n_dip_tm1=mean(temp)
		gen s`var'=`var'/n_dip_tm1
		drop temp n_dip_tm1
		
		gen s2`var'=`var'/dip
	}
	
	* Weights
	gen temp=n_imp if event_time==-1
	bys codice_comune_final: egen n_imp_tm1=mean(temp)
	gen ln_imp_tm1=ln(n_imp_tm1)
		
	* Aggregate for diff-in-diff
	gen d_agg=1 if event_time>=0 & event_time!=.
	replace d_agg=0 if d_agg==.
	label var d_agg "Post"
	gen d_agg_T=d_agg*treated
	label var d_agg_T "Post*T"

	gen dip_media=(dipendenti_gen+dipendenti_feb +dipendenti_mar +dipendenti_apr+dipendenti_mag+dipendenti_giu + ///
		dipendenti_lug+dipendenti_ago+dipendenti_set+dipendenti_ott+dipendenti_nov+dipendenti_dic)/12
	gen adip_media=asinh(dip_media)
	gen aret_av=asinh(ret_av)
	gen sfirst_eM=sfirst_e30M +sfirst_e3140M +sfirst_e4150M +sfirst_e51M
	gen first_eM=first_e30M +first_e3140M +first_e4150M +first_e51M
	gen sprev_not_emplM=sprev_not_empl30M+ sprev_not_empl3140M +sprev_not_empl4150M+ sprev_not_empl51M
	gen prev_not_emplM=prev_not_empl30M+ prev_not_empl3140M +prev_not_empl4150M+ prev_not_empl51M
	
	local var_list "n_az n_imp dip ret_comp ret_av dip_media dipendenti_full_time dipendenti_part_time birth_ia death_ia ret_comp_conn ret_comp_notconn ret_comp_conn_m ret_av_conn ret_av_notconn ret_av_conn_m ret_p10 ret_p25 ret_p50 ret_p75 ret_p90 wage giorni_retribuiti giorni_dip"
	foreach var of local var_list {
		gen l`var'=log(`var')
	}	
	
	label var dip_media "Av. N Empl"	
	label var fr_az_1d_at_1 "1d-Ateco 1"
	label var fr_az_1d_at_2 "1d-Ateco 2"
	label var fr_az_1d_at_3 "1d-Ateco 3"
	label var fr_az_1d_at_4 "1d-Ateco 4"
	label var fr_az_1d_at_5 "1d-Ateco 5"
	label var fr_az_1d_at_6 "1d-Ateco 6"
	label var fr_az_1d_at_7 "1d-Ateco 7"
	label var fr_az_1d_at_8 "1d-Ateco 8"
	label var fr_az_1d_at_9 "1d-Ateco 9"
	label var fr_az_1d_at_10 "1d-Ateco 10"	
	label var media_dir "Av. N of Managers"
	label var media_imp "Av. N of White C. Workers"
	label var media_ope "Av. N of Blue C. Workers"
	label var media_app "Av. N of Apprentices"
	label var media_nc "Av. N of Other Workers."
	label var ret_comp "Wage Bill"
	label var ret_av "Av. Earnings"
	label var retmedmens_dir "Wage Bill - Managers"
	label var retmedmens_imp "Wage Bill - White C."
	label var retmedmens_ope "Wage Bill - Blue C."
	label var retmedmens_app "Wage Bill - Apprent."
	label var retmedmens_nc "Wage Bill - Others"	
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var stag "N of Seasonal Workers"
	label var ind "N of Perm. Workers"
	label var det "N of Temp. Workers"
	label var f "Natural Person"
	label var residenti "Residents"
	label var dip_media "Av. N of Workers"
	label var media_dir "Av. N of Managers"
	label var media_imp "Av. N of White C. Workers"
	label var media_ope "Av. N of Blue C. Workers"
	label var media_app "Av. N of Apprentices"
	label var media_nc "Av. N of Other Workers"
	label var ret_comp "Wage Bill"
	label var ret_av "Av. Earnings"	
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var adip_media "Asinh(Av. N of Workers)"
	label var dip_media "Av. N of Workers"
	label var media_dir "Av. N of Managers"
	label var media_imp "Av. N of White C. Workers"
	label var media_ope "Av. N of Blue C. Workers"
	label var media_app "Av. N of Apprentices"
	label var media_nc "Av. N of Other Workers."
	label var ret_comp "Wage Bill"
	label var ret_av "Av. Earnings"	
	label var ldip_media "Log N of Employees"
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var det "N of Temp. Workers"
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var stag "N of Seasonal Workers"
	label var ind "N of Perm. Workers"
	label var det "N of Temp. Workers"
	label var ldip_media "Log(Av. N Empl)"
	label var ldip "Log(N Empl)"
	label var ldip_media "Log(Av. N Empl)"
	label var sh_ft "Share FT"
	label var sh_pt "Share PT"
	label var sh_det "Share Temp."
	label var sh_ind "Share Perm."
	label var sh_stag "Share Seasonal"
	label var sh_dir "Share Manager" 
	label var sh_ope "Share Blue C."
	label var sh_imp "Share White C."
	label var sh_app "Share Apprent."
	label var sh_nc "Share Other"
	label var n_az "N Establishments"
	label var n_imp "N Firms"
	label var ln_az "Log(N Establishments)"
	label var ln_imp "Log(N Firms)"
	label var lret_comp "Log(Wage Bill)"
	label var lret_av "Log(Av. Earnings)"
	label var birth "# Entries"
	label var death "# Exits"
	label var birth_re "# Reactivated Establ."
	label var death_temp "# Temp. Exits"
	label var death_def "# Perm. Exits"
	label var death_susp "# Suspended Eastabl."
	label var birth_ia "# Entries (Firms)"
	label var death_ia "# Exits (Firms)"
	label var birth_ia_re "# Reactivated Firms"
	label var death_ia_temp "# Temp. Exits  (Firms)"
	label var death_ia_def "# Perm. Exits (Firms)"
	label var death_ia_susp "# Suspended Firms"
	label var abirth "A(# Entries)"
	label var adeath "A(# Exits)"
	label var abirth_re "A(# React. Establ.)"
	label var adeath_temp "A(# Temp. Exits)"
	label var adeath_def "A(# Perm. Exits)"
	label var adeath_susp "A(# Susp. Eastabl.)"
	label var abirth_ia "A(# Entries) - Firms"
	label var adeath_ia "A(# Exits) - Firms"
	label var abirth_ia_re "A(# React.) - Firms"
	label var adeath_ia_temp "A(# Temp. Exits) - Firms"
	label var adeath_ia_def "A(# Perm. Exits) - Firms"
	label var adeath_ia_susp "A(# Susp.) - Firms"
	label var lresidenti "Log (Residents)"
	label var lbirth_iac "Log(Entries Cum.)"
	label var ldeath_iac "Log(Exits Cum.)"
	label var lbirth_ia_rec "Log(React. Cum)" 
	label var ldeath_ia_defc "Log(Perm. Exits Cum.)"
	label var ldeath_ia_tempc "Log(Temp. Exits Cum.)"
	label var ldeath_ia_suspc "Log(Susp. Cum)"
	label var sfirst_e "Share New Entrants"
	label var sprev_not_empl "Share Prev. Not Employed" 
	label var lfirst_ec "Log(New Entrants Cum.)"
	label var lprev_not_emplc "Log(Prev. Not Employed Cum.)" 
	label var sbirth_ia "Share Entries"
	label var sdeath_ia "Share Exists"
	label var sbirth_ia_re "Share Reactivation" 
	label var sdeath_ia_def "Share Perm. Exits"
	label var sdeath_ia_temp "Share Temp. Exists"
	label var sdeath_ia_susp "Share Susp."
	label var residenti "Residents"
	label var birth_iac "Entries Cum."
	label var death_iac "Deaths Cum."
	label var birth_ia_rec "React. Cum." 
	label var death_ia_defc "Perm. Exits Cum."
	label var death_ia_tempc "Temp. Exits Cum."
	label var death_ia_suspc "Susp. Cum."
	label var first_ec "New Entrants Cum."
	label var prev_not_emplc "Prev. Not Empl. Cum."
	label var sfirst_eM "Share Male New Entrants"
	label var sfirst_e30M "Share Male New Entrants <=30"
	label var sfirst_e3140M "Share Male New Entrants 31-40"
	label var sfirst_e4150M "Share Male New Entrants 41-50"
	label var sfirst_e51M "Share Male New Entrants >=51"
	label var first_eM "N Male New Entrants"
	label var first_e30M "N Male New Entrants <=30"
	label var first_e3140M "N Male New Entrants 31-40"
	label var first_e4150M "N Male New Entrants 41-50"
	label var first_e51M "N Male New Entrants >=51"
	label var sfirst_e30 "Share New Entrants <=30"
	label var sfirst_e3140 "Share New Entrants 31-40"
	label var sfirst_e4150 "Share New Entrants 41-50"
	label var sfirst_e51 "Share New Entrants >=51"
	label var first_e30 "N New Entrants <=30"
	label var first_e3140 "N New Entrants 31-40"
	label var first_e4150 "N New Entrants 41-50"
	label var first_e51 "N New Entrants >=51"
	label var sprev_not_emplM "Share Male Prev. Not Employed"
	label var sprev_not_empl30M "Share Male Prev. Not Employed <=30"
	label var sprev_not_empl3140M "Share Male Prev. Not Employed 31-40"
	label var sprev_not_empl4150M "Share Male Prev. Not Employed 41-50"
	label var sprev_not_empl51M "Share Male Prev. Not Employed >=51"
	label var prev_not_emplM "N Male Prev. Not Employed"
	label var prev_not_empl30M "N Male Prev. Not Employed <=30"
	label var prev_not_empl3140M "N Male Prev. Not Employed 31-40"
	label var prev_not_empl4150M "N Male Prev. Not Employed 41-50"
	label var prev_not_empl51M "N Male Prev. Not Employed >=51"
	label var sprev_not_empl30 "Share Prev. Not Employed <=30"
	label var sprev_not_empl3140 "Share Prev. Not Employed 31-40"
	label var sprev_not_empl4150 "Share Prev. Not Employed 41-50"
	label var sprev_not_empl51 "Share Prev. Not Employed >=51"
	label var prev_not_empl30 "N Prev. Not Employed <=30"
	label var prev_not_empl3140 "N Prev. Not Employed 31-40"
	label var prev_not_empl4150 "N Prev. Not Employed 41-50"
	label var prev_not_empl51 "N Prev. Not Employed >=51"
	label variable ret_p10 "10th pct Earnings"
	label variable ret_p25 "25th pct Earnings"
	label variable ret_p50 "50th pct Earnings"
	label variable ret_p75 "75th pct Earnings"
	label variable ret_p90 "90th pct Earnings"
	
	gen qMI_d=(qMI_rate==2)
	label var qMI_d "Share Above Mediam MI"
	
	foreach var of varlist ret_comp_M retmedmens_app	retmedmens_dir	retmedmens_imp	retmedmens_nc	retmedmens_ope {
	    local l`var': variable label `var'
	    gen `var'_M=`var'/1000000
		label var `var'_M "`l`var'' - Million"
	}
	
*** Save final dataset
	if "`one_shock_overall'"=="no" & "`one_shock_per_muni'"=="no" & "`select_bal'"=="no" & `same_region'==0 & `l_window'==5 & `u_window'==9 {
		save "data/Carabinieri_INPS.dta", replace
	}
	
end	

*------------------------------------------------------------------------------*
*	Build Final Dataset : CCDs unrealated to Mafia Infiltration
*------------------------------------------------------------------------------*
						
capture program drop build_final_comm
program define build_final_comm
	syntax, one_shock_overall(string) one_shock_per_muni(string) select_bal(string) l_window(integer) ///
		u_window(integer) same_region(integer)
	
	if `same_region'!=1 & `same_region'!=0 {
		ERROR IN REGION
	}
	
	*** Globals
	global L_event_time=`l_window'-2
	global U_event_time=`u_window'+2
	
	* Define the set of dummies to be included in the regression
	
	if `l_window'==5 & `u_window'==9 {
		di "M5 P9"
		global event_study_dummies "dm6 dm5 dm4 dm3 dm2 d0 dp1 dp2 dp3 dp4 dp5 dp6 dp7 dp8 dp9 dp10"
		global event_study_dummies_T "dm6_T dm5_T dm4_T dm3_T dm2_T d0_T dp1_T dp2_T dp3_T dp4_T dp5_T dp6_T dp7_T dp8_T dp9_T dp10_T"
		global event_study_dummies_T_table "dm5_T dm4_T dm3_T dm2_T d0_T dp1_T dp2_T dp3_T dp4_T dp5_T dp6_T dp7_T dp8_T dp9_T"
		global event_study_dummies_h "dm6_h dm5_h dm4_h dm3_h dm2_h d0_h dp1_h dp2_h dp3_h dp4_h dp5_h dp6_h dp7_h dp8_h dp9_h dp10_h"
		global event_study_dummies_T_h "dm6_T_h dm5_T_h dm4_T_h dm3_T_h dm2_T_h d0_T_h dp1_T_h dp2_T_h dp3_T_h dp4_T_h dp5_T_h dp6_T_h dp7_T_h dp8_T_h dp9_T_h dp10_T_h" 
		global event_study_dummies_T_table_h "dm5_T_h dm4_T_h dm3_T_h dm2_T_h d0_T_h dp1_T_h dp2_T_h dp3_T_h dp4_T_h dp5_T_h dp6_T_h dp7_T_h dp8_T_h dp9_T_h"
	}
	
	if !((`l_window'==5 & `u_window'==9)) {
		di "ERROR SET UP EVENT TIME DUMMIES"
		ERROR

	}
	
	* Desinenze for naming files correctly
	if `same_region'==1 {
		global d ""
	
	}
	
	if `same_region'==0 {
		global d "_otherregion"
	
	}

	*** Select the shocks
	* Import comuni commissariati
	use "data\Comuni_commissariati_jan2017.dta", clear
	keep Codicecatastaledelcomune
	duplicates drop

	compress
	save "data\list_comm_mafia.dta", replace
	
	* Import comuni commissariati for all reasons
	use "data\sc1990-2015_comm.dta", clear
	drop if Codicecatastaledelcomune==""
	drop _merge

	merge m:1 Codicecatastaledelcomune using "data\list_comm_mafia.dta", gen(_merge)
	drop if _merge==2 | _merge==3 // drop comuni commissariati for mafia reasons
	drop _merge 
	
	rename Codicecatastaledelcomune codice_comune
	rename year anno
	keep codice_comune anno
	duplicates drop
	
	gen a=1
	bys codice_comune: egen n_shocks=total(a)
	gen d0=1
	
	
	* Select only muni which have at most 1 shock in the whole 1983-2015 period
	if "`one_shock_overall'"!="yes" & "`one_shock_overall'"!="no" {
		di "ERROR option one_shock_overall"
		error
	}
	
	if "`one_shock_overall'"=="yes" {
	di "only one"
	drop if n_shocks==3 | n_shocks==2
	}
	
	if "`select_bal'"=="no" {
		di "Not balanced"
		
	}
	* Select balanced sample
	if "`select_bal'"!="yes" & "`select_bal'"!="no" {
		di "ERROR option select_bal"
		error
	}
	if "`select_bal'"=="yes" {
		di "SELECT BALANCED SAMPLE DOES NOT WORK"
		IF WE WANT A BALANCED SAMPLE WE HAVE TO UPDATE THE CODE
		if `l_window'<0 {
			di "ERROR: lower bound on the event time has to be entered as a positive number"
			error
		}
		
		tab anno if d0==1
		di "Lower bound event time: `l_window' AND upper bound event time: `u_window'"
		
		replace d0=0 if anno >2017-`u_window' | anno <1983+`l_window'
		drop if d0==0
		tab anno if d0==1
		}
		
	* Select only one shock per municipality (the last one if there are multiple ones)
	if "`one_shock_per_muni'"!="yes" & "`one_shock_per_muni'"!="no" {
		di "ERROR option one_shock_per_muni"
		error
	}
	if "`one_shock_per_muni'"=="yes" {
		di "SELECT ONE SHOCK PER MUNI"
		IF WE WANT ONE SHOCK PER MUNI WE HAVE TO UPDATE THE CODE
		bys codice_comune: egen n_shock_afterdrop=sum(d0)
		bys codice_comune (anno): gen order_shock_afterdrop=sum(d0) 
		bys codice_comune: egen max_shock=max(order_shock_afterdrop)
		drop if n_shock_afterdrop>1 & n_shock_afterdrop!=. & order_shock_afterdrop<max_shock
	
		tab anno if d0==1			
	}
	
	save "data/shocks_to_merge.dta", replace
	
	
	use "data\governi_elezioni_1986_2020_expanded.dta", clear
	drop if cod_catastale_comune==""
	xtset cod_catastale_comune_num anno
	rename cod_catastale_comune codice_comune
	drop counter*

	compress
	save "data/governi_elezioni_1986_2020_expanded_fixed.dta", replace

	* This file contains MI rate for all provinces
	keep sigla_provincia MI_rate donation daily_newsp
	duplicates drop
	rename sigla_provincia provincia_sede
	rename MI_rate MI_rate_v2
	rename donation donation_v2
	rename daily_newsp daily_newsp_v2
	save "data/MI_rate_province.dta", replace

	
	use "data/dataset_base_all_shocks_only_matched_muni${d}_comm.dta", clear
	
	egen codice_comune_final_num=group(codice_comune_final)
	
	gen above5_temp=(pop_1991>5000 & treated==1)
	replace above5_temp=. if (pop_1991==. & treated==1) | (treated==0)
	bys strata: egen above5=mean(above5_temp)
	
	xtile qpop_1991_temp =pop_1991 if treated==1, n(2)
	bys strata: egen qpop_1991=mean(qpop_1991_temp)
	recode qpop_1991 (1=0) (2=1)
	
	* merge in additional variables
	gen codice_comune=codice_comune_old
	drop *first_e* *prev_not_empl* 
	
	merge m:1 codice_comune anno using "data/counts_new_entrants_vJ2021.dta"
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data\new_entrants_new_firm_1983_2020.dta"
	drop if _m==2
	drop _merge
	
	merge m:1 codice_comune anno using "data\dip_conn_1983_2020.dta"
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data/percentili_wage_1983_2020.dta"
	drop if _merge==2
	drop _merge
	
	merge m:1 codice_comune anno using "data\dip_ret_new_old.dta"
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data/daily_wage_1983_2020.dta" 
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data/giorni_retribuiti.dta"
	drop if _merge==2
	drop _merge codice_comune
	gen giorni_dip=giorni_retribuiti/dip
	label var giorni_dip "Days Worked Per Worker"
	
	foreach var of varlist dip_conn dip_notconn dip_conn_m n_imp_conn n_imp_notconn n_imp_conn_m ret_comp_conn ret_comp_notconn ret_comp_conn_m first_e first_e30 first_e3140 first_e4150 first_e51 first_e30M first_e3140M first_e4150M first_e51M prev_not_empl prev_not_empl30 prev_not_empl3140 prev_not_empl4150 prev_not_empl51 prev_not_empl30M prev_not_empl3140M prev_not_empl4150M prev_not_empl51M dip_connt1 dip_connt2 dip_connt3 dip_connq1 dip_connq2 dip_connq3 dip_connq4 first_eI prev_notemplI dip_m0_n dip_m0_o dip_m1_n dip_m1_o dip_m2_n dip_m2_o dip_m3_n dip_m3_o dip_m4_n dip_m4_o dip_m5_n dip_m5_o dip_m9_n dip_m9_o ret_tot_m0_n ret_tot_m0_o ret_tot_m1_n ret_tot_m1_o ret_tot_m2_n ret_tot_m2_o ret_tot_m3_n ret_tot_m3_o ret_tot_m4_n ret_tot_m4_o ret_tot_m5_n ret_tot_m5_o ret_tot_m9_n ret_tot_m9_o wage giorni_retribuiti giorni_dip {
	    replace `var'=0 if `var'==.
	}
	
	gen cpi=.
	replace cpi=32.57902 if anno==1983
	replace cpi=36.09576 if anno==1984
	replace cpi=39.41873 if anno==1985
	replace cpi=41.7143 if anno==1986
	replace cpi=43.6946 if anno==1987
	replace cpi=45.90478 if anno==1988
	replace cpi=48.77834 if anno==1989

	replace cpi=51.92776 if anno==1990
	replace cpi=55.17325 if anno==1991
	replace cpi=58.08121 if anno==1992
	replace cpi=60.76847 if anno==1993
	replace cpi=63.23071 if anno==1994
	replace cpi=66.54111 if anno==1995
	replace cpi=69.2074 if anno==1996
	replace cpi=70.62138 if anno==1997
	replace cpi=72.00208 if anno==1998
	replace cpi=73.19981 if anno==1999

	replace cpi=75.05739 if anno==2000
	replace cpi=77.14787 if anno==2001
	replace cpi=79.0498 if anno==2002
	replace cpi=81.16246 if anno==2003
	replace cpi=82.9535 if anno==2004
	replace cpi=84.60037 if anno==2005
	replace cpi=86.36923 if anno==2006
	replace cpi=87.94956 if anno==2007
	replace cpi=90.89397 if anno==2008
	replace cpi=91.59818 if anno==2009

	replace cpi=92.99553 if anno==2010
	replace cpi=95.5814 if anno==2011
	replace cpi=98.48837 if anno==2012
	replace cpi=99.68993 if anno==2013
	replace cpi=99.93023 if anno==2014
	replace cpi=99.96899 if anno==2015
	replace cpi=99.875 if anno==2016
	replace cpi=101.1 if anno==2017
	replace cpi=102.25 if anno==2018
	replace cpi=102.875 if anno==2019
	replace cpi=102.7333 if anno==2020
	assert cpi!=.
	
	* real earngings
	foreach var of varlist ret_comp retmedmens_dir retmedmens_imp retmedmens_app retmedmens_ope retmedmens_nc retmedmens_tot retribuzione_complessiva_wd retribuzione_complessiva_co retribuzione_complessiva_l retribuzione_complessiva_l2 retribuzione_complessiva_ar ret_comp_wd ret_comp_co ret_comp_l ret_comp_l2 ret_comp_ar ret_comp_M ret_av ret_comp_conn ret_comp_notconn ret_comp_conn_m ret_av_conn ret_av_notconn ret_av_conn_m ret_p10 ret_p25 ret_p50 ret_p75 ret_p90 ret_tot_m0_n ret_tot_m0_o ret_tot_m1_n ret_tot_m1_o ret_tot_m2_n ret_tot_m2_o ret_tot_m3_n ret_tot_m3_o ret_tot_m4_n ret_tot_m4_o ret_tot_m5_n ret_tot_m5_o ret_tot_m9_n ret_tot_m9_o ret_av_m0_n ret_av_m0_o ret_av_m1_n ret_av_m1_o ret_av_m2_n ret_av_m2_o ret_av_m3_n ret_av_m3_o ret_av_m4_n ret_av_m4_o ret_av_m5_n ret_av_m5_o ret_av_m9_n ret_av_m9_o wage wage_prev_not wage_prev {
	    cap drop l`var'
		cap drop ln`var'
		cap drop a`var'
		replace `var'=`var'*100/cpi
	}
	
	* Winzorize at 1 and 99th pct. and generate asinh
	local var_list "residenti media_dir media_imp media_ope media_app media_nc ret_comp retmedmens_nc retmedmens_app retmedmens_ope retmedmens_imp retmedmens_dir dipendenti_full_time dipendenti_part_time stag ind det n_az n_imp dip ret_av birth death birth_re death_def death_temp death_susp birth_ia death_ia birth_ia_re death_ia_def death_ia_temp death_ia_susp dipendenti_gen dipendenti_feb dipendenti_mar dipendenti_apr dipendenti_mag dipendenti_giu dipendenti_lug dipendenti_ago dipendenti_set dipendenti_ott dipendenti_nov dipendenti_dic first_e first_e30 first_e3140 first_e4150 first_e51 first_e30M first_e3140M first_e4150M first_e51M prev_not_empl prev_not_empl30 prev_not_empl3140 prev_not_empl4150 prev_not_empl51 prev_not_empl30M prev_not_empl3140M prev_not_empl4150M prev_not_empl51M dip_conn dip_notconn dip_conn_m dip_connt1 dip_connt2 dip_connt3 dip_connq1 dip_connq2 dip_connq3 dip_connq4 n_imp_conn n_imp_notconn n_imp_conn_m ret_comp_conn ret_comp_notconn ret_comp_conn_m ret_av_conn ret_av_notconn ret_av_conn_m ldip_conn ldip_conn_m ldip_notconn ln_imp_conn ln_imp_notconn ln_imp_conn_m ldip_connt1 ldip_connt2 ldip_connt3 ldip_connq1 ldip_connq2 ldip_connq3 ldip_connq4 ret_p10 ret_p25 ret_p50 ret_p75 ret_p90 first_eI prev_notemplI dip2 dip_m0_n dip_m0_o dip_m1_n dip_m1_o dip_m2_n dip_m2_o dip_m3_n dip_m3_o dip_m4_n dip_m4_o dip_m5_n dip_m5_o dip_m9_n dip_m9_o ret_tot_m0_n ret_tot_m0_o ret_tot_m1_n ret_tot_m1_o ret_tot_m2_n ret_tot_m2_o ret_tot_m3_n ret_tot_m3_o ret_tot_m4_n ret_tot_m4_o ret_tot_m5_n ret_tot_m5_o ret_tot_m9_n ret_tot_m9_o ret_av_m0_n ret_av_m0_o ret_av_m1_n ret_av_m1_o ret_av_m2_n ret_av_m2_o ret_av_m3_n ret_av_m3_o ret_av_m4_n ret_av_m4_o ret_av_m5_n ret_av_m5_o ret_av_m9_n ret_av_m9_o wage giorni_retribuiti giorni_dip wage_prev_not"
	foreach num of numlist 1983/2017 {
		foreach var of local var_list {
			sum `var' if anno==`num', d
			replace `var'=`r(p1)' if `var'<`r(p1)' & anno==`num'
			replace `var'=`r(p99)' if `var'>`r(p99)' & anno==`num'
		}
	}
	
local var_list "wage_prev"
	foreach num of numlist 1984/2017 {
		foreach var of local var_list {
			sum `var' if anno==`num', d
			replace `var'=`r(p1)' if `var'<`r(p1)' & anno==`num'
			replace `var'=`r(p99)' if `var'>`r(p99)' & anno==`num'
		}
	}	
	
	* Share of FT and PT workers 
	gen sh_ft=dipendenti_full_time/dip
	gen sh_pt=dipendenti_part_time/dip
	gen sh_det=det/dip
	gen sh_ind=ind/dip
	gen sh_stag=stag/dip
	gen sh_dir=media_dir/dip
	gen sh_ope=media_ope/dip
	gen sh_imp=media_imp/dip
	gen sh_app=media_app/dip
	gen sh_nc=media_nc/dip
	
	gen lresidenti=ln(residenti)
	
	gen codice_comune=codice_comune_old
	merge m:1 codice_comune anno using "data/governi_elezioni_1986_2020_expanded_fixed.dta"

	drop if _merge==2
	drop _merge codice_comune

	merge m:1 provincia_sede using "data/MI_rate_province.dta", gen(m1)
	assert m1!=1 
	drop if m1==2
	drop m1

	replace MI_rate=MI_rate_v2 if MI_rate==. 
	assert MI_rate!=.
	drop MI_rate_v2
	
	replace donation=donation_v2 if donation==. 
	bys regione anno: egen donation_mean=mean(donation)
	replace donation=donation_mean if donation==.
	assert donation!=.
	drop donation_mean donation_v2
	
	replace daily_newsp=daily_newsp_v2 if daily_newsp==.  
	
	xtile qMI_rate=MI_rate, n(2)
	xtile qturnout1=turnout1 , n(3)
	replace qturnout1=999 if qturnout1==. 
	assert qturnout1!=. 
	tab qturnout1, gen(d_turn)
	bys regione anno: egen turnout1_mean=mean(turnout1)
	replace turnout1=turnout1_mean if turnout1==.
	
	replace spectrum=8 if spectrum==. 
	assert spectrum!=.
	
	gen spectrum_agg=1 if spectrum==1 | spectrum==2
	replace spectrum_agg=2 if spectrum==3
	replace spectrum_agg=3 if spectrum==4 | spectrum==5
	replace spectrum_agg=4 if spectrum==6
	replace spectrum_agg=5 if spectrum==8
	
	gen spectrum_cont=-1 if spectrum_agg==1
	replace spectrum_cont=1 if spectrum_agg==3
	replace spectrum_cont=0 if spectrum_cont==.
	
	bys regione anno: egen educ_dg_mean=mean(educ_dg)
	replace educ_dg= educ_dg_mean if educ_dg==.
	
	
	*** Merge in shocks
	gen codice_comune = codice_comune_old
	merge m:1 codice_comune d0 anno using "data/shocks_to_merge.dta",keepusing(d0)
	drop if _merge==2
	drop codice_comune
	gen b=1 if _merge==3
	bys strata: egen bb=total(b)
	assert bb==0 | bb==1
	
	drop if bb==0
	drop bb b _merge


	* Bin up end points
	local lower_bin=`l_window'+1
	local upper_bin=`u_window'+1
	
	foreach num of numlist `upper_bin'/34 {
		replace dp`upper_bin'=1 if dp`num'==1
	}

	foreach num of numlist `lower_bin'/34 {
		replace dm`lower_bin'=1 if dm`num'==1
	}
	
	* Balanced Sample
	gen balanced_temp=1 if d0==1
	foreach num of numlist 1/`u_window' {
		replace balanced_temp=1 if dp`num'==1
	}
	foreach num of numlist 1/`l_window' {
		replace balanced_temp=1 if dm`num'==1
	}
	
	bys codice_comune_final: egen balanced=total(balanced_temp)
	
	gen check=`u_window'+`l_window'+1
	
	gen event_time=0 if d0==1
	foreach num of numlist 1/34 {
	replace event_time=-`num' if dm`num'==1 
	replace event_time=`num' if dp`num'==1
	}
	
	* Interactions between event time dummies and treatment
	gen d0_T=d0*treated
	foreach num of numlist 1/34 {
	gen dp`num'_T= dp`num'*treated
	gen dm`num'_T= dm`num'*treated
	}	
	
	
	* Generate cumulative outcomes
	local var_list "birth_ia birth_ia_re death_ia death_ia_susp death_ia_def death_ia_temp prev_not_empl first_e"
	foreach var of local var_list {
		
		bys codice_comune_final (anno): gen `var'c=sum(`var')
		gen l`var'c=ln(`var'c)
	}
	
	* Gen shares
	local var_list "birth_ia birth_ia_re death_ia death_ia_susp death_ia_def death_ia_temp"
	foreach var of local var_list {
		gen temp=n_imp if event_time==-1
		bys codice_comune_final: egen n_imp_tm1=mean(temp)
		gen s`var'=`var'/n_imp_tm1
		drop temp n_imp_tm1
	}
	
	*Gen shares
	foreach var of varlist first_e prev_not_empl first_e30 first_e3140 first_e4150 first_e51 first_e30M first_e3140M first_e4150M first_e51M prev_not_empl30 prev_not_empl3140 prev_not_empl4150 prev_not_empl51 prev_not_empl30M prev_not_empl3140M prev_not_empl4150M prev_not_empl51M first_eI prev_notemplI dip2 dip_m0_n dip_m0_o dip_m1_n dip_m1_o dip_m2_n dip_m2_o dip_m3_n dip_m3_o dip_m4_n dip_m4_o dip_m5_n dip_m5_o dip_m9_n dip_m9_o ret_tot_m0_n ret_tot_m0_o ret_tot_m1_n ret_tot_m1_o ret_tot_m2_n ret_tot_m2_o ret_tot_m3_n ret_tot_m3_o ret_tot_m4_n ret_tot_m4_o ret_tot_m5_n ret_tot_m5_o ret_tot_m9_n ret_tot_m9_o ret_av_m0_n ret_av_m0_o ret_av_m1_n ret_av_m1_o ret_av_m2_n ret_av_m2_o ret_av_m3_n ret_av_m3_o ret_av_m4_n ret_av_m4_o ret_av_m5_n ret_av_m5_o ret_av_m9_n ret_av_m9_o {
		replace `var'=0 if `var'==.
		gen temp=dip if event_time==-1
		bys codice_comune_final: egen n_dip_tm1=mean(temp)
		gen s`var'=`var'/n_dip_tm1
		drop temp n_dip_tm1
		
	}
	
	* Weights
	gen temp=n_imp if event_time==-1
	bys codice_comune_final: egen n_imp_tm1=mean(temp)
	gen ln_imp_tm1=ln(n_imp_tm1)
		
	* Aggregate for diff-in-diff
	gen d_agg=1 if event_time>=0 & event_time!=.
	replace d_agg=0 if d_agg==.
	label var d_agg "Post"
	gen d_agg_T=d_agg*treated
	label var d_agg_T "Post*T"

	gen dip_media=(dipendenti_gen+dipendenti_feb +dipendenti_mar +dipendenti_apr+dipendenti_mag+dipendenti_giu + ///
		dipendenti_lug+dipendenti_ago+dipendenti_set+dipendenti_ott+dipendenti_nov+dipendenti_dic)/12
	gen adip_media=asinh(dip_media)
	gen aret_av=asinh(ret_av)
	gen sfirst_eM=sfirst_e30M +sfirst_e3140M +sfirst_e4150M +sfirst_e51M
	gen first_eM=first_e30M +first_e3140M +first_e4150M +first_e51M
	gen sprev_not_emplM=sprev_not_empl30M+ sprev_not_empl3140M +sprev_not_empl4150M+ sprev_not_empl51M
	gen prev_not_emplM=prev_not_empl30M+ prev_not_empl3140M +prev_not_empl4150M+ prev_not_empl51M
	
	local var_list "n_az n_imp dip ret_comp ret_av dip_media dipendenti_full_time dipendenti_part_time birth_ia death_ia ret_comp_conn ret_comp_notconn ret_comp_conn_m ret_av_conn ret_av_notconn ret_av_conn_m ret_p10 ret_p25 ret_p50 ret_p75 ret_p90 dip2 dip_m0_n dip_m0_o dip_m1_n dip_m1_o dip_m2_n dip_m2_o dip_m3_n dip_m3_o dip_m4_n dip_m4_o dip_m5_n dip_m5_o dip_m9_n dip_m9_o ret_tot_m0_n ret_tot_m0_o ret_tot_m1_n ret_tot_m1_o ret_tot_m2_n ret_tot_m2_o ret_tot_m3_n ret_tot_m3_o ret_tot_m4_n ret_tot_m4_o ret_tot_m5_n ret_tot_m5_o ret_tot_m9_n ret_tot_m9_o ret_av_m0_n ret_av_m0_o ret_av_m1_n ret_av_m1_o ret_av_m2_n ret_av_m2_o ret_av_m3_n ret_av_m3_o ret_av_m4_n ret_av_m4_o ret_av_m5_n ret_av_m5_o ret_av_m9_n ret_av_m9_o wage giorni_retribuiti giorni_dip wage_prev_not wage_prev"
	foreach var of local var_list {
		gen l`var'=log(`var')
	}	
	
	* Generate file for pairing
	preserve
		keep if d0==1
		keep anno codice_comune_old strata d0 ln_imp_tm1
		sort strata
		export excel using "data\Muni_Pairing${d}_comm.xls", firstrow(variables) replace
	restore
	
	label var dip_media "Av. N Empl"	
	label var fr_az_1d_at_1 "1d-Ateco 1"
	label var fr_az_1d_at_2 "1d-Ateco 2"
	label var fr_az_1d_at_3 "1d-Ateco 3"
	label var fr_az_1d_at_4 "1d-Ateco 4"
	label var fr_az_1d_at_5 "1d-Ateco 5"
	label var fr_az_1d_at_6 "1d-Ateco 6"
	label var fr_az_1d_at_7 "1d-Ateco 7"
	label var fr_az_1d_at_8 "1d-Ateco 8"
	label var fr_az_1d_at_9 "1d-Ateco 9"
	label var fr_az_1d_at_10 "1d-Ateco 10"	
	label var media_dir "Av. N of Managers"
	label var media_imp "Av. N of White C. Workers"
	label var media_ope "Av. N of Blue C. Workers"
	label var media_app "Av. N of Apprentices"
	label var media_nc "Av. N of Other Workers."
	label var ret_comp "Wage Bill"
	label var ret_av "Av. Earnings"
	label var retmedmens_dir "Wage Bill - Managers"
	label var retmedmens_imp "Wage Bill - White C."
	label var retmedmens_ope "Wage Bill - Blue C."
	label var retmedmens_app "Wage Bill - Apprent."
	label var retmedmens_nc "Wage Bill - Others"	
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var stag "N of Seasonal Workers"
	label var ind "N of Perm. Workers"
	label var det "N of Temp. Workers"
	label var f "Natural Person"
	label var residenti "Residents"
	label var dip_media "Av. N of Workers"
	label var media_dir "Av. N of Managers"
	label var media_imp "Av. N of White C. Workers"
	label var media_ope "Av. N of Blue C. Workers"
	label var media_app "Av. N of Apprentices"
	label var media_nc "Av. N of Other Workers"
	label var ret_comp "Wage Bill"
	label var ret_av "Av. Earnings"
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var adip_media "Asinh(Av. N of Workers)"
	label var dip_media "Av. N of Workers"
	label var media_dir "Av. N of Managers"
	label var media_imp "Av. N of White C. Workers"
	label var media_ope "Av. N of Blue C. Workers"
	label var media_app "Av. N of Apprentices"
	label var media_nc "Av. N of Other Workers."
	label var ret_comp "Wage Bill"
	label var ret_av "Av. Earnings"	
	label var ldip_media "Log N of Employees"
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var det "N of Temp. Workers"
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var stag "N of Seasonal Workers"
	label var ind "N of Perm. Workers"
	label var det "N of Temp. Workers"
	label var ldip_media "Log(Av. N Empl)"
	label var ldip "Log(N Empl)"
	label var ldip_media "Log(Av. N Empl)"
	label var sh_ft "Share FT"
	label var sh_pt "Share PT"
	label var sh_det "Share Temp."
	label var sh_ind "Share Perm."
	label var sh_stag "Share Seasonal"
	label var sh_dir "Share Manager" 
	label var sh_ope "Share Blue C."
	label var sh_imp "Share White C."
	label var sh_app "Share Apprent."
	label var sh_nc "Share Other"
	label var n_az "N Establishments"
	label var n_imp "N Firms"
	label var ln_az "Log(N Establishments)"
	label var ln_imp "Log(N Firms)"
	label var lret_comp "Log(Wage Bill)"
	label var lret_av "Log(Av. Earnings)"
	label var birth "# Entries"
	label var death "# Exits"
	label var birth_re "# Reactivated Establ."
	label var death_temp "# Temp. Exits"
	label var death_def "# Perm. Exits"
	label var death_susp "# Suspended Eastabl."
	label var birth_ia "# Entries (Firms)"
	label var death_ia "# Exits (Firms)"
	label var birth_ia_re "# Reactivated Firms"
	label var death_ia_temp "# Temp. Exits  (Firms)"
	label var death_ia_def "# Perm. Exits (Firms)"
	label var death_ia_susp "# Suspended Firms"
	label var abirth "A(# Entries)"
	label var adeath "A(# Exits)"
	label var abirth_re "A(# React. Establ.)"
	label var adeath_temp "A(# Temp. Exits)"
	label var adeath_def "A(# Perm. Exits)"
	label var adeath_susp "A(# Susp. Eastabl.)"
	label var abirth_ia "A(# Entries) - Firms"
	label var adeath_ia "A(# Exits) - Firms"
	label var abirth_ia_re "A(# React.) - Firms"
	label var adeath_ia_temp "A(# Temp. Exits) - Firms"
	label var adeath_ia_def "A(# Perm. Exits) - Firms"
	label var adeath_ia_susp "A(# Susp.) - Firms"
	label var lresidenti "Log (Residents)"
	label var lbirth_iac "Log(Entries Cum.)"
	label var ldeath_iac "Log(Exits Cum.)"
	label var lbirth_ia_rec "Log(React. Cum)" 
	label var ldeath_ia_defc "Log(Perm. Exits Cum.)"
	label var ldeath_ia_tempc "Log(Temp. Exits Cum.)"
	label var ldeath_ia_suspc "Log(Susp. Cum)"
	label var sfirst_e "Share New Entrants"
	label var sprev_not_empl "Share Prev. Not Employed" 
	label var lfirst_ec "Log(New Entrants Cum.)"
	label var lprev_not_emplc "Log(Prev. Not Employed Cum.)" 
	label var sbirth_ia "Share Entries"
	label var sdeath_ia "Share Exists"
	label var sbirth_ia_re "Share Reactivation" 
	label var sdeath_ia_def "Share Perm. Exits"
	label var sdeath_ia_temp "Share Temp. Exists"
	label var sdeath_ia_susp "Share Susp."
	label var residenti "Residents"
	label var birth_iac "Entries Cum."
	label var death_iac "Deaths Cum."
	label var birth_ia_rec "React. Cum." 
	label var death_ia_defc "Perm. Exits Cum."
	label var death_ia_tempc "Temp. Exits Cum."
	label var death_ia_suspc "Susp. Cum."
	label var first_ec "New Entrants Cum."
	label var prev_not_emplc "Prev. Not Empl. Cum."
	label var sfirst_eM "Share Male New Entrants"
	label var sfirst_e30M "Share Male New Entrants <=30"
	label var sfirst_e3140M "Share Male New Entrants 31-40"
	label var sfirst_e4150M "Share Male New Entrants 41-50"
	label var sfirst_e51M "Share Male New Entrants >=51"
	label var first_eM "N Male New Entrants"
	label var first_e30M "N Male New Entrants <=30"
	label var first_e3140M "N Male New Entrants 31-40"
	label var first_e4150M "N Male New Entrants 41-50"
	label var first_e51M "N Male New Entrants >=51"
	label var sfirst_e30 "Share New Entrants <=30"
	label var sfirst_e3140 "Share New Entrants 31-40"
	label var sfirst_e4150 "Share New Entrants 41-50"
	label var sfirst_e51 "Share New Entrants >=51"
	label var first_e30 "N New Entrants <=30"
	label var first_e3140 "N New Entrants 31-40"
	label var first_e4150 "N New Entrants 41-50"
	label var first_e51 "N New Entrants >=51"
	label var sprev_not_emplM "Share Male Prev. Not Employed"
	label var sprev_not_empl30M "Share Male Prev. Not Employed <=30"
	label var sprev_not_empl3140M "Share Male Prev. Not Employed 31-40"
	label var sprev_not_empl4150M "Share Male Prev. Not Employed 41-50"
	label var sprev_not_empl51M "Share Male Prev. Not Employed >=51"
	label var prev_not_emplM "N Male Prev. Not Employed"
	label var prev_not_empl30M "N Male Prev. Not Employed <=30"
	label var prev_not_empl3140M "N Male Prev. Not Employed 31-40"
	label var prev_not_empl4150M "N Male Prev. Not Employed 41-50"
	label var prev_not_empl51M "N Male Prev. Not Employed >=51"
	label var sprev_not_empl30 "Share Prev. Not Employed <=30"
	label var sprev_not_empl3140 "Share Prev. Not Employed 31-40"
	label var sprev_not_empl4150 "Share Prev. Not Employed 41-50"
	label var sprev_not_empl51 "Share Prev. Not Employed >=51"
	label var prev_not_empl30 "N Prev. Not Employed <=30"
	label var prev_not_empl3140 "N Prev. Not Employed 31-40"
	label var prev_not_empl4150 "N Prev. Not Employed 41-50"
	label var prev_not_empl51 "N Prev. Not Employed >=51"
	label variable ret_p10 "10th pct Earnings"
	label variable ret_p25 "25th pct Earnings"
	label variable ret_p50 "50th pct Earnings"
	label variable ret_p75 "75th pct Earnings"
	label variable ret_p90 "90th pct Earnings"
	
	gen qMI_d=(qMI_rate==2)
	label var qMI_d "Share Above Mediam MI"
	
	foreach var of varlist ret_comp_M retmedmens_app	retmedmens_dir	retmedmens_imp	retmedmens_nc	retmedmens_ope {
	    local l`var': variable label `var'
	    gen `var'_M=`var'/1000000
		label var `var'_M "`l`var'' - Million"
	}
	
*** Save final dataset
	if "`one_shock_overall'"=="no" & "`one_shock_per_muni'"=="no" & "`select_bal'"=="no" & `same_region'==0 & `l_window'==5 & `u_window'==9 {
		save "data/Mafia_Unrelated_CCDs_INPS.dta", replace
	}
	
end	

*------------------------------------------------------------------------------*
*					Build Final Dataset : Spillovers
*------------------------------------------------------------------------------*
						
capture program drop build_final_spil
program define build_final_spil
	syntax, l_window(integer) ///
		u_window(integer) same_region(integer) radius(integer)
	
	if `same_region'!=1 & `same_region'!=0 {
		ERROR IN REGION
	}
	
	*** Globals
	global L_event_time=`l_window'-2
	global U_event_time=`u_window'+2
	
	* Define the set of dummies to be included in the regression
	if `l_window'==5 & `u_window'==9 {
		di "M5 P9"
		global event_study_dummies "dm6 dm5 dm4 dm3 dm2 d0 dp1 dp2 dp3 dp4 dp5 dp6 dp7 dp8 dp9 dp10"
		global event_study_dummies_T "dm6_T dm5_T dm4_T dm3_T dm2_T d0_T dp1_T dp2_T dp3_T dp4_T dp5_T dp6_T dp7_T dp8_T dp9_T dp10_T"
		global event_study_dummies_T_table "dm5_T dm4_T dm3_T dm2_T d0_T dp1_T dp2_T dp3_T dp4_T dp5_T dp6_T dp7_T dp8_T dp9_T"
		global event_study_dummies_h "dm6_h dm5_h dm4_h dm3_h dm2_h d0_h dp1_h dp2_h dp3_h dp4_h dp5_h dp6_h dp7_h dp8_h dp9_h dp10_h"
		global event_study_dummies_T_h "dm6_T_h dm5_T_h dm4_T_h dm3_T_h dm2_T_h d0_T_h dp1_T_h dp2_T_h dp3_T_h dp4_T_h dp5_T_h dp6_T_h dp7_T_h dp8_T_h dp9_T_h dp10_T_h" 
		global event_study_dummies_T_table_h "dm5_T_h dm4_T_h dm3_T_h dm2_T_h d0_T_h dp1_T_h dp2_T_h dp3_T_h dp4_T_h dp5_T_h dp6_T_h dp7_T_h dp8_T_h dp9_T_h"
	}
	
	if !((`l_window'==5 & `u_window'==9)) {
		di "ERROR SET UP EVENT TIME DUMMIES"
		ERROR

	}
	
	* Desinenze for naming files correctly
	if `same_region'==1 {
		global d ""
		global r "_r`radius'"
	
	}
	
	if `same_region'==0 {
		global d "_otherregion"
		global r "_r`radius'"
	
	}

	
	use "data\governi_elezioni_1986_2020_expanded.dta", clear
	drop if cod_catastale_comune==""
	xtset cod_catastale_comune_num anno
	rename cod_catastale_comune codice_comune
	drop counter*

	compress
	save "data/governi_elezioni_1986_2020_expanded_fixed.dta", replace

	* This file contains MI rate for all provinces
	keep sigla_provincia MI_rate donation daily_newsp
	duplicates drop
	rename sigla_provincia provincia_sede
	rename MI_rate MI_rate_v2
	rename donation donation_v2
	rename daily_newsp daily_newsp_v2
	save "data/MI_rate_province.dta", replace

	
	use "data/dataset_base_all_shocks_only_matched_muni${d}_spillover${r}.dta", clear
	
	
	replace codice_comune_old=strtrim(codice_comune_old)
	drop if codice_comune_old==""
	
	egen codice_comune_final_num=group(codice_comune_final)
	
	gen above5_temp=(pop_1991>5000 & treated==1)
	replace above5_temp=. if (pop_1991==. & treated==1) | (treated==0)
	bys strata: egen above5=mean(above5_temp)
	
	xtile qpop_1991_temp =pop_1991 if treated==1, n(2)
	bys strata: egen qpop_1991=mean(qpop_1991_temp)
	recode qpop_1991 (1=0) (2=1)
	
	* merge in additional variables
	gen codice_comune=codice_comune_old
	drop *first_e* *prev_not_empl* 
	
	merge m:1 codice_comune anno using "data/counts_new_entrants_vJ2021.dta"
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data\new_entrants_new_firm_1983_2020.dta"
	drop if _m==2
	drop _merge
	
	merge m:1 codice_comune anno using "data\dip_conn_1983_2020.dta"
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data/percentili_wage_1983_2020.dta"
	drop if _merge==2
	drop _merge
	
	merge m:1 codice_comune anno using "data\dip_ret_new_old.dta"
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data/daily_wage_1983_2020.dta" 
	drop if _merge==2
	drop _merge 
	
	merge m:1 codice_comune anno using "data/giorni_retribuiti.dta"
	drop if _merge==2
	drop _merge codice_comune
	gen giorni_dip=giorni_retribuiti/dip
	label var giorni_dip "Days Worked Per Worker"
	
	foreach var of varlist dip_conn dip_notconn dip_conn_m n_imp_conn n_imp_notconn n_imp_conn_m ret_comp_conn ret_comp_notconn ret_comp_conn_m first_e first_e30 first_e3140 first_e4150 first_e51 first_e30M first_e3140M first_e4150M first_e51M prev_not_empl prev_not_empl30 prev_not_empl3140 prev_not_empl4150 prev_not_empl51 prev_not_empl30M prev_not_empl3140M prev_not_empl4150M prev_not_empl51M dip_connt1 dip_connt2 dip_connt3 dip_connq1 dip_connq2 dip_connq3 dip_connq4 first_eI prev_notemplI dip_m0_n dip_m0_o dip_m1_n dip_m1_o dip_m2_n dip_m2_o dip_m3_n dip_m3_o dip_m4_n dip_m4_o dip_m5_n dip_m5_o dip_m9_n dip_m9_o ret_tot_m0_n ret_tot_m0_o ret_tot_m1_n ret_tot_m1_o ret_tot_m2_n ret_tot_m2_o ret_tot_m3_n ret_tot_m3_o ret_tot_m4_n ret_tot_m4_o ret_tot_m5_n ret_tot_m5_o ret_tot_m9_n ret_tot_m9_o wage giorni_retribuiti giorni_dip {
	    replace `var'=0 if `var'==.
	}
	
	gen cpi=.
	replace cpi=32.57902 if anno==1983
	replace cpi=36.09576 if anno==1984
	replace cpi=39.41873 if anno==1985
	replace cpi=41.7143 if anno==1986
	replace cpi=43.6946 if anno==1987
	replace cpi=45.90478 if anno==1988
	replace cpi=48.77834 if anno==1989

	replace cpi=51.92776 if anno==1990
	replace cpi=55.17325 if anno==1991
	replace cpi=58.08121 if anno==1992
	replace cpi=60.76847 if anno==1993
	replace cpi=63.23071 if anno==1994
	replace cpi=66.54111 if anno==1995
	replace cpi=69.2074 if anno==1996
	replace cpi=70.62138 if anno==1997
	replace cpi=72.00208 if anno==1998
	replace cpi=73.19981 if anno==1999

	replace cpi=75.05739 if anno==2000
	replace cpi=77.14787 if anno==2001
	replace cpi=79.0498 if anno==2002
	replace cpi=81.16246 if anno==2003
	replace cpi=82.9535 if anno==2004
	replace cpi=84.60037 if anno==2005
	replace cpi=86.36923 if anno==2006
	replace cpi=87.94956 if anno==2007
	replace cpi=90.89397 if anno==2008
	replace cpi=91.59818 if anno==2009

	replace cpi=92.99553 if anno==2010
	replace cpi=95.5814 if anno==2011
	replace cpi=98.48837 if anno==2012
	replace cpi=99.68993 if anno==2013
	replace cpi=99.93023 if anno==2014
	replace cpi=99.96899 if anno==2015
	replace cpi=99.875 if anno==2016
	replace cpi=101.1 if anno==2017
	replace cpi=102.25 if anno==2018
	replace cpi=102.875 if anno==2019
	replace cpi=102.7333 if anno==2020
	assert cpi!=.
	
	* real earngings
	foreach var of varlist ret_comp retmedmens_dir retmedmens_imp retmedmens_app retmedmens_ope retmedmens_nc retmedmens_tot retribuzione_complessiva_wd retribuzione_complessiva_co retribuzione_complessiva_l retribuzione_complessiva_l2 retribuzione_complessiva_ar ret_comp_wd ret_comp_co ret_comp_l ret_comp_l2 ret_comp_ar ret_comp_M ret_av ret_comp_conn ret_comp_notconn ret_comp_conn_m ret_av_conn ret_av_notconn ret_av_conn_m ret_p10 ret_p25 ret_p50 ret_p75 ret_p90 ret_tot_m0_n ret_tot_m0_o ret_tot_m1_n ret_tot_m1_o ret_tot_m2_n ret_tot_m2_o ret_tot_m3_n ret_tot_m3_o ret_tot_m4_n ret_tot_m4_o ret_tot_m5_n ret_tot_m5_o ret_tot_m9_n ret_tot_m9_o ret_av_m0_n ret_av_m0_o ret_av_m1_n ret_av_m1_o ret_av_m2_n ret_av_m2_o ret_av_m3_n ret_av_m3_o ret_av_m4_n ret_av_m4_o ret_av_m5_n ret_av_m5_o ret_av_m9_n ret_av_m9_o wage {
	    cap drop l`var'
		cap drop ln`var'
		cap drop a`var'
		replace `var'=`var'*100/cpi
	}
	
	* Winzorize at 1 and 99th pct. and generate asinh
	local var_list "residenti media_dir media_imp media_ope media_app media_nc ret_comp retmedmens_nc retmedmens_app retmedmens_ope retmedmens_imp retmedmens_dir dipendenti_full_time dipendenti_part_time stag ind det n_az n_imp dip ret_av birth death birth_re death_def death_temp death_susp birth_ia death_ia birth_ia_re death_ia_def death_ia_temp death_ia_susp dipendenti_gen dipendenti_feb dipendenti_mar dipendenti_apr dipendenti_mag dipendenti_giu dipendenti_lug dipendenti_ago dipendenti_set dipendenti_ott dipendenti_nov dipendenti_dic first_e first_e30 first_e3140 first_e4150 first_e51 first_e30M first_e3140M first_e4150M first_e51M prev_not_empl prev_not_empl30 prev_not_empl3140 prev_not_empl4150 prev_not_empl51 prev_not_empl30M prev_not_empl3140M prev_not_empl4150M prev_not_empl51M dip_conn dip_notconn dip_conn_m dip_connt1 dip_connt2 dip_connt3 dip_connq1 dip_connq2 dip_connq3 dip_connq4 n_imp_conn n_imp_notconn n_imp_conn_m ret_comp_conn ret_comp_notconn ret_comp_conn_m ret_av_conn ret_av_notconn ret_av_conn_m ldip_conn ldip_conn_m ldip_notconn ln_imp_conn ln_imp_notconn ln_imp_conn_m ldip_connt1 ldip_connt2 ldip_connt3 ldip_connq1 ldip_connq2 ldip_connq3 ldip_connq4 ret_p10 ret_p25 ret_p50 ret_p75 ret_p90 first_eI prev_notemplI dip2 dip_m0_n dip_m0_o dip_m1_n dip_m1_o dip_m2_n dip_m2_o dip_m3_n dip_m3_o dip_m4_n dip_m4_o dip_m5_n dip_m5_o dip_m9_n dip_m9_o ret_tot_m0_n ret_tot_m0_o ret_tot_m1_n ret_tot_m1_o ret_tot_m2_n ret_tot_m2_o ret_tot_m3_n ret_tot_m3_o ret_tot_m4_n ret_tot_m4_o ret_tot_m5_n ret_tot_m5_o ret_tot_m9_n ret_tot_m9_o ret_av_m0_n ret_av_m0_o ret_av_m1_n ret_av_m1_o ret_av_m2_n ret_av_m2_o ret_av_m3_n ret_av_m3_o ret_av_m4_n ret_av_m4_o ret_av_m5_n ret_av_m5_o ret_av_m9_n ret_av_m9_o wage giorni_retribuiti giorni_dip"
	foreach num of numlist 1983/2017 {
		foreach var of local var_list {
			sum `var' if anno==`num', d
			replace `var'=`r(p1)' if `var'<`r(p1)' & anno==`num'
			replace `var'=`r(p99)' if `var'>`r(p99)' & anno==`num'
		}
	}
	
	* Share of FT and PT workers 
	gen sh_ft=dipendenti_full_time/dip
	gen sh_pt=dipendenti_part_time/dip
	gen sh_det=det/dip
	gen sh_ind=ind/dip
	gen sh_stag=stag/dip
	gen sh_dir=media_dir/dip
	gen sh_ope=media_ope/dip
	gen sh_imp=media_imp/dip
	gen sh_app=media_app/dip
	gen sh_nc=media_nc/dip
	
	gen lresidenti=ln(residenti)
	
	gen codice_comune=codice_comune_old
	merge m:1 codice_comune anno using "data/governi_elezioni_1986_2020_expanded_fixed.dta"

	drop if _merge==2
	drop _merge codice_comune

	merge m:1 provincia_sede using "data/MI_rate_province.dta", gen(m1)
	assert m1!=1 
	drop if m1==2
	drop m1

	replace MI_rate=MI_rate_v2 if MI_rate==. 
	assert MI_rate!=.
	drop MI_rate_v2
	
	replace donation=donation_v2 if donation==. 
	bys regione anno: egen donation_mean=mean(donation)
	replace donation=donation_mean if donation==.
	assert donation!=.
	drop donation_mean donation_v2
	
	replace daily_newsp=daily_newsp_v2 if daily_newsp==.  
	
	xtile qMI_rate=MI_rate, n(2)
	xtile qturnout1=turnout1 , n(3)
	replace qturnout1=999 if qturnout1==. 
	assert qturnout1!=. 
	tab qturnout1, gen(d_turn)
	bys regione anno: egen turnout1_mean=mean(turnout1)
	replace turnout1=turnout1_mean if turnout1==.
	
	replace spectrum=8 if spectrum==. 
	assert spectrum!=.
	
	gen spectrum_agg=1 if spectrum==1 | spectrum==2
	replace spectrum_agg=2 if spectrum==3
	replace spectrum_agg=3 if spectrum==4 | spectrum==5
	replace spectrum_agg=4 if spectrum==6
	replace spectrum_agg=5 if spectrum==8
	
	gen spectrum_cont=-1 if spectrum_agg==1
	replace spectrum_cont=1 if spectrum_agg==3
	replace spectrum_cont=0 if spectrum_cont==.
	
	bys regione anno: egen educ_dg_mean=mean(educ_dg)
	replace educ_dg= educ_dg_mean if educ_dg==.

	* Bin up end points
	local lower_bin=`l_window'+1
	local upper_bin=`u_window'+1
	
	foreach num of numlist `upper_bin'/34 {
		replace dp`upper_bin'=1 if dp`num'==1
	}

	foreach num of numlist `lower_bin'/34 {
		replace dm`lower_bin'=1 if dm`num'==1
	}
	
	* Balanced Sample
	gen balanced_temp=1 if d0==1
	foreach num of numlist 1/`u_window' {
		replace balanced_temp=1 if dp`num'==1
	}
	foreach num of numlist 1/`l_window' {
		replace balanced_temp=1 if dm`num'==1
	}
	
	bys codice_comune_final: egen balanced=total(balanced_temp)
	
	gen check=`u_window'+`l_window'+1
	
	gen event_time=0 if d0==1
	foreach num of numlist 1/34 {
	replace event_time=-`num' if dm`num'==1 
	replace event_time=`num' if dp`num'==1
	}
	
	* Interactions between event time dummies and treatment
	gen d0_T=d0*treated
	foreach num of numlist 1/34 {
	gen dp`num'_T= dp`num'*treated
	gen dm`num'_T= dm`num'*treated
	}	
	
	
	* Generate cumulative outcomes
	local var_list "birth_ia birth_ia_re death_ia death_ia_susp death_ia_def death_ia_temp prev_not_empl first_e"
	foreach var of local var_list {
		
		bys codice_comune_final (anno): gen `var'c=sum(`var')
		gen l`var'c=ln(`var'c)
	}
	
	* Gen shares
	local var_list "birth_ia birth_ia_re death_ia death_ia_susp death_ia_def death_ia_temp"
	foreach var of local var_list {
		gen temp=n_imp if event_time==-1
		bys codice_comune_final: egen n_imp_tm1=mean(temp)
		gen s`var'=`var'/n_imp_tm1
		drop temp n_imp_tm1
	}
	
	*Gen shares
	foreach var of varlist first_e prev_not_empl first_e30 first_e3140 first_e4150 first_e51 first_e30M first_e3140M first_e4150M first_e51M prev_not_empl30 prev_not_empl3140 prev_not_empl4150 prev_not_empl51 prev_not_empl30M prev_not_empl3140M prev_not_empl4150M prev_not_empl51M first_eI prev_notemplI dip2 dip_m0_n dip_m0_o dip_m1_n dip_m1_o dip_m2_n dip_m2_o dip_m3_n dip_m3_o dip_m4_n dip_m4_o dip_m5_n dip_m5_o dip_m9_n dip_m9_o ret_tot_m0_n ret_tot_m0_o ret_tot_m1_n ret_tot_m1_o ret_tot_m2_n ret_tot_m2_o ret_tot_m3_n ret_tot_m3_o ret_tot_m4_n ret_tot_m4_o ret_tot_m5_n ret_tot_m5_o ret_tot_m9_n ret_tot_m9_o ret_av_m0_n ret_av_m0_o ret_av_m1_n ret_av_m1_o ret_av_m2_n ret_av_m2_o ret_av_m3_n ret_av_m3_o ret_av_m4_n ret_av_m4_o ret_av_m5_n ret_av_m5_o ret_av_m9_n ret_av_m9_o {
		replace `var'=0 if `var'==.
		gen temp=dip if event_time==-1
		bys codice_comune_final: egen n_dip_tm1=mean(temp)
		gen s`var'=`var'/n_dip_tm1
		drop temp n_dip_tm1
		
	}
	
	* Weights
	gen temp=n_imp if event_time==-1
	bys codice_comune_final: egen n_imp_tm1=mean(temp)
	gen ln_imp_tm1=ln(n_imp_tm1)
		
	* Aggregate for diff-in-diff
	gen d_agg=1 if event_time>=0 & event_time!=.
	replace d_agg=0 if d_agg==.
	label var d_agg "Post"
	gen d_agg_T=d_agg*treated
	label var d_agg_T "Post*T"

	gen dip_media=(dipendenti_gen+dipendenti_feb +dipendenti_mar +dipendenti_apr+dipendenti_mag+dipendenti_giu + ///
		dipendenti_lug+dipendenti_ago+dipendenti_set+dipendenti_ott+dipendenti_nov+dipendenti_dic)/12
	gen adip_media=asinh(dip_media)
	gen aret_av=asinh(ret_av)
	gen sfirst_eM=sfirst_e30M +sfirst_e3140M +sfirst_e4150M +sfirst_e51M
	gen first_eM=first_e30M +first_e3140M +first_e4150M +first_e51M
	gen sprev_not_emplM=sprev_not_empl30M+ sprev_not_empl3140M +sprev_not_empl4150M+ sprev_not_empl51M
	gen prev_not_emplM=prev_not_empl30M+ prev_not_empl3140M +prev_not_empl4150M+ prev_not_empl51M
	
	local var_list "n_az n_imp dip ret_comp ret_av dip_media dipendenti_full_time dipendenti_part_time birth_ia death_ia ret_comp_conn ret_comp_notconn ret_comp_conn_m ret_av_conn ret_av_notconn ret_av_conn_m ret_p10 ret_p25 ret_p50 ret_p75 ret_p90 dip2 dip_m0_n dip_m0_o dip_m1_n dip_m1_o dip_m2_n dip_m2_o dip_m3_n dip_m3_o dip_m4_n dip_m4_o dip_m5_n dip_m5_o dip_m9_n dip_m9_o ret_tot_m0_n ret_tot_m0_o ret_tot_m1_n ret_tot_m1_o ret_tot_m2_n ret_tot_m2_o ret_tot_m3_n ret_tot_m3_o ret_tot_m4_n ret_tot_m4_o ret_tot_m5_n ret_tot_m5_o ret_tot_m9_n ret_tot_m9_o ret_av_m0_n ret_av_m0_o ret_av_m1_n ret_av_m1_o ret_av_m2_n ret_av_m2_o ret_av_m3_n ret_av_m3_o ret_av_m4_n ret_av_m4_o ret_av_m5_n ret_av_m5_o ret_av_m9_n ret_av_m9_o wage giorni_retribuiti giorni_dip"
	foreach var of local var_list {
		gen l`var'=log(`var')
	}	
	
	label var dip_media "Av. N Empl"	
	label var fr_az_1d_at_1 "1d-Ateco 1"
	label var fr_az_1d_at_2 "1d-Ateco 2"
	label var fr_az_1d_at_3 "1d-Ateco 3"
	label var fr_az_1d_at_4 "1d-Ateco 4"
	label var fr_az_1d_at_5 "1d-Ateco 5"
	label var fr_az_1d_at_6 "1d-Ateco 6"
	label var fr_az_1d_at_7 "1d-Ateco 7"
	label var fr_az_1d_at_8 "1d-Ateco 8"
	label var fr_az_1d_at_9 "1d-Ateco 9"
	label var fr_az_1d_at_10 "1d-Ateco 10"	
	label var media_dir "Av. N of Managers"
	label var media_imp "Av. N of White C. Workers"
	label var media_ope "Av. N of Blue C. Workers"
	label var media_app "Av. N of Apprentices"
	label var media_nc "Av. N of Other Workers."
	label var ret_comp "Wage Bill"
	label var ret_av "Av. Earnings"
	label var retmedmens_dir "Wage Bill - Managers"
	label var retmedmens_imp "Wage Bill - White C."
	label var retmedmens_ope "Wage Bill - Blue C."
	label var retmedmens_app "Wage Bill - Apprent."
	label var retmedmens_nc "Wage Bill - Others"	
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var stag "N of Seasonal Workers"
	label var ind "N of Perm. Workers"
	label var det "N of Temp. Workers"
	label var f "Natural Person"
	label var residenti "Residents"
	label var dip_media "Av. N of Workers"
	label var media_dir "Av. N of Managers"
	label var media_imp "Av. N of White C. Workers"
	label var media_ope "Av. N of Blue C. Workers"
	label var media_app "Av. N of Apprentices"
	label var media_nc "Av. N of Other Workers"
	label var ret_comp "Wage Bill"
	label var ret_av "Av. Earnings"	
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var adip_media "Asinh(Av. N of Workers)"
	label var dip_media "Av. N of Workers"
	label var media_dir "Av. N of Managers"
	label var media_imp "Av. N of White C. Workers"
	label var media_ope "Av. N of Blue C. Workers"
	label var media_app "Av. N of Apprentices"
	label var media_nc "Av. N of Other Workers."
	label var ret_comp "Wage Bill"
	label var ret_av "Av. Earnings"
	label var ldip_media "Log N of Employees"
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var det "N of Temp. Workers"
	label var dip "N of Employees"
	label var dipendenti_part_time "N of PT Workers"
	label var dipendenti_full_time "N of FT Workers"
	label var stag "N of Seasonal Workers"
	label var ind "N of Perm. Workers"
	label var det "N of Temp. Workers"
	label var ldip_media "Log(Av. N Empl)"
	label var ldip "Log(N Empl)"
	label var ldip_media "Log(Av. N Empl)"
	label var sh_ft "Share FT"
	label var sh_pt "Share PT"
	label var sh_det "Share Temp."
	label var sh_ind "Share Perm."
	label var sh_stag "Share Seasonal"
	label var sh_dir "Share Manager" 
	label var sh_ope "Share Blue C."
	label var sh_imp "Share White C."
	label var sh_app "Share Apprent."
	label var sh_nc "Share Other"
	label var n_az "N Establishments"
	label var n_imp "N Firms"
	label var ln_az "Log(N Establishments)"
	label var ln_imp "Log(N Firms)"
	label var lret_comp "Log(Wage Bill)"
	label var lret_av "Log(Av. Earnings)"
	label var birth "# Entries"
	label var death "# Exits"
	label var birth_re "# Reactivated Establ."
	label var death_temp "# Temp. Exits"
	label var death_def "# Perm. Exits"
	label var death_susp "# Suspended Eastabl."
	label var birth_ia "# Entries (Firms)"
	label var death_ia "# Exits (Firms)"
	label var birth_ia_re "# Reactivated Firms"
	label var death_ia_temp "# Temp. Exits  (Firms)"
	label var death_ia_def "# Perm. Exits (Firms)"
	label var death_ia_susp "# Suspended Firms"
	label var abirth "A(# Entries)"
	label var adeath "A(# Exits)"
	label var abirth_re "A(# React. Establ.)"
	label var adeath_temp "A(# Temp. Exits)"
	label var adeath_def "A(# Perm. Exits)"
	label var adeath_susp "A(# Susp. Eastabl.)"
	label var abirth_ia "A(# Entries) - Firms"
	label var adeath_ia "A(# Exits) - Firms"
	label var abirth_ia_re "A(# React.) - Firms"
	label var adeath_ia_temp "A(# Temp. Exits) - Firms"
	label var adeath_ia_def "A(# Perm. Exits) - Firms"
	label var adeath_ia_susp "A(# Susp.) - Firms"
	label var lresidenti "Log (Residents)"
	label var lbirth_iac "Log(Entries Cum.)"
	label var ldeath_iac "Log(Exits Cum.)"
	label var lbirth_ia_rec "Log(React. Cum)" 
	label var ldeath_ia_defc "Log(Perm. Exits Cum.)"
	label var ldeath_ia_tempc "Log(Temp. Exits Cum.)"
	label var ldeath_ia_suspc "Log(Susp. Cum)"
	label var sfirst_e "Share New Entrants"
	label var sprev_not_empl "Share Prev. Not Employed" 
	label var lfirst_ec "Log(New Entrants Cum.)"
	label var lprev_not_emplc "Log(Prev. Not Employed Cum.)" 
	label var sbirth_ia "Share Entries"
	label var sdeath_ia "Share Exists"
	label var sbirth_ia_re "Share Reactivation" 
	label var sdeath_ia_def "Share Perm. Exits"
	label var sdeath_ia_temp "Share Temp. Exists"
	label var sdeath_ia_susp "Share Susp."
	label var residenti "Residents"
	label var birth_iac "Entries Cum."
	label var death_iac "Deaths Cum."
	label var birth_ia_rec "React. Cum." 
	label var death_ia_defc "Perm. Exits Cum."
	label var death_ia_tempc "Temp. Exits Cum."
	label var death_ia_suspc "Susp. Cum."
	label var first_ec "New Entrants Cum."
	label var prev_not_emplc "Prev. Not Empl. Cum."
	label var sfirst_eM "Share Male New Entrants"
	label var sfirst_e30M "Share Male New Entrants <=30"
	label var sfirst_e3140M "Share Male New Entrants 31-40"
	label var sfirst_e4150M "Share Male New Entrants 41-50"
	label var sfirst_e51M "Share Male New Entrants >=51"
	label var first_eM "N Male New Entrants"
	label var first_e30M "N Male New Entrants <=30"
	label var first_e3140M "N Male New Entrants 31-40"
	label var first_e4150M "N Male New Entrants 41-50"
	label var first_e51M "N Male New Entrants >=51"
	label var sfirst_e30 "Share New Entrants <=30"
	label var sfirst_e3140 "Share New Entrants 31-40"
	label var sfirst_e4150 "Share New Entrants 41-50"
	label var sfirst_e51 "Share New Entrants >=51"
	label var first_e30 "N New Entrants <=30"
	label var first_e3140 "N New Entrants 31-40"
	label var first_e4150 "N New Entrants 41-50"
	label var first_e51 "N New Entrants >=51"
	label var sprev_not_emplM "Share Male Prev. Not Employed"
	label var sprev_not_empl30M "Share Male Prev. Not Employed <=30"
	label var sprev_not_empl3140M "Share Male Prev. Not Employed 31-40"
	label var sprev_not_empl4150M "Share Male Prev. Not Employed 41-50"
	label var sprev_not_empl51M "Share Male Prev. Not Employed >=51"
	label var prev_not_emplM "N Male Prev. Not Employed"
	label var prev_not_empl30M "N Male Prev. Not Employed <=30"
	label var prev_not_empl3140M "N Male Prev. Not Employed 31-40"
	label var prev_not_empl4150M "N Male Prev. Not Employed 41-50"
	label var prev_not_empl51M "N Male Prev. Not Employed >=51"
	label var sprev_not_empl30 "Share Prev. Not Employed <=30"
	label var sprev_not_empl3140 "Share Prev. Not Employed 31-40"
	label var sprev_not_empl4150 "Share Prev. Not Employed 41-50"
	label var sprev_not_empl51 "Share Prev. Not Employed >=51"
	label var prev_not_empl30 "N Prev. Not Employed <=30"
	label var prev_not_empl3140 "N Prev. Not Employed 31-40"
	label var prev_not_empl4150 "N Prev. Not Employed 41-50"
	label var prev_not_empl51 "N Prev. Not Employed >=51"
	label variable ret_p10 "10th pct Earnings"
	label variable ret_p25 "25th pct Earnings"
	label variable ret_p50 "50th pct Earnings"
	label variable ret_p75 "75th pct Earnings"
	label variable ret_p90 "90th pct Earnings"
	
	gen qMI_d=(qMI_rate==2)
	label var qMI_d "Share Above Mediam MI"
	
	foreach var of varlist ret_comp_M retmedmens_app	retmedmens_dir	retmedmens_imp	retmedmens_nc	retmedmens_ope {
	    local l`var': variable label `var'
	    gen `var'_M=`var'/1000000
		label var `var'_M "`l`var'' - Million"
	}
	
*** Save final dataset
	if `same_region'==0 & `l_window'==5 & `u_window'==9 & `radius'==20 {
		save "data/Spillovers_20km_INPS.dta", replace
	}
	
end	

	
********************************************************************************
*								RUN MAIN PROGRAM
********************************************************************************
main
exit
