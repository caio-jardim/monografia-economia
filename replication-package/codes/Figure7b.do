capture log close
log using "logs/Figure47b.log", replace
********************************************************************************

* READ THE ANALYSIS FILE * 	
					
********************************************************************************
*load
	use "data/corrupt_politicians_board_analysis",replace
	gen uno=1	
 	label variable present_in_board    		"Share of Dismissed Local Politicians Present in the Board of Firms"
	label variable present_in_board_top     "Share of Corrupt Politician Present on the Board of some Firm"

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
	global specName "CONNESSIONI_CORROTTE"
	global outcomes_to_run present_in_board present_in_board_top
********************************************************************************

* RUN EVENT STUDY * 	
					
********************************************************************************
	do "codes/event_studyFun" 					
