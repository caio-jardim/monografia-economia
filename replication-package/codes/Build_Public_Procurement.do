args ncores
set processors 2


clear all
set more off, perm
set seed 1234

********************************************************************************
*				MAIN PROGRAM: BUILD PUBLIC PROCUREMENT DATA
********************************************************************************
capture program drop main
program define main
	
	*** Clean 2008-2016 public procurement data
	build_anac_2008_2016
	
	*** Clean 2000-2007 public procurement data
	build_anac_2000_2007

	**** Construct cleaned public procurement data datasets to be imported in the INPS server
	build_inps

end

********************************************************************************
*				SUB PROGRAMS
********************************************************************************

*------------------------------------------------------------------------------*
*				Build ANAC
*------------------------------------------------------------------------------*
capture program drop build_anac_2008_2016 
	program define build_anac_2008_2016

	***************************** Import amministrazioni 
	import delimited "data/amministrazioni.txt", clear
	keep cf des_amm provincia regione
	gen temp0=lower(des_amm)
	gen temp1=substr(temp0,1,6)
	drop if cf=="null"
	duplicates tag cf, gen(tag1)
	drop if tag1>0
	duplicates drop
	save "data/cf_den_amministr.dta", replace

	******************************* Import aggiudicazioni - part 1
	import excel "data/aggiudicazioni.xlsx", sheet("aggiudicazioni") firstrow clear

	codebook Ngara cig codicefiscale

	* Remove leading and trailing blanks from all string variables and use lower case letters only
	ds, has(type string)
	foreach var of varlist `r(varlist)' {
		replace `var'=strtrim(`var')
		replace `var'=lower(`var')
	}

	gen anno=year(data_aggiudicazione)

	* Removing leading and trailing blanks from ragione sociale and codicefiscale
	gen ragionesociale_cleaned=strtrim(ragionesociale)
	gen codicefiscale_cleaned=strtrim(codicefiscale)

	* Clean codice fiscale
	gen l=length(codicefiscale_cleaned)
	gen cf1=substr(codicefiscale_cleaned, 1,1)

	gen personagiuridica=1 if cf1=="0" | cf1=="1" | cf1=="2" | cf1=="3" | cf1=="4" | cf1=="5" ///
		| cf1=="6" | cf1=="7" | cf1=="8" | cf1=="9"
	replace personagiuridica=0 if personagiuridica==.

	/*
	Some of the codici fiscali that belong to personegiuridiche have some missing
	zeros at the beginning of the code
	*/
	gen cf="0"+ codicefiscale_cleaned if l==10 & personagiuridica==1
	replace cf= codicefiscale_cleaned if l==11 & personagiuridica==1
	replace cf="00"+ codicefiscale_cleaned if l==9 & personagiuridica==1
	replace cf="000"+ codicefiscale_cleaned if l==8 & personagiuridica==1
	replace cf="0000"+ codicefiscale_cleaned if l==7 & personagiuridica==1
	replace cf="00000"+ codicefiscale_cleaned if l==6 & personagiuridica==1
	replace cf=codicefiscale_cleaned if l==16 & personagiuridica==0

	* I manually checked the names and fixed some
	replace cf="09290018200" if codicefiscale_cleaned =="009290/0182"
	replace cf="09290018200" if codicefiscale_cleaned =="00092900182"
	replace cf="09290018200" if codicefiscale_cleaned =="090290/0182"
	replace cf="09290018200" if codicefiscale_cleaned =="09 290/0182"
	replace cf="00002902097" if codicefiscale_cleaned =="290/297"
	replace cf="00002902097" if codicefiscale_cleaned =="ATU36812801"
	replace cf="00002902097" if codicefiscale_cleaned =="0ATU368128010000"
	replace cf="000290/2097" if cf=="0000290/297"
	replace cf="97654980586" if codicefiscale_cleaned =="0009765498058600"
	replace cf="40003159840" if codicefiscale_cleaned =="400003159840"
	replace cf="04276600473" if codicefiscale_cleaned =="42/766/00473"
	replace cf="14316490167" if codicefiscale_cleaned =="143/164/90167"

	gen l2=length(cf)
	assert l2==0 | l2==11 | l2==16

	bys cf (anno): gen obs=_n
	bys cf: egen n_appear=max(obs)

	drop K Idgruppo l l2 cf1
	label var codicefiscale "Codice Fiscale (Originale)"
	label var cf "Codice Fiscale (Cleaned)" 
	
	drop ruolo obs
	duplicates drop
	
	* There are multiple obs for each cig cf anno. They look identical, often
	*	the ragione sociale is spelled slightly differently. I keep the first
	duplicates tag cig cf anno, gen(tag1)
	bys cig cf anno: gen n=_n
	keep if n==1
	drop n tag1
	
	compress
	save "data/aggiudicazioni.dta", replace

	* Small datasets
	preserve 
	keep cf anno
	duplicates drop
	restore

	preserve
	keep cig codicefiscale anno
	duplicates drop
	save "data/cig_aggiudicazioni.dta", replace

	keep cig
	duplicates drop
	save "data/cig_aggiudicazioni_unique.dta", replace
	restore

	****************************** Import Perfezionati
	import delimited "data/perfezionati.txt", delimiter(tab) varnames(nonames) clear
	
	* Delete leading and trailing blanks from strings, and use lower case letters only
	ds, has(type string)
	foreach var of varlist `r(varlist)' {
		replace `var'=strtrim(`var')
		replace `var'=lower(`var')
	}

	rename v1 cf_amministrazione
	rename v2 denom_amministrazione
	rename v3 denom_staz_appaltante
	rename v4 ngara
	rename v5 gara_lotti
	rename v6 importo_gara
	rename v7 cig
	rename v8 cf_utente
	rename v9 cognome_utente
	rename v10 nome_utente
	rename v11 oggetto
	rename v12 urgenza
	rename v13 importo_lotto
	rename v14 data_scadenza
	rename v15 anno
	rename v16 data_pubblicazione
	rename v17 id_cpv
	rename v18 descrizione_cpv
	rename v19 scelta_contraente
	rename v20 condizioni
	rename v21 oggetto_principale
	rename v22 id_categ_prevalente
	rename v23 desc_categ_prev
	rename v24 codice_fiscale_aggiudicatario
	rename v25 denominazione_aggiudicatario
	rename v26 ruolo
	rename v27 importo_aggiudicazione
	rename v28 flag_esclusione
	rename v29 motivo_esclusione
	rename v30 stat
	rename v31 data_stato

	destring importo_gara, dpcomma replace

	replace cf_amministrazione = "00426650131" in 1

	save "data/perfezionati.dta", replace

	*** Cross walk cf stazione appaltante and cig
	preserve
	keep cf_amministrazione cig
	duplicates drop
	save "data/list_cf_cig_perf.dta", replace
	restore

	** Crosswalk between cf amministrazione and denominazione amministrazione
	* First Round 
	preserve
	keep cf_amministrazione
	duplicates drop
	rename cf_amministrazione cf
	merge 1:1 cf using "data/cf_den_amministr.dta"
	keep if _merge==3
	keep cf des_amm provincia regione
	save "data/cf_den_amministr_matched.dta", replace
	restore

	*Second Round: those I was not able to match in the first round
	preserve
		keep cf_amministrazione denom_amministrazione
		duplicates drop
		rename cf_amministrazione cf
		merge m:1 cf using "data/cf_den_amministr_matched.dta"
		keep if _merge==1
		drop if denom_amministrazione=="amministrazione comunale di montalcino"
		drop if denom_amministrazione=="comune di monterosso almo ufficio tecnico comunale"
		drop if denom_amministrazione=="comune coredo"
		drop if denom_amministrazione=="comune vervo'"
		drop if denom_amministrazione=="comune montefalco"
		drop if denom_amministrazione=="comune santa lucia di serino"
		drop if denom_amministrazione=="comune montoro inferiore"
		drop if denom_amministrazione=="municipio"
		drop if denom_amministrazione=="amministrazione comunale di orciano di pesaro"
		drop if denom_amministrazione=="amministrazione comunale di san giorgio di pesaro"
		drop if denom_amministrazione=="comune di terzolas provincia di trento"
		drop if denom_amministrazione=="comune di sant omobono imagna"
		drop if denom_amministrazione=="comune di cespellano"

		replace denom_amministrazione="comune di panchia" if denom_amministrazione=="comune di panchi√É¬Ä" 
		replace denom_amministrazione="comune di bosentino" if denom_amministrazione=="comune di bosentino cfisc. 80005010220" 
		replace denom_amministrazione="comune di montoro inferiore" if denom_amministrazione=="comune di montoro inferiore (av)"
		replace denom_amministrazione="comune di piagge" if denom_amministrazione=="amministrazione comunale di piagge"
		replace denom_amministrazione="comune di casciana terme" if denom_amministrazione=="comune casciana terme"
		replace denom_amministrazione="comune di ossuccio" if denom_amministrazione=="amministrazione comunale ossuccio"
		replace denom_amministrazione="comune di montorio al vomano" if denom_amministrazione=="comune montorio al vomano"
		replace denom_amministrazione="comune di castelfranco di sopra" if denom_amministrazione=="comune castelfranco di sopra"

		save "data/cf_den_amministr_matched2nd.dta", replace
		append using "data/cf_den_amministr_matched.dta"
		replace denom_amministrazione=des_amm if denom_amministrazione==""
		drop des_amm _merge

		save "data/list_cf_den_amministr.dta", replace
	restore	
	
	************ Recover variables from perfezionati
	use  "data/perfezionati.dta", clear

	merge m:1 cig using "data/cig_aggiudicazioni_unique.dta"
	keep if _merge==3
	
	gen temp=substr(scelta_contraente, 1, 14)
	gen procedura=1 if temp=="accordo quadro"
	replace procedura=2 if temp=="affidamento di"
	replace procedura=3 if temp=="affidamento in"
	replace procedura=4 if temp=="confronto comp"
	replace procedura=5 if temp=="dialogo compet"
	replace procedura=6 if temp=="procedura aper"
	replace procedura=7 if temp=="procedura nego"
	replace procedura=8 if temp=="procedura rist"
	replace procedura=9 if temp=="procedura sele"
	replace procedura=10 if temp=="sistema dinami"

	drop temp
	gen temp=substr(condizioni, 1, 14)
	replace procedura=1 if temp=="accordo quadro"
	replace procedura=2 if temp=="affidamento di"
	replace procedura=3 if temp=="affidamento in"
	replace procedura=4 if temp=="confronto comp"
	replace procedura=5 if temp=="dialogo compet"
	replace procedura=6 if temp=="procedura aper"
	replace procedura=7 if temp=="procedura nego"
	replace procedura=8 if temp=="procedura rist"
	replace procedura=9 if temp=="procedura sele"
	replace procedura=10 if temp=="sistema dinami"

	drop temp
	gen temp=substr(oggetto_principale, 1, 14)
	replace procedura=1 if temp=="accordo quadro"
	replace procedura=2 if temp=="affidamento di"
	replace procedura=3 if temp=="affidamento in"
	replace procedura=4 if temp=="confronto comp"
	replace procedura=5 if temp=="dialogo compet"
	replace procedura=6 if temp=="procedura aper"
	replace procedura=7 if temp=="procedura nego"
	replace procedura=8 if temp=="procedura rist"
	replace procedura=9 if temp=="procedura sele"
	replace procedura=10 if temp=="sistema dinami"

	drop temp
	gen temp=substr(oggetto_principale, 1, 9)
	gen lsf=1 if temp=="lavori"
	replace lsf=2 if temp=="forniture"
	replace lsf=3 if temp=="servizi"

	drop temp
	gen temp=substr(id_categ_prevalente, 1, 14)
	replace lsf=1 if temp=="lavori"
	replace lsf=2 if temp=="forniture"
	replace lsf=3 if temp=="servizi"

	drop temp
	gen temp=substr(desc_categ_prev, 1, 14)
	replace lsf=1 if temp=="lavori"
	replace lsf=2 if temp=="forniture"
	replace lsf=3 if temp=="servizi"
	
	gen newvar = subinstr(importo_lotto,",",".",.)
	destring newvar, replace force
	drop importo_lotto
	rename newvar importo_lotto
	
	keep cig lsf procedura importo_lotto

	destring importo_lotto, replace force
	duplicates drop
	compress
	save "data/variabili_perf.dta", replace

	************ List of cig with denominazione and cf stazione appaltante
	use "data/list_cf_cig_perf.dta", clear
	rename cf_amm cf
	merge m:1 cf using "data/list_cf_den_amministr.dta"
	assert _merge==3
	drop _merge

	replace denom_amministrazione=lower(denom_amministrazione)
	gen a1=substr(denom_amministrazione, 1, 10)
	gen comune="casciana terme lari" if  a1=="comune cas"
	replace comune="roma capitale" if a1=="roma capit"
	replace comune="tremosine sul garda" if a1=="tremosine "
	gen end=length(denom_amministrazione)
	replace comune=substr(denom_amministrazione, 11, end) if a1=="comune di "

	rename cf cf_comune
	drop end denom_amministrazione a1

	replace cf_comune="80009710221" if comune=="zambana"
	replace cf_comune="81002370229" if comune=="villa agnedo"
	replace cf_comune="80008210223" if comune=="vattaro"
	replace cf_comune="91001540227" if comune=="valfloriana"
	replace cf_comune="81002290229" if comune=="strigno"
	replace cf_comune="81002390227" if comune=="spera"
	replace cf_comune="00371860222" if comune=="segonzano"
	replace cf_comune="85000870221" if comune=="ala"
	replace cf_comune="80005010220" if comune=="bosentino"
	replace cf_comune="00796050177" if comune=="brione"
	replace cf_comune="83005150228" if comune=="caldes"
	replace cf_comune="81001190222" if comune=="caldonazzo"
	replace cf_comune="80003200054" if comune=="calliano"
	replace cf_comune="00270680226" if comune=="cavalese"
	replace cf_comune="80006350229" if comune=="centa san nicolo'"
	replace cf_comune="86003010229" if comune=="cimego"
	replace cf_comune="80007570221" if comune=="cimone"
	replace cf_comune="81001750934" if comune=="clauzetto"
	replace cf_comune="83005270224" if comune=="dambel"
	replace cf_comune="80005230224" if comune=="fierozzo"
	replace cf_comune="80005250222" if comune=="frassilongo"
	replace cf_comune="80007710223" if comune=="giovo"
	replace cf_comune="00253930226" if comune=="levico terme"
	replace cf_comune="01204890634" if comune=="marigliano"
	replace cf_comune="80014070223" if comune=="mezzolombardo"
	replace cf_comune="82001610540" if comune=="montefalco"
	replace cf_comune="80009310220" if comune=="nave san rocco"
	replace cf_comune="85005290227" if comune=="nomi"
	replace cf_comune="00689040137" if comune=="peglio"
	replace cf_comune="00173390667" if comune=="pratola peligna"
	replace cf_comune="83003060221" if comune=="rumo"
	replace cf_comune="93003450017" if comune=="samone"
	replace cf_comune="86002670221" if comune=="san lorenzo in banale"
	replace cf_comune="82002730222" if comune=="vigo di fassa"
	replace cf_comune="86002890225" if comune=="vigo rendena"
	replace cf_comune="86002990223" if comune=="zuclo"
	
	replace cf_comune="00232820340" if comune=="montechiarugolo"
	replace cf_comune="00243770872" if comune=="paterno"
	replace cf_comune="03967670872" if comune=="santa maria di licodia"
	
	replace cf_comune="00410550222" if comune=="calliano"
	replace cf_comune="81000350819" if comune=="campobello di mazara"
	replace cf_comune="81003670759" if comune=="castro"
	replace cf_comune="82000410769" if comune=="chiaromonte"
	replace cf_comune="91035680197" if comune=="crema"
	replace cf_comune="01155460254" if comune=="longarone"
	replace cf_comune="00177300886" if comune=="monterosso almo"
	replace cf_comune="03038600825" if comune=="petralia soprana"
	replace cf_comune="02781180340" if comune=="polesine parmense"
	replace cf_comune="82001830619" if comune=="sant'angelo d'alife"
	replace cf_comune="03990160164" if comune=="sant'omobono terme"
	replace cf_comune="02225300645" if comune=="santa lucia di serino"
	replace cf_comune="81000110817" if comune=="santa ninfa"
	replace cf_comune="01862180757" if comune=="surbo"
	replace cf_comune="00225310705" if comune=="tavenna"

	replace comune="san cipriano d'aversa" if comune=="can cipriano d' aversa"
	replace comune="paterno" if comune=="paterno'"

	duplicates drop

	saveold "data/list_cig_cf_den_amministr.dta", v(12) replace

	***************************************** Import aggiudicazioni - part 2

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
	replace comune=lower(comune)
	replace comune="reggio calabria" if comune=="reggio di calabria"
	replace comune="leini'" if comune=="leini"
	rename year_shock anno

	keep if anno>=2008 & anno<=2014
	keep comune
	duplicates drop
	save "data/prova.dta", replace

	**
	use "data/aggiudicazioni.dta", clear

	merge m:1 cig using  "data/list_cig_cf_den_amministr.dta"
	drop if _merge==2
	 merge m:1 comune  using "data/prova.dta", gen(merge_t)
	drop if merge_t==2
	
	merge m:1 cf using "$data_amadeus/financials_cf.dta", gen(m3)
	drop if m3==2

	preserve
	keep if m3==3 & merge_t==3
	keep  cf
	rename cf codicefiscale
	duplicates drop
	save "data/treated_firm_financial.dta", replace
	restore

	merge m:1 cig using "data/variabili_perf.dta", gen(m4)
	assert _merge!=2
	drop _merge

	replace lsf=999 if lsf==.
	label define lsf 1 "Lavori" 2 "Servizi" 3 "Forniture" 4 "Unknown"
	label values lsf lsf

	replace procedura=999 if procedura==.
	label define procedura 1 "Accordo Quadro" 2 "Affidamento Diretto" 3 "Affidamento in Economia" ///
		4  "Confronto Competitivo" 5 "Dialogo Competitivo" 6 "Pr. Aperta" ///
		7 "Pr. Negoziata" 8 "Pr. Ristretta" 9 "Pr. Selettiva" 10 "Sistema Dinamico"
	label values procedura procedura

	bys comune cf (data_aggiudicazione): gen fake_time=_n
	
	drop if cf=="" | comune==""

	egen fake_id= group(comune cf)
	xtset fake_id fake_time

	gen win=1 
	gen win_last2y_same_muni=.
	foreach x of numlist 1/1 {
	replace win_last2y_same_muni=1 if L`x'.win==1 & L`x'.anno>anno-2
	}

	drop fake*
	bys cf (data_aggiudicazione): gen fake_time=_n
	egen cf_num=group(cf)

	xtset cf_num fake_time
	gen win_last2=.
	foreach x of numlist 1/1 {
	replace win_last2y=1 if L`x'.win==1 & L`x'.anno>anno-2
	}
	
	drop n_appear m3 merge* m4 fake_time ragionesociale codicef*
	
	compress
	save "data/aggiudicazioni_cleaned.dta", replace

