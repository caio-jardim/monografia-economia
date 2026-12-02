

args ncores
set processors 2

clear all
set more off, perm



*******************************************************************************
*      				 Main Program 				     *
*******************************************************************************


capture program drop main
program define main
paths
    
*** Build House Price Data
build_house_price

*** Build House Price Data Collapsed at the Muni, Sem, Cat level
build_house_price_cat

*** Build House Price Data Collapsed at the Muni, Sem, Cat level and merge in shocks and other variables
build_house_price_cat_final


		
end

*******************************************************************************
*       	     	   Define Path Macro 	        		      *
*******************************************************************************
capture program drop paths
program define paths
	
	global data_dir "data"
	global log "log"
	* Mat Size
	set matsize 5000
	* Graphs
	set scheme s1mono

end

*******************************************************************************
*       	        Build house price data          		      *
*******************************************************************************

capture program drop build_house_price
program define build_house_price
syntax,

	*** 2002 
	* I have to keep this apart because 2002 has data only starting from the 2nd semester
	clear
	tempfile valori_2002_2
	save `valori_2002_2', emptyok
	insheet using "data/QI_22_17_20022_VALORI.csv", delimiter(";") clear
	gen year=2002
	gen sem=2
	save `valori_2002_2', replace 

	*** 2003-2010
	local counter =17
	* Loop for year
	foreach year of numlist 2003/2010 {
		* Loop for semester
		forval sem = 1/2 {
			clear
			tempfile valori_`year'`sem'
			save `valori_`year'`sem'', emptyok

			local counter=(`counter'-1)
			insheet using "data//QUO_NAZ/QI_22_`counter'_`year'`sem'_VALORI.csv", delimiter(";") clear
			gen year=`year'
			gen sem=`sem'
			save `valori_`year'`sem'', replace
			di "save `valori_`year'`sem''"
		    }
	}

	*** 2011 
	local counter=3
	local counter2=18

		forval sem = 1/2 {
			clear
			tempfile valori_2011`sem'
			save `valori_2011`sem'', emptyok
			local counter=(`counter'-1)
			local counter2=(`counter2'+13)
			insheet using "data/QI_`counter2'_`counter'_2011`sem'_VALORI.csv", delimiter(";") clear
			if `sem'==2 {
			drop if _n==1
			drop v22
			foreach var of varlist * {
				label variable `var' "`=v1[2]'"

				replace `var'="" if _n==1
				destring `var', replace
			}
			drop if _n==1
			rename v1 area_territoriale
			rename v2 regione
			rename v3 prov
			rename v4 comune_istat
			rename v5 comune_cat
			rename v7 comune_amm
			rename v8 comune_descrizione
			rename v9 fascia
			rename v10 zona
			rename v11 linkzona
			rename v12 cod_tip
			rename v13 descr_tipologia	
			rename v14 stato
			rename v15 stato_prev
			rename v16 compr_min
			rename v17 compr_max
			rename v18 sup_nl_compr
			rename v19 loc_min
			rename v20 loc_max
			rename v21 sup_nl_loc		
		}
			
			gen year=2011
			gen sem=`sem'
			save `valori_2011`sem'', replace
			di "save `valori_2011`sem''"
		    }

	*** 2012
	local counter=1
	local counter2=38

		forval sem = 1/2 {
			clear
			tempfile valori_2012`sem'
			save `valori_2012`sem'', emptyok
			local counter2=(`counter2'+17)
			insheet using "data/QI_`counter2'_`counter'_2012`sem'_VALORI.csv", delimiter(";") clear
			
			*if `sem'==2 {
			drop if _n==1
			drop v22
			foreach var of varlist * {
				label variable `var' "`=v1[2]'"

				replace `var'="" if _n==1
				destring `var', replace
			*}
			
			
		}
			drop if _n==1
			rename v1 area_territoriale
			rename v2 regione
			rename v3 prov
			rename v4 comune_istat
			rename v5 comune_cat
			rename v7 comune_amm
			rename v8 comune_descrizione
			rename v9 fascia
			rename v10 zona
			rename v11 linkzona
			rename v12 cod_tip
			rename v13 descr_tipologia	
			rename v14 stato
			rename v15 stato_prev
			rename v16 compr_min
			rename v17 compr_max
			rename v18 sup_nl_compr
			rename v19 loc_min
			rename v20 loc_max
			rename v21 sup_nl_loc
			drop v6
			
			cap destring comune_istat, replace
			cap replace cod_tip
			cap destring cod_tip, replace
			
			gen year=2012
			gen sem=`sem'
			save `valori_2012`sem'', replace
			di "save `valori_2012`sem''"
		    }

	*** 2013
	local counter=1
	local counter2=103

		forval sem = 1/2 {
			clear
			tempfile valori_2013`sem'
			save `valori_2013`sem'', emptyok
			local counter2=(`counter2'+25)
			insheet using "data/QI_`counter2'_`counter'_2013`sem'_VALORI.csv", delimiter(";") clear
			*if `sem'==2 {
			drop if _n==1
			drop v22
			foreach var of varlist * {
				label variable `var' "`=v1[2]'"

				replace `var'="" if _n==1
				destring `var', replace
			*}
			
			
		}
			drop if _n==1
			rename v1 area_territoriale
			rename v2 regione
			rename v3 prov
			rename v4 comune_istat
			rename v5 comune_cat
			rename v7 comune_amm
			rename v8 comune_descrizione
			rename v9 fascia
			rename v10 zona
			rename v11 linkzona
			rename v12 cod_tip
			rename v13 descr_tipologia	
			rename v14 stato
			rename v15 stato_prev
			rename v16 compr_min
			rename v17 compr_max
			rename v18 sup_nl_compr
			rename v19 loc_min
			rename v20 loc_max
			rename v21 sup_nl_loc
			drop v6
		
			cap destring comune_istat, replace
			cap destring cod_tip, replace
			
			gen year=2013
			gen sem=`sem'
			save `valori_2013`sem'', replace
			di "save `valori_2013`sem''"
		    }

	*** 2014
	local counter=1
	local counter2=263

		forval sem = 1/2 {
			clear
			tempfile valori_2014`sem'
			save `valori_2014`sem'', emptyok
			local counter2=(`counter2'-12)
			insheet using "data/QI_`counter2'_`counter'_2014`sem'_VALORI.csv", delimiter(";") clear
			*if `sem'==2 {
			drop if _n==1
			drop v22
			foreach var of varlist * {
				label variable `var' "`=v1[2]'"

				replace `var'="" if _n==1
				destring `var', replace
			*}
			
		}
			drop if _n==1
			rename v1 area_territoriale
			rename v2 regione
			rename v3 prov
			rename v4 comune_istat
			rename v5 comune_cat
			rename v7 comune_amm
			rename v8 comune_descrizione
			rename v9 fascia
			rename v10 zona
			rename v11 linkzona
			rename v12 cod_tip
			rename v13 descr_tipologia	
			rename v14 stato
			rename v15 stato_prev
			rename v16 compr_min
			rename v17 compr_max
			rename v18 sup_nl_compr
			rename v19 loc_min
			rename v20 loc_max
			rename v21 sup_nl_loc
			drop v6

			
			cap destring comune_istat, replace
			cap destring cod_tip, replace
			
			gen year=2014
			gen sem=`sem'
			save `valori_2014`sem'', replace
			di "save `valori_2014`sem''"
		    }
			
	*** 2015
	local counter=1
	local counter2=215

		forval sem = 1/2 {
			clear
			tempfile valori_2015`sem'
			save `valori_2015`sem'', emptyok
			local counter2=(`counter2'+49)
			insheet using "data/QI_`counter2'_`counter'_2015`sem'_VALORI.csv", delimiter(";") clear
			*if `sem'==2 {
			drop if _n==1
			drop v22
			foreach var of varlist * {
				label variable `var' "`=v1[2]'"

				replace `var'="" if _n==1
				destring `var', replace
			*}
			
		}
			drop if _n==1
			rename v1 area_territoriale
			rename v2 regione
			rename v3 prov
			rename v4 comune_istat
			rename v5 comune_cat
			rename v7 comune_amm
			rename v8 comune_descrizione
			rename v9 fascia
			rename v10 zona
			rename v11 linkzona
			rename v12 cod_tip
			rename v13 descr_tipologia	
			rename v14 stato
			rename v15 stato_prev
			rename v16 compr_min
			rename v17 compr_max
			rename v18 sup_nl_compr
			rename v19 loc_min
			rename v20 loc_max
			rename v21 sup_nl_loc
			drop v6
			
			cap destring comune_istat, replace
			cap destring cod_tip, replace
			
			gen year=2015
			gen sem=`sem'
			save `valori_2015`sem'', replace
			di "save `valori_2015`sem''"
		    }
			
	**** Append
	use `valori_2002_2', clear
	* Loop for year
	foreach year of numlist 2003/2010 {
		* Loop for semester
		forval sem = 1/2 {
			append using `valori_`year'`sem''
		    }
	}

	append using `valori_20111'
	append using `valori_20112'
	append using `valori_20121'
	append using `valori_20122'
	append using `valori_20131'
	append using `valori_20132'
	append using `valori_20141'
	append using `valori_20142'
	append using `valori_20151'
	append using `valori_20152'

	drop v21 v6

	rename comune_istat codice_istat
	rename comune_cat codice_cat2
	rename comune_amm codice_cat

	compress
	save "data/prezzi_case_temp.dta", replace

	* Generate cross walk from province to region
	gen regione2=substr(regione, 1, 3)
	keep prov regione2
	duplicates drop
	drop if regione2=="" | prov==""
	compress
	save "data/prov_reg_xwalk.dta", replace

	use "data/prezzi_case_temp.dta", clear
	merge m:1 prov using "data/prov_reg_xwalk.dta"
	assert _merge==3
	drop _merge regione
	rename regione2 regione


	gen categoria=1 if cod_tip==1
	replace categoria=1 if cod_tip==2 | cod_tip==3 | (cod_tip>=19 & cod_tip<=22)
	replace categoria=2 if cod_tip==5 | cod_tip==9 | cod_tip==17| cod_tip==23 | cod_tip==24
	replace categoria=3 if cod_tip==6 | cod_tip==18
	replace categoria=4 if cod_tip==7 | cod_tip==8 | cod_tip==10 
	replace categoria=5 if cod_tip==13 | cod_tip==14 | cod_tip==15 | cod_tip==16

	label define categoria 1 "Residential" 2 "Commercial" 3 "Offices" 4 "Productive" ///
		5 "Parking"
	label values categoria categoria

	destring loc_min, replace dpcomma
	destring loc_max, replace dpcomma 
	
	* The province of the town of Chiopris Viscone was miscoded
	replace prov="UD" if codice_cat=="C641"
	
	gen range_compr=compr_max-compr_min
	gen range_loc=loc_max-loc_min
	gen compr_midpt=(compr_min+compr_max)/2
	gen loc_midpt=(loc_min+loc_max)/2
	
	compress
	save "data/prezzi_case_2002_2015.dta", replace
	erase "data/prezzi_case_temp.dta"


	* Two things are potentially weird here: why is is that 2002 has so many obs given
	*	the fact that it has only one semester; and why does 2003 have so many?
	tab year

	tab year sem

	* The codici change or get recoded between 2002 and 2003
	tab cod_tip year
	tab descr_tipologia year
end

*******************************************************************************
*            Build house price data - muni, cat, sem       		      *
*******************************************************************************

capture program drop build_house_price_cat
program define build_house_price_cat
syntax,
	
	*** Collapse at time-city-category level
	use "data/prezzi_case_2002_2015.dta",  clear
	* I am collapsing at the time-city-category level. This means that I am giving 
	*	equal weight to all sub-categories within the same category. I might
	*	want to revisit that
	collapse (mean) compr_min compr_max loc_min loc_max range_compr range_loc compr_midpt loc_midpt, ///
		by(area_territoriale prov codice_istat codice_cat comune_descrizione year sem regione categoria)
	
	compress	
	
	reshape wide compr_min compr_max loc_min loc_max range_compr range_loc ///
		compr_midpt loc_midpt, i(codice_cat year sem) j(categoria)
	save "data/prezzi_case_cat_2002_2015.dta", replace
	
end


*******************************************************
*            Build house price data final  		      *
*******************************************************

capture program drop build_house_price_cat_final 
program define build_house_price_cat_final
	syntax,
	
	
	** Comuni Commissariati
	clear
	tempfile c
	save `c', emptyok
	
	use "data/Comuni_commissariati_oct2016.dta", clear
	keep if shock_b==1
	
	gen a=1 
	bys Codicecatastaledelcomune: egen n_shocks_original_p=total(a)
	save `c', replace
	
	** Population 2011
	clear
	tempfile a
	save `a', emptyok
	
	import excel "data/elenco-comuni-italiani.xls", ///
		sheet("CODICI COMUNI 23042016") firstrow clear
	rename CodiceCatastaledelcomune codice_cat
	rename Popolazionelegale201109102 pop_2011
	drop if codice_cat==""
	gen codice_istat=CodiceRegione+ CodiceComuneformatoalfanumeri
	destring codice_istat, replace
	save `a', replace

	** Population 2001
	clear
	tempfile pop2001
	save `pop2001', emptyok
	import excel "data/Pop_cens2001.xls", ///
		sheet("Dati") firstrow clear
	rename T_3_supPop__PopResidenteTot pop_2001	
	save `pop2001', replace


	** Region-year level NIC (CPI for the whole population from ISTAT)
	clear
	tempfile nic
	save `nic', emptyok
	use "data/nic.dta", clear
	rename anno year
	save `nic', replace
	
	** Nation-year level NIC (CPI for the whole population from ISTAT)
	clear
	tempfile nic_ita
	save `nic_ita', emptyok
	use "data/nic_italia.dta", clear
	rename anno year
	save `nic_ita', replace
	
	
	** Use Price data
	use "data/prezzi_case_cat_2002_2015.dta", clear
	
	rename year year_shock
	rename codice_cat Codicecatastaleattualedelcom
	
	merge m:1 Codicecatastaleattualedelcom year_shock sem using `c', keepusing(shock_b n_shocks_original_p)	
	
	* Notice that Casapesenna and Santa Maria La Carita' do not get merged
	drop if _merge==2
	rename Codicecatastaleattualedelcom codice_cat
	rename year_shock year
	
	rename shock_b d0
	bys codice_cat: egen treated=mean(d0)
	replace treated=0 if treated==.
	
	replace d0=0 if d0==.

	bys codice_cat: egen n_shocks_original=mean(n_shocks_original_p)
	replace n_shocks_original=0 if n_shocks_original==.
	
	bys codice_cat: egen n_shocks_sample=total(d0)
	
	* This is my new time variable
	cap drop hy
	gen hy = (year-1960)*2 + sem-1
	format hy %th
	
	* Change codes manually to improve matching with istat documentation
	* (te municipalities which changed codice catastale appear in the price 
	* data with their old codes which are no longer valid)
	replace codice_cat="M335" if comune_descrizione=="BELLAGIO"
	replace codice_cat="M334" if comune_descrizione=="BREMBILLA"
	replace codice_cat="M373" if comune_descrizione=="CAMPIGLIA CERVO"
	replace codice_cat="M372" if comune_descrizione=="CORTEOLONA"
	replace codice_cat="M315" if comune_descrizione=="GRAVEDONA"
	replace codice_cat="M371" if comune_descrizione=="LESSONA"
	replace codice_cat="M312" if comune_descrizione=="LONATO"
	replace codice_cat="M339" if comune_descrizione=="MACCAGNO"
	replace codice_cat="M302" if comune_descrizione=="MONTIGLIO"
	replace codice_cat="M304" if comune_descrizione=="MOSSO SANTA MARIA"
	
	merge m:1 codice_cat using `a', gen(m_p) keepusing(pop_2011 CodiceComunenumericocon10*p CodiceComuneformatonumerico)
	drop if m_p!=3
	drop m_p
	
	* I am changing the codes so that I can merge with the 2001 population 
	* taken from the Atlante statistico dei Comuni 
	replace CodiceComuneformatonumerico=13019 if comune_descrizione=="BELLAGIO"
	replace CodiceComuneformatonumerico=16039 if comune_descrizione=="BREMBILLA"
	replace CodiceComuneformatonumerico=96011 if comune_descrizione=="CAMPIGLIA CERVO"
	replace CodiceComuneformatonumerico=18056 if comune_descrizione=="CORTEOLONA"
	replace CodiceComuneformatonumerico=96029 if comune_descrizione=="LESSONA"
	replace CodiceComuneformatonumerico=12049 if comune_descrizione=="MACCAGNO CON PINO E VEDDASCA"
	replace CodiceComuneformatonumerico=12049 if comune_descrizione=="MACCAGNO"
	replace CodiceComuneformatonumerico=16192 if comune_descrizione=="SANT'OMOBONO TERME"
	
	* La Valletta Brianza, Montoro, Tremezzina and Verderio could not be found
	rename CodiceComuneformatonumerico N_ISTAT
	merge m:1  N_ISTAT using `pop2001', gen(m33) 
	drop if m33!=3
	drop m33
	
	** Regional CPI
	merge m:1 regione year using `nic', gen(merge_nic)
	* The price data starts in 2002
	assert year==1999 | year==2000 | year==2001 if merge_nic==2
	* The NIC does not have data on Molise
	assert regione=="MOL" if merge_nic==1
	drop if merge_nic!=3
	drop merge_nic
	
	save "data/prezzi_case_cat_2002_2015_final.dta", replace
	
end	

*******************************************************************************
*      				Run Main Program 			     *
*******************************************************************************

main
//main program
exit

