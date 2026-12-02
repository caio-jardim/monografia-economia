
clear all
set seed 1234

********************************************************************************
*								MAIN PROGRAM
********************************************************************************

capture program drop main
program define main
	
	***** Build CPI from ISTAT
	cpi_istat
	
	***** Merge Mafia Index UniME and Carabinieri with cadastral codes
	tab_mafia
	
	**** Mafia Index (Dugato et al., 2020)
	mafia_d
	
	**** Build Dataset that Identifies Neighbors In A Radius Of X km From Treated
	spillover_n
	
end

********************************************************************************
*								SUB PROGRAMS
********************************************************************************

*------------------------------------------------------------------------------*
*							BUILD CPI DATA FROM ISTAT
*------------------------------------------------------------------------------*

capture program drop cpi_istat
program define cpi_istat

*** Nic at the regional level
* Untill 2010
clear
tempfile until2010
save `until2010', emptyok

insheet using "data/NIC_Annual_file_untill_2010.csv" , delim("|") clear

keep if territorio=="Abruzzo" | territorio=="Basilicata" | territorio=="Calabria" ///
	| territorio=="Campania" | territorio=="Emilia-Romagna" | territorio=="Friuli-Venezia Giulia" ///
	| territorio=="Lazio" | territorio=="Lombardia" | territorio=="Marche" ///
	| territorio=="Puglia" | territorio=="Sicilia" | territorio=="Toscana" ///
	| territorio=="Valle d'Aosta / VallÈe d'Aoste" | territorio=="Veneto" ///
	| territorio=="Liguria" | territorio=="Piemonte" | territorio=="Umbria" ///
	| territorio=="Sardegna" | territorio=="Molise" | territorio=="Trentino Alto Adige / S¸dtirol"
	
keep if coicopnic==" -- housing, water, electricity, gas and other fuels"
keep if misura=="numeri indici"
keep territorio coicopnic anno v16

destring anno, replace
sort territorio anno
duplicates drop
drop if v16==.
collapse v16, by(territorio anno coicopnic)
gen a=1 if anno>=2002 & anno<=2015
bys territorio: egen aa=total(a)
tab aa
drop aa
save `until2010', replace


* Untill 2011-2016
clear
tempfile until2015
save `until2015', emptyok

insheet using "data/NIC_Annual_file_2011_2016.csv" , delim("|") clear

keep if territorio=="Abruzzo" | territorio=="Basilicata" | territorio=="Calabria" ///
	| territorio=="Campania" | territorio=="Emilia-Romagna" | territorio=="Friuli-Venezia Giulia" ///
	| territorio=="Lazio" | territorio=="Lombardia" | territorio=="Marche" ///
	| territorio=="Puglia" | territorio=="Sicilia" | territorio=="Toscana" ///
	| territorio=="Valle d'Aosta / VallÈe d'Aoste" | territorio=="Veneto" ///
	| territorio=="Liguria" | territorio=="Piemonte" | territorio=="Umbria" ///
	| territorio=="Sardegna" | territorio=="Molise" | territorio=="Trentino Alto Adige / S¸dtirol"

keep if coicoprevistat ==" -- housing, water, electricity, gas and other fuels"
keep if misura=="numeri indici"
keep territorio coicoprevistat anno v16

destring anno, replace
sort territorio anno
duplicates drop
drop if v16==.

save `until2015', replace

use `until2010'
append using `until2015'

* change the base
gen convert=v16/100 if anno==2010
bys territorio: egen d=mean(convert)
gen nic_house=v16 if anno<=2010
replace nic_house=v16*d if anno>=2011

keep nic_house territorio anno
gen regione="ABR" if territorio=="Abruzzo"
replace regione="BAS" if territorio=="Basilicata"
replace regione="CAL" if territorio=="Calabria"
replace regione="CAM" if territorio=="Campania"
replace regione="EMI" if territorio=="Emilia-Romagna"
replace regione="FRI" if territorio=="Friuli-Venezia Giulia"
replace regione="LAZ" if territorio=="Lazio"
replace regione="LOM" if territorio=="Lombardia"
replace regione="MAR" if territorio=="Marche"
replace regione="PUG" if territorio=="Puglia"
replace regione="TOS" if territorio=="Toscana"
replace regione="PIE" if territorio=="Piemonte"
replace regione="LIG" if territorio=="Liguria"
replace regione="SAR" if territorio=="Sardegna"
replace regione="SIC" if territorio=="Sicilia"
replace regione="MOL" if territorio=="Molise"
replace regione="UMB" if territorio=="Umbria"
replace regione="TRE" if territorio=="Trentino Alto Adige / S¸dtirol"
replace regione="VEN" if territorio=="Veneto"
replace regione="VAL" if territorio=="Valle d'Aosta / VallÈe d'Aoste"

