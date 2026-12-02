*** Figure E2

use "data/Calderoni_INPS.dta", clear

local var_list "ldip ln_imp lret_comp lwage"
foreach y of local var_list {


	reghdfe `y' dm6 dm5 dm4 dm3 dm2 /*dm1*/ d0 dp1 dp2 dp3 dp4 dp5 dp6 dp7 dp8 dp9 dp10 ///
		dm6_T dm5_T dm4_T dm3_T dm2_T /*dm1_T*/ d0_T dp1_T dp2_T dp3_T dp4_T dp5_T dp6_T dp7_T dp8_T dp9_T dp10_T ///
		[aweight=ln_imp_tm1], ///
		absorb(codice_comune_final_num regione_anno) cluster(codice_comune_num)
	parmest, saving("data/`y'_calderoni.dta", replace)	
	
}

use "data/Carabinieri_INPS.dta", clear

local var_list "ldip ln_imp lret_comp lwage"
foreach y of local var_list {


	reghdfe `y' dm6 dm5 dm4 dm3 dm2 /*dm1*/ d0 dp1 dp2 dp3 dp4 dp5 dp6 dp7 dp8 dp9 dp10 ///
		dm6_T dm5_T dm4_T dm3_T dm2_T /*dm1_T*/ d0_T dp1_T dp2_T dp3_T dp4_T dp5_T dp6_T dp7_T dp8_T dp9_T dp10_T ///
		[aweight=ln_imp_tm1], ///
		absorb(codice_comune_final_num regione_anno) cluster(codice_comune_num)
	parmest, saving("data/`y'_carabinieri.dta", replace)	
	
}	

use "data/UniME_INPS.dta", clear

local var_list "ldip ln_imp lret_comp lwage"
foreach y of local var_list {


	reghdfe `y' dm6 dm5 dm4 dm3 dm2 /*dm1*/ d0 dp1 dp2 dp3 dp4 dp5 dp6 dp7 dp8 dp9 dp10 ///
		dm6_T dm5_T dm4_T dm3_T dm2_T /*dm1_T*/ d0_T dp1_T dp2_T dp3_T dp4_T dp5_T dp6_T dp7_T dp8_T dp9_T dp10_T ///
		[aweight=ln_imp_tm1], ///
		absorb(codice_comune_final_num regione_anno) cluster(codice_comune_num)
	parmest, saving("data/`y'_unime.dta", replace)	
	
}	
	
** Panel A	
use "data/ldip_baseline.dta", clear // The baseline estimates are the same as Figure 2

foreach var of varlist estimate min95 max95 {
	rename `var' `var'_main
}

merge 1:1 parm using "data/ldip_calderoni"
assert _merge==3
drop _merge

foreach var of varlist	estimate min95 max95 {
	rename `var' `var'_c
}

merge 1:1 parm using "data/ldip_dugato" // These estimates are the same as Figure E1
assert _merge==3
drop _merge

foreach var of varlist	estimate min95 max95 {
	rename `var' `var'_d
}

merge 1:1 parm using "data/ldip_unime"
assert _merge==3
drop _merge

foreach var of varlist	estimate min95 max95 {
	rename `var' `var'_a_v2
}

merge 1:1 parm using "data/ldip_carabinieri"
assert _merge==3
drop _merge

foreach var of varlist	estimate min95 max95 {
	rename `var' `var'_a_v3
}

gen temp=substr(parm,-2,2)
keep if temp=="_T"
drop temp
gen temp=substr(parm,-3,1)
replace temp="-" + temp if substr(parm,2,1)=="m"
replace temp="10" if substr(parm,3,2)=="10"

rename temp event_time
destring event_time, replace
local new = _N + 3
set obs `new'
replace event_time=-1 if event_time==.
keep if event_time>-6 & event_time<10
replace estimate_main=0 if event_time==-1
replace estimate_c=0 if event_time==-1
replace estimate_d=0 if event_time==-1
replace estimate_a_v2=0 if event_time==-1
replace estimate_a_v3=0 if event_time==-1


sort event_time

graph twoway (scatter estimate_main event_time, mcolor(dknavy) lcolor(dknavy) msymbol(square) connect(direct)) ///
	(rcap min95_main max95_main event_time, lcolor(dknavy%65)) ///
	(scatter estimate_c event_time, mcolor(orange) lcolor(orange) msymbol(triangle) connect(direct)) ///
	(rcap min95_c max95_c event_time, lcolor(orange%65)) ///
	(scatter estimate_d event_time, mcolor(midblue%70) lcolor(midblue%70) msymbol(D) connect(direct)) ///
	(rcap min95_d max95_d event_time, lcolor(midblue%65)) ///
	(scatter estimate_a_v2 event_time, mcolor(midgreen) lcolor(midgreen) msymbol(circle) connect(direct)) ///
	(rcap min95_a_v2 max95_a_v2 event_time, lcolor(midgreen)) ///
	(scatter estimate_a_v3 event_time, mcolor(cranberry%70) lcolor(cranberry%70) msymbol(X) connect(direct)) ///
	(rcap min95_a_v3 max95_a_v3 event_time, lcolor(cranberry%50)), ///
	title("Log(N Employees)") xlabel(-5(1)9,nogrid) xtitle(Years Relative to CCD) ///
	legend(position(6) cols(3) order(1 "Baseline" 3 "Calderoni" 5 "Dugato" 7 "Uni ME" 9 "Carabinieri")) xline(-0.5, lcolor(red) lpattern(dash))				
graph export "figures/FigureE2_PanelA.pdf", replace

** Panel B	
use "data/ln_imp_baseline.dta", clear // The baseline estimates are the same as Figure 2

foreach var of varlist estimate min95 max95 {
	rename `var' `var'_main
}

