
*** Table G3 Panel C 

use "data/Baseline_politicians.dta", clear

* columns 1,2,3, and 6
local var_list sh_firsttime male educ_dg age

estpost summarize `var_list' if event_time>=-5 & event_time<=-1
est sto full_matched

estpost summarize `var_list' if treated==1 & event_time>=-5 & event_time<=-1
est sto treated_matched

estpost summarize `var_list' if treated==0 & event_time>=-5 & event_time<=-1
est sto controls_matched

esttab full_matched treated_matched controls_matched using "tables/TableG3_PanelC_col1-4.csv", ///
	cells("mean(fmt(%9.2f)) count(fmt(%9.0g))") ///
	title("Additional Municipality Characteristics") ///
	nonumb mtitle("Matched Sample" "T" "C") label replace

* column 5
estpost ttest `var_list' if event_time>=-5 & event_time<=-1, by(treated) unequal
est sto balanced_m1

esttab balanced_m1 using "tables/TableG3_PanelC_col5.csv", ///
	label cells("p(fmt(%9.2f))") ///
	title("Additional Municipality Characteristics") ///
	mtitles("p") nonumb  replace
