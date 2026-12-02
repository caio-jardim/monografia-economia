capture log close
log using "logs/Figure7a.log", replace
********************************************************************************

* READ THE ANALYSIS FILE * 	
					
********************************************************************************
*load
	use "data/connessioni_esponenti_ready_for_analysis",replace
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
	global specName "CONNESSIONI_POLITICHE"
	global outcomes_to_run connesso_same_prov connesso
********************************************************************************

* RUN EVENT STUDY * 	
					
********************************************************************************
	do "codes/event_studyFunPOL" 	
	