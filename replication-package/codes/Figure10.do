
*** Figure 10 

use "data/Basline_INPS.dta", clear

rename dh_sh_not_prev_gov_1 dh_sh_np_1 

foreach h dh_sh_np_1 {
	
	local var_list "ldip ln_imp"
	foreach y of local var_list {
		
		* Below Median
		reghdfe `y' dm6 dm5 dm4 dm3 dm2 /*dm1*/ d0 dp1 dp2 dp3 dp4 dp5 dp6 dp7 dp8 dp9 dp10 ///
		dm6_T dm5_T dm4_T dm3_T dm2_T /*dm1_T*/ d0_T dp1_T dp2_T dp3_T dp4_T dp5_T dp6_T dp7_T dp8_T dp9_T dp10_T ///
			if `h'==0 [aweight=ln_imp_tm1], ///
			absorb(codice_comune_final_num regione_anno) cluster(codice_comune_num)
		parmest, saving("data/`y'_hetero_below.dta", replace)
		
		* Above Median	
		reghdfe `y' dm6 dm5 dm4 dm3 dm2 /*dm1*/ d0 dp1 dp2 dp3 dp4 dp5 dp6 dp7 dp8 dp9 dp10 ///
		dm6_T dm5_T dm4_T dm3_T dm2_T /*dm1_T*/ d0_T dp1_T dp2_T dp3_T dp4_T dp5_T dp6_T dp7_T dp8_T dp9_T dp10_T ///
			if `h'==1 [aweight=ln_imp_tm1], ///
			absorb(codice_comune_final_num regione_anno) cluster(codice_comune_num)
		parmest, saving("data/`y'_hetero_above.dta", replace)

	}
}

** Panel A
use "data/ldip_hetero_below.dta", clear

foreach var of varlist estimate stderr min95 max95 {
	rename `var' `var'_main
}
merge 1:1 parm using "data/ldip_hetero_above.dta"
assert _merge==3
drop _merge


gen temp=substr(parm,-2,2)
keep if temp=="_T"
drop temp
gen temp=substr(parm,-3,1)
replace temp="-" + temp if substr(parm,2,1)=="m"
replace temp="10" if substr(parm,3,2)=="10"

rename temp event_time
destring event_time, replace
local new = _N + 2
set obs `new'
replace event_time=-1 if event_time==.
keep if event_time>-5 & event_time<10
replace estimate=0 if event_time==-1
replace estimate_main=0 if event_time==-1

sort event_time

graph twoway (scatter estimate_main event_time, mcolor(dknavy) lcolor(dknavy) msymbol(square) connect(direct)) ///
	(rcap min95_main max95_main event_time, lcolor(dknavy)) ///
	(scatter estimate event_time, mcolor(orange) lcolor(orange) msymbol(triangle) connect(direct)) ///
	(rcap min95 max95 event_time, lcolor(orange)), ///
	title("Log(N Employees)") xtitle("Years Relative to CCD") ///
	ylabel(#4) xlabel(-5(1)9, nogrid) legend(position(6) cols(2) order(1 "Below-Median Share of Non-Incumbent Politicians" 3 "Above-Median Share of Non-Incumbent Politicians")) xline(-0.5, lcolor(red) lpattern(dash)) ///
	graphregion(color(white)) bgcolor(white)			
graph export "figures/Figure10_PanelA.pdf", replace

** Panel B
use "data/ln_imp_hetero_below.dta", clear

foreach var of varlist estimate stderr min95 max95 {
	rename `var' `var'_main
}
merge 1:1 parm using "data/ln_imp_hetero_above.dta"
assert _merge==3
drop _merge


gen temp=substr(parm,-2,2)
keep if temp=="_T"
drop temp
gen temp=substr(parm,-3,1)
replace temp="-" + temp if substr(parm,2,1)=="m"
replace temp="10" if substr(parm,3,2)=="10"

rename temp event_time
destring event_time, replace
local new = _N + 2
set obs `new'
replace event_time=-1 if event_time==.
keep if event_time>-5 & event_time<10
replace estimate=0 if event_time==-1
replace estimate_main=0 if event_time==-1

sort event_time

graph twoway (scatter estimate_main event_time, mcolor(dknavy) lcolor(dknavy) msymbol(square) connect(direct)) ///
	(rcap min95_main max95_main event_time, lcolor(dknavy)) ///
	(scatter estimate event_time, mcolor(orange) lcolor(orange) msymbol(triangle) connect(direct)) ///
	(rcap min95 max95 event_time, lcolor(orange)), ///
	title("Log(N Firms)") xtitle("Years Relative to CCD") ///
	ylabel(#4) xlabel(-5(1)9, nogrid) legend(position(6) cols(2) order(1 "Below-Median Share of Non-Incumbent Politicians" 3 "Above-Median Share of Non-Incumbent Politicians")) xline(-0.5, lcolor(red) lpattern(dash)) ///
	graphregion(color(white)) bgcolor(white)			
graph export "figures/Figure10_PanelB.pdf", replace

** Inline number
use "data\variables_for_heterogeneity_clean.dta", clear
sum h_sh_not_prev_gov_1, d
di "Median `r(p50)'"