compress
save "data/nic.dta", replace

***** NIC at the National level
* Untill 2010
clear
tempfile until2010
save `until2010', emptyok

insheet using "data/NIC_Annual_file_untill_2010.csv" , delim("|") clear

keep if territorio=="Italia"
	
keep if coicopnic==" -- housing, water, electricity, gas and other fuels"
keep if misura=="numeri indici"
keep territorio coicopnic anno v16

destring anno, replace
sort territorio anno
duplicates drop
drop if v16==.
collapse v16, by(territorio anno coicopnic)
gen a=1 if anno>=2002 & anno<=2015
bys territorio: egen aa=total(a)
tab aa
drop aa
save `until2010', replace


* Untill 2011-2016
clear
tempfile until2015
save `until2015', emptyok

insheet using "data/NIC_Annual_file_2011_2016.csv" , delim("|") clear

keep if territorio=="Italia"

keep if coicoprevistat ==" -- housing, water, electricity, gas and other fuels"
keep if misura=="numeri indici"
keep territorio coicoprevistat anno v16

destring anno, replace
sort territorio anno
duplicates drop
drop if v16==.

save `until2015', replace

use `until2010'
append using `until2015'

* change the base
gen convert=v16/100 if anno==2010
bys territorio: egen d=mean(convert)
gen nic_house_ita=v16 if anno<=2010
replace nic_house_ita=v16*d if anno>=2011

keep nic_house_ita anno

compress
save "data/nic_italia.dta", replace

end

*------------------------------------------------------------------------------*
*			MERGE MAFIA INDEX UNIME AND CARABINIERI WITH CADASTRAL CODES
*------------------------------------------------------------------------------*

