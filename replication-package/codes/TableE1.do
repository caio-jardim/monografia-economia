*** Table E1

*** Panel A
use "data/Basline_INPS.dta", clear

* columns 1,2,3
local var_list "high_mafia"

estpost summarize `var_list' if event_time==-1
est sto full_matched

estpost summarize `var_list' if treated==1 & event_time==-1
est sto treated_matched

estpost summarize `var_list' if treated==0 & event_time==-1
est sto controls_matched

esttab full_matched treated_matched controls_matched using "tables\TableE1_PanelA_col1-3.csv", ///
	cells("mean(fmt(%9.2f))") ///
	title("Municipality Characteristics") ///
	nonumb mtitle("Matched Sample" "T" "C") label replace
	
* column 5
estpost ttest `var_list' if event_time==-1, by(treated) unequal
est sto balanced_m1

esttab balanced_m1 using "tables\TableE1_PanelA_col5.csv", ///
	label cells("p(fmt(%9.2f))") ///
	title("Municipality Characteristics") ///
	mtitles("p") nonumb  replace
	
*** Panel B
use "data/Dugato_INPS.dta", clear

* columns 1,2,3
local var_list "high_mafia"

estpost summarize `var_list' if event_time==-1
est sto full_matched

estpost summarize `var_list' if treated==1 & event_time==-1
est sto treated_matched

estpost summarize `var_list' if treated==0 & event_time==-1
est sto controls_matched

esttab full_matched treated_matched controls_matched using "tables\TableE1_PanelB_col1-3.csv", ///
	cells("mean(fmt(%9.2f))") ///
	title("Municipality Characteristics") ///
	nonumb mtitle("Matched Sample" "T" "C") label replace
	
* column 5
estpost ttest `var_list' if event_time==-1, by(treated) unequal
est sto balanced_m1

esttab balanced_m1 using "tables\TableE1_PanelB_col5.csv", ///
	label cells("p(fmt(%9.2f))") ///
	title("Municipality Characteristics") ///
	mtitles("p") nonumb  replace	
