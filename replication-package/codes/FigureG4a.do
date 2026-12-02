capture log close
log using "logs/FigureG4a.log", replace
********************************************************************************

* READ THE ANALYSIS FILE * 	
					
********************************************************************************
*load
	use "data/connessioni_esponenti_ready_for_analysis_PLACEBO",replace
	gen uno=1	
 	label variable connesso 			"Share of Connected Politicians"
	label variable connesso_same_prov   "Share of Connected Politicians"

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
	global specName "CONNESSIONI_POLITICHE_PLACEBO"
	global outcomes_to_run connesso_same_prov connesso
********************************************************************************

* RUN EVENT STUDY * 	
					
********************************************************************************
	do "codes/event_studyFunPOL" 					

	
********************************************************************************

* CREATE COMBINED GRAPH * 	
					
********************************************************************************	
	set scheme plotplain
	use "figures/CONNESSIONI_POLITICHE_PLACEBO/SRC_COEFFICIENTS",clear
	keep Coeff2 Lower2 Upper2 MEDIA2 OUTCOME2 x
	rename Coeff2 CoeffPLACEBO
	rename Lower2 LowerPLACEBO
	rename Upper2 UpperPLACEBO
	rename MEDIA2 MEDIAPLACEBO
	gen SE_PLACEBO = (CoeffPLACEBO-LowerPLACEBO)/(1.96)
	merge 1:1 x using "figures/CONNESSIONI_POLITICHE/SRC_COEFFICIENTS"
	keep Coeff2 Lower2 Upper2 MEDIA2 OUTCOME2 CoeffPLACEBO LowerPLACEBO UpperPLACEBO MEDIAPLACEBO x SE_PLACEBO
	list
	replace x = x+1
	twoway (scatter Coeff2 x if x<0, mcolor(dknavy) lcolor(dknavy) msymbol(square) connect(direct) legend(label(1 "Mafia-Related CCDs"))) ///
        (rcap Lower2 Upper2 x if x<0, lcolor(dknavy)) ///
		(scatter Coeff2 x if x>1, mcolor(dknavy) lcolor(dknavy) msymbol(square) connect(direct)) ///
        (rcap Lower2 Upper2 x if x>1, lcolor(dknavy)) ///
		(scatter CoeffPLACEBO x if x<0, mcolor(orange) lcolor(orange) msymbol(triangle) connect(direct) legend(label(5 "Mafia-Unrelated CCDs"))) ///
        (rcap LowerPLACEBO UpperPLACEBO x if x<0, lcolor(orange)) /// 
        (scatter CoeffPLACEBO x if x>1, mcolor(orange) lcolor(orange) msymbol(triangle) connect(direct)) ///
        (rcap LowerPLACEBO UpperPLACEBO x if x>1, lcolor(orange)), /// 
	    legend(order(1 5)) legend(ring(2) position(6) rows(1)) ylabel(-0.30(0.10)0.15) xlabel(-4(1)9,nogrid) xtitle("Year Relative to CCD") ytitle("Effect on Share of Connected Politicians", size(vsmall)) xline(-0.5, lcolor(red) lpattern(dash))  graphregion(color(white)) bgcolor(white)
		graph export "figures/COMBINE_CONNESSIONI.pdf", replace
		graph save   "figures/COMBINE_CONNESSIONI", replace
		
	replace SE_PLACEBO		=	SE_PLACEBO / MEDIAPLACEBO
	replace CoeffPLACEBO    = CoeffPLACEBO / MEDIAPLACEBO
	replace LowerPLACEBO	= CoeffPLACEBO - 1.96*SE_PLACEBO
	replace UpperPLACEBO	= CoeffPLACEBO + 1.96*SE_PLACEBO
	
	
	gen SE2		  =	(Coeff2-Lower2)/(1.96)
	replace SE2=	SE2 / MEDIA2
	replace Coeff2 = Coeff2/MEDIA2
	replace Lower2 = Coeff2 - 1.96*SE2
	replace Upper2 = Coeff2 + 1.96*SE2
	
	list
	
	twoway (scatter Coeff2 x, mcolor(dknavy) lcolor(dknavy) msymbol(square) connect(direct) legend(label(1 "Mafia-Related CCDs"))) ///
        (rcap Lower2 Upper2 x, lcolor(dknavy)) ///
        (scatter CoeffPLACEBO x, mcolor(orange) lcolor(orange) msymbol(triangle) connect(direct) legend(label(3 "Mafia-Unrelated CCDs"))) ///
        (rcap LowerPLACEBO UpperPLACEBO x, lcolor(cranberry)), /// 
	    legend(order(1 3)) legend(ring(2) position(6) rows(1)) ylabel(-1(0.10)1) xlabel($lb(1)$ub) xtitle("Year Relative to CCD") ytitle("Percent Effect on Share of Connected Politicians", size(vsmall)) xline(-0.5, lcolor(red) lpattern(dash))  graphregion(color(white)) bgcolor(white)
		
	graph export "figures/COMBINE_CONNESSIONI_PERCE.pdf", replace
	graph save   "figures/COMBINE_CONNESSIONI_PERCE", replace	
		
	