end

*------------------------------------------------------------------------------*
*				Build ANAC 2000-2007
*------------------------------------------------------------------------------*
capture program drop build_anac_2000_2007 
	program define build_anac_2000_2007
	
	clear 
	tempfile cf_den_amministr_clean
	use "data/cf_den_amministr.dta", clear
	keep if temp1=="comune"
	* There are few municipalities with the same name in two different places, I am
	*	dropping them
	duplicates tag des_a, gen(a)
	drop if a==1
	replace des_amm=lower(des_amm)
	save `cf_den_amministr_clean', emptyok
	
	********* Import Perfezionati Ante 2008
	insheet using "data/perfezionati_ante_2008.csv", comma clear
	
	* Delete leading and trailing blanks from strings, and use lower case letters only
	ds, has(type string)
	foreach var of varlist `r(varlist)' {
		replace `var'=strtrim(`var')
		replace `var'=lower(`var')
	}
	
	rename col1 cf_amministrazione
	rename col2 denom_amministrazione
	rename col3 denom_staz_appaltante
	rename col4 ngara
	rename col5 base_asta
	rename col6 cig
	rename col7 oggetto
	rename col8 urgenza
	rename col9 importo_lotto
	rename col10 data_scadenza_pagamenti
	rename col11 data_comunicazione
	rename col12 id_cpv
	rename col13 scelta_contraente
	rename col14 oggetto_principale
	rename col15 id_categ_prevalente
	rename col16 flag_esclusione
	rename col17 motivo_esclusione
		
	gen procedura=6 if scelta_contraente=="pubblico incanto"
	replace procedura=7 if scelta_contraente=="trattativa privata"
	replace procedura=8 if scelta_contraente=="licitazione privata"
	replace procedura=8 if scelta_contraente=="licitazione privata semplificata"
	replace procedura=11 if scelta_contraente=="appalto concorso"

	replace procedura=999 if procedura==.
	label define procedura 1 "Accordo Quadro" 2 "Affidamento Diretto" 3 "Affidamento in Economia" ///
		4  "Confronto Competitivo" 5 "Dialogo Competitivo" 6 "Pr. Aperta" ///
		7 "Pr. Negoziata" 8 "Pr. Ristretta" 9 "Pr. Selettiva" 10 "Sistema Dinamico" ///
		11 "Appalto concorso" // nota: appalto concorso happens only before 2008
	label values procedura procedura

	gen lsf=1
	label define lsf 1 "Lavori" 2 "Servizi" 3 "Forniture" 4 "Unknown"
	label values lsf lsf
	
	tostring cf_amministrazione, replace
	
	drop if cig==""
	
	* There are a few duplicates. It is because there are two entries for the
	*	categoria principale. I keep the first
	duplicates tag cig, gen(tag1)
	bys cig (id_categ_prevalente): gen n=_n
	keep if n==1
	drop tag1 n
	
	duplicates tag cig, gen(tag1)
	assert tag1==0
	drop tag1
	
	tostring cf_amministrazione, gen(cf_amm2) format(%17.0g)
	gen l=length(cf_amm2)
	replace cf_amm2="0"+cf_amm2 if l==10
	replace cf_amm2="00"+cf_amm2 if l==9
	replace cf_amm2="000"+cf_amm2 if l==8
	replace cf_amm2="0000"+cf_amm2 if l==7
	
	rename cf_amm2 cf
	
	* Some changed over time, so I am using the latest classification
	replace cf="00173390667" if cf=="00017390667"
	replace cf="81000710707" if cf=="00070670708"
	replace cf="91035680197" if cf=="00111540191"
	replace cf="81002570414" if cf=="00125710418"
	replace cf="81000470039" if cf=="00143240034"
	replace cf="00095110078" if cf=="00167850072"
	replace cf="92005940884" if cf=="00177300886"
	replace cf="81001650555" if cf=="00177610557"

	replace cf="82004010029" if cf=="01734410028"
	replace cf="85002910017" if cf=="00252668001"
	replace cf="86003150017" if cf=="02465950018"
	replace cf="83001330030" if cf=="00524500030"
	replace cf="82000590016" if cf=="02229590019"
	replace cf="01772920938" if cf=="80003950930"
	replace cf="83000090015" if cf=="02274760012"
	replace cf="82000210011" if cf=="01131200014"
	replace cf="82500150014" if cf=="01739830014"
	replace cf="83000390019" if cf=="02084870019"
	replace cf="83000070025" if cf=="00400880027"
	replace cf="83501110015" if cf=="02180640019"
	replace cf="02401970229" if cf=="00201020229"
	replace cf="06396970482" if cf=="01293700488"
	replace cf="82501510018" if cf=="03841780012"
	replace cf="00214810046" if cf=="00294400049"
	replace cf="82500830011" if cf=="01776580019"
	replace cf="86003330015" if cf=="03802500011"
	replace cf="81000930800" if cf=="00288960800"
	replace cf="84500810019" if cf=="02301970014"
	
	replace cf="84500230028" if cf=="00403150022"
	replace cf="85501510011" if cf=="05197320012"
	replace cf="03396710125" if cf=="00258870120"
	replace cf="01219790589" if cf=="00974011009"
	replace cf="02790550640" if cf=="80001550641"
	replace cf="02790550640" if cf=="80004570646"
	replace cf="94031420014" if cf=="01131720011"
	replace cf="00123800641" if cf=="80001330648"
	replace cf="90002610013" if cf=="02085860019"
	replace cf="02401730227" if cf=="86003250221"
	replace cf="02147150227" if cf=="00279340228"
	replace cf="84502090016" if cf=="02007520014"
	replace cf="01151950258" if cf=="00142890250"
	replace cf="02760670303" if cf=="83001170303"
	* Code all the municipi di roma as roma capitale
	replace cf="02438750586" if cf=="02438750583"
	replace cf="02438750586" if cf=="01057861005"
	replace cf="02438750586" if cf=="01057961005"
	replace cf="02438750586" if cf=="01057961005"
	replace cf="02438750586" if cf=="01057861005"
	
	replace cf="01484840184" if cf=="84001190184"
	replace cf="81001650746" if cf=="81001650749s"
	replace cf="06403950485" if cf=="00582650487"
	replace cf="02705440341" if cf=="00215910340"
	replace cf="02760670303" if cf=="83000570305"
	replace cf="94007720785" if cf=="00345480784"
	replace cf="04110220409" if cf=="00736020405"
	replace cf="01772920938" if cf=="91003500930"
	replace cf="01151950258" if cf=="00207120254"
	replace cf="03396710125" if cf=="84002890121"
	replace cf="02423810205" if cf=="80002690206"
	replace cf="83002150015" if cf=="01726630013"

	* Assign to every municipality its name as it is in the 2008-2016 data
	* Step 1: I merge on the codice fiscale
	merge m:1 cf using "data/cf_den_amministr.dta"
	drop if _merge==2
	rename des_amm des_amm_clean
	rename cf cf_amm2
	
	* Step 2: I merge on names
	rename denom_amministrazione des_amm
	merge m:1 des_amm using `cf_den_amministr_clean', gen(m2) keepusing(cf)
	*drop if m2==2
	replace des_amm_clean=des_amm if m2==3
	replace cf_amm2=cf if _merge==1 & m2==3
	
	list cf_amm2 des_amm if _merge==1 & m2==1
	
	replace des_amm_clean= des_amm if des_amm_clean==""
	replace des_amm_clean=lower(des_amm_clean)
	
	drop l _merge m2
	
	replace cf_amm2="00232820340" if des_amm_clean=="comune di montechiarugolo"
	replace cf_amm2="00243770872" if des_amm_clean=="comune di paterno"
	replace cf_amm2="03967670872" if des_amm_clean=="comune di santa maria di licodia"
	
	replace cf_amm2="00410550222" if des_amm_clean=="comune di calliano"
	replace cf_amm2="81000350819" if des_amm_clean=="comune di campobello di mazara"
	replace cf_amm2="81003670759" if des_amm_clean=="comune di castro"
	replace cf_amm2="82000410769" if des_amm_clean=="comune di chiaromonte"
	replace cf_amm2="91035680197" if des_amm_clean=="comune di crema"
	replace cf_amm2="01155460254" if des_amm_clean=="comune di longarone"
	replace cf_amm2="00177300886" if des_amm_clean=="comune di monterosso almo"
	replace cf_amm2="03038600825" if des_amm_clean=="comune di petralia soprana"
	replace cf_amm2="02781180340" if des_amm_clean=="comune di polesine parmense"
	replace cf_amm2="82001830619" if des_amm_clean=="comune di sant'angelo d'alife"
	replace cf_amm2="03990160164" if des_amm_clean=="comune di sant'omobono terme"
	replace cf_amm2="02225300645" if des_amm_clean=="comune di santa lucia di serino"
	replace cf_amm2="81000110817" if des_amm_clean=="comune di santa ninfa"
	replace cf_amm2="01862180757" if des_amm_clean=="comune di surbo"
	replace cf_amm2="00225310705" if des_amm_clean=="comune di tavenna"
	replace des_amm_clean="comune di san cipriano d'aversa" if des_amm_clean=="comune di san cipriano d' aversa"
	
	
	drop if cig==""
	* There are a few duplicates given by the fact that there might be multiple categories (categoria prevalente)
	*	I keep the first
	duplicates tag cig, gen(tag)
	bys cig id_categ: gen n=_n
	keep if n==1
	drop n tag
	
	save "data/perfezionati_ante2008.dta", replace

	
	******* Import Aggiudicati Ante 2008
	insheet using "data/aggiudicazioni_ante_2008.csv", comma clear
	
	drop in 1
	
	* Delete leading and trailing blanks from strings, and use lower case letters only
	ds, has(type string)
	foreach var of varlist `r(varlist)' {
		replace `var'=strtrim(`var')
		replace `var'=lower(`var')
	}
	
	rename col1 ngara
	rename col2 cig
	rename col3 oggetto
	rename col4 importo_aggiudicazione
	rename col5 data_aggiudicazione
	rename col6 cf
	rename col7 ragione_sociale
	
	gen anno = substr(data_aggiudicazione,1,4)
	* There are 200 obs which are not alligned correctly, I am exracting the info
	*	I care about
	gen a=1 if anno!="2000" & anno!="2001" & anno!="2002" & anno!="2003" & ///
		anno!="2004" & anno!="2005" & anno!="2006" & anno!="2007" & anno!="2008" ///
		& anno!="2009" & anno!="2010" & anno!="2020" & anno!="1999" & anno!="1991" ///
		& anno!="1931" & anno!="1905" & anno!="1906" & anno!="1899" & anno!="2203"
	gen aa=1 if a==1 & ngara!=.
	gen t=_n
	tsset t	
	gen cf_temp=importo_aggiudicazione if a==1 & L.a==1
	gen rag_temp=data_aggiudicazione if a==1 & L.a==1
	gen data_temp=oggetto if a==1 & L.a==1
	replace cf=cf_temp[_n+1] if  a==1 & F.a==1
	replace ragione_sociale=rag_temp[_n+1] if  a==1 & F.a==1
	replace data_aggiudicazione=data_temp[_n+1] if  a==1 & F.a==1	
	drop a aa t cf_temp rag_temp data_temp

	drop anno
	gen anno = substr(data_aggiudicazione,1,4)
	
	drop if ngara==.
	
	compress
	save "data/aggiudicati_ante2008.dta", replace

	*** Import aggiudicati part 2

	* Import comuni commissariati
	clear 
	tempfile comuni_comm
	save `comuni_comm', emptyok

	use "data/Comuni_commissariati_jan2017.dta", clear
	ds, has(type string)
	foreach var of varlist `r(varlist)' {
		replace `var'=strtrim(`var')
		replace `var'=lower(`var')
	}
	replace comune=lower(comune)
	replace comune="reggio calabria" if comune=="reggio di calabria"
	replace comune="leini'" if comune=="leini"
	rename year_shock anno

	keep if anno>=2000 & anno<=2010
	keep comune
	duplicates drop
	save `comuni_comm', replace
	
	**
	use "data/aggiudicati_ante2008.dta", clear
	
	drop if anno=="non "
	drop if anno==""
	destring anno, replace
	drop if anno >2010 | anno<2000
	
	drop importo_aggiudicazione
	
	merge 1:1 cig using "data/perfezionati_ante2008.dta",keepusing(lsf procedura provincia regione importo_lotto cf_amm2 des_amm_clean)
	assert _merge!=1
	keep if _merge==3
	drop _merge
	
	rename des_amm_clean comune_temp
	rename cf_amm2 cf_comune
	
	gen a1=substr(comune_temp, 1, 10)
	replace comune_temp="roma capitale" if a1=="roma capit"
	gen end=length(comune_temp)
	gen comune=""
	replace comune=substr(comune_temp, 11, end) if a1=="comune di "
	replace comune="roma capitale" if a1=="roma capit"
	drop comune_temp
	
	merge m:1 comune using `comuni_comm'
	
	drop if _merge==2
	drop _merge a1
	
	rename ngara Ngara
	rename ragione_sociale ragionesociale
	gen l =length(cf)
	gen personagiuridica=(l==11)
	drop l
	
	gen data1=subinstr(data_aggiudicazione,"-","/",.)
	drop data_aggiudicazione
	gen data_aggiudicazione = date(data1, "YMD", 2007)
	format data_aggiudicazione %td
	
	* There are some duplicates, I keep the first
	duplicates tag cig cf anno, gen(tag1)
	bys tag cig anno: gen n=_n
	keep if n==1
	drop n tag1
	
	drop data1 end
	compress
	save "data/aggiudicati_ante2008_clean.dta", replace
end

*------------------------------------------------------------------------------*
	*			Build INPS
*------------------------------------------------------------------------------*
capture program drop build_inps
program define build_inps

	*** 2008-2016
	use "data/aggiudicazioni_cleaned.dta", clear
	drop *ragionesociale* codicefiscale
	compress
	export delimited using "aggiudicazioni_cleaned_inps.csv", ///
		delim("#") replace

	*** 2008-2016
	use "data/aggiudicati_ante2008_clean.dta", clear
	drop *ragionesociale* 
	compress
	export delimited using "data/aggiudicati_ante2008_clean_inps.csv", replace

end

********************************************************************************
*				RUN MAIN PROGRAM
********************************************************************************
main
exit	