capture program drop tab_mafia
program define tab_mafia

	version 16
	clear all
	set more off

	local thisfile mafia_merge

	** Open and save the crosswalk file in stata format
	import excel using "data/tabella_comuni.xlsx", firstrow clear

	** Reordering the variables later 
	qui describe, varlist
	local myvars `r(varlist)'

	** The variables in the mafia file do not have the (proper) spaces in the municipality
	** names, make a secondary variable and remove them here
	g comune1971=subinstr(Denominazionecomune, " ", "", 10)
		replace comune1971=subinstr(comune1971, "'", "", 10) //accents also not in mafia data

	tempfile xwalk
	save "`xwalk'"

	** Open the mafia data and clean up the variables to be more similar to the crosswalk
	import excel using "data/mafia dummies.xlsx", firstrow clear

	** All in caps
	replace comune1971=strupper(comune1971)
	replace provincia1971=strupper(provincia1971)
	replace regione1971=strupper(regione1971)

	** Manually replace the one error in the provinces
	replace provincia1971="REGGIO DI CALABRIA" if provincia1971=="REGGIODICALABRIA"

	** Manually replace a small number of municipalities which ex-post I have discovered
	** are spelled wrong
	** I have also verified all of these have the same province listed in both datasets
	replace comune1971="CASTRONOVODISICILIA" if comune1971=="CASTRONUOVODISICILIA"
	replace comune1971="FONDACHELLI-FANTINA" if comune1971=="FONDACHELLIFANTINA"
	replace comune1971="GIARDINI-NAXOS" if comune1971=="GIARDINI"
	replace comune1971="NOCERATERINESE" if comune1971=="NOCERATIRINESE"
	replace comune1971="ROSETOCAPOSPULICO" if comune1971=="ROSITOCAPOSPULICO"
	replace comune1971="SCALETTAZANCLEA" if comune1971=="SCALETTAZANGLEA"
	replace comune1971="TORELLADEILOMBARDI" if comune1971=="TORELLADELOMBARDI"

	** Rename variables
	//rename comune1971 Denominazionecomune 
	rename provincia1971 Denominazioneprovincia

	merge 1:m comune1971 Denominazioneprovincia using "`xwalk'" //there are a small 
		//# of duplicates by munipality/province name, but none of them are in the 
		//provinces in the mafia dataset
	tempfile all
	save "`all'"

	** For those that do not match, verify that they are in bordering provinces and 
	** then replace the information for a merge back into the original data
	levelsof comune1971 if _merge==1, local(comunes)
	local browser
	foreach comune in `comunes' {
		local browser `"`browser'comune1971=="`comune'"|Denominazionecomune=="`comune'"|"'
	}
	//di "`browser'"

	keep if `browser'comune1971=="ACQUARO" //last thing is just to to close off the expression
			tab _merge //sanity check
	sort comune1971 Denominazionecomune
	tab Denominazioneprovincia if _merge==1
	tab Denominazioneprovincia if _merge==2

	** Now actually replace . I have manually checked that all of these are bordering provinces in the same region
	replace mafia_unime=mafia_unime[_n-1] if comune1971==comune1971[_n-1] & ((Denominazioneprovincia=="VIBO VALENTIA" & Denominazioneprovincia[_n-1]=="CATANZARO")|(Denominazioneprovincia=="CROTONE" & Denominazioneprovincia[_n-1]=="CATANZARO")|(Denominazioneprovincia=="BENEVENTO" & Denominazioneprovincia[_n-1]=="AVELLINO"))
	replace mafia_cgc=mafia_cgc[_n-1] if comune1971==comune1971[_n-1] & ((Denominazioneprovincia=="VIBO VALENTIA" & Denominazioneprovincia[_n-1]=="CATANZARO")|(Denominazioneprovincia=="CROTONE" & Denominazioneprovincia[_n-1]=="CATANZARO")|(Denominazioneprovincia=="BENEVENTO" & Denominazioneprovincia[_n-1]=="AVELLINO"))

	tab comune1971 if comune1971!=comune1971[_n-1] & comune1971!=comune1971[_n+1] //these are in the mafia data but are not in the new table, likely municipalities which have been dissolved/absorbed over time
		levelsof comune1971 if comune1971!=comune1971[_n-1] & comune1971!=comune1971[_n+1], local(extras)
		local browser
			foreach comune in `extras' {
				local browser `"`browser' & comune1971!="`comune'""'
			}

	drop if _merge==1 //only keep the tabella information
	drop _merge
	tempfile cleaned
	save "`cleaned'"

	** Now open the main data back up again
	use "`all'", clear
	rename _merge mergeone
	merge m:1 comune1971 Denominazioneprovincia using "`cleaned'", nogen update //correctly updates the 78 which have been further cleaned

	drop if mergeone==1 `browser' //drops the ones which have been cleaned, keeps the 11 which haven't and are only in th emafia file

	** Cleaning the data back up a tiny bit
	rename mergeone merge_mafia_flags
	order `myvars'

	save "data/tabella_mafia_merged.dta", replace

end

*------------------------------------------------------------------------------*
*				MERGE MAFIA INDEX DUGATO ET AL. (2020)
*------------------------------------------------------------------------------*

