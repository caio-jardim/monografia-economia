*** Table D1

use "data/Mafia_Unrelated_CCDs_INPS.dta", clear

* columns 1,2,3
local var_list "pop_1991 n_az n_imp f dip wage wage_prev_not wage_prev ret_comp_M sfirst_e sprev_not_empl sprev_not_empl30 sbirth_ia sdeath_ia turnout1"

estpost summarize `var_list' if event_time==-1
est sto full_matched

estpost summarize `var_list' if treated==1 & event_time==-1
est sto treated_matched

estpost summarize `var_list' if treated==0 & event_time==-1
est sto controls_matched

esttab full_matched treated_matched controls_matched using "tables\TableD1_col1-3.csv", ///
	cells("mean(fmt(%9.2f))") ///
	title("Municipality Characteristics") ///
	nonumb mtitle("Matched Sample" "T" "C") label replace
	
* column 5
estpost ttest `var_list' if event_time==-1, by(treated) unequal
est sto balanced_m1

esttab balanced_m1 using "tables\TableD1_col5.csv", ///
	label cells("p(fmt(%9.2f))") ///
	title("Municipality Characteristics") ///
	mtitles("p") nonumb  replace
	
	