*** Table G4

use "data/WithinRegion_INPS.dta", clear

local var_list "ldip ln_imp lret_comp lwage"
foreach y of local var_list {


	reghdfe `y' dm6 dm5 dm4 dm3 dm2 /*dm1*/ d0 dp1 dp2 dp3 dp4 dp5 dp6 dp7 dp8 dp9 dp10 ///
		dm6_T dm5_T dm4_T dm3_T dm2_T /*dm1_T*/ d0_T dp1_T dp2_T dp3_T dp4_T dp5_T dp6_T dp7_T dp8_T dp9_T dp10_T ///
		[aweight=ln_imp_tm1], ///
		absorb(codice_comune_final_num regione_anno) cluster(codice_comune_num)
		
	est sto `y'
		
	sum `y' if e(sample)==1
	local mean_dp_temp =round(r(mean),0.001)
	estadd local mean_dp=`mean_dp_temp', replace	
	
}

esttab ldip ln_imp lret_comp lwage ///
	using "tables/TableG4.csv", ///, ///
	cells(b(star fmt(%9.5f)) se(par fmt(%9.5f))) ///
	star(* 0.10 ** 0.05 *** 0.01) s(N mean_dp, fmt(%9.0g) ///
	label("N" "Mean")) ///
	keep(d0 dp3 dp9) replace 