capture program drop mafia_d
program define mafia_d
	
	
	/*
	Before running this program, read "mafia_pointmap_class.pdf"
	*/
	
	* Import xwalk istat-codice catastale
	import delimited "data/listacomuni.txt", delimiter(";") clear
	rename comune comune2
	save "data/listacomuni.dta", replace

	* Import raw data		
	import delimited "data/mafia_pointmap_class.csv", case(upper) clear 
	replace COLORNUM=3 if COMUNE=="Lampedusa e Linosa"	
	rename *, lower
	gen color="dark green" if colornum==1
	replace color="medium green" if colornum==2
	replace color="light green" if colornum==3
	replace color="yellow" if colornum==4
	replace color="orange" if colornum==5
	replace color="dark orange" if colornum==6
	replace color="red" if colornum==7

	gen mafia_index_dugato=3.17 if colornum==1
	replace mafia_index_dugato=13.22 if colornum==2
	replace mafia_index_dugato=27.27 if colornum==3
	replace mafia_index_dugato=41.32 if colornum==4
	replace mafia_index_dugato=55.37 if colornum==5
	replace mafia_index_dugato=69.42 if colornum==6
	replace mafia_index_dugato=88.22 if colornum==7

	gen istat=pro_com

	keep istat cod_reg cod_prov cod_cm cod_pcm pro_com_t pro_com comune comune_a colornum color mafia_index_dugato

	rename pro_com PRO_COM


	merge 1:1 istat using "data/listacomuni.dta"


	replace codfisco="M336" if istat==13251
	replace codfisco="M341" if istat==13252
	replace codfisco="M340" if istat==20071
	replace codfisco="M344" if istat==22230
	replace codfisco="M345" if istat==22231
	replace codfisco="M343" if istat==22232
	replace codfisco="M332" if istat==25070
	replace codfisco="E672" if istat==25071
	replace codfisco="M317" if istat==30188
	replace codfisco="M325" if istat==34049
	replace codfisco="M320" if istat==37061
	replace codfisco="M339" if istat==12142
	replace codfisco="M335" if istat==13250
	replace codfisco="M333" if istat==16252
	replace codfisco="M334" if istat==16253
	replace codfisco="M338" if istat==18191
	replace codfisco="M323" if istat==38027
	replace codfisco="M331" if istat==41068
	replace codfisco="M318" if istat==42050
	replace codfisco="M319" if istat==46036
	replace codfisco="M347" if istat==46037
	replace codfisco="M321" if istat==48052
	replace codfisco="M326" if istat==48053
	replace codfisco="M327" if istat==50040
	replace codfisco="M328" if istat==50041
	replace codfisco="M322" if istat==51040
	replace codfisco="M329" if istat==51041
	replace codfisco="M330" if istat==64121
	replace codfisco="M346" if istat==93053
	replace codfisco="M337" if istat==97091
	replace codfisco="M324" if istat==99028
	assert codfisco!=""

	drop if _merge==2
	drop comune2 provincia regione prefisso cap abitanti link _merge
	rename codfisco cod_cat
	compress

	save "data/mafia_pointmap_class.dta", replace


end 

*------------------------------------------------------------------------------*
*	BUILD DATASET THAT IDENTIFIES NEIGHBORS IN A RADIUS OF X km FROM TREATED
*------------------------------------------------------------------------------*

