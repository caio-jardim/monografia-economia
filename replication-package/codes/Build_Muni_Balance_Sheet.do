
clear all
set more off, perm



*******************************************************************************
*      				 Main Program 				     *
*******************************************************************************


capture program drop main
program define main

    
*** Build Balancesheet of Municipalities (Enti Territoriali)
build_bilancio_enti_terr

		
end

*******************************************************************************
*       	        Build Balancesheet of Municipalities          		      *
*******************************************************************************

capture program drop build_bilancio_enti_terr
program define build_bilancio_enti_terr
syntax,
		

	* Import Anagrafica Enti
	clear
	tempfile anagr_enti
	save `anagr_enti', emptyok
	import excel "data/anagrafica enti.xlsx", sheet("anagrafica enti") firstrow clear
	count if provincia=="NAPOLI"
	save `anagr_enti', replace


		* Build modello_voci_dati.csv
		
		clear
		tempfile voci
		save `voci', emptyok
			
		foreach anno of numlist 1998/2002 	{
			clear
			tempfile voci_`anno'
			save `voci_`anno'', emptyok

			di " voci `anno'"
			import delimited "data/`anno'/2016_04_26_estrazioneCCOU`anno'/_MODELLO/modello_voci_dati.csv", delimiter(";") clear
		
			save `voci_`anno'', replace
		}

		foreach anno of numlist 1998/2002 {
			clear
			tempfile voci_`anno'
			save `voci_`anno'', emptyok

			di " voci `anno'"
			import delimited "data/`anno'/2016_04_26_estrazioneCCOU`anno'/_MODELLO/modello_voci_dati.csv", delimiter(";") clear
		
			save `voci_`anno'', replace
		}

		foreach anno of numlist 2003/2004 {
			clear
			tempfile voci_`anno'
			save `voci_`anno'', emptyok

			di " voci `anno'"
			import delimited "data/`anno'/2016_04_27_estrazioneCCOU`anno'/_MODELLO/modello_voci_dati.csv", delimiter(";") clear
		
			save `voci_`anno'', replace
		}


		foreach anno of numlist 2005/2006 {
			clear
			tempfile voci_`anno'
			save `voci_`anno'', emptyok

			di " voci `anno'"
			import delimited "data/`anno'/2016_04_28_estrazioneCCOU`anno'/_MODELLO/modello_voci_dati.csv", delimiter(";") clear
		
			save `voci_`anno'', replace
		}


		foreach anno of numlist 2007/2009 {
			clear
			tempfile voci_`anno'
			save `voci_`anno'', emptyok

			di " voci `anno'"
			import delimited "data/`anno'/2016_04_29_estrazioneCCOU`anno'/_MODELLO/modello_voci_dati.csv", delimiter(";") clear
		
			save `voci_`anno'', replace
		}


		foreach anno of numlist 2010/2011 {
			clear
			tempfile voci_`anno'
			save `voci_`anno'', emptyok

			di " voci `anno'"
			import delimited "data/`anno'/2016_05_02_estrazioneCCOU`anno'/_MODELLO/modello_voci_dati.csv", delimiter(";") clear
			cap destring v2, replace
			save `voci_`anno'', replace
		}


		foreach anno of numlist 2012 {
			clear
			tempfile voci_`anno'
			save `voci_`anno'', emptyok

			di " voci `anno'"
			import delimited "data/`anno'/2016_05_05_estrazioneCCOU`anno'/_MODELLO/modello_voci_dati.csv", delimiter(";") clear
			cap destring v2, replace
			save `voci_`anno'', replace
		}


		foreach anno of numlist 2013/2014 {
			clear
			tempfile voci_`anno'
			save `voci_`anno'', emptyok
		
			di " voci `anno'"
			import delimited "data/`anno'/2016_05_11_estrazioneCCOU`anno'/_MODELLO/modello_voci_dati.csv", delimiter(";") clear
			drop v7
			cap destring v2, replace
			save `voci_`anno'', replace
		}


		foreach anno of numlist 2015 {
			clear
			tempfile voci_`anno'
			save `voci_`anno'', emptyok

			di " voci `anno'"
			import delimited "data/`anno'/2017_01_27_estrazioneCCOU`anno'/_MODELLO/modello_voci_dati.csv", delimiter(";") clear
			drop v7
			cap destring v2, replace
			save `voci_`anno'', replace
		}
		
		* Append modello_voci_anno	
		clear
		foreach anno of numlist 1998/2015 {
			di " voci `anno'"
			append using `voci_`anno''
			}
		drop v7
		
		save `voci', replace


	*Loop:
	*	I am looping across regions, then years, then provinces


	* These are all italian regions.
	local REGIONE "ABRUZZO BASILICATA CALABRIA CAMPANIA EMILIA_ROMAGNA FRIULI_VENEZIA_GIULIA LAZIO LIGURIA LOMBARDIA MOLISE PIEMONTE PUGLIA SARDEGNA SICILIA TOSCANA TRENTINO_ALTO_ADIGE UMBRIA VALLE_DAOSTA VENETO"


	local ABRUZZO "CHIETI LAQUILA PESCARA TERAMO"
	local BASILICATA "MATERA POTENZA"
	local CALABRIA "CATANZARO COSENZA CROTONE REGGIO_DI_CALABRIA VIBO_VALENTIA"
	local CAMPANIA "AVELLINO BENEVENTO CASERTA NAPOLI SALERNO"
	local EMILIA_ROMAGNA "BOLOGNA FERRARA FORLI_CESENA MODENA PARMA PIACENZA RAVENNA REGGIO_NELLEMILIA RIMINI"
	local FRIULI_VENEZIA_GIULIA "GORIZIA PORDENONE TRIESTE UDINE"
	local LAZIO "FROSINONE LATINA RIETI ROMA VITERBO"
	local LIGURIA "GENOVA IMPERIA LA_SPEZIA SAVONA"
	local LOMBARDIA "BERGAMO BRESCIA COMO CREMONA LECCO LODI MANTOVA MILANO MONZA_E_DELLA_BRIANZA PAVIA SONDRIO VARESE"
	local MARCHE "ANCONA ASCOLI_PICENO FERMO MACERATA PESARO_URBINO"
	local MOLISE "CAMPOBASSO ISERNIA"
	local PIEMONTE "ALESSANDRIA ASTI BIELLA CUNEO NOVARA TORINO VERBANO_CUSIO_OSSOLA VERCELLI"
	local PUGLIA "BARI BARLETTA_ANDRIA_TRANI BRINDISI FOGGIA LECCE TARANTO"
	local SARDEGNA "CAGLIARI CARBONIA_IGLESIAS MEDIO_CAMPIDANO NUORO OGLIASTRA OLBIA_TEMPIO ORISTANO SASSARI"
	local SICILIA "AGRIGENTO CALTANISSETTA CATANIA ENNA MESSINA PALERMO RAGUSA SIRACUSA TRAPANI"
	local TOSCANA "AREZZO FIRENZE GROSSETO LIVORNO LUCCA MASSA PISA PISTOIA PRATO SIENA"
	local TRENTINO_ALTO_ADIGE "BOLZANO TRENTO"
	local UMBRIA "PERUGIA TERNI"
	local VALLE_DAOSTA "AOSTA"
	local VENETO "BELLUNO PADOVA ROVIGO TREVISO VENEZIA VERONA VICENZA"


	foreach regione of local REGIONE {
		foreach anno of numlist 1998/2002 {
			foreach prov of local `regione' {
				clear
				tempfile `prov'_`anno'
				save ``prov'_`anno'', emptyok
			
				di "`regione': `prov' `anno'"
				import delimited "data/`anno'/2016_04_26_estrazioneCCOU`anno'/`regione'/`prov'/`prov'_dati.txt", delimiter("#") varnames(nonames) clear 
				drop v1
				cap destring v7, replace
				cap drop v9	
				
				rename v2 anno
				rename v3 codice_ente
				rename v4 codice_modello
				rename v5 codice_quadro
				rename v6 codice_voce
				rename v7 n_colonna
				rename v8 valore
			
				merge m:1 anno codice_modello codice_quadro codice_voce using `voci_`anno''
			
				keep if (codice_quadro==1 & codice_voce==1 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==80 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==135 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==310 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==395 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==420 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==425 & n_colonna==1) | ///		
				(codice_quadro==2 & codice_voce==430 & n_colonna==1) | ///	
				(codice_quadro==4 & codice_voce==5 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==40 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==45 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==55 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==80 & n_colonna==10) | ///		
				(codice_quadro==4 & codice_voce==90 & n_colonna==10) | ///	
				(codice_quadro==4 & codice_voce==105 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==110 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==125 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==150 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==175 & n_colonna==10) | ///		
				(codice_quadro==4 & codice_voce==180 & n_colonna==10) | ///	
				(codice_quadro==4 & codice_voce==185 & n_colonna==10) | ///
				(codice_quadro==5 & codice_voce==5 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==40 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==45 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==55 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==80 & n_colonna==11) | ///		
				(codice_quadro==5 & codice_voce==90 & n_colonna==11) | ///	
				(codice_quadro==5 & codice_voce==105 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==110 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==125 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==150 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==175 & n_colonna==11) | ///		
				(codice_quadro==5 & codice_voce==180 & n_colonna==11) | ///	
				(codice_quadro==5 & codice_voce==185 & n_colonna==11)
				
				gen time_fake=codice_quadro*1000+codice_voce
				
				keep valore codice_ente time_fake
				reshape wide valore, i(codice_ente) j(time_fake)
				gen anno=`anno'
			
				save ``prov'_`anno'', replace
				save "data/`prov'_`anno'.dta", replace

			}
		}
		
		foreach anno of numlist 2003/2004 {
			foreach prov of local `regione' {
				clear
				tempfile `prov'_`anno'
				save ``prov'_`anno'', emptyok
			
				di "`regione': `prov' `anno'"
				import delimited "data/`anno'/2016_04_27_estrazioneCCOU`anno'/`regione'/`prov'/`prov'_dati.txt", delimiter("#") varnames(nonames) clear 
				drop v1
				cap destring v7, replace
				cap drop v9

				rename v2 anno
				rename v3 codice_ente
				rename v4 codice_modello
				rename v5 codice_quadro
				rename v6 codice_voce
				rename v7 n_colonna
				rename v8 valore
			
				merge m:1 anno codice_modello codice_quadro codice_voce using `voci_`anno''
			
				keep if (codice_quadro==1 & codice_voce==1 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==80 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==135 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==310 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==395 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==420 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==425 & n_colonna==1) | ///		
				(codice_quadro==2 & codice_voce==430 & n_colonna==1) | ///	
				(codice_quadro==4 & codice_voce==5 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==40 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==45 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==55 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==80 & n_colonna==10) | ///		
				(codice_quadro==4 & codice_voce==90 & n_colonna==10) | ///	
				(codice_quadro==4 & codice_voce==105 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==110 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==125 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==150 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==175 & n_colonna==10) | ///		
				(codice_quadro==4 & codice_voce==180 & n_colonna==10) | ///	
				(codice_quadro==4 & codice_voce==185 & n_colonna==10) | ///
				(codice_quadro==5 & codice_voce==5 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==40 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==45 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==55 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==80 & n_colonna==11) | ///		
				(codice_quadro==5 & codice_voce==90 & n_colonna==11) | ///	
				(codice_quadro==5 & codice_voce==105 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==110 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==125 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==150 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==175 & n_colonna==11) | ///		
				(codice_quadro==5 & codice_voce==180 & n_colonna==11) | ///	
				(codice_quadro==5 & codice_voce==185 & n_colonna==11)
				
				gen time_fake=codice_quadro*1000+codice_voce
				
				keep valore codice_ente time_fake
				reshape wide valore, i(codice_ente) j(time_fake)
				gen anno=`anno'
				
				save ``prov'_`anno'', replace
				save "data/`prov'_`anno'.dta", replace

			}
		}
		
		foreach anno of numlist 2005/2006 {
			foreach prov of local `regione' {
				clear
				tempfile `prov'_`anno'
				save ``prov'_`anno'', emptyok
			
				di "`regione': `prov' `anno'"
				import delimited "data/`anno'/2016_04_28_estrazioneCCOU`anno'/`regione'/`prov'/`prov'_dati.txt", delimiter("#") varnames(nonames) clear 
				drop v1
				cap destring v7, replace
				cap drop v9
				
				rename v2 anno
				rename v3 codice_ente
				rename v4 codice_modello
				rename v5 codice_quadro
				rename v6 codice_voce
				rename v7 n_colonna
				rename v8 valore
			
				merge m:1 anno codice_modello codice_quadro codice_voce using `voci_`anno''
			
				keep if (codice_quadro==1 & codice_voce==1 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==80 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==135 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==310 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==395 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==420 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==425 & n_colonna==1) | ///		
				(codice_quadro==2 & codice_voce==430 & n_colonna==1) | ///	
				(codice_quadro==4 & codice_voce==5 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==40 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==45 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==55 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==80 & n_colonna==10) | ///		
				(codice_quadro==4 & codice_voce==90 & n_colonna==10) | ///	
				(codice_quadro==4 & codice_voce==105 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==110 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==125 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==150 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==175 & n_colonna==10) | ///		
				(codice_quadro==4 & codice_voce==180 & n_colonna==10) | ///	
				(codice_quadro==4 & codice_voce==185 & n_colonna==10) | ///
				(codice_quadro==5 & codice_voce==5 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==40 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==45 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==55 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==80 & n_colonna==11) | ///		
				(codice_quadro==5 & codice_voce==90 & n_colonna==11) | ///	
				(codice_quadro==5 & codice_voce==105 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==110 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==125 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==150 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==175 & n_colonna==11) | ///		
				(codice_quadro==5 & codice_voce==180 & n_colonna==11) | ///	
				(codice_quadro==5 & codice_voce==185 & n_colonna==11)
				
				gen time_fake=codice_quadro*1000+codice_voce
				
				keep valore codice_ente time_fake
				reshape wide valore, i(codice_ente) j(time_fake)
				gen anno=`anno'
				
				save ``prov'_`anno'', replace
				save "data/`prov'_`anno'.dta", replace
			}
		}
		
		foreach anno of numlist 2007 {
			foreach prov of local `regione' {
				clear
				tempfile `prov'_`anno'
				save ``prov'_`anno'', emptyok
			
				di "`regione': `prov' `anno'"
				import delimited "data/`anno'/2016_04_29_estrazioneCCOU`anno'/`regione'/`prov'/`prov'_dati.txt", delimiter("#") varnames(nonames) clear 
				drop v1
				cap destring v7, replace
				cap drop v9
				
				rename v2 anno
				rename v3 codice_ente
				rename v4 codice_modello
				rename v5 codice_quadro
				rename v6 codice_voce
				rename v7 n_colonna
				rename v8 valore
			
				merge m:1 anno codice_modello codice_quadro codice_voce using `voci_`anno''
			
				keep if (codice_quadro==1 & codice_voce==1 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==80 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==135 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==310 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==395 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==420 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==425 & n_colonna==1) | ///		
				(codice_quadro==2 & codice_voce==430 & n_colonna==1) | ///	
				(codice_quadro==4 & codice_voce==5 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==40 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==45 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==55 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==80 & n_colonna==10) | ///		
				(codice_quadro==4 & codice_voce==90 & n_colonna==10) | ///	
				(codice_quadro==4 & codice_voce==105 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==110 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==125 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==150 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==175 & n_colonna==10) | ///		
				(codice_quadro==4 & codice_voce==180 & n_colonna==10) | ///	
				(codice_quadro==4 & codice_voce==185 & n_colonna==10) | ///
				(codice_quadro==5 & codice_voce==5 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==40 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==45 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==55 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==80 & n_colonna==11) | ///		
				(codice_quadro==5 & codice_voce==90 & n_colonna==11) | ///	
				(codice_quadro==5 & codice_voce==105 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==110 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==125 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==150 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==175 & n_colonna==11) | ///		
				(codice_quadro==5 & codice_voce==180 & n_colonna==11) | ///	
				(codice_quadro==5 & codice_voce==185 & n_colonna==11)
				
				gen time_fake=codice_quadro*1000+codice_voce
				
				keep valore codice_ente time_fake
				reshape wide valore, i(codice_ente) j(time_fake)
				gen anno=`anno'
				
				save ``prov'_`anno'', replace
				save "data/`prov'_`anno'.dta", replace
			}
		}

		foreach anno of numlist 2008/2009 {
			foreach prov of local `regione' {
				clear
				tempfile `prov'_`anno'
				save ``prov'_`anno'', emptyok
			
				di "`regione': `prov' `anno'"
				import delimited "data/`anno'/2016_04_29_estrazioneCCOU`anno'/`regione'/`prov'/`prov'_dati.txt", delimiter("#") varnames(nonames) clear 
				drop v1
				cap destring v7, replace
				cap drop v9
				
				rename v2 anno
				rename v3 codice_ente
				rename v4 codice_modello
				rename v5 codice_quadro
				rename v6 codice_voce
				rename v7 n_colonna
				rename v8 valore
			
				merge m:1 anno codice_modello codice_quadro codice_voce using `voci_`anno''
			
				keep if (codice_quadro==1 & codice_voce==1 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==80 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==135 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==310 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==395 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==420 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==425 & n_colonna==1) | ///		
				(codice_quadro==2 & codice_voce==430 & n_colonna==1) | ///	
				(codice_quadro==4 & codice_voce==5 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==40 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==45 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==55 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==80 & n_colonna==10) | ///		
				(codice_quadro==4 & codice_voce==90 & n_colonna==10) | ///	
				(codice_quadro==4 & codice_voce==105 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==110 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==125 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==150 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==172 & n_colonna==10) | ///		
				(codice_quadro==4 & codice_voce==180 & n_colonna==10) | ///	
				(codice_quadro==4 & codice_voce==188 & n_colonna==10) | ///
				(codice_quadro==5 & codice_voce==5 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==40 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==45 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==55 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==80 & n_colonna==11) | ///		
				(codice_quadro==5 & codice_voce==90 & n_colonna==11) | ///	
				(codice_quadro==5 & codice_voce==105 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==110 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==125 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==150 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==172 & n_colonna==11) | ///		
				(codice_quadro==5 & codice_voce==180 & n_colonna==11) | ///	
				(codice_quadro==5 & codice_voce==188 & n_colonna==11)
				
				gen time_fake=codice_quadro*1000+codice_voce
				
				keep valore codice_ente time_fake
				reshape wide valore, i(codice_ente) j(time_fake)
				gen anno=`anno'

				save ``prov'_`anno'', replace
				save "data/`prov'_`anno'.dta", replace
			}
		}
			
		foreach anno of numlist 2010/2011 {
			foreach prov of local `regione' {
				clear
				tempfile `prov'_`anno'
				save ``prov'_`anno'', emptyok
			
				di "`regione': `prov' `anno'"
				import delimited "data/`anno'/2016_05_02_estrazioneCCOU`anno'/`regione'/`prov'/`prov'_dati.txt", delimiter("#") varnames(nonames) clear 
				drop v1
				destring v2, replace force
				cap destring v7, replace
				cap drop v9

				rename v2 anno
				rename v3 codice_ente
				rename v4 codice_modello
				rename v5 codice_quadro
				rename v6 codice_voce
				rename v7 n_colonna
				rename v8 valore
			
				merge m:1 anno codice_modello codice_quadro codice_voce using `voci_`anno''
			
				keep if (codice_quadro==1 & codice_voce==1 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==80 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==135 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==310 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==395 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==420 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==425 & n_colonna==1) | ///		
				(codice_quadro==2 & codice_voce==430 & n_colonna==1) | ///	
				(codice_quadro==4 & codice_voce==5 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==40 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==45 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==55 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==80 & n_colonna==10) | ///		
				(codice_quadro==4 & codice_voce==90 & n_colonna==10) | ///	
				(codice_quadro==4 & codice_voce==105 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==110 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==125 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==150 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==172 & n_colonna==10) | ///		
				(codice_quadro==4 & codice_voce==180 & n_colonna==10) | ///	
				(codice_quadro==4 & codice_voce==188 & n_colonna==10) | ///
				(codice_quadro==5 & codice_voce==5 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==40 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==45 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==55 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==80 & n_colonna==11) | ///		
				(codice_quadro==5 & codice_voce==90 & n_colonna==11) | ///	
				(codice_quadro==5 & codice_voce==105 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==110 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==125 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==150 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==172 & n_colonna==11) | ///		
				(codice_quadro==5 & codice_voce==180 & n_colonna==11) | ///	
				(codice_quadro==5 & codice_voce==188 & n_colonna==11)
				
				gen time_fake=codice_quadro*1000+codice_voce
				
				keep valore codice_ente time_fake
				reshape wide valore, i(codice_ente) j(time_fake)
				gen anno=`anno'
				
				save ``prov'_`anno'', replace
				save "data/`prov'_`anno'.dta", replace
			}
		}
		
		foreach anno of numlist 2012 {
			foreach prov of local `regione' {
				clear
				tempfile `prov'_`anno'
				save ``prov'_`anno'', emptyok
			
				di "`regione': `prov' `anno'"
				import delimited "data/`anno'/2016_05_05_estrazioneCCOU`anno'/`regione'/`prov'/`prov'_dati.txt", delimiter("#") varnames(nonames) clear 
				drop v1
				destring v2, replace force
				cap destring v7, replace
				cap drop v9
				
				rename v2 anno
				rename v3 codice_ente
				rename v4 codice_modello
				rename v5 codice_quadro
				rename v6 codice_voce
				rename v7 n_colonna
				rename v8 valore
			
				merge m:1 anno codice_modello codice_quadro codice_voce using `voci_`anno''
			
				keep if (codice_quadro==1 & codice_voce==1 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==80 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==135 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==310 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==395 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==420 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==425 & n_colonna==1) | ///		
				(codice_quadro==2 & codice_voce==430 & n_colonna==1) | ///	
				(codice_quadro==4 & codice_voce==5 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==40 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==45 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==55 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==80 & n_colonna==10) | ///		
				(codice_quadro==4 & codice_voce==90 & n_colonna==10) | ///	
				(codice_quadro==4 & codice_voce==105 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==110 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==125 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==150 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==172 & n_colonna==10) | ///		
				(codice_quadro==4 & codice_voce==180 & n_colonna==10) | ///	
				(codice_quadro==4 & codice_voce==188 & n_colonna==10) | ///
				(codice_quadro==5 & codice_voce==5 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==40 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==45 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==55 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==80 & n_colonna==11) | ///		
				(codice_quadro==5 & codice_voce==90 & n_colonna==11) | ///	
				(codice_quadro==5 & codice_voce==105 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==110 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==125 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==150 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==172 & n_colonna==11) | ///		
				(codice_quadro==5 & codice_voce==180 & n_colonna==11) | ///	
				(codice_quadro==5 & codice_voce==188 & n_colonna==11)
				
				gen time_fake=codice_quadro*1000+codice_voce
				
				keep valore codice_ente time_fake
				reshape wide valore, i(codice_ente) j(time_fake)
				gen anno=`anno'
				
				save ``prov'_`anno'', replace
				save "data/`prov'_`anno'.dta", replace
			}
		}
		
		foreach anno of numlist 2013/2014 {
			foreach prov of local `regione' {
				clear
				tempfile `prov'_`anno'
				save ``prov'_`anno'', emptyok
			
				di "`regione': `prov' `anno'"
				import delimited "data/`anno'/2016_05_11_estrazioneCCOU`anno'/`regione'/`prov'/`prov'_dati.txt", delimiter("#") varnames(nonames) clear 
				
				drop v1
				destring v2, replace force
				cap destring v7, replace
				cap drop v9
				
				rename v2 anno
				rename v3 codice_ente
				rename v4 codice_modello
				rename v5 codice_quadro
				rename v6 codice_voce
				rename v7 n_colonna
				rename v8 valore
			
				merge m:1 anno codice_modello codice_quadro codice_voce using `voci_`anno''
			
				keep if (codice_quadro==1 & codice_voce==1 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==80 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==135 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==310 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==395 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==420 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==425 & n_colonna==1) | ///		
				(codice_quadro==2 & codice_voce==430 & n_colonna==1) | ///	
				(codice_quadro==4 & codice_voce==5 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==40 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==45 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==55 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==80 & n_colonna==10) | ///		
				(codice_quadro==4 & codice_voce==90 & n_colonna==10) | ///	
				(codice_quadro==4 & codice_voce==105 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==110 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==125 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==150 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==172 & n_colonna==10) | ///		
				(codice_quadro==4 & codice_voce==180 & n_colonna==10) | ///	
				(codice_quadro==4 & codice_voce==188 & n_colonna==10) | ///
				(codice_quadro==5 & codice_voce==5 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==40 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==45 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==55 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==80 & n_colonna==11) | ///		
				(codice_quadro==5 & codice_voce==90 & n_colonna==11) | ///	
				(codice_quadro==5 & codice_voce==105 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==110 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==125 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==150 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==172 & n_colonna==11) | ///		
				(codice_quadro==5 & codice_voce==180 & n_colonna==11) | ///	
				(codice_quadro==5 & codice_voce==188 & n_colonna==11)
				
				gen time_fake=codice_quadro*1000+codice_voce
				
				keep valore codice_ente time_fake
				reshape wide valore, i(codice_ente) j(time_fake)
				gen anno=`anno'

				save ``prov'_`anno'', replace
				save "data/`prov'_`anno'.dta", replace
			}
		}
		
		foreach anno of numlist 2015 {
			foreach prov of local `regione' {
				clear
				tempfile `prov'_`anno'
				save ``prov'_`anno'', emptyok
			
				di "`regione': `prov' `anno'"
				import delimited "data/`anno'/2017_01_27_estrazioneCCOU`anno'/`regione'/`prov'/`prov'_dati.txt", delimiter("#") varnames(nonames) clear 
				drop v1
				destring v2, replace force
				cap destring v7, replace
				cap drop v9
				
				rename v2 anno
				rename v3 codice_ente
				rename v4 codice_modello
				rename v5 codice_quadro
				rename v6 codice_voce
				rename v7 n_colonna
				rename v8 valore
			
				merge m:1 anno codice_modello codice_quadro codice_voce using `voci_`anno''
			
				keep if (codice_quadro==1 & codice_voce==1 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==80 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==135 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==310 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==395 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==420 & n_colonna==1) | ///
				(codice_quadro==2 & codice_voce==425 & n_colonna==1) | ///		
				(codice_quadro==2 & codice_voce==430 & n_colonna==1) | ///	
				(codice_quadro==4 & codice_voce==5 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==40 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==45 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==55 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==80 & n_colonna==10) | ///		
				(codice_quadro==4 & codice_voce==90 & n_colonna==10) | ///	
				(codice_quadro==4 & codice_voce==105 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==110 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==125 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==150 & n_colonna==10) | ///
				(codice_quadro==4 & codice_voce==172 & n_colonna==10) | ///		
				(codice_quadro==4 & codice_voce==180 & n_colonna==10) | ///	
				(codice_quadro==4 & codice_voce==188 & n_colonna==10) | ///
				(codice_quadro==5 & codice_voce==5 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==40 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==45 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==55 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==80 & n_colonna==11) | ///		
				(codice_quadro==5 & codice_voce==90 & n_colonna==11) | ///	
				(codice_quadro==5 & codice_voce==105 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==110 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==125 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==150 & n_colonna==11) | ///
				(codice_quadro==5 & codice_voce==172 & n_colonna==11) | ///		
				(codice_quadro==5 & codice_voce==180 & n_colonna==11) | ///	
				(codice_quadro==5 & codice_voce==188 & n_colonna==11)
				
				gen time_fake=codice_quadro*1000+codice_voce
				
				keep valore codice_ente time_fake
				reshape wide valore, i(codice_ente) j(time_fake)
				gen anno=`anno'
				
				save ``prov'_`anno'', replace
				save "data/`prov'_`anno'.dta", replace
			}
		}
	}


	* Append
	clear
	foreach regione of local REGIONE {
		foreach anno of numlist 1998/2015 {
			foreach prov of local `regione' {
				di "`regione': `prov' `anno'"
				append using "data/`prov'_`anno'.dta"
			}
		}
		
		}
		
		compress
		
		rename codice_ente codiceente
		
		merge m:1 codiceente using `anagr_enti'
		assert _merge!=1
		drop if _merge==2
		drop _merge
		
		rename codiceente codice_ente
		compress
		saveold "data/CCOU_1998_2005_reshaped.dta", v(12) replace
	


		* Import comuni commissariati
		clear 
		tempfile o
		save `o', emptyok

		use "data/Comuni_commissariati_jan2017.dta", clear
		ds, has(type string)
		foreach var of varlist `r(varlist)' {
			replace `var'=strtrim(`var')
			replace `var'=lower(`var')
		}
		replace comune=upper(comune)
		
		rename year_shock anno
		bys comune (anno): gen order=_n
		bys comune: egen n_shocks=max(order)
		
		gen codicecatastale=upper(Codicecatastaleattualedelcom)
		
		keep if anno>=1998 & anno<=2015
		keep comune anno codicecatastale n_shocks
		duplicates drop
		save `o', replace

		*** Im a m creating a balanced panel of municipalites over 18 years (1998-2015)	
		use "data/CCOU_1998_2005_reshaped.dta", clear

		keep codice_ente regione provincia codiceentesut codicecatastale tipoente descrizione codprov codreg codzona annoinizio annofine
		duplicates drop

		expand 18
		bys codice_ente: gen n=_n
		gen anno=n+1997
		drop n
		
		merge 1:1 codice_ente anno using "data/CCOU_1998_2005_reshaped.dta"
		assert _merge!=2
		gen missing=(_merge==1)
		drop _merge

		rename valore1001 pop_resid
		rename valore2080 taxes
		rename valore2135 transf
		rename valore2310 services
		rename valore2395 sell_transf
		rename valore2420 credit
		rename valore2425 oth_services
		rename valore2430 tot_revenues
		rename valore4005 admin_sc
		rename valore4040 justice_sc
		rename valore4045 police_sc
		rename valore4055 educ_sc
		rename valore4080 culture_sc
		rename valore4090 sport_sc
		rename valore4110 roads_sc
		rename valore4105 turism_sc
		rename valore4125 envir_sc
		rename valore4175 dev_sc
		rename valore4150 social_sc
		rename valore4180 prod_sc
		rename valore4185 tot_sc
		rename valore5005 admin_inv
		rename valore5040 justice_inv
		rename valore5045 police_inv
		rename valore5055 educ_inv
		rename valore5080 culture_inv
		rename valore5110 roads_inv
		rename valore5090 sport_inv
		rename valore5105 turism_inv
		rename valore5125 envir_inv
		rename valore5175 dev_inv
		rename valore5150 social_inv
		rename valore5180 prod_inv
		rename valore5185 tot_inv
			
		label var pop_resid "Population"
		label var taxes "Taxes"
		label var transf "Transfers (Revenues)"
		label var services "Revenues for Services"
		label var sell_transf "Sells and Other Transfers"
		label var credit "Credit"
		label var oth_services "Services for Others"
		label var tot_revenues "Total Revenues - original"
		label var admin_sc "Administration (Current Exp.)"
		label var justice_sc "Justice (Current Exp.)"
		label var police_sc "Police (Current Exp.)" 
		label var educ_sc "Education (Current Exp.)"
		label var culture_sc "Culture (Current Exp.)"
		label var sport_sc "Sport (Current Exp.)"
		label var roads_sc "Roads (Current Exp.)"
		label var turism_sc "Turism (Current Exp.)"
		label var envir_sc "Environment (Current Exp.)"
		label var dev_sc "Development (Current Exp.)"
		label var social_sc "Social (Current Exp.)"
		label var prod_sc "Productive Sector (Current Exp.)"
		label var tot_sc "Total Current Exp. - original"
		label var admin_inv "Administration (Investment)"
		label var justice_inv "Justice (Investment)"
		label var police_inv "Police (Investment)" 
		label var educ_inv "Education (Investment)"
		label var culture_inv "Culture (Investment)"
		label var sport_inv "Sport (Investment)"
		label var roads_inv "Roads (Investment)"
		label var turism_inv "Turism (Investment)"
		label var envir_inv "Environment (Investment)"
		label var dev_inv "Development (Investment)"
		label var social_inv "Social (Investment)"
		label var prod_inv "Productive Sector (Investment)"
		label var tot_inv "Total Investment - original"
		
		replace tot_sc=valore4188 if tot_sc=="" & valore4188!=""
		replace tot_inv=valore5188 if tot_inv=="" & valore5188!=""
		replace dev_sc=valore4172 if dev_sc=="" & valore4172!=""
		replace dev_inv=valore5172 if dev_inv=="" & valore5172!=""
		
		
		foreach var of varlist pop_resid-tot_inv {
			replace `var'=subinstr(`var',",",".",.)
			destring `var', replace
		}
		
		destring pop_resid, replace force
		drop valore4188 valore5188 valore4172 valore5172
		
		xtset codice_ente anno
		
		replace pop_resid=(F.pop_resid+L.pop_resid)/2 if pop_resid==0 & F.pop_resid!=0 & L.pop_resid!=0
		replace pop_resid=. if pop_resid==0
		replace pop_resid=(F.pop_resid-L.pop_resid)/2 if codice_ente==4150510450 & anno==2010
		
		replace pop_resid=4380 if codice_ente==4180670130 & anno==1999
		replace pop_resid=4403 if codice_ente==4180670130 & anno==2000
		replace pop_resid=4367 if codice_ente==4180670130 & anno==2001	
		replace pop_resid=39794 if codice_ente==4150510050 & anno==2000
		replace pop_resid=(F.pop_resid+L.pop_resid)/2 if codice_ente==4150510450 & anno==2010
		replace pop_resid=2471 if codice_ente==4180670230 & anno==2000
		replace pop_resid=2466 if codice_ente==4180670230 & anno==2001
		replace pop_resid=179509 if codice_ente==4180670630 & anno==2000
		replace pop_resid=179021 if codice_ente==4180670630 & anno==2001
		replace pop_resid=1332 if codice_ente==4180670830 & anno==2000
		replace pop_resid=1321 if codice_ente==4180670830 & anno==2002
		replace pop_resid=16410 if codice_ente==4180970130 & anno==2012
		replace pop_resid=4430 if codice_ente==4181030300 & anno==2000
		replace pop_resid=4454 if codice_ente==4181030300 & anno==2002
		replace pop_resid=11218 if codice_ente==5190210230 & anno==2000
		replace pop_resid=11093 if codice_ente==5190210230 & anno==2002
		replace pop_resid=21140 if codice_ente==5190210400 & anno==2000
		replace pop_resid=21168 if codice_ente==5190210400 & anno==2002
		replace pop_resid=6283 if codice_ente==5190550480 & anno==2000
		replace pop_resid=6283 if codice_ente==5190550480 & anno==2001	
		replace pop_resid=1861 if codice_ente==5190550590 & anno==2000
		replace pop_resid=1793 if codice_ente==5190550590 & anno==2001
		replace pop_resid=34000 if codice_ente==5190760010 & anno==2000
		replace pop_resid=34174 if codice_ente==5190760010 & anno==2001
		
		* The variable weird flags the population entries which look weird
		xtset
		foreach var of varlist pop_resid {
			cap drop weird abs n
			gen weird=.
			
			gen abs=abs((`var'-L.`var')/L.`var') 
			replace weird=1 if abs((`var'-L.`var')/L.`var')>0.5 
			* I can not construct abs for the beginning and end point
			replace weird=. if anno==2015 | anno==1998
			replace weird=. if anno==1999 & L.`var'==.
			replace weird=. if `var'==. | L.`var'==.
			bys codice_ente (anno): gen n=sum(weird) if weird==1
			
			xtset
			replace `var'=(F.`var'+L.`var')/2 if n==1 & F.n==2
			
			drop abs weird n
			gen weird=.
			gen abs=abs((`var'-L.`var')/L.`var') 
			replace weird=1 if abs((`var'-L.`var')/L.`var')>0.5 
			* I can not construct abs for the beginning and end point
			replace weird=. if anno==2015 | anno==1998
			replace weird=. if anno==1999 & L.`var'==.
			replace weird=. if `var'==. | L.`var'==.
			
		}
		
		cap drop ww
		bys codice_ente: egen ww=total(weird)
		xtset
		
		* Fill in the two year gap
		* this variable indexes the first missing entry of a two-year gap
		gen twoy_gap=.

		foreach var of varlist pop_resid-tot_inv {
			replace twoy_gap=1  if `var'==. & F.`var'==. & L.`var'!=. & F2.`var'!=.
			replace `var'=(F2.`var'+L.`var')/2 if `var'==. & F.`var'==. & L.`var'!=. & F2.`var'!=.
			replace `var'=(F1.`var'+L2.`var')/2 if `var'==. & L.`var'==. & L2.`var'!=. & F1.`var'!=.	
		}
		
		* Fill in one year gap
		gen a=.
		foreach var of varlist pop_resid-tot_inv {
			replace a=1  if `var'==. & F.`var'!=. & L.`var'!=.
			replace `var'=(F.`var'+L.`var')/2 if `var'==. & F.`var'!=. & L.`var'!=.	
		}
		
		drop a 
		
		gen missing_nonreplaced=(missing==1 & pop_resid==.)
		
		* Replaces the entries which are missing in just one variable with zeros
		foreach var of varlist taxes-tot_inv {
			replace `var'=0 if `var'==. & missing_nonreplaced==0

		}
		
		/*
		I am generating the totals and using them instead of the totals than the
			data provides. I am going to use these because with these I can
			do the accounting exercises (total=sum of components)
		*/
		gen double tot_sc2=admin_sc +justice_sc +police_sc+ educ_sc+ culture_sc+ sport_sc+ roads_sc+ turism_sc +envir_sc+ dev_sc+ social_sc+ prod_sc  
		gen double tot_inv2=admin_inv+ justice_inv+ police_inv+ educ_inv +culture_inv+ sport_inv +roads_inv +turism_inv+ envir_inv+ dev_inv+ social_inv+ prod_inv  
		label var tot_sc2 "Total Current Exp."
		label var tot_inv2 "Total Investment"
		
		* I am not including entrate da servizi per conto di terzi perchè sono entrate fittizie
		gen revenues_sc=taxes+ transf+ services
		gen revenues_inv=sell_transf +credit
		gen tot_exp=tot_inv2+ tot_sc2
		label var revenues_sc "Revenues for Curr. Exp"
		label var revenues_inv "Revenues for Investm."
		label var tot_exp "Total Expenditure"
		gen tot_revenues2=revenues_sc+revenues_inv
		label var tot_revenues2 "Total Revenues"
		
		egen check5=rowtotal(taxes transf services sell_transf credit)


		* Gen Asinh
		foreach var of varlist pop_resid-tot_inv revenues_sc revenues_inv tot_exp tot_sc2 tot_inv2 tot_revenues2 {	
			local l`var' : variable label `var'
			gen a_`var'=asinh(`var')
			label var a_`var' "Asinh(`l`var'') "
		}
		
		merge 1:1 codicecatastale anno using `o'
		assert _merge!=2


		gen d0=1 if _merge==3
		
		replace d0=0 if _merge==3 & missing==1 & pop_resid==.
		replace d0=0 if d0==.
		
		bys codice_ente: egen nshock_period=total(d0)
		
		gen treated=1 if nshock_period>0
		replace treated=0 if treated==.

		compress
		saveold "data/CCOU_1998_2005.dta", v(12) replace

	end
	

*******************************************************************************
*      				Run Main Program 			     *
*******************************************************************************

main
//main program
exit	



















