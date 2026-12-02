*** Figure G1 

use "data/Basline_INPS.dta", clear

local var_list "dip ret_comp"
foreach var of local var_list {
	local l`var': variable label `var'
	gen `var'_m1=`var' if F1.d0==1
	label var `var'_m1 "`l`var'' (t-1)"
}

gen lret_comp_m1=ln(ret_comp_m1)
gen ldip_m1=ln(dip_m1)

set scheme s1mono
sum dip_m1, d
twoway (histogram ldip_m1 if F1.d0==1 & treated==1 & dip_m1<=`r(p99)', lcolor(black) color(yellow)) ///
	(histogram ldip_m1 if F1.d0==1 & treated==0 & dip_m1<=`r(p99)', lcolor(black) color(none)), ///
	note("Trimmed at the 99th percentile.") legend(order(1 "Matched T" 2 "Matched Controls"))
graph export "figures/FigureG1_PanelA.pdf", replace

sum lret_comp_m1, d
twoway (histogram lret_comp_m1 if F1.d0==1 & treated==1 & lret_comp_m1<=`r(p99)', lcolor(black) color(yellow)) ///
	(histogram lret_comp_m1 if F1.d0==1 & treated==0 & lret_comp_m1<=`r(p99)', lcolor(black) color(none)), ///
	note("Trimmed at the 99th percentile.") legend(order(1 "Matched T" 2 "Matched Controls"))
graph export "figures/FigureG1_PanelB.pdf", replace	