capture program drop spillover_n
program define spillover_n

	/*
	This program generates a dataset that identifies the neighboring municipalities
		in a radius of X km from treated municipalities. It is made up of the 
		following sections
		1) DEFINE GLOBALS
		2) FIND CENTROIDS OF ITALIAN MUNICIPALITIES 
		3) COMPUTE DISTANCES BETWEEN CENTROIDS 
		4) KEEP NEIGHBORS WITHIN CERTAIN RADII
		5) FORMAT OUTPUT DATASET
	*/

	* 					1) DEFINE GLOBALS

	*Set Macros
	global radius_choice 100


	* 				2) FIND CENTROIDS OF ITALIAN MUNICIPALITIES 				

	if 1==0{

		shp2dta using "data/Com2015_ED50_g", ///
				data("data/municipality_shape_data") coord("data/municipality_shape_coor") ///
				replace genid(comm_ID) gencentroids(centroid)
			
	}

	
	* 				3) COMPUTE DISTANCES BETWEEN CENTROIDS 				*

	if 1==0{
		
		
		local DATE_LIST jan2017
		
		foreach date of local DATE_LIST {

				*Small Fixes to Treatment Dataset (for merging purposes)
				use "data/Comuni_commissariati_`date'", clear
				gen 		COD_PRO				=real(CodiceISTATdellaprovincia)
				clonevar 	cod_cat_treated		= Codicecatastaledelcomune
				bys cod_cat_treated: gen total_obs_comune= _N
				bys cod_cat_treated (year_shock): gen running_obs_comune=_n
				
				*Apply usual fixes to Municipality Names to merge in treatment information
				clonevar name_comune= comune
				replace name_comune=proper(name_comune)
				replace name_comune=subinstr(name_comune, "ì", "i'", .)
				replace name_comune=subinstr(name_comune, "à", "a'", .)
				replace name_comune=subinstr(name_comune, "ò", "o'", .)
				replace name_comune=subinstr(name_comune, "ù", "u'", .)
				replace name_comune=subinstr(name_comune, "è", "e'", .)
				replace name_comune=subinstr(name_comune, "é", "e'", .)	
				replace name_comune=strtrim(name_comune)
				replace name_comune=stritrim(name_comune)
					
				gen treated=1
				*Label Variables
				label variable cod_cat_treated 			"Codice Catastale Treated Municipality"
				label variable total_obs_comune 		"Total Count of Treatments"
				label variable running_obs_comune		"Running Count of Treatments"
				
				*Save Dataset with counts of treatments
				preserve
				keep cod_cat_treated name_comune COD_PRO year_shock total_obs_comune running_obs_comune
				save "data/Comuni_commissariati_counts_`date'", replace
				restore
				
				*Save List of Treated Municipalities	
				bys cod_cat_treated: keep if _n==1
				save "data/list_treated_municipalities_`date'", replace

				*Merge Coordinates and Treatment information
				use "data/municipality_shape_data", clear
				
				*Apply usual fixes to Municipality Names to merge in treatment information
				clonevar name_comune= COMUNE
				replace name_comune=proper(name_comune)
				replace name_comune=subinstr(name_comune, "ì", "i'", .)
				replace name_comune=subinstr(name_comune, "à", "a'", .)
				replace name_comune=subinstr(name_comune, "ò", "o'", .)
				replace name_comune=subinstr(name_comune, "ù", "u'", .)
				replace name_comune=subinstr(name_comune, "è", "e'", .)
				replace name_comune=subinstr(name_comune, "é", "e'", .)	
				replace name_comune=strtrim(name_comune)
				replace name_comune=stritrim(name_comune)
				
				
				*Manual Fix to a few names that do not merge correctly
				replace name_comune="Leini" 				if name_comune=="Leini'"
				replace name_comune="Cassano Allo Ionio" 	if name_comune=="Cassano All'Ionio"
				replace name_comune="Trentola Ducenta"   	if name_comune=="Trentola-Ducenta"
				
				merge 1:1 name_comune COD_PRO 	using "data/list_treated_municipalities_`date'", ///
												keepus(treated)
										
				list name_comune if _merge==2
				
				*Check Match
				gen aux_using= _merge==2
				sum aux_using
				local check_match=r(max)
				
				if `check_match'==0{
				di "All treated municipalities matched correctly. PROCEED"
				}
				
				if `check_match'==1{
				di "WARNING: At least one treated municipality did not match correctly"
				}
				
				replace treated=0 if treated==.
				drop _merge
				drop aux_using
				
				*Save Intermediate Dataset
				save "data/municipalities_shape_treatment_`date'", replace
				
				
				*Define all possible combinations of treated vs untreated municipalities
				keep comm_ID name_comune COD_PRO  x_centroid y_centroid treated
				rename 	comm_ID comm_ID1
				clonevar comm_ID2= comm_ID1
				
				*Keep only treated municipalities in "comm_ID1"
				replace comm_ID1=. if treated==0
				*Keep only control municipalities in "comm_ID2"
				replace comm_ID2=. if treated==1
				
				drop if comm_ID1==. & comm_ID2==.
				
				*Generate all possible combinations of treated/control municipalities	
				fillin comm_ID1 comm_ID2	
				
				*Fill in relevant information for treated municipalities
				bys comm_ID1 (name_comune): replace name_comune= name_comune[_N]
				
				foreach var in COD_PRO x_centroid y_centroid{
					bys comm_ID1 (`var'): replace `var'=`var'[1]
					}
					
				rename  name_comune				name_comune1
				rename  COD_PRO 				COD_PRO1
				rename  x_centroid 				x_centroid1
				rename  y_centroid 				y_centroid1	
				
				drop if comm_ID1==.
				drop if comm_ID2==.
				
				*Fill in relevant information for control municipalities
				rename comm_ID2 comm_ID
				cap drop _merge
				merge m:1 comm_ID using "data/municipalities_shape_treatment_`date'", ///
								  keep(master match) keepus(name_comune COD_PRO x_centroid y_centroid)
				list name_comune if _merge==1				  
				
				rename 	comm_ID					comm_ID2
				rename  name_comune 			name_comune2
				rename  COD_PRO 				COD_PRO2
				rename  x_centroid 				x_centroid2
				rename  y_centroid 				y_centroid2	
				
				drop treated
				drop _fillin
				drop _merge
				sort name_comune1 name_comune2
				
				*Compute distance in km (using the good old pythagora's theorem) in km [note: I did not use "geodist" because we would have needed Lat/Long instead of X/Y coordinates]
				gen distance = (sqrt((x_centroid1-x_centroid2)^2 + (y_centroid1-y_centroid2)^2))/1000
				
				save "data/distances_treated_controls_`date'", replace
		}
		
	}	



	* 			4) KEEP NEIGHBORS WITHIN CERTAIN RADII	(e.g., 100 km)		

	if 1==1{
		local DATE_LIST jan2017
		foreach date of local DATE_LIST{
			use "data/distances_treated_controls_`date'", clear
			
			foreach radius in $radius_choice{
				preserve
				keep if distance<`radius'
				save "data/neighbors_within_radius_`radius'_`date'", replace
				restore
				}
		}		
	}


	* 						5) FORMAT OUTPUT DATASET							*


	if 1==1{	
		foreach date of local DATE_LIST{
		
			foreach radius in $radius_choice{	
				use "data/neighbors_within_radius_`radius'_`date'", clear
				
				*Minor Fixes on strings
				foreach var in name_comune1 name_comune2{
				replace `var'=upper(`var')
				replace `var'="CALATAFIMI" 				if `var'=="CALATAFIMI-SEGESTA"
				replace `var'="PONT CANAVESE" 			if `var'=="PONT-CANAVESE"
				replace `var'="SAINT-RHEMY-EN-BOSSES" 	if `var'=="SAINT-RHE'MY-EN-BOSSES"
				replace `var'="PONT CANAVESE" 			if `var'=="PONT-CANAVESE"
				replace `var'="STALETTI" 				if `var'=="STALETTI'"
				replace `var'="BAIARDO"					if `var'=="BAJARDO"
				}

				
				*Merge in "Codice Catastale" for Treated Municipalities
				rename name_comune1 denom_comune
				tostring (COD_PRO1), gen(cod_istat_provincia)
				merge m:1 denom_comune cod_istat_provincia using "data/raccordo_comuni_mod.dta", nogen keep(master match) keepus(cod_catastale_comune codice_comune_old)		
				rename cod_catastale_comune 			cod_cat_treated
				rename codice_comune_old				cod_cat_vecchio_treated
				rename denom_comune 	denominaz_treated
				rename cod_istat_provincia	COD_PRO_treated
				
				
				*Do the Same for Control Municipalities
				rename name_comune2 denom_comune
				tostring (COD_PRO2), gen(cod_istat_provincia)
				merge m:1 denom_comune cod_istat_provincia using "data/raccordo_comuni_mod.dta", nogen keep(master match) keepus(cod_catastale_comune codice_comune_old)		
				rename cod_catastale_comune 			cod_cat_controllo
				rename codice_comune_old				cod_cat_vecchio_controllo
				rename denom_comune 	denominaz_controllo
				rename cod_istat_provincia	COD_PRO_controllo

				

				label variable denominaz_treated		"Name of Treated Municipality"
				label variable COD_PRO_treated			"Province Code of Treated Municipality"
				label variable cod_cat_treated			"Codice Catastale of Treated Municipality"
				label variable cod_cat_vecchio_treated	"OLD Codice Catastale of Treated Municipality"
				label variable denominaz_controllo		"Name of Within-Radius Control Municipality"
				label variable COD_PRO_controllo		"Province Code of Control Municipality"
				label variable cod_cat_controllo		"Codice Catastale of Control Municipality"
				label variable cod_cat_vecchio_controllo "OLD Codice Catastale of Control Municipality"
				
				keep 	denominaz_treated COD_PRO_treated cod_cat_treated cod_cat_vecchio_treated ///		
						denominaz_controllo  COD_PRO_controllo cod_cat_controllo cod_cat_vecchio_controllo distance
						
						
				*Expand Data for Municipalities that have been treated multiple times		
				
				*Merge in info on total number of treatments
				merge m:1 cod_cat_treated using "data/list_treated_municipalities_`date'", keep(master match) nogen keepus(total_obs_comune)
				expand total_obs_comune
				bys cod_cat_treated cod_cat_controllo: gen running_obs_comune=_n
				
				*Merge in info on year of treatment
				merge m:1 cod_cat_treated running_obs_comune using "data/Comuni_commissariati_counts_`date'", keep(master match) nogen keepus(year_shock)
				sort cod_cat_treated year_shock distance
				drop total_obs_comune running_obs_comune
				
				order 	denominaz_treated COD_PRO_treated cod_cat_treated cod_cat_vecchio_treated ///
						denominaz_controllo COD_PRO_controllo cod_cat_controllo cod_cat_vecchio_controllo year_shock distance
						
				label variable distance "Distance (km) Treated-Control"		
						
				*Save Output Dataset
				save "data/SPILLOVER_neighbors_within_radius_`radius'_`date'", replace
				}
		}	
							
	}		
 
 end
 
********************************************************************************
*								RUN MAIN PROGRAM
********************************************************************************
main
exit