merge 1:1 parm using "data/ln_imp_calderoni"
assert _merge==3
drop _merge

foreach var of varlist	estimate min95 max95 {
	rename `var' `var'_c
}

merge 1:1 parm using "data/ln_imp_dugato" // These estimates are the same as Figure E1
assert _merge==3
drop _merge

foreach var of varlist	estimate min95 max95 {
	rename `var' `var'_d
}

merge 1:1 parm using "data/ln_imp_unime"
assert _merge==3
drop _merge

foreach var of varlist	estimate min95 max95 {
	rename `var' `var'_a_v2
}

merge 1:1 parm using "data/ln_imp_carabinieri"
assert _merge==3
drop _merge

foreach var of varlist	estimate min95 max95 {
	rename `var' `var'_a_v3
}

gen temp=substr(parm,-2,2)
keep if temp=="_T"
drop temp
gen temp=substr(parm,-3,1)
replace temp="-" + temp if substr(parm,2,1)=="m"
replace temp="10" if substr(parm,3,2)=="10"

rename temp event_time
destring event_time, replace
local new = _N + 3
set obs `new'
replace event_time=-1 if event_time==.
keep if event_time>-6 & event_time<10
replace estimate_main=0 if event_time==-1
replace estimate_c=0 if event_time==-1
replace estimate_d=0 if event_time==-1
replace estimate_a_v2=0 if event_time==-1
replace estimate_a_v3=0 if event_time==-1


sort event_time

graph twoway (scatter estimate_main event_time, mcolor(dknavy) lcolor(dknavy) msymbol(square) connect(direct)) ///
	(rcap min95_main max95_main event_time, lcolor(dknavy%65)) ///
	(scatter estimate_c event_time, mcolor(orange) lcolor(orange) msymbol(triangle) connect(direct)) ///
	(rcap min95_c max95_c event_time, lcolor(orange%65)) ///
	(scatter estimate_d event_time, mcolor(midblue%70) lcolor(midblue%70) msymbol(D) connect(direct)) ///
	(rcap min95_d max95_d event_time, lcolor(midblue%65)) ///
	(scatter estimate_a_v2 event_time, mcolor(midgreen) lcolor(midgreen) msymbol(circle) connect(direct)) ///
	(rcap min95_a_v2 max95_a_v2 event_time, lcolor(midgreen)) ///
	(scatter estimate_a_v3 event_time, mcolor(cranberry%70) lcolor(cranberry%70) msymbol(X) connect(direct)) ///
	(rcap min95_a_v3 max95_a_v3 event_time, lcolor(cranberry%50)), ///
	title("Log(N Firms)") xlabel(-5(1)9,nogrid) xtitle(Years Relative to CCD) ///
	legend(position(6) cols(3) order(1 "Baseline" 3 "Calderoni" 5 "Dugato" 7 "Uni ME" 9 "Carabinieri")) xline(-0.5, lcolor(red) lpattern(dash))				
graph export "figures/FigureE2_PanelB.pdf", replace

** Panel C	
use "data/lret_comp_baseline.dta", clear // The baseline estimates are the same as Figure 2

foreach var of varlist estimate min95 max95 {
	rename `var' `var'_main
}

merge 1:1 parm using "data/lret_comp_calderoni"
assert _merge==3
drop _merge

foreach var of varlist	estimate min95 max95 {
	rename `var' `var'_c
}

merge 1:1 parm using "data/lret_comp_dugato" // These estimates are the same as Figure E1
assert _merge==3
drop _merge

foreach var of varlist	estimate min95 max95 {
	rename `var' `var'_d
}

merge 1:1 parm using "data/lret_comp_unime"
assert _merge==3
drop _merge

foreach var of varlist	estimate min95 max95 {
	rename `var' `var'_a_v2
}

merge 1:1 parm using "data/lret_comp_carabinieri"
assert _merge==3
drop _merge

foreach var of varlist	estimate min95 max95 {
	rename `var' `var'_a_v3
}

gen temp=substr(parm,-2,2)
keep if temp=="_T"
drop temp
gen temp=substr(parm,-3,1)
replace temp="-" + temp if substr(parm,2,1)=="m"
replace temp="10" if substr(parm,3,2)=="10"

