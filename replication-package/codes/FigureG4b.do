capture log close
log using "logs/FigureG4b.log", replace
********************************************************************************

* READ THE ANALYSIS FILE * 	
					
********************************************************************************
*load
	use "data/placebo_corrupt_politicians_board_analysis",replace
	gen uno=1	
 	label variable present_in_board    		"Share of Dismissed Local Politicians Present in the Board of Firms"
	label variable present_in_board_top     "Share of Dismissed Mayor + vice-Mayors Present in the Board of Firms"

********************************************************************************

* SET OPTIONS * 	
					
********************************************************************************
	egen codice_comune = group(codice_cat)
*set event study
	global CONTROLS "EDD*"
	global FE_1 "id"
	global FE_2 "TIME_FE"
	global CLUSTER_SE "codice_cat"	 
	global NOTA ""   
	global WEIGHT "peso"	
	global SAMPLE_RESTR "uno==1"
	global specName "CONNESSIONI_CORROTTE_PLACEBO"
	global outcomes_to_run present_in_board present_in_board_top
********************************************************************************

* RUN EVENT STUDY * 	
					
********************************************************************************
	do "codes/event_studyFun" 					
********************************************************************************

* COMPARE THE COEFFICIENTS NOW * 	
					
********************************************************************************
	set scheme plotplain
	use "figures/CONNESSIONI_CORROTTE_PLACEBO/SRC_COEFFICIENTS",clear
	keep Coeff2 Lower2 Upper2 MEDIA2 OUTCOME2 x
	rename Coeff2 CoeffPLACEBO
	rename Lower2 LowerPLACEBO
	rename Upper2 UpperPLACEBO
	rename MEDIA2 MEDIAPLACEBO
	gen SE_PLACEBO = (CoeffPLACEBO-LowerPLACEBO)/(1.96)
	merge 1:1 x using "figures/CONNESSIONI_CORROTTE/SRC_COEFFICIENTS"
	keep Coeff2 Lower2 Upper2 MEDIA2 OUTCOME2 CoeffPLACEBO LowerPLACEBO UpperPLACEBO MEDIAPLACEBO x SE_PLACEBO
	replace x = x+1
	twoway (scatter Coeff2 x, mcolor(dknavy) lcolor(dknavy) msymbol(square) connect(direct) legend(label(1 "Mafia-Related CCDs"))) ///
        (rcap Lower2 Upper2 x, lcolor(dknavy)) ///
        (scatter CoeffPLACEBO x, mcolor(orange) lcolor(orange) msymbol(triangle) connect(direct) legend(label(3 "Mafia-Unrelated CCDs"))) ///
        (rcap LowerPLACEBO UpperPLACEBO x, lcolor(orange)), /// 
	    legend(order(1 3)) legend(ring(2) position(6) rows(1)) ylabel(-0.30(0.10)0.15) xlabel(-4(1)9,nogrid) xtitle("Year Relative to CCD") ytitle("Effect on Share of Corrupt Politician Present on the Board of some Firm", size(vsmall)) xline(-0.5, lcolor(red) lpattern(dash))  graphregion(color(white)) bgcolor(white)
		graph export "figures/COMBINE_CORROTTI.pdf", replace
		graph save   "figures/COMBINE_CORROTTI", replace
		
	replace SE_PLACEBO		=	SE_PLACEBO / MEDIAPLACEBO
	replace CoeffPLACEBO    = CoeffPLACEBO / MEDIAPLACEBO
	replace LowerPLACEBO	= CoeffPLACEBO - 1.96*SE_PLACEBO
	replace UpperPLACEBO	= CoeffPLACEBO + 1.96*SE_PLACEBO
	
	
	gen SE2		  =	(Coeff2-Lower2)/(1.96)
	replace SE2=	SE2 / MEDIA2
	replace Coeff2 = Coeff2/MEDIA2
	replace Lower2 = Coeff2 - 1.96*SE2
	replace Upper2 = Coeff2 + 1.96*SE2
	
	twoway (scatter Coeff2 x, mcolor(dknavy) lcolor(dknavy) msymbol(square) connect(direct) legend(label(1 "Mafia-Related CCDs"))) ///
        (rcap Lower2 Upper2 x, lcolor(dknavy)) ///
        (scatter CoeffPLACEBO x, mcolor(cranberry) lcolor(cranberry) msymbol(square) connect(direct) legend(label(3 "Mafia-Unrelated CCDs"))) ///
        (rcap LowerPLACEBO UpperPLACEBO x, lcolor(cranberry)), /// 
	    legend(order(1 3)) legend(ring(2) position(6) rows(1)) ylabel(-1(0.10)1) xlabel($lb(1)$ub) xtitle("Year Relative to CCD") ytitle("Percent Effect on Share of Dismissed Mayor + vice-Mayors Present in the Board of Firms", size(vsmall)) xline(-0.5, lcolor(red) lpattern(dash))  graphregion(color(white)) bgcolor(white)
		
	graph export "figures/COMBINE_CORROTTI_PERCE.pdf", replace
	graph save   "figures/COMBINE_CORROTTI_PERCE", replace	
		
		
	