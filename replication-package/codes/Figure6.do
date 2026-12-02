*** Figure 6 

** Mafia-Related CCDs
use "data/Baseline_politicians.dta", clear

local var_list sh_firsttime male educ_dg age
foreach y of local var_list {
	
	reghdfe `y'  dm5 dm4 dm3 dm2 /*dm1*/ d0 dp1 dp2 dp3 dp4 dp5 dp6 dp7 dp8 dp9 dp10 ///
		dm5_T dm4_T dm3_T dm2_T /*dm1_T*/ d0_T dp1_T dp2_T dp3_T dp4_T dp5_T dp6_T dp7_T dp8_T dp9_T dp10_T ///
		, absorb(i.codice_regione##i.year codice_comune_new)
	parmest, saving("data/`y' event_study.dta", replace)
	
}

	
** Mafia-Unrelated CCDs	
use "data/Mafia_Unrelated_CCDs_politicians.dta", clear

local var_list sh_firsttime male educ_dg age

foreach y of local var_list {

	reghdfe `y'  dm5 dm4 dm3 dm2 /*dm1*/ d0 dp1 dp2 dp3 dp4 dp5 dp6 dp7 dp8 dp9 dp10 ///
		dm5_T dm4_T dm3_T dm2_T /*dm1_T*/ d0_T dp1_T dp2_T dp3_T dp4_T dp5_T dp6_T dp7_T dp8_T dp9_T dp10_T ///
		, absorb(i.codice_regione##i.year codice_comune_new)
	parmest, saving("data/`y' event_study_comm.dta", replace)

}

** Panel A
use "data/sh_firsttime event_study.dta", clear

foreach var of varlist estimate stderr min95 max95 {
	rename `var' `var'_main
}
merge 1:1 parm using "data/sh_firsttime event_study_comm.dta"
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

graph twoway (scatter estimate_main event_time if event_time<=-1, mcolor(dknavy) lcolor(dknavy) msymbol(square) connect(direct)) ///
	(scatter estimate_main event_time if event_time>=2, mcolor(dknavy) lcolor(dknavy) msymbol(square) connect(direct)) ///
	(rcap min95_main max95_main event_time if event_time!=0 & event_time!=1, lcolor(dknavy))	///
(scatter estimate event_time if event_time<=-1, mcolor(orange) lcolor(orange) msymbol(triangle) connect(direct)) ///
	(scatter estimate event_time if event_time>=2, mcolor(orange) lcolor(orange) msymbol(triangle) connect(direct)) ///
		(rcap min95 max95 event_time if event_time!=0 & event_time!=1, lcolor(orange)), ///
		title("Share of First-Time Politicians")  xtitle("Years Relative to CCD") ///
		xlabel(14) xlabel(-4(1)9, nogrid) legend(order(1 "Mafia-Related CCDs" 4 "Mafia-Unrelated CCDs") pos(6) col(2)) xline(-0.5, lcolor(red) lpattern(dash)) ///
		graphregion(color(white)) bgcolor(white)	
graph export "figures/Figure6_PanelA.pdf", replace

* Panel B
use "data/male event_study.dta", clear

foreach var of varlist estimate stderr min95 max95 {
	rename `var' `var'_main
}
merge 1:1 parm using "data/male event_study_comm.dta"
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

graph twoway (scatter estimate_main event_time if event_time<=-1, mcolor(dknavy) lcolor(dknavy) msymbol(square) connect(direct)) ///
	(scatter estimate_main event_time if event_time>=2, mcolor(dknavy) lcolor(dknavy) msymbol(square) connect(direct)) ///
	(rcap min95_main max95_main event_time if event_time!=0 &  event_time!=1, lcolor(dknavy))	///
(scatter estimate event_time if event_time<=-1, mcolor(orange) lcolor(orange) msymbol(triangle) connect(direct)) ///
	(scatter estimate event_time if event_time>=2, mcolor(orange) lcolor(orange) msymbol(triangle) connect(direct)) ///
		(rcap min95 max95 event_time if event_time!=0 & event_time!=1, lcolor(orange)), ///
		title("Share of Male Politicians")  xtitle("Years Relative to CCD") ///
		xlabel(14) xlabel(-4(1)9, nogrid) legend(order(1 "Mafia-Related CCDs" 4 "Mafia-Unrelated CCDs") pos(6) col(2)) xline(-0.5, lcolor(red) lpattern(dash)) ///
		graphregion(color(white)) bgcolor(white)	
graph export "figures/Figure6_PanelB.pdf", replace

* Panel C
use "data/educ_dg event_study.dta", clear

foreach var of varlist estimate stderr min95 max95 {
	rename `var' `var'_main
}
merge 1:1 parm using "data/educ_dg event_study_comm.dta"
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

graph twoway (scatter estimate_main event_time if event_time<=-1, mcolor(dknavy) lcolor(dknavy) msymbol(square) connect(direct)) ///
	(scatter estimate_main event_time if event_time>=2, mcolor(dknavy) lcolor(dknavy) msymbol(square) connect(direct)) ///
	(rcap min95_main max95_main event_time if event_time!=0 & event_time!=1, lcolor(dknavy))	///
(scatter estimate event_time if event_time<=-1, mcolor(orange) lcolor(orange) msymbol(triangle) connect(direct)) ///
	(scatter estimate event_time if event_time>=2, mcolor(orange) lcolor(orange) msymbol(triangle) connect(direct)) ///
		(rcap min95 max95 event_time if event_time!=0 & event_time!=1, lcolor(orange)), ///
		title("Education")  xtitle("Years Relative to CCD") ///
		xlabel(14) xlabel(-4(1)9, nogrid) legend(order(1 "Mafia-Related CCDs" 4 "Mafia-Unrelated CCDs") pos(6) col(2)) xline(-0.5, lcolor(red) lpattern(dash)) ///
		graphregion(color(white)) bgcolor(white)	
graph export "figures/Figure6_PanelC.pdf", replace

* Panel D
use "data/age event_study.dta", clear

foreach var of varlist estimate stderr min95 max95 {
	rename `var' `var'_main
}
merge 1:1 parm using "data/age event_study_comm.dta"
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

graph twoway (scatter estimate_main event_time if event_time<=-1, mcolor(dknavy) lcolor(dknavy) msymbol(square) connect(direct)) ///
	(scatter estimate_main event_time if event_time>=2, mcolor(dknavy) lcolor(dknavy) msymbol(square) connect(direct)) ///
	(rcap min95_main max95_main event_time if event_time!=0 & event_time!=1, lcolor(dknavy))	///
(scatter estimate event_time if event_time<=-1, mcolor(orange) lcolor(orange) msymbol(triangle) connect(direct)) ///
	(scatter estimate event_time if event_time>=2, mcolor(orange) lcolor(orange) msymbol(triangle) connect(direct)) ///
		(rcap min95 max95 event_time if event_time!=0 & event_time!=1, lcolor(orange)), ///
		title("Age")  xtitle("Years Relative to CCD") ///
		xlabel(14) xlabel(-4(1)9, nogrid) legend(order(1 "Mafia-Related CCDs" 4 "Mafia-Unrelated CCDs") pos(6) col(2)) xline(-0.5, lcolor(red) lpattern(dash)) ///
		graphregion(color(white)) bgcolor(white)	
graph export "figures/Figure6_PanelD.pdf", replace
