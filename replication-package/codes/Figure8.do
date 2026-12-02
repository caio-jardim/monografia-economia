*** Figure 8

use "data/Basline_INPS.dta", clear

local var_list "ln_imp_mafia ln_imp_nomafia ldip_mafia ldip_nomafia"
foreach y of local var_list {


	reghdfe `y' dm6 dm5 dm4 dm3 dm2 /*dm1*/ d0 dp1 dp2 dp3 dp4 dp5 dp6 dp7 dp8 dp9 dp10 ///
		dm6_T dm5_T dm4_T dm3_T dm2_T /*dm1_T*/ d0_T dp1_T dp2_T dp3_T dp4_T dp5_T dp6_T dp7_T dp8_T dp9_T dp10_T ///
		[aweight=ln_imp_tm1], ///
		absorb(codice_comune_final_num regione_anno) cluster(codice_comune_num)
	parmest, saving("data/`y'_baseline.dta", replace)	
	
}

** Panel A	
use "data/ln_imp_mafia_baseline.dta", clear

foreach var of varlist estimate min95 max95 {
	rename `var' `var'_main
}
merge 1:1 parm using "data/ln_imp_nomafia_baseline.dta"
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
keep if event_time>-6 & event_time<10
replace estimate=0 if event_time==-1
replace estimate_main=0 if event_time==-1

sort event_time

graph twoway (scatter estimate_main event_time, mcolor(dknavy) lcolor(dknavy) msymbol(square) connect(direct)) ///
	(rcap min95_main max95_main event_time, lcolor(dknavy)) ///
	(scatter estimate event_time, mcolor(orange) lcolor(orange) msymbol(triangle) connect(direct)) ///
	(rcap min95 max95 event_time, lcolor(orange)), ///
	title("Log(N Firms)") xtitle("Years Relative to CCD") ///
	ylabel(#4) xlabel(-5(1)9, nogrid) legend(position(6) cols(2) order(1 "Mafia Sectors" 3 "Non-Mafia Sectors")) xline(-0.5, lcolor(red) lpattern(dash)) ///
	graphregion(color(white)) bgcolor(white)			
graph export "figures/Figure8_PanelA.pdf", replace

** Panel B	
use "data/ldip_mafia_baseline.dta", clear

foreach var of varlist estimate min95 max95 {
	rename `var' `var'_main
}
merge 1:1 parm using "data/ldip_nomafia_baseline.dta"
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
keep if event_time>-6 & event_time<10
replace estimate=0 if event_time==-1
replace estimate_main=0 if event_time==-1

sort event_time

graph twoway (scatter estimate_main event_time, mcolor(dknavy) lcolor(dknavy) msymbol(square) connect(direct)) ///
	(rcap min95_main max95_main event_time, lcolor(dknavy)) ///
	(scatter estimate event_time, mcolor(orange) lcolor(orange) msymbol(triangle) connect(direct)) ///
	(rcap min95 max95 event_time, lcolor(orange)), ///
	title("Log(N Employees)") xtitle("Years Relative to CCD") ///
	ylabel(#4) xlabel(-5(1)9, nogrid) legend(position(6) cols(2) order(1 "Mafia Sectors" 3 "Non-Mafia Sectors")) xline(-0.5, lcolor(red) lpattern(dash)) ///
	graphregion(color(white)) bgcolor(white)		
graph export "figures/Figure8_PanelB.pdf", replace