rename temp event_time
destring event_time, replace
local new = _N + 3
set obs `new'
replace event_time=-1 if event_time==.
keep if event_time>-6 & event_time<10
replace estimate_main=0 if event_time==-1
replace estimate_c=0 if event_time==-1
replace estimate_d=0 if event_time==-1
replace estimate_a_v2=0 if event_time==-1
replace estimate_a_v3=0 if event_time==-1


sort event_time

graph twoway (scatter estimate_main event_time, mcolor(dknavy) lcolor(dknavy) msymbol(square) connect(direct)) ///
	(rcap min95_main max95_main event_time, lcolor(dknavy%65)) ///
	(scatter estimate_c event_time, mcolor(orange) lcolor(orange) msymbol(triangle) connect(direct)) ///
	(rcap min95_c max95_c event_time, lcolor(orange%65)) ///
	(scatter estimate_d event_time, mcolor(midblue%70) lcolor(midblue%70) msymbol(D) connect(direct)) ///
	(rcap min95_d max95_d event_time, lcolor(midblue%65)) ///
	(scatter estimate_a_v2 event_time, mcolor(midgreen) lcolor(midgreen) msymbol(circle) connect(direct)) ///
	(rcap min95_a_v2 max95_a_v2 event_time, lcolor(midgreen)) ///
	(scatter estimate_a_v3 event_time, mcolor(cranberry%70) lcolor(cranberry%70) msymbol(X) connect(direct)) ///
	(rcap min95_a_v3 max95_a_v3 event_time, lcolor(cranberry%50)), ///
	title("Log(Wage Bill)") xlabel(-5(1)9,nogrid) xtitle(Years Relative to CCD) ///
	legend(position(6) cols(3) order(1 "Baseline" 3 "Calderoni" 5 "Dugato" 7 "Uni ME" 9 "Carabinieri")) xline(-0.5, lcolor(red) lpattern(dash))				
graph export "figures/FigureE2_PanelC.pdf", replace

** Panel D	
use "data/lwage_baseline.dta", clear // The baseline estimates are the same as Figure 2

foreach var of varlist estimate min95 max95 {
	rename `var' `var'_main
}

merge 1:1 parm using "data/lwage_calderoni"
assert _merge==3
drop _merge

foreach var of varlist	estimate min95 max95 {
	rename `var' `var'_c
}

merge 1:1 parm using "data/lwage_dugato" // These estimates are the same as Figure E1
assert _merge==3
drop _merge

foreach var of varlist	estimate min95 max95 {
	rename `var' `var'_d
}

merge 1:1 parm using "data/lwage_unime"
assert _merge==3
drop _merge

foreach var of varlist	estimate min95 max95 {
	rename `var' `var'_a_v2
}

merge 1:1 parm using "data/lwage_carabinieri"
assert _merge==3
drop _merge

foreach var of varlist	estimate min95 max95 {
	rename `var' `var'_a_v3
}

gen temp=substr(parm,-2,2)
keep if temp=="_T"
drop temp
gen temp=substr(parm,-3,1)
replace temp="-" + temp if substr(parm,2,1)=="m"
replace temp="10" if substr(parm,3,2)=="10"

rename temp event_time
destring event_time, replace
local new = _N + 3
set obs `new'
replace event_time=-1 if event_time==.
keep if event_time>-6 & event_time<10
replace estimate_main=0 if event_time==-1
replace estimate_c=0 if event_time==-1
replace estimate_d=0 if event_time==-1
replace estimate_a_v2=0 if event_time==-1
replace estimate_a_v3=0 if event_time==-1


sort event_time

graph twoway (scatter estimate_main event_time, mcolor(dknavy) lcolor(dknavy) msymbol(square) connect(direct)) ///
	(rcap min95_main max95_main event_time, lcolor(dknavy%65)) ///
	(scatter estimate_c event_time, mcolor(orange) lcolor(orange) msymbol(triangle) connect(direct)) ///
	(rcap min95_c max95_c event_time, lcolor(orange%65)) ///
	(scatter estimate_d event_time, mcolor(midblue%70) lcolor(midblue%70) msymbol(D) connect(direct)) ///
	(rcap min95_d max95_d event_time, lcolor(midblue%65)) ///
	(scatter estimate_a_v2 event_time, mcolor(midgreen) lcolor(midgreen) msymbol(circle) connect(direct)) ///
	(rcap min95_a_v2 max95_a_v2 event_time, lcolor(midgreen)) ///
	(scatter estimate_a_v3 event_time, mcolor(cranberry%70) lcolor(cranberry%70) msymbol(X) connect(direct)) ///
	(rcap min95_a_v3 max95_a_v3 event_time, lcolor(cranberry%50)), ///
	title("Log(Wage)") xlabel(-5(1)9,nogrid) xtitle(Years Relative to CCD) ///
	legend(position(6) cols(3) order(1 "Baseline" 3 "Calderoni" 5 "Dugato" 7 "Uni ME" 9 "Carabinieri")) xline(-0.5, lcolor(red) lpattern(dash))				
graph export "figures/FigureE2_PanelD.pdf", replace
