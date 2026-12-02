*read inputs
	set scheme s1color
	local label_Y 			= "$labellaY"
	local spec_NAME 		= "$nameSpec"

*start with rotation of the coefficients
	import delimited "$beta_path",clear
	gen x=_n+$lb - 1
	rename v1 betahat
	list
	save "tables/my_coeffs",replace
	import delimited "$V_path",clear
	list
	local max_bins=14
	matrix SE = J(`max_bins'+1,1,.) 
	forval 	righe=1/4{
				sum v`righe' in `righe'
				local numero = sqrt(r(mean))
				mat SE[`righe',1]=`numero'
	}
	mat SE[5,1]=0 //omitted
	forval 	righe=5/14{
				sum v`righe' in `righe'
				local numero = sqrt(r(mean))
				mat SE[`righe'+1,1]=`numero'
	}
	svmat SE 
	keep SE1
	gen x=_n+$lb - 1
	drop if SE1==.
	merge 1:1 x using "tables/my_coeffs"
	save "tables/my_coeffs",replace
	list
	
*plot event-study 
	gen coeff_ut = betahat 
	gen upper_ut = betahat + 1.96*SE1
	gen lower_ut = betahat - 1.96*SE1
	sum x
	local MINIMO  = r(min)
	local MASSIMO = r(max)
	reg betahat x if x<0
	local SLOPE = _b[x]
	local SLOPE_r=round(`SLOPE',0.001)
	predict pr_tr, xb

	twoway (scatter coeff_ut x, mcolor(dknavy) lcolor(dknavy) msymbol(square) connect(direct)) ///
			(line pr_tr x, lcolor(dknavy) lpattern(dash)) ///
			(rcap lower_ut upper_ut x, lcolor(dknavy)), ///
			xlabel(`MINIMO'(1)`MASSIMO') legend(off) xtitle("Year Relative to CCD") ytitle("Effect on `label_Y'") xline(-0.5, lcolor(red) lpattern(dash))  graphregion(color(white)) bgcolor(white) note("Slope of Linear Trend: `SLOPE_r'")
			graph export "figures/NOT_ROTATED_eventStudy_estimates___________`spec_NAME'.png", replace
			graph save   "figures/NOT_ROTATED_eventStudy_estimates___________`spec_NAME'", replace	

*plot event-study deviated from linear trend
	gen res_b=betahat-pr_tr
	gen res_bu=res_b+1.96*SE1
	gen res_bl=res_b-1.96*SE1
	su res_b if x==-1
	global SHIFT = r(min) 
	replace res_b = res_b-${SHIFT}
	replace res_bu = res_bu-${SHIFT}
	replace res_bl = res_bl-${SHIFT}
	twoway (scatter res_b x, mcolor(dknavy) lcolor(dknavy) msymbol(square) connect(direct)) ///
			(rcap res_bl res_bu x, lcolor(dknavy)), ///
			xlabel(`MINIMO'(1)`MASSIMO') legend(off) xtitle("Year Relative to CCD") ytitle("Effect on `label_Y'") xline(-0.5, lcolor(red) lpattern(dash))  graphregion(color(white)) bgcolor(white)
			graph export "figures/ROTATED_eventStudy_estimates___________`spec_NAME'.png", replace
			graph save   "figures/ROTATED_eventStudy_estimates___________`spec_NAME'", replace	
	
*do honest approach
	 list res_b 
	 mkmat res_b if x !=-1, matrix(beta_coeff)
	 matlist beta_coeff
	 import delimited "$V_path",clear
	 list
	 mkmat v1 v2 v3 v4 v5 v6 v7 v8 v9 v10 v11 v12 v13 v14, matrix(sigma_MAT)
	 mat beta_coeff=beta_coeff'
	 matlist beta_coeff
	 matlist sigma_MAT
	 matrix l_vec = J($N_POST_PERIODS, 1, 1/$N_POST_PERIODS)
	 local plotopts xtitle(M) ytitle(95% Robust CI for Average Effect of CCD)
	 local MAX_D = abs(`SLOPE' * 0.75)
	 disp `MAX_D'
	 honestdid, numpre($N_PRE_PERIODS) b(beta_coeff) vcov(sigma_MAT) mvec(0($gap)`MAX_D') delta(sd) coefplot l_vec(l_vec) `plotopts'
	 graph export "figures/HONEST_eventStudy_estimates___________`spec_NAME'.png", replace	 
	
	 
	 