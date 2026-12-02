args ncores
set processors 4


clear all
set more off, perm
set seed 1234

********************************************************************************
*				MAIN PROGRAM
********************************************************************************
capture program drop main
program define main
	
	*** Matching Algorithm: Baseline Sample
	*	option:
	*	- covariates for matching: defined in a global at the beginning of the program
	*	- same region: 1 if I want to match within the same region. 0 otherwise
	matched_muni, same_region(0)
	
	*** Matching Algorithm: Political variables (mafia index Dugato et al.)
	*	option:
	*	- covariates for matching: defined in a global at the beginning of the program
	*	- same region: 1 if I want to match within the same region. 0 otherwise
	matched_muni_polvar_d, same_region(0)
	
	*** Matching Algorithm: Political variables - L (mafia index Dugato et al.)
	*	option:
	*	- covariates for matching: defined in a global at the beginning of the program
	*	- same region: 1 if I want to match within the same region. 0 otherwise
	matched_muni_polvar_dl, same_region(0)
	
	*** Matching Algorithm: Political variables (mafia index Calderoni et al.)
	*	option:
	*	- covariates for matching: defined in a global at the beginning of the program
	*	- same region: 1 if I want to match within the same region. 0 otherwise
	matched_muni_polvar_c, same_region(0)
	
	*** Matching Algorithm: Political variables (mafia index UniME)
	*	option:
	*	- covariates for matching: defined in a global at the beginning of the program
	*	- same region: 1 if I want to match within the same region. 0 otherwise
	matched_muni_polvar_u, same_region(0)
	
	*** Matching Algorithm: Political variables (mafia index Carabinieri)
	*	option:
	*	- covariates for matching: defined in a global at the beginning of the program
	*	- same region: 1 if I want to match within the same region. 0 otherwise
	matched_muni_polvar_ca, same_region(0)
	
	*** Matached Algorithm: Excluding municipalities in a radius of X km from treated
	*	option:
	*	- covariates for matching: defined in a global at the beginning of the program
	*	- same region: 1 if I want to match within the same region. 0 otherwise
	*	- km: radius
	matched_muni_dropkm, same_region(0) km(20)
	
	*** Matching Algorithm: Relaxing the out of region restriction (out of a 20 km radius)
	*	option:
	*	- covariates for matching: defined in a global at the beginning of the program
	*	- same region: 1 if I want to match within the same region. 0 otherwise
	*	- km: radius
	matched_muni_km, km(20)
	
	*** Matching Algorithm: Spillovers
	*	option:
	*	- covariates for matching: defined in a global at the beginning of the program
	*	- same region: 1 if I want to match within the same region. 0 otherwise
	*	- km: radius
	matched_muni_spill, same_region(0) radius(20)
	
	*** Matching Algorithm: CCDs unrealated to Mafia Infiltration
	*	option:
	*	- covariates for matching: defined in a global at the beginning of the program
	*	- same region: 1 if I want to match within the same region. 0 otherwise
	matched_muni_comm, same_region(0)
	
end
********************************************************************************
*				SUB PROGRAMS
********************************************************************************

*------------------------------------------------------------------------------*
*					Matching Algorithm: Baseline Sample
*------------------------------------------------------------------------------*

capture program drop matched_muni
program define matched_muni
	syntax, same_region(integer)
	
	/*
	This program creates the matched sample and it is made up of the 
		following sections
		1) DEFINE GLOBALS
		2) EXPAND THE DATA
		3) PERFORM THE MATCHING 
		4) BUILD THE THE MATCHED SAMPLE
	*/
	
	if `same_region'!=1 & `same_region'!=0 {
		ERROR IN REGION
	}

	
	*						1) DEFINE GLOBALS
	* List of variables used in the matching algorithm
	global covariates_matching "ldip_m1 ldip_m2 pop_1991 lwage_m1 fr_az_1d_at_1 fr_az_1d_at_2 fr_az_1d_at_3 fr_az_1d_at_4 fr_az_1d_at_5 fr_az_1d_at_6 fr_az_1d_at_7 fr_az_1d_at_8 fr_az_1d_at_9 fr_az_1d_at_10"
	
	* Desinenze for naming files correctly
	if `same_region'==1 {
		global d ""
	
	}
	
	if `same_region'==0 {
		global d "_otherregion"
	
	}
	
	*								2) EXPAND THE DATA

	use "data/municipality_year_1983_2017.dta", clear
	merge 1:1 codice_comune anno using "data\municipality_year_cambio_matricola_1984_2015.dta"
	drop if _merge==2
	drop _merge 
	replace cambio_matricola=0 if cambio_matricola==.
	gen lncambio_mat=ln(cambio_matricola)
	gen acambio_mat=asinh(cambio_matricola)
	
	
	gen fr_az_1d_at_1=fr_az_at07_1 +fr_az_at07_2+fr_az_at07_3 +fr_az_at07_4+ ///
		fr_az_at07_5 +fr_az_at07_31+ fr_az_at07_32
	gen fr_az_1d_at_2=fr_az_at07_6 +fr_az_at07_7+ fr_az_at07_8 
	gen fr_az_1d_at_3= fr_az_at07_9 +fr_az_at07_10 +fr_az_at07_11 +fr_az_at07_12 
	gen fr_az_1d_at_4=fr_az_at07_13+ fr_az_at07_14+ fr_az_at07_15+ fr_az_at07_16 +fr_az_at07_17 
	gen fr_az_1d_at_5=fr_az_at07_18 +fr_az_at07_19 
	gen fr_az_1d_at_6=fr_az_at07_20+ fr_az_at07_21 
	gen fr_az_1d_at_7=fr_az_at07_22 +fr_az_at07_23 
	gen fr_az_1d_at_8=fr_az_at07_24 +fr_az_at07_25 +fr_az_at07_26 
	gen fr_az_1d_at_9=fr_az_at07_27 +fr_az_at07_28+ fr_az_at07_29 +fr_az_at07_30  
	gen fr_az_1d_at_10=fr_az_at07_33
	
	* Generate Average Wage
	gen ret_av=ret_comp/dip
	label var ret_av "Average Wage"
	
	replace d0=. if d0==0
	
	bys codice_comune_num (anno): gen counter_shock=sum(d0)
	
	* Expand
	bys codice_comune_num: egen n_shocks_localita=total(d0)
	expand n_shocks_localita
	
	bys codice_comune_num anno: gen counter=_n
	
	gen d0_temp=d0 if counter==counter_shock
	replace d0_temp=d0 if counter==counter_shock
	replace d0_temp=d0 if counter==counter_shock
	
	* Egen new muni id (after the expand)
	egen codice_comune_new=group(codice_comune_num counter)
	
	xtset, clear
	xtset codice_comune_new anno
	
	drop d0
	rename d0_temp d0
	
	* Here I am generating the cells as a combination of regione and anno shock
	assert regione!=.
	gen anno_temp=anno if d0==1
	bys codice_comune_new: egen anno_shock=mean(anno_temp)
	
	drop anno_temp
	egen cell=group(regione anno_shock)
	compress
	save "data/municipality_year_1983_2017_expanded.dta", replace
	
	
	*					3) PERFORM THE MATCHING 
	use "data/municipality_year_1983_2017_expanded.dta", clear
	
	* I drop the control muni that do not exist for the whole period
	gen k=1
	bys codice_comune_new: egen kk=total(k)
	drop if kk<35 & treated==0
	
	* Erase all files in the folder
	local files : dir "data/cell_muni" files "*.dta"
	foreach file in `files' {
		di "`file'"
		rm "data/cell_muni/`file'"	
	}

	levels cell, local(gr)
	foreach g of local gr { // for out of region
    *foreach g of numlist 1/23 25/29 31/74 76/77 { // for within region
  
		preserve
			*** Select the cell (combination of Region and year shock)
			di "Iteration `g'"
			gen temp_reg=regione if cell==`g'
			egen regione_bys=mean(temp_reg)
			
			gen temp_anno=anno_shock if cell==`g'
			egen anno_shock_full=mean(temp_anno)
			bys codice_comune_new: egen anno_shock_treated=mean(anno_shock)
						
			** Select on the region
			
			if `same_region'==1 {
				keep if regione==regione_bys
			}
			
			if `same_region'==0 {
				* I keep all the treated units in the cell plus all the control
				*	units which are located in a region other than the one that
				*	defines the cell
				drop if (regione==regione_bys & treated==0) | ///
					(regione!=regione_bys & treated==1)
			}
				
			* I am selecting municipalities that existed for at least 3 years ///
			*	before the dismissal. I also impose they have to exist in
			*	the year of the dismissal.
			gen b=1 if anno==anno_shock_full
			xtset
			gen a=.
			replace a=1 if F1.b==1
			replace a=1 if F2.b==1
			replace a=1 if F3.b==1
			bys codice_comune_new: egen aa=total(a)
			assert aa<=3
			
			** Select on the year
			* I keep the T units and the NT in each cell which have existed for at 
			*	least 3 years before the dismissal and in the year of the dismissal.
			xtset
			gen to_keep =1 if treated==1 & anno_shock_full==anno_shock_treated & aa==3
			replace to_keep=1 if treated==0 & aa==3
							
			keep if to_keep==1
			
			** it can happen that there are no treated units who have been alive
			*	for at least three years in a cell, hence I can not run the pscore
			count if treated==1
			di "Number of treated obs `r(N)'"
			
			if `r(N)'==0 {
				di "no treated units in this cell"
				clear
				set obs 1
				gen codice_comune_new=.
				gen n_temp=.
				gen note="No T units"
				compress
				save "data/cell_muni/cell_muni_`g'.dta", replace
			
			}
			
			else {
				di "ELSE 1"
				
				** it can happen that there is only one treated unit in a given cell. 
				*	In such a case I can not run the pscore. I save the identifier
				bys codice_comune_new: gen nvals= _n==1 if treated==1
				replace nvals= sum(nvals)
				replace nvals= nvals[_N]
				
				sum nvals
				di "`r(mean)'"
				
				if `r(mean)'==1 {
					di "Only one treated unit"
					keep codice_comune_new treated
					keep if treated==1
					duplicates drop
					gen n_temp=.
					gen note="Only 1 T unit"
					compress
					save "data/cell_muni/cell_muni_`g'.dta", replace
				}
				
				else  {
				di "ELSE 2"
				
				* Build a Cross Section
				xtset
				
				gen wage_m1=ret_comp if F1.b==1
				gen dip_m1=dip if F1.b==1
				gen wage_m2=L1.ret_comp if F1.b==1
				gen dip_m2=L1.dip if F1.b==1
				gen ret_av_m1=ret_av if F1.b==1
				gen ret_av_m2=L1.ret_av if F1.b==1
				gen res_m1=residenti if F1.b==1
				gen res_m2=L1.residenti if F1.b==1
				gen ldip_m1=ln(dip_m1)
				gen ldip_m2=ln(dip_m2)
				gen lwage_m1=ln(wage_m1)
				
				keep if F1.b==1
				
				xtile wage_m1_q=wage_m1, n(4)
				xtile dip_m1_q=dip_m1, n(4)
				
				gen fake_y=rnormal(0, 260)
				
				sort codice_comune_new anno
				set seed 1234
				
				psmatch2 treated $covariates_matching, ///
					outcome(fake_y) neig(1) common noreplacement 
				
				gen n_temp=_id if treated==0
				replace n_temp=_n1 if treated==1
				gen c=1
				bys n_temp: egen cc=total(c)
				tab cc
				
				* I keep the treated and the matched units
				keep if treated==1 | cc>=2
				keep codice_comune_new n_temp treated _pscore _pdif
				
				compress
				save "data/cell_muni/cell_muni_`g'.dta", replace
				}
	
			}
				
		restore	
		
	}	
	

	* 					4) BUILD THE THE MATCHED SAMPLE
		
	clear
	gen cell=.
	
	local files : dir "data/cell_muni" files "*.dta"
	foreach file in `files' {
		di "`file'"
		* Estract "cell" from file name
		local l=length(`"`file'"')-4-10
		*di `l'
		local g= substr(`"`file'"',11,`l')
		di `g'
		append using "data/cell_muni/cell_muni_`g'.dta"
		replace cell=`g' if cell==.
		
		
	}
	compress
	save "data/matched_ids_step1_muni${d}.dta", replace

	egen strata=group(cell n_temp), missing
	
	gen a=1 
	bys strata: egen aa=total(a)
	bys strata: egen tr_mean=mean(treated)
	
	compress
	save "data/matched_ids_muni${d}.dta", replace
	
	* N of cells for which the code run
	codebook cell
	* N cells with no T units
	cap count if note=="No T units" // this does not occurr in the Universe
	* N of treated firms with only
	cap count if note=="Only 1 T unit" // this does not occurr in the Universe
	* N of treated incumbent firms
	codebook codice_comune_new if treated==1
	* N of treated incumbent firms which have been matched
	codebook codice_comune_new if treated==1 & tr_mean!=1
	* N of treated incumbent firms which have not been matched
	codebook codice_comune_new if treated==1 & tr_mean==1
	* N of control incumbent firms which have been matched
	codebook codice_comune_new if treated==0
	
	sum _pdif, d
	
	drop _pscore _pdif
	
	** I want to keep only the units that are matched
	* Drop cells that do not have any T unit
	cap drop if note=="No T units"
	* Drop T units that are not matched
	drop if tr_mean==1
	
	cap drop note // this does not occur in the Universe
	drop a aa tr_mean n_temp
	compress 
	save "data/matched_ids_only_matched_muni${d}.dta", replace
	
	*** Reshape wide
	bys codice_comune_new: gen counter_strata=_n
	bys codice_comune_new: egen n_strata=max(counter_strata)
	reshape wide cell strata, i(codice_comune_new) j(counter_strata)
	compress
	save "data/matched_ids_only_matched_wide_muni${d}.dta", replace
	
	*** Save _pscore
	use "data/matched_ids_muni${d}.dta", clear
	
	* I want to keep only the units that are matched
	* Drop cells that do not have any T unit
	cap drop if note=="No T units"
	* Drop T units that are not matched
	drop if tr_mean==1
	
	keep codice_comune_new strata _pscore
	compress
	save "data/pscore_muni${d}.dta", replace
	
	*** Merge back to original data
	use  "data/municipality_year_1983_2017_expanded.dta", clear
	
	merge m:1 codice_comune_new using "data/matched_ids_only_matched_wide_muni${d}.dta"
	assert _merge!=2
	* keep only matched units
	keep if _merge==3
	drop _merge

	
	drop cell
	reshape long cell strata, i(codice_comune_new anno) j(counter_fake)
	drop if strata==.
	
	* merge in pscore
	merge m:1 codice_comune_new strata using "data/pscore_muni${d}.dta"
	assert _merge==3
	drop _merge
	
	egen codice_comune_final=group(strata codice_comune_new)
	drop codice_comune_new
	rename codice_comune codice_comune_old
	rename codice_comune_num codice_comune_num_old
	
	xtset, clear
	xtset codice_comune_final anno
	
	* Checks
	bys codice_comune_final: egen dd=total(d0)
	assert dd==1 | dd==0
	assert dd==treated
	drop dd
	
	bys strata: egen anno_shock_strata=mean(anno_shock)
	
	* I define the event time for the matched units as well
	bys strata anno: egen d0_temp=mean(d0)
	bys strata: egen bb=sum(d0_temp)
	assert bb==2
	drop bb
	drop d0
	rename d0_temp d0
	
	replace d0=0 if d0==.
	xtset
	* Generate leads and lags of d0
	foreach num of numlist 1/34 {
		gen dm`num'=F`num'.d0
		replace dm`num'=0 if dm`num'==.
		gen dp`num'=L`num'.d0
		replace dp`num'=0 if dp`num'==.
	}
	
	egen a=rowtotal(d0 dm1 dp1 dm2 dp2 dm3 dp3 dm4 dp4 dm5 dp5 dm6 dp6 dm7 dp7 dm8 dp8 dm9 dp9 dm10 dp10 dm11 dp11 dm12 dp12 dm13 dp13 dm14 dp14 dm15 dp15 dm16 dp16 dm17 dp17 dm18 dp18 dm19 dp19 dm20 dp20 dm21 dp21 dm22 dp22 dm23 dp23 dm24 dp24 dm25 dp25 dm26 dp26 dm27 dp27 dm28 dp28 dm29 dp29 dm30 dp30 dm31 dp31 dm32 dp32 dm33 dp33 dm34 dp34 )
	assert a==1
	drop a
	
	compress
	save "data/dataset_base_all_shocks_only_matched_muni${d}.dta", replace	
	
end

*------------------------------------------------------------------------------*
*			Matached Dataset for Municipalities - Political variables (small set) -- Dugato
*------------------------------------------------------------------------------*


capture program drop matched_muni_polvar_d 
program define matched_muni_polvar_d
	syntax, same_region(integer)

	if `same_region'!=1 & `same_region'!=0 {
		ERROR IN REGION
	}
	
	/*
	This program creates the matched sample and it is made up of the 
		following sections
		1) DEFINE GLOBALS
		2) PREP INTERMEDIATE DATA
		3) PERFORM THE MATCHING 
		4) BUILD THE THE MATCHED SAMPLE
	*/

	*							1) DEFINE GLOBALS
	
	* This is the set of covariates I am matching over	
	global covariates_matching "ldip_m1 ldip_m2 pop_1991 lwage_m1 fr_az_1d_at_1 fr_az_1d_at_2 fr_az_1d_at_3 fr_az_1d_at_4 fr_az_1d_at_5 fr_az_1d_at_6 fr_az_1d_at_7 fr_az_1d_at_8 fr_az_1d_at_9 fr_az_1d_at_10 turnout1 i.high_mafia spectrum_cont"
	
	
	* Desinenze for naming files correctly
	if `same_region'==1 {
		global d ""
	
	}
	
	if `same_region'==0 {
		global d "_otherregion"
	
	}
	
	*							2) PREP INTERMEDIATE DATA

	* DATASET CONTAINING VARIABLES FOR MATCHING
	use "E:\VisitInps1\afenizia\Importazioni\governi_elezioni_1986_2020_expanded.dta", clear
	drop if cod_catastale_comune==""
	xtset cod_catastale_comune_num anno
	rename cod_catastale_comune codice_comune
	drop counter*

	compress
	save "data/governi_elezioni_1986_2020_expanded_fixed.dta", replace

	* This file contains MI rate for all provinces
	keep sigla_provincia MI_rate
	duplicates drop
	rename sigla_provincia provincia_sede
	rename MI_rate MI_rate_v2
	save "data/MI_rate_province.dta", replace
	
	* This files contains the Dugato mafia index
	use "E:\VisitInps1\afenizia\Importazioni\mafia_pointmap_class.dta",	clear
	rename cod_cat codice_comune
	compress
	save "data/MI_muni.dta", replace
	
	* 						3) PERFORM THE MATCHING 
	use "data/municipality_year_1983_2017_expanded.dta", clear 
	
	* Merge dataset containing political variables
	drop if codice_comune==""
	merge m:1 codice_comune anno using "data/governi_elezioni_1986_2020_expanded_fixed.dta"

	drop if _merge==2
	drop _merge

	merge m:1 provincia_sede using "data/MI_rate_province.dta", gen(m1)
	assert m1!=1 
	drop if m1==2
	drop m1
	
	merge m:1 codice_comune using "data/MI_muni.dta", gen(m2) keepusing(mafia_index_dugato)
	assert m2!=1
	drop if m2==2
	drop m2

	replace MI_rate=MI_rate_v2 if MI_rate==. // assign MI_rate of the province to observations that do not get merged with the file for matching

	assert MI_rate!=.
	drop MI_rate_v2
	
	xtile qMI_rate=MI_rate, n(2)
	xtile qturnout1=turnout1 , n(3)
	replace qturnout1=999 if qturnout1==. // missing category
	assert qturnout1!=. 
	tab qturnout1, gen(d_turn)
	bys regione anno: egen turnout1_mean=mean(turnout1)
	replace turnout1=turnout1_mean if turnout1==.
	
	
	replace spectrum=8 if spectrum==. // missing category
	assert spectrum!=.
	
	gen spectrum_agg=1 if spectrum==1 | spectrum==2
	replace spectrum_agg=2 if spectrum==3
	replace spectrum_agg=3 if spectrum==4 | spectrum==5
	replace spectrum_agg=4 if spectrum==6
	replace spectrum_agg=5 if spectrum==8
	
	gen spectrum_cont=-1 if spectrum_agg==1
	replace spectrum_cont=1 if spectrum_agg==3
	replace spectrum_cont=0 if spectrum_cont==.
	
	gen high_mafia=(mafia_index_dugato>27)

	* I drop the control muni that do not exist for the whole period
	gen k=1
	bys codice_comune_new: egen kk=total(k)
	drop if kk<35 & treated==0
	
	* Erase all files in the folder
	local files : dir "data/cell_muni" files "*.dta"
	foreach file in `files' {
		di "`file'"
		rm "data/cell_muni/`file'"	
	}

	levels cell, local(gr)
	foreach g of numlist 1/2 4/42 44 46/77 {
 
		preserve
			*** Select the cell (combination of Region and year shock)
			di "Iteration `g'"
			gen temp_reg=regione if cell==`g'
			egen regione_bys=mean(temp_reg)
			
			gen temp_anno=anno_shock if cell==`g'
			egen anno_shock_full=mean(temp_anno)
			bys codice_comune_new: egen anno_shock_treated=mean(anno_shock)
			
			** Select on the region
			
			if `same_region'==1 {
				keep if regione==regione_bys
			}
			
			if `same_region'==0 {
				* I keep all the treated units in the cell plus all the control
				*	units which are located in a region other than the one that
				*	defines the cell
				drop if (regione==regione_bys & treated==0) | ///
					(regione!=regione_bys & treated==1)
			}
				
			* I am selecting municipalities who have been alive for at least 3 years ///
			*	before the dismissal. I also impose they have to be alive in
			*	the year of the dismissal.
			gen b=1 if anno==anno_shock_full
			xtset
			gen a=.
			replace a=1 if F1.b==1
			replace a=1 if F2.b==1
			replace a=1 if F3.b==1
			bys codice_comune_new: egen aa=total(a)
			assert aa<=3
			
			** Select on the year
			* I keep the T units and the NT in each cell which have been alive for at 
			*	least 3 years before the dismissal and in the year of the dismissal.
			xtset
			gen to_keep =1 if treated==1 & anno_shock_full==anno_shock_treated & aa==3
			replace to_keep=1 if treated==0 & aa==3
							
			keep if to_keep==1
			
			** it can happen that there are no treated units who have been alive
			*	for at least three years in a cell, hence I can not run the pscore
			count if treated==1
			di "Number of treated obs `r(N)'"
			
			if `r(N)'==0 {
				di "no treated units in this cell"
				clear
				set obs 1
				gen codice_comune_new=.
				gen n_temp=.
				gen note="No T units"
				compress
				save "data/cell_muni/cell_muni_`g'.dta", replace
			
			}
			
			else {
				di "ELSE 1"
				
				** it can happen that there is only one treated unit in a given cell. 
				*	In such a case I can not run the pscore. hence I save the identifier
				bys codice_comune_new: gen nvals= _n==1 if treated==1
				replace nvals= sum(nvals)
				replace nvals= nvals[_N]
				
				sum nvals
				di "`r(mean)'"
				
				if `r(mean)'==1 {
					di "Only one treated unit"
					keep codice_comune_new treated
					keep if treated==1
					duplicates drop
					gen n_temp=.
					gen note="Only 1 T unit"
					compress
					save "data/cell_muni/cell_muni_`g'.dta", replace
				}
				
				else  {
				di "ELSE 2"
				
				* Build a Cross Section
				xtset
				
				gen wage_m1=ret_comp if F1.b==1
				gen dip_m1=dip if F1.b==1
				gen wage_m2=L1.ret_comp if F1.b==1
				gen dip_m2=L1.dip if F1.b==1
				gen ret_av_m1=ret_av if F1.b==1
				gen ret_av_m2=L1.ret_av if F1.b==1
				gen res_m1=residenti if F1.b==1
				gen res_m2=L1.residenti if F1.b==1
				gen ldip_m1=ln(dip_m1)
				gen ldip_m2=ln(dip_m2)
				gen lwage_m1=ln(wage_m1)
				
				keep if F1.b==1
				
				xtile wage_m1_q=wage_m1, n(4)
				xtile dip_m1_q=dip_m1, n(4)
				
				gen fake_y=rnormal(0, 260)
				
				sort codice_comune_new anno
				set seed 1234
				
				psmatch2 treated $covariates_matching, ///
					outcome(fake_y) caliper(0.25) neig(1) common noreplacement
				
				
				gen n_temp=_id if treated==0
				replace n_temp=_n1 if treated==1
				gen c=1
				bys n_temp: egen cc=total(c)
				tab cc
				
				* I keep the treated and the matched units
				keep if treated==1 | cc>=2
				keep codice_comune_new n_temp treated _pscore _pdif
				
				compress
				save "data/cell_muni/cell_muni_`g'.dta", replace
				}
	
			}
				
		restore	
		
	}	
	
	

	*					4) BUILD THE THE MATCHED SAMPLE
		
	clear
	gen cell=.
	
	local files : dir "data/cell_muni" files "*.dta"
	foreach file in `files' {
		di "`file'"
		* Estract "cell" from file name
		local l=length(`"`file'"')-4-10
		*di `l'
		local g= substr(`"`file'"',11,`l')
		di `g'
		append using "data/cell_muni/cell_muni_`g'.dta"
		replace cell=`g' if cell==.
		
		
	}
	compress
	save "data/matched_ids_step1_muni${d}_dugato.dta", replace
	
	
	egen strata=group(cell n_temp), missing
	
	gen a=1 
	bys strata: egen aa=total(a)
	bys strata: egen tr_mean=mean(treated)
	
	compress
	save "data/matched_ids_muni${d}_dugato.dta", replace
	
	* N of cells for which the code run
	codebook cell
	* N cells with no T units
	cap count if note=="No T units" // this does not occurr in the Universe
	* N of treated firms with only
	cap count if note=="Only 1 T unit" // this does not occurr in the Universe
	* N of treated incumbent firms
	codebook codice_comune_new if treated==1
	* N of treated incumbent firms which have been matched
	codebook codice_comune_new if treated==1 & tr_mean!=1
	* N of treated incumbent firms which have not been matched
	codebook codice_comune_new if treated==1 & tr_mean==1
	* N of control incumbent firms which have been matched
	codebook codice_comune_new if treated==0
	
	sum _pdif, d
	
	drop _pscore _pdif
	
	** I want to keep only the units that are matched
	* Drop cells that do not have any T unit
	cap drop if note=="No T units"
	* Drop T units that are not matched
	drop if tr_mean==1
	
	cap drop note // this does not occur in the Universe
	drop a aa tr_mean n_temp
	compress 
	save "data/matched_ids_only_matched_muni${d}_dugato.dta", replace
	
	*** Reshape wide
	bys codice_comune_new: gen counter_strata=_n
	bys codice_comune_new: egen n_strata=max(counter_strata)
	reshape wide cell strata, i(codice_comune_new) j(counter_strata)
	compress
	save "data/matched_ids_only_matched_wide_muni${d}_dugato.dta", replace
	
	*** Save _pscore
	use "data/matched_ids_muni${d}_dugato.dta", clear
	
	* I want to keep only the units that are matched
	* Drop cells that do not have any T unit
	cap drop if note=="No T units"
	* Drop T units that are not matched
	drop if tr_mean==1
	
	keep codice_comune_new strata _pscore
	compress
	save "data/pscore_muni${d}_dugato.dta", replace
	
	*** Merge back to original data
	use  "data/municipality_year_1983_2017_expanded.dta", clear
	
	merge m:1 codice_comune_new using "data/matched_ids_only_matched_wide_muni${d}_dugato.dta"
	assert _merge!=2
	* keep only matched units
	keep if _merge==3
	drop _merge

	
	drop cell
	reshape long cell strata, i(codice_comune_new anno) j(counter_fake)
	
	drop if strata==.
	
	* merge in pscore
	merge m:1 codice_comune_new strata using "data/pscore_muni${d}_dugato.dta"
	assert _merge==3
	drop _merge
	
	egen codice_comune_final=group(strata codice_comune_new)
	drop codice_comune_new
	rename codice_comune codice_comune_old
	rename codice_comune_num codice_comune_num_old
	
	xtset, clear
	xtset codice_comune_final anno
	
	* Checks
	bys codice_comune_final: egen dd=total(d0)
	assert dd==1 | dd==0
	assert dd==treated
	drop dd
	
	bys strata: egen anno_shock_strata=mean(anno_shock)
	
	* I define the event time for the matched units as well
	bys strata anno: egen d0_temp=mean(d0)
	bys strata: egen bb=sum(d0_temp)
	assert bb==2
	drop bb
	drop d0
	rename d0_temp d0
	
	replace d0=0 if d0==.
	xtset
	* Generate leads and lags of d0
	foreach num of numlist 1/34 {
		gen dm`num'=F`num'.d0
		replace dm`num'=0 if dm`num'==.
		gen dp`num'=L`num'.d0
		replace dp`num'=0 if dp`num'==.
	}
	
	egen a=rowtotal(d0 dm1 dp1 dm2 dp2 dm3 dp3 dm4 dp4 dm5 dp5 dm6 dp6 dm7 dp7 dm8 dp8 dm9 dp9 dm10 dp10 dm11 dp11 dm12 dp12 dm13 dp13 dm14 dp14 dm15 dp15 dm16 dp16 dm17 dp17 dm18 dp18 dm19 dp19 dm20 dp20 dm21 dp21 dm22 dp22 dm23 dp23 dm24 dp24 dm25 dp25 dm26 dp26 dm27 dp27 dm28 dp28 dm29 dp29 dm30 dp30 dm31 dp31 dm32 dp32 dm33 dp33 dm34 dp34 )
	assert a==1
	drop a
	
	compress
	save "data/dataset_base_all_shocks_only_matched_muni${d}_dugato.dta", replace	
	
end

*------------------------------------------------------------------------------*
*			Matached Dataset for Municipalities - Political variables (Large set) -- Dugato
*------------------------------------------------------------------------------*


capture program drop matched_muni_polvar_dl 
program define matched_muni_polvar_dl
	syntax, same_region(integer)
	

	if `same_region'!=1 & `same_region'!=0 {
		ERROR IN REGION
	}
	
	/*
	This program creates the matched sample and it is made up of the 
		following sections
		1) DEFINE GLOBALS
		2) PREP INTERMEDIATE DATA
		3) PERFORM THE MATCHING 
		4) BUILD THE THE MATCHED SAMPLE
	*/

	*								1) DEFINE GLOBALS
	
	* This is the set of covariates I am matching over		
	global covariates_matching "ldip_m1 ldip_m2 pop_1991 lwage_m1 fr_az_1d_at_1 fr_az_1d_at_2 fr_az_1d_at_3 fr_az_1d_at_4 fr_az_1d_at_5 fr_az_1d_at_6 fr_az_1d_at_7 fr_az_1d_at_8 fr_az_1d_at_9 fr_az_1d_at_10 turnout1 i.high_mafia spectrum_cont educ_dg age"
	
	* Desinenze for naming files correctly
	if `same_region'==1 {
		global d ""
	
	}
	
	if `same_region'==0 {
		global d "_otherregion"
	
	}
	
	*						2) PREP INTERMEDIATE DATA
	use "E:\VisitInps1\afenizia\Importazioni\governi_elezioni_1986_2020_expanded.dta", clear
	drop if cod_catastale_comune==""
	xtset cod_catastale_comune_num anno
	rename cod_catastale_comune codice_comune
	drop counter*

	compress
	save "data/governi_elezioni_1986_2020_expanded_fixed.dta", replace

	* This file contains MI rate for all provinces
	keep sigla_provincia MI_rate donation daily_newsp eps_registered
	duplicates drop
	rename sigla_provincia provincia_sede
	rename MI_rate MI_rate_v2
	rename donation donation_v2
	rename daily_newsp daily_newsp_v2
	rename eps_registered eps_registered_v2
	
	save "data/MI_rate_province.dta", replace
	
	* This files contains the Dugato mafia index
	use "E:\VisitInps1\afenizia\Importazioni\mafia_pointmap_class.dta",	clear
	rename cod_cat codice_comune
	compress
	save "data/MI_muni.dta", replace
	
	
	* 						3) PERFORM THE MATCHING 
		use "data/municipality_year_1983_2017_expanded.dta", clear 
	
	* Merge dataset containing political variables
	drop if codice_comune==""
	merge m:1 codice_comune anno using "data/governi_elezioni_1986_2020_expanded_fixed.dta"

	drop if _merge==2
	drop _merge

	merge m:1 provincia_sede using "data/MI_rate_province.dta", gen(m1)
	assert m1!=1 
	drop if m1==2
	drop m1
	
	merge m:1 codice_comune using "data/MI_muni.dta", gen(m2) keepusing(mafia_index_dugato)
	assert m2!=1
	drop if m2==2
	drop m2

	replace MI_rate=MI_rate_v2 if MI_rate==. // assign MI_rate of the province to observations that do not get merged with the file for matching

	assert MI_rate!=.
	drop MI_rate_v2
	
	xtile qMI_rate=MI_rate, n(2)
	xtile qturnout1=turnout1 , n(3)
	replace qturnout1=999 if qturnout1==. // missing category
	assert qturnout1!=. 
	tab qturnout1, gen(d_turn)
	bys regione anno: egen turnout1_mean=mean(turnout1)
	replace turnout1=turnout1_mean if turnout1==.
	
	
	replace spectrum=8 if spectrum==. // missing category
	assert spectrum!=.
	
	gen spectrum_agg=1 if spectrum==1 | spectrum==2
	replace spectrum_agg=2 if spectrum==3
	replace spectrum_agg=3 if spectrum==4 | spectrum==5
	replace spectrum_agg=4 if spectrum==6
	replace spectrum_agg=5 if spectrum==8
	
	gen spectrum_cont=-1 if spectrum_agg==1
	replace spectrum_cont=1 if spectrum_agg==3
	replace spectrum_cont=0 if spectrum_cont==.
	
	replace daily_newsp=daily_newsp_v2 if daily_newsp==.  // assign province value
	replace eps_registered=eps_registered_v2 if eps_registered==. // assign provice value

	
	replace donation=donation_v2 if donation==. // assign province value
	bys regione anno: egen donation_mean=mean(donation)
	replace donation=donation_mean if donation==.
	assert donation!=.
	drop donation_mean donation_v2
	
	bys regione anno: egen educ_dg_mean=mean(educ_dg)
	replace educ_dg= educ_dg_mean if educ_dg==.
	
	bys regione anno: egen age_mean=mean(age)
	replace age= age_mean if age==.
		
	gen high_mafia=(mafia_index_dugato>27)

	* I drop the control muni that do not exist for the whole period
	gen k=1
	bys codice_comune_new: egen kk=total(k)
	drop if kk<35 & treated==0
	
	* Erase all files in the folder
	local files : dir "data/cell_muni" files "*.dta"
	foreach file in `files' {
		di "`file'"
		rm "data/cell_muni/`file'"	
	}

	levels cell, local(gr)
	foreach g of numlist 1/30 32/34 36/77 { 
		
		preserve
			*** Select the cell (combination of Region and year shock)
			di "Iteration `g'"
			gen temp_reg=regione if cell==`g'
			egen regione_bys=mean(temp_reg)
			
			gen temp_anno=anno_shock if cell==`g'
			egen anno_shock_full=mean(temp_anno)
			bys codice_comune_new: egen anno_shock_treated=mean(anno_shock)
			
			** Select on the region
			
			if `same_region'==1 {
				keep if regione==regione_bys
			}
			
			if `same_region'==0 {
				* I keep all the treated units in the cell plus all the control
				*	units which are located in a region other than the one that
				*	defines the cell
				drop if (regione==regione_bys & treated==0) | ///
					(regione!=regione_bys & treated==1)
			}
				
			* I am selecting municipalities who have been alive for at least 3 years ///
			*	before the dismissal. I also impose they have to be alive in
			*	the year of the dismissal.
			gen b=1 if anno==anno_shock_full
			xtset
			gen a=.
			replace a=1 if F1.b==1
			replace a=1 if F2.b==1
			replace a=1 if F3.b==1
			bys codice_comune_new: egen aa=total(a)
			assert aa<=3
			
			** Select on the year
			* I keep the T units and the NT in each cell which have been alive for at 
			*	least 3 years before the dismissal and in the year of the dismissal.
			xtset
			gen to_keep =1 if treated==1 & anno_shock_full==anno_shock_treated & aa==3
			replace to_keep=1 if treated==0 & aa==3
							
			keep if to_keep==1
			
			** it can happen that there are no treated units who have been alive
			*	for at least three years in a cell, hence I can not run the pscore
			count if treated==1
			di "Number of treated obs `r(N)'"
			
			if `r(N)'==0 {
				di "no treated units in this cell"
				clear
				set obs 1
				gen codice_comune_new=.
				gen n_temp=.
				gen note="No T units"
				compress
				save "data/cell_muni/cell_muni_`g'.dta", replace
			
			}
			
			else {
				di "ELSE 1"
				
				** it can happen that there is only one treated unit in a given cell. 
				*	In such a case I can not run the pscore. hence I save the identifier
				bys codice_comune_new: gen nvals= _n==1 if treated==1
				replace nvals= sum(nvals)
				replace nvals= nvals[_N]
				
				sum nvals
				di "`r(mean)'"
				
				if `r(mean)'==1 {
					di "Only one treated unit"
					keep codice_comune_new treated
					keep if treated==1
					duplicates drop
					gen n_temp=.
					gen note="Only 1 T unit"
					compress
					save "data/cell_muni/cell_muni_`g'.dta", replace
				}
				
				else  {
				di "ELSE 2"
				
				* Build a Cross Section
				xtset
				
				gen wage_m1=ret_comp if F1.b==1
				gen dip_m1=dip if F1.b==1
				gen wage_m2=L1.ret_comp if F1.b==1
				gen dip_m2=L1.dip if F1.b==1
				gen ret_av_m1=ret_av if F1.b==1
				gen ret_av_m2=L1.ret_av if F1.b==1
				gen res_m1=residenti if F1.b==1
				gen res_m2=L1.residenti if F1.b==1
				gen ldip_m1=ln(dip_m1)
				gen ldip_m2=ln(dip_m2)
				gen lwage_m1=ln(wage_m1)
				
				keep if F1.b==1
				
				xtile wage_m1_q=wage_m1, n(4)
				xtile dip_m1_q=dip_m1, n(4)
				
				gen fake_y=rnormal(0, 260)
				
				sort codice_comune_new anno
				set seed 1234
				
				psmatch2 treated $covariates_matching, ///
					outcome(fake_y) caliper(0.25) neig(1) common noreplacement
				
				gen n_temp=_id if treated==0
				replace n_temp=_n1 if treated==1
				gen c=1
				bys n_temp: egen cc=total(c)
				tab cc
				
				* I keep the treated and the matched units
				keep if treated==1 | cc>=2
				keep codice_comune_new n_temp treated _pscore _pdif
				
				compress
				save "data/cell_muni/cell_muni_`g'.dta", replace
				}
	
			}
				
		restore	
		
	}	
	
	*					4) BUILD THE THE MATCHED SAMPLE
	clear
	gen cell=.
	
	local files : dir "data/cell_muni" files "*.dta"
	foreach file in `files' {
		di "`file'"
		* Estract "cell" from file name
		local l=length(`"`file'"')-4-10
		*di `l'
		local g= substr(`"`file'"',11,`l')
		di `g'
		append using "data/cell_muni/cell_muni_`g'.dta"
		replace cell=`g' if cell==.
		
		
	}
	compress
	save "data/matched_ids_step1_muni${d}_dugatol.dta", replace
	
	
	egen strata=group(cell n_temp), missing
	
	gen a=1 
	bys strata: egen aa=total(a)
	bys strata: egen tr_mean=mean(treated)
	
	compress
	save "data/matched_ids_muni${d}_dugatol.dta", replace
	
	* N of cells for which the code run
	codebook cell
	* N cells with no T units
	cap count if note=="No T units" // this does not occurr in the Universe
	* N of treated firms with only
	cap count if note=="Only 1 T unit" // this does not occurr in the Universe
	* N of treated incumbent firms
	codebook codice_comune_new if treated==1
	* N of treated incumbent firms which have been matched
	codebook codice_comune_new if treated==1 & tr_mean!=1
	* N of treated incumbent firms which have not been matched
	codebook codice_comune_new if treated==1 & tr_mean==1
	* N of control incumbent firms which have been matched
	codebook codice_comune_new if treated==0
	
	sum _pdif, d
	
	drop _pscore _pdif
	
	** I want to keep only the units that are matched
	* Drop cells that do not have any T unit
	cap drop if note=="No T units"
	* Drop T units that are not matched
	drop if tr_mean==1
	
	cap drop note // this does not occur in the Universe
	drop a aa tr_mean n_temp
	compress 
	save "data/matched_ids_only_matched_muni${d}_dugatol.dta", replace
	
	*** Reshape wide
	bys codice_comune_new: gen counter_strata=_n
	bys codice_comune_new: egen n_strata=max(counter_strata)
	reshape wide cell strata, i(codice_comune_new) j(counter_strata)
	compress
	save "data/matched_ids_only_matched_wide_muni${d}_dugatol.dta", replace
	
	*** Save _pscore
	use "data/matched_ids_muni${d}_dugatol.dta", clear
	
	* I want to keep only the units that are matched
	* Drop cells that do not have any T unit
	cap drop if note=="No T units"
	* Drop T units that are not matched
	drop if tr_mean==1
	
	keep codice_comune_new strata _pscore
	compress
	save "data/pscore_muni${d}_dugatol.dta", replace
	
	*** Merge back to original data
	use  "data/municipality_year_1983_2017_expanded.dta", clear
	
	merge m:1 codice_comune_new using "data/matched_ids_only_matched_wide_muni${d}_dugatol.dta"
	assert _merge!=2
	* keep only matched units
	keep if _merge==3
	drop _merge

	drop cell
	reshape long cell strata, i(codice_comune_new anno) j(counter_fake)
	
	drop if strata==.
	
	* merge in pscore
	merge m:1 codice_comune_new strata using "data/pscore_muni${d}_dugatol.dta"
	assert _merge==3
	drop _merge
	
	egen codice_comune_final=group(strata codice_comune_new)
	drop codice_comune_new
	rename codice_comune codice_comune_old
	rename codice_comune_num codice_comune_num_old
	
	xtset, clear
	xtset codice_comune_final anno
	
	* Checks
	bys codice_comune_final: egen dd=total(d0)
	assert dd==1 | dd==0
	assert dd==treated
	drop dd
	
	bys strata: egen anno_shock_strata=mean(anno_shock)
	
	* I define the event time for the matched units as well
	bys strata anno: egen d0_temp=mean(d0)
	bys strata: egen bb=sum(d0_temp)
	assert bb==2
	drop bb
	drop d0
	rename d0_temp d0
	
	replace d0=0 if d0==.
	xtset
	* Generate leads and lags of d0
	foreach num of numlist 1/34 {
		gen dm`num'=F`num'.d0
		replace dm`num'=0 if dm`num'==.
		gen dp`num'=L`num'.d0
		replace dp`num'=0 if dp`num'==.
	}
	
	egen a=rowtotal(d0 dm1 dp1 dm2 dp2 dm3 dp3 dm4 dp4 dm5 dp5 dm6 dp6 dm7 dp7 dm8 dp8 dm9 dp9 dm10 dp10 dm11 dp11 dm12 dp12 dm13 dp13 dm14 dp14 dm15 dp15 dm16 dp16 dm17 dp17 dm18 dp18 dm19 dp19 dm20 dp20 dm21 dp21 dm22 dp22 dm23 dp23 dm24 dp24 dm25 dp25 dm26 dp26 dm27 dp27 dm28 dp28 dm29 dp29 dm30 dp30 dm31 dp31 dm32 dp32 dm33 dp33 dm34 dp34 )
	assert a==1
	drop a
	
	compress
	save "data/dataset_base_all_shocks_only_matched_muni${d}_dugatol.dta", replace	
	
	
end

*------------------------------------------------------------------------------*
*			Matached Dataset for Municipalities - Political variables (small set) -- Calderoni
*------------------------------------------------------------------------------*

capture program drop matched_muni_polvar_c 
program define matched_muni_polvar_c
	syntax, same_region(integer)
		
	if `same_region'!=1 & `same_region'!=0 {
		ERROR IN REGION
	}
	
	/*
	This program creates the matched sample and it is made up of the 
		following sections
		1) DEFINE GLOBALS
		2) PREP INTERMEDIATE DATA
		3) PERFORM THE MATCHING 
		4) BUILD THE THE MATCHED SAMPLE
	*/

	*							1) DEFINE GLOBALS
	* This is the set of covariates I am matching over	
	global covariates_matching "ldip_m1 ldip_m2 pop_1991 lwage_m1 fr_az_1d_at_1 fr_az_1d_at_2 fr_az_1d_at_3 fr_az_1d_at_4 fr_az_1d_at_5 fr_az_1d_at_6 fr_az_1d_at_7 fr_az_1d_at_8 fr_az_1d_at_9 fr_az_1d_at_10 turnout1 i.qMI_rate spectrum_cont"
	
	* Desinenze for naming files correctly
	if `same_region'==1 {
		global d ""
	
	}
	
	if `same_region'==0 {
		global d "_otherregion"
	
	}
	

	*							2) PREP INTERMEDIATE DATA
	use "E:\VisitInps1\afenizia\Importazioni\governi_elezioni_1986_2020_expanded.dta", clear
	drop if cod_catastale_comune==""
	xtset cod_catastale_comune_num anno
	rename cod_catastale_comune codice_comune
	drop counter*

	compress
	save "data/governi_elezioni_1986_2020_expanded_fixed.dta", replace

	* This file contains MI rate for all provinces
	keep sigla_provincia MI_rate
	duplicates drop
	rename sigla_provincia provincia_sede
	rename MI_rate MI_rate_v2
	save "data/MI_rate_province.dta", replace

	
	*					3) PERFORM THE MATCHING
	use "data/municipality_year_1983_2017_expanded.dta", clear // this file is created by matched_muni_ale_raffa
	
	* Merge dataset containing political variables
	drop if codice_comune==""
	merge m:1 codice_comune anno using "data/governi_elezioni_1986_2020_expanded_fixed.dta"

	drop if _merge==2
	drop _merge

	merge m:1 provincia_sede using "data/MI_rate_province.dta", gen(m1)
	assert m1!=1 
	drop if m1==2
	drop m1

	replace MI_rate=MI_rate_v2 if MI_rate==. // assign MI_rate of the province to observations that do not get merged with the file for matching

	assert MI_rate!=.
	drop MI_rate_v2
	
	xtile qMI_rate=MI_rate, n(2)
	xtile qturnout1=turnout1 , n(3)
	replace qturnout1=999 if qturnout1==. // missing category
	assert qturnout1!=. 
	tab qturnout1, gen(d_turn)
	bys regione anno: egen turnout1_mean=mean(turnout1)
	replace turnout1=turnout1_mean if turnout1==.
	
	
	replace spectrum=8 if spectrum==. // missing category
	assert spectrum!=.
	
	gen spectrum_agg=1 if spectrum==1 | spectrum==2
	replace spectrum_agg=2 if spectrum==3
	replace spectrum_agg=3 if spectrum==4 | spectrum==5
	replace spectrum_agg=4 if spectrum==6
	replace spectrum_agg=5 if spectrum==8
	
	gen spectrum_cont=-1 if spectrum_agg==1
	replace spectrum_cont=1 if spectrum_agg==3
	replace spectrum_cont=0 if spectrum_cont==.

	* I drop the control muni that do not exist for the whole period
	gen k=1
	bys codice_comune_new: egen kk=total(k)
	drop if kk<35 & treated==0
	
	* Erase all files in the folder
	local files : dir "data/cell_muni" files "*.dta"
	foreach file in `files' {
		di "`file'"
		rm "data/cell_muni/`file'"	
	}

	levels cell, local(gr)
    foreach g of numlist 1/2 4/51 53/77 {
		preserve
			*** Select the cell (combination of Region and year shock)
			di "Iteration `g'"
			gen temp_reg=regione if cell==`g'
			egen regione_bys=mean(temp_reg)
			
			gen temp_anno=anno_shock if cell==`g'
			egen anno_shock_full=mean(temp_anno)
			bys codice_comune_new: egen anno_shock_treated=mean(anno_shock)
			
			** Select on the region
			
			if `same_region'==1 {
				keep if regione==regione_bys
			}
			
			if `same_region'==0 {
				* I keep all the treated units in the cell plus all the control
				*	units which are located in a region other than the one that
				*	defines the cell
				drop if (regione==regione_bys & treated==0) | ///
					(regione!=regione_bys & treated==1)
			}
				
			* I am selecting municipalities who have been alive for at least 3 years ///
			*	before the dismissal. I also impose they have to be alive in
			*	the year of the dismissal.
			gen b=1 if anno==anno_shock_full
			xtset
			gen a=.
			replace a=1 if F1.b==1
			replace a=1 if F2.b==1
			replace a=1 if F3.b==1
			bys codice_comune_new: egen aa=total(a)
			assert aa<=3
			
			** Select on the year
			* I keep the T units and the NT in each cell which have been alive for at 
			*	least 3 years before the dismissal and in the year of the dismissal.
			xtset
			gen to_keep =1 if treated==1 & anno_shock_full==anno_shock_treated & aa==3
			replace to_keep=1 if treated==0 & aa==3
							
			keep if to_keep==1
			
			** it can happen that there are no treated units who have been alive
			*	for at least three years in a cell, hence I can not run the pscore
			count if treated==1
			di "Number of treated obs `r(N)'"
			
			if `r(N)'==0 {
				di "no treated units in this cell"
				clear
				set obs 1
				gen codice_comune_new=.
				gen n_temp=.
				gen note="No T units"
				compress
				save "data/cell_muni/cell_muni_`g'.dta", replace
			
			}
			
			else {
				di "ELSE 1"
				
				** it can happen that there is only one treated unit in a given cell. 
				*	In such a case I can not run the pscore. hence I save the identifier
				bys codice_comune_new: gen nvals= _n==1 if treated==1
				replace nvals= sum(nvals)
				replace nvals= nvals[_N]
				
				sum nvals
				di "`r(mean)'"
				
				if `r(mean)'==1 {
					di "Only one treated unit"
					keep codice_comune_new treated
					keep if treated==1
					duplicates drop
					gen n_temp=.
					gen note="Only 1 T unit"
					compress
					save "data/cell_muni/cell_muni_`g'.dta", replace
				}
				
				else  {
				di "ELSE 2"
				
				* Build a Cross Section
				xtset
				
				gen wage_m1=ret_comp if F1.b==1
				gen dip_m1=dip if F1.b==1
				gen wage_m2=L1.ret_comp if F1.b==1
				gen dip_m2=L1.dip if F1.b==1
				gen ret_av_m1=ret_av if F1.b==1
				gen ret_av_m2=L1.ret_av if F1.b==1
				gen res_m1=residenti if F1.b==1
				gen res_m2=L1.residenti if F1.b==1
				gen ldip_m1=ln(dip_m1)
				gen ldip_m2=ln(dip_m2)
				gen lwage_m1=ln(wage_m1)
				
				keep if F1.b==1
				
				xtile wage_m1_q=wage_m1, n(4)
				xtile dip_m1_q=dip_m1, n(4)
				
				gen fake_y=rnormal(0, 260)
				
				sort codice_comune_new anno
				set seed 1234
				
				psmatch2 treated $covariates_matching, ///
					outcome(fake_y) caliper(0.25) neig(1) common noreplacement
				
				gen n_temp=_id if treated==0
				replace n_temp=_n1 if treated==1
				gen c=1
				bys n_temp: egen cc=total(c)
				tab cc
				
				* I keep the treated and the matched units
				keep if treated==1 | cc>=2
				keep codice_comune_new n_temp treated _pscore _pdif
				
				compress
				save "data/cell_muni/cell_muni_`g'.dta", replace
				}
	
			}
				
		restore	
		
	}	
	
	* 						4) BUILD THE THE MATCHED SAMPLE
	clear
	gen cell=.
	
	local files : dir "data/cell_muni" files "*.dta"
	foreach file in `files' {
		di "`file'"
		* Estract "cell" from file name
		local l=length(`"`file'"')-4-10
		*di `l'
		local g= substr(`"`file'"',11,`l')
		di `g'
		append using "data/cell_muni/cell_muni_`g'.dta"
		replace cell=`g' if cell==.
		
		
	}
	compress
	save "data/matched_ids_step1_muni${d}_vJ2021.dta", replace
	
	
	egen strata=group(cell n_temp), missing
	
	gen a=1 
	bys strata: egen aa=total(a)
	bys strata: egen tr_mean=mean(treated)
	
	compress
	save "data/matched_ids_muni${d}_vJ2021.dta", replace
	
	* N of cells for which the code run
	codebook cell
	* N cells with no T units
	cap count if note=="No T units" // this does not occurr in the Universe
	* N of treated firms with only
	cap count if note=="Only 1 T unit" // this does not occurr in the Universe
	* N of treated incumbent firms
	codebook codice_comune_new if treated==1
	* N of treated incumbent firms which have been matched
	codebook codice_comune_new if treated==1 & tr_mean!=1
	* N of treated incumbent firms which have not been matched
	codebook codice_comune_new if treated==1 & tr_mean==1
	* N of control incumbent firms which have been matched
	codebook codice_comune_new if treated==0
	
	sum _pdif, d
	
	drop _pscore _pdif
	
	** I want to keep only the units that are matched
	* Drop cells that do not have any T unit
	cap drop if note=="No T units"
	* Drop T units that are not matched
	drop if tr_mean==1
	
	cap drop note // this does not occur in the Universe
	drop a aa tr_mean n_temp
	compress 
	save "data/matched_ids_only_matched_muni${d}_vJ2021.dta", replace
	
	*** Reshape wide
	bys codice_comune_new: gen counter_strata=_n
	bys codice_comune_new: egen n_strata=max(counter_strata)
	reshape wide cell strata, i(codice_comune_new) j(counter_strata)
	compress
	save "data/matched_ids_only_matched_wide_muni${d}_vJ2021.dta", replace
	
	
	*** Merge back to original data
	use  "data/municipality_year_1983_2017_expanded.dta", clear
	
	merge m:1 codice_comune_new using "data/matched_ids_only_matched_wide_muni${d}_vJ2021.dta"
	assert _merge!=2
	* keep only matched units
	keep if _merge==3
	drop _merge

	
	drop cell
	reshape long cell strata, i(codice_comune_new anno) j(counter_fake)

	drop if strata==.
	
	egen codice_comune_final=group(strata codice_comune_new)
	drop codice_comune_new
	rename codice_comune codice_comune_old
	rename codice_comune_num codice_comune_num_old
	
	xtset, clear
	xtset codice_comune_final anno
	
	* Checks
	bys codice_comune_final: egen dd=total(d0)
	assert dd==1 | dd==0
	assert dd==treated
	drop dd
	
	bys strata: egen anno_shock_strata=mean(anno_shock)
	
	* I define the event time for the matched units as well
	bys strata anno: egen d0_temp=mean(d0)
	bys strata: egen bb=sum(d0_temp)
	assert bb==2
	drop bb
	drop d0
	rename d0_temp d0
	
	replace d0=0 if d0==.
	xtset
	* Generate leads and lags of d0
	foreach num of numlist 1/34 {
		gen dm`num'=F`num'.d0
		replace dm`num'=0 if dm`num'==.
		gen dp`num'=L`num'.d0
		replace dp`num'=0 if dp`num'==.
	}
	
	egen a=rowtotal(d0 dm1 dp1 dm2 dp2 dm3 dp3 dm4 dp4 dm5 dp5 dm6 dp6 dm7 dp7 dm8 dp8 dm9 dp9 dm10 dp10 dm11 dp11 dm12 dp12 dm13 dp13 dm14 dp14 dm15 dp15 dm16 dp16 dm17 dp17 dm18 dp18 dm19 dp19 dm20 dp20 dm21 dp21 dm22 dp22 dm23 dp23 dm24 dp24 dm25 dp25 dm26 dp26 dm27 dp27 dm28 dp28 dm29 dp29 dm30 dp30 dm31 dp31 dm32 dp32 dm33 dp33 dm34 dp34 )
	assert a==1
	drop a
	
	compress
	save "data/dataset_base_all_shocks_only_matched_muni${d}_vJ2021.dta", replace	
	
end

*------------------------------------------------------------------------------*
*			Matached Dataset for Municipalities - Political variables (small set) -- UniME
*------------------------------------------------------------------------------*

capture program drop matched_muni_polvar_u 
program define matched_muni_polvar_u
	syntax, same_region(integer)
	

	if `same_region'!=1 & `same_region'!=0 {
		ERROR IN REGION
	}
	
	/*
	This program creates the matched sample and it is made up of the 
		following sections
		1) DEFINE GLOBALS
		2) PREP INTERMEDIATE DATA
		3) PERFORM THE MATCHING 
		4) BUILD THE THE MATCHED SAMPLE
	*/

	*								1) DEFINE GLOBALS
	
	* This is the set of covariates I am matching over	
	global covariates_matching "ldip_m1 ldip_m2 pop_1991 lwage_m1 fr_az_1d_at_1 fr_az_1d_at_2 fr_az_1d_at_3 fr_az_1d_at_4 fr_az_1d_at_5 fr_az_1d_at_6 fr_az_1d_at_7 fr_az_1d_at_8 fr_az_1d_at_9 fr_az_1d_at_10 turnout1 i.mafia_unime spectrum_cont"
	
	
	* Desinenze for naming files correctly
	if `same_region'==1 {
		global d ""
	
	}
	
	if `same_region'==0 {
		global d "_otherregion"
	
	}
	
	*						2) PREP INTERMEDIATE DATA
	use "E:\VisitInps1\afenizia\Importazioni\governi_elezioni_1986_2020_expanded.dta", clear
	drop if cod_catastale_comune==""
	xtset cod_catastale_comune_num anno
	rename cod_catastale_comune codice_comune
	drop counter*

	compress
	save "data/governi_elezioni_1986_2020_expanded_fixed.dta", replace

	* This file contains MI rate for all provinces
	keep sigla_provincia MI_rate
	duplicates drop
	rename sigla_provincia provincia_sede
	rename MI_rate MI_rate_v2
	save "data/MI_rate_province.dta", replace
	
	* This files contains the Accardo mafia indicator
	use "E:\VisitInps1\afenizia\Importazioni\tabella_mafia_merged.dta", clear
	rename Codicecatastaleattualedelcom codice_comune
	keep codice_comune mafia_unime mafia_cgc 
	keep if mafia_cgc==1 | mafia_unime==1
	duplicates drop
	compress
	save "data/Accardo_muni.dta", replace
	
	
	* 						3) PERFORM THE MATCHING
	use "data/municipality_year_1983_2017_expanded.dta", clear 
	
	* Merge dataset containing political variables
	drop if codice_comune==""
	merge m:1 codice_comune anno using "data/governi_elezioni_1986_2020_expanded_fixed.dta"

	drop if _merge==2
	drop _merge

	merge m:1 provincia_sede using "data/MI_rate_province.dta", gen(m1)
	assert m1!=1 
	drop if m1==2
	drop m1
	
	merge m:1 codice_comune using "data/MI_muni.dta", gen(m2) keepusing(mafia_index_dugato)
	assert m2!=1
	drop if m2==2
	drop m2
	
	merge m:1 codice_comune using "data/Accardo_muni.dta", gen(m3) 
	drop if m3==2 
	drop m3
	
	replace MI_rate=MI_rate_v2 if MI_rate==. // assign MI_rate of the province to observations that do not get merged with the file for matching

	assert MI_rate!=.
	drop MI_rate_v2
	
	xtile qMI_rate=MI_rate, n(2)
	xtile qturnout1=turnout1 , n(3)
	replace qturnout1=999 if qturnout1==. // missing category
	assert qturnout1!=. 
	tab qturnout1, gen(d_turn)
	bys regione anno: egen turnout1_mean=mean(turnout1)
	replace turnout1=turnout1_mean if turnout1==.
	
	
	replace spectrum=8 if spectrum==. // missing category
	assert spectrum!=.
	
	gen spectrum_agg=1 if spectrum==1 | spectrum==2
	replace spectrum_agg=2 if spectrum==3
	replace spectrum_agg=3 if spectrum==4 | spectrum==5
	replace spectrum_agg=4 if spectrum==6
	replace spectrum_agg=5 if spectrum==8
	
	gen spectrum_cont=-1 if spectrum_agg==1
	replace spectrum_cont=1 if spectrum_agg==3
	replace spectrum_cont=0 if spectrum_cont==.
	
	gen high_mafia=(mafia_index_dugato>27)
	
	replace mafia_unime=0 if mafia_unime==.
	replace mafia_cgc=0 if mafia_cgc==.
	gen mafia_acc=(mafia_unime==1 | mafia_cgc==1)
	
	* I drop the control muni that do not exist for the whole period
	gen k=1
	bys codice_comune_new: egen kk=total(k)
	drop if kk<35 & treated==0
	
	* Erase all files in the folder
	local files : dir "data/cell_muni" files "*.dta"
	foreach file in `files' {
		di "`file'"
		rm "data/cell_muni/`file'"	
	}

	levels cell, local(gr)
	foreach g of numlist 1 3/41 43/44 46/77 { 
 
		preserve
			*** Select the cell (combination of Region and year shock)
			di "Iteration `g'"
			gen temp_reg=regione if cell==`g'
			egen regione_bys=mean(temp_reg)
			
			gen temp_anno=anno_shock if cell==`g'
			egen anno_shock_full=mean(temp_anno)
			bys codice_comune_new: egen anno_shock_treated=mean(anno_shock)
			
			** Select on the region
			
			if `same_region'==1 {
				keep if regione==regione_bys
			}
			
			if `same_region'==0 {
				* I keep all the treated units in the cell plus all the control
				*	units which are located in a region other than the one that
				*	defines the cell
				drop if (regione==regione_bys & treated==0) | ///
					(regione!=regione_bys & treated==1)
			}
				
			* I am selecting municipalities who have been alive for at least 3 years ///
			*	before the dismissal. I also impose they have to be alive in
			*	the year of the dismissal.
			gen b=1 if anno==anno_shock_full
			xtset
			gen a=.
			replace a=1 if F1.b==1
			replace a=1 if F2.b==1
			replace a=1 if F3.b==1
			bys codice_comune_new: egen aa=total(a)
			assert aa<=3
			
			** Select on the year
			* I keep the T units and the NT in each cell which have been alive for at 
			*	least 3 years before the dismissal and in the year of the dismissal.
			xtset
			gen to_keep =1 if treated==1 & anno_shock_full==anno_shock_treated & aa==3
			replace to_keep=1 if treated==0 & aa==3
							
			keep if to_keep==1
			
			** it can happen that there are no treated units who have been alive
			*	for at least three years in a cell, hence I can not run the pscore
			count if treated==1
			di "Number of treated obs `r(N)'"
			
			if `r(N)'==0 {
				di "no treated units in this cell"
				clear
				set obs 1
				gen codice_comune_new=.
				gen n_temp=.
				gen note="No T units"
				compress
				save "data/cell_muni/cell_muni_`g'.dta", replace
			
			}
			
			else {
				di "ELSE 1"
				
				** it can happen that there is only one treated unit in a given cell. 
				*	In such a case I can not run the pscore. hence I save the identifier
				bys codice_comune_new: gen nvals= _n==1 if treated==1
				replace nvals= sum(nvals)
				replace nvals= nvals[_N]
				
				sum nvals
				di "`r(mean)'"
				
				if `r(mean)'==1 {
					di "Only one treated unit"
					keep codice_comune_new treated
					keep if treated==1
					duplicates drop
					gen n_temp=.
					gen note="Only 1 T unit"
					compress
					save "data/cell_muni/cell_muni_`g'.dta", replace
				}
				
				else  {
				di "ELSE 2"
				
				* Build a Cross Section
				xtset
				
				gen wage_m1=ret_comp if F1.b==1
				gen dip_m1=dip if F1.b==1
				gen wage_m2=L1.ret_comp if F1.b==1
				gen dip_m2=L1.dip if F1.b==1
				gen ret_av_m1=ret_av if F1.b==1
				gen ret_av_m2=L1.ret_av if F1.b==1
				gen res_m1=residenti if F1.b==1
				gen res_m2=L1.residenti if F1.b==1
				gen ldip_m1=ln(dip_m1)
				gen ldip_m2=ln(dip_m2)
				gen lwage_m1=ln(wage_m1)
				
				keep if F1.b==1
				
				xtile wage_m1_q=wage_m1, n(4)
				xtile dip_m1_q=dip_m1, n(4)
				
				gen fake_y=rnormal(0, 260)
				
				sort codice_comune_new anno
				set seed 1234
				
				psmatch2 treated $covariates_matching, ///
					outcome(fake_y) caliper(0.25) neig(1) common noreplacement
				
				gen n_temp=_id if treated==0
				replace n_temp=_n1 if treated==1
				gen c=1
				bys n_temp: egen cc=total(c)
				tab cc
				
				* I keep the treated and the matched units
				keep if treated==1 | cc>=2
				keep codice_comune_new n_temp treated _pscore _pdif
				
				compress
				save "data/cell_muni/cell_muni_`g'.dta", replace
				}
	
			}
				
		restore	
		
	}	
	
	*						4) BUILD THE THE MATCHED SAMPLE
	clear
	gen cell=.
	
	local files : dir "data/cell_muni" files "*.dta"
	foreach file in `files' {
		di "`file'"
		* Estract "cell" from file name
		local l=length(`"`file'"')-4-10
		*di `l'
		local g= substr(`"`file'"',11,`l')
		di `g'
		append using "data/cell_muni/cell_muni_`g'.dta"
		replace cell=`g' if cell==.
		
		
	}
	compress
	save "data/matched_ids_step1_muni${d}_accardo_v2.dta", replace
	
	
	egen strata=group(cell n_temp), missing
	
	gen a=1 
	bys strata: egen aa=total(a)
	bys strata: egen tr_mean=mean(treated)
	
	compress
	save "data/matched_ids_muni${d}_accardo_v2.dta", replace
	
	* N of cells for which the code run
	codebook cell
	* N cells with no T units
	cap count if note=="No T units" // this does not occurr in the Universe
	* N of treated firms with only
	cap count if note=="Only 1 T unit" // this does not occurr in the Universe
	* N of treated incumbent firms
	codebook codice_comune_new if treated==1
	* N of treated incumbent firms which have been matched
	codebook codice_comune_new if treated==1 & tr_mean!=1
	* N of treated incumbent firms which have not been matched
	codebook codice_comune_new if treated==1 & tr_mean==1
	* N of control incumbent firms which have been matched
	codebook codice_comune_new if treated==0
	
	sum _pdif, d
	
	drop _pscore _pdif
	
	** I want to keep only the units that are matched
	* Drop cells that do not have any T unit
	cap drop if note=="No T units"
	* Drop T units that are not matched
	drop if tr_mean==1
	
	cap drop note // this does not occur in the Universe
	drop a aa tr_mean n_temp
	compress 
	save "data/matched_ids_only_matched_muni${d}_accardo_v2.dta", replace
	
	*** Reshape wide
	bys codice_comune_new: gen counter_strata=_n
	bys codice_comune_new: egen n_strata=max(counter_strata)
	reshape wide cell strata, i(codice_comune_new) j(counter_strata)
	compress
	save "data/matched_ids_only_matched_wide_muni${d}_accardo_v2.dta", replace
	
	*** Save _pscore
	use "data/matched_ids_muni${d}_accardo_v2.dta", clear
	
	* I want to keep only the units that are matched
	* Drop cells that do not have any T unit
	cap drop if note=="No T units"
	* Drop T units that are not matched
	drop if tr_mean==1
	
	keep codice_comune_new strata _pscore
	compress
	save "data/pscore_muni${d}_accardo_v2.dta", replace
	
	*** Merge back to original data
	use  "data/municipality_year_1983_2017_expanded.dta", clear
	
	merge m:1 codice_comune_new using "data/matched_ids_only_matched_wide_muni${d}_accardo_v2.dta"
	assert _merge!=2
	* keep only matched units
	keep if _merge==3
	drop _merge

	
	drop cell
	reshape long cell strata, i(codice_comune_new anno) j(counter_fake)
	
	drop if strata==.
	
	* merge in pscore
	merge m:1 codice_comune_new strata using "data/pscore_muni${d}_accardo_v2.dta"
	assert _merge==3
	drop _merge
	
	egen codice_comune_final=group(strata codice_comune_new)
	drop codice_comune_new
	rename codice_comune codice_comune_old
	rename codice_comune_num codice_comune_num_old
	
	xtset, clear
	xtset codice_comune_final anno
	
	* Checks
	bys codice_comune_final: egen dd=total(d0)
	assert dd==1 | dd==0
	assert dd==treated
	drop dd
	
	bys strata: egen anno_shock_strata=mean(anno_shock)
	
	* I define the event time for the matched units as well
	bys strata anno: egen d0_temp=mean(d0)
	bys strata: egen bb=sum(d0_temp)
	assert bb==2
	drop bb
	drop d0
	rename d0_temp d0
	
	replace d0=0 if d0==.
	xtset
	* Generate leads and lags of d0
	foreach num of numlist 1/34 {
		gen dm`num'=F`num'.d0
		replace dm`num'=0 if dm`num'==.
		gen dp`num'=L`num'.d0
		replace dp`num'=0 if dp`num'==.
	}
	
	egen a=rowtotal(d0 dm1 dp1 dm2 dp2 dm3 dp3 dm4 dp4 dm5 dp5 dm6 dp6 dm7 dp7 dm8 dp8 dm9 dp9 dm10 dp10 dm11 dp11 dm12 dp12 dm13 dp13 dm14 dp14 dm15 dp15 dm16 dp16 dm17 dp17 dm18 dp18 dm19 dp19 dm20 dp20 dm21 dp21 dm22 dp22 dm23 dp23 dm24 dp24 dm25 dp25 dm26 dp26 dm27 dp27 dm28 dp28 dm29 dp29 dm30 dp30 dm31 dp31 dm32 dp32 dm33 dp33 dm34 dp34 )
	assert a==1
	drop a
	
	compress
	save "data/dataset_base_all_shocks_only_matched_muni${d}_accardo_v2.dta", replace	
		
end

*------------------------------------------------------------------------------*
*			Matached Dataset for Municipalities - Political variables (small set) -- Carabinieri
*------------------------------------------------------------------------------*

capture program drop matched_muni_polvar_ca 
program define matched_muni_polvar_ca
	syntax, same_region(integer)
	
	* ATTENZIONE I DATI SONO 1983-2015
	

	if `same_region'!=1 & `same_region'!=0 {
		ERROR IN REGION
	}
	
	/*
	This program creates the matched sample and it is made up of the 
		following sections
		1) DEFINE GLOBALS
		2) PREP INTERMEDIATE DATA
		3) PERFORM THE MATCHING 
		4) BUILD THE THE MATCHED SAMPLE
	*/

	*								1) DEFINE GLOBALS
	
	* This is the set of covariates I am matching over	
	global covariates_matching "ldip_m1 ldip_m2 pop_1991 lwage_m1 fr_az_1d_at_1 fr_az_1d_at_2 fr_az_1d_at_3 fr_az_1d_at_4 fr_az_1d_at_5 fr_az_1d_at_6 fr_az_1d_at_7 fr_az_1d_at_8 fr_az_1d_at_9 fr_az_1d_at_10 turnout1 i.mafia_cgc spectrum_cont"
	
	
	* Desinenze for naming files correctly
	if `same_region'==1 {
		global d ""
	
	}
	
	if `same_region'==0 {
		global d "_otherregion"
	
	}
	
	*							2) PREP INTERMEDIATE DATA
	use "E:\VisitInps1\afenizia\Importazioni\governi_elezioni_1986_2020_expanded.dta", clear
	drop if cod_catastale_comune==""
	xtset cod_catastale_comune_num anno
	rename cod_catastale_comune codice_comune
	drop counter*

	compress
	save "data/governi_elezioni_1986_2020_expanded_fixed.dta", replace

	* This file contains MI rate for all provinces
	keep sigla_provincia MI_rate
	duplicates drop
	rename sigla_provincia provincia_sede
	rename MI_rate MI_rate_v2
	save "data/MI_rate_province.dta", replace
	
	* This files contains the Accardo mafia indicator
	use "E:\VisitInps1\afenizia\Importazioni\tabella_mafia_merged.dta", clear
	rename Codicecatastaleattualedelcom codice_comune
	keep codice_comune mafia_unime mafia_cgc 
	keep if mafia_cgc==1 | mafia_unime==1
	duplicates drop
	compress
	save "data/Accardo_muni.dta", replace
	
	
	*						3) PERFORM THE MATCHING 
	use "data/municipality_year_1983_2017_expanded.dta", clear // 
	
	* Merge dataset containing political variables
	drop if codice_comune==""
	merge m:1 codice_comune anno using "data/governi_elezioni_1986_2020_expanded_fixed.dta"

	drop if _merge==2
	drop _merge

	merge m:1 provincia_sede using "data/MI_rate_province.dta", gen(m1)
	assert m1!=1 
	drop if m1==2
	drop m1
	
	merge m:1 codice_comune using "data/MI_muni.dta", gen(m2) keepusing(mafia_index_dugato)
	assert m2!=1
	drop if m2==2
	drop m2
	
	merge m:1 codice_comune using "data/Accardo_muni.dta", gen(m3) 
	drop if m3==2 
	drop m3
	
	replace MI_rate=MI_rate_v2 if MI_rate==. // assign MI_rate of the province to observations that do not get merged with the file for matching

	assert MI_rate!=.
	drop MI_rate_v2
	
	xtile qMI_rate=MI_rate, n(2)
	xtile qturnout1=turnout1 , n(3)
	replace qturnout1=999 if qturnout1==. // missing category
	assert qturnout1!=. 
	tab qturnout1, gen(d_turn)
	bys regione anno: egen turnout1_mean=mean(turnout1)
	replace turnout1=turnout1_mean if turnout1==.
	
	
	replace spectrum=8 if spectrum==. // missing category
	assert spectrum!=.
	
	gen spectrum_agg=1 if spectrum==1 | spectrum==2
	replace spectrum_agg=2 if spectrum==3
	replace spectrum_agg=3 if spectrum==4 | spectrum==5
	replace spectrum_agg=4 if spectrum==6
	replace spectrum_agg=5 if spectrum==8
	
	gen spectrum_cont=-1 if spectrum_agg==1
	replace spectrum_cont=1 if spectrum_agg==3
	replace spectrum_cont=0 if spectrum_cont==.
	
	gen high_mafia=(mafia_index_dugato>27)
	
	replace mafia_unime=0 if mafia_unime==.
	replace mafia_cgc=0 if mafia_cgc==.
	gen mafia_acc=(mafia_unime==1 | mafia_cgc==1)
	
	* I drop the control muni that do not exist for the whole period
	gen k=1
	bys codice_comune_new: egen kk=total(k)
	drop if kk<35 & treated==0
	
	* Erase all files in the folder
	local files : dir "data/cell_muni" files "*.dta"
	foreach file in `files' {
		di "`file'"
		rm "data/cell_muni/`file'"	
	}

	levels cell, local(gr)
	*foreach g of local gr {
	foreach g of numlist 1/6 8/77 { // based on mafia_cgc
 
		preserve
			*** Select the cell (combination of Region and year shock)
			di "Iteration `g'"
			gen temp_reg=regione if cell==`g'
			egen regione_bys=mean(temp_reg)
			
			gen temp_anno=anno_shock if cell==`g'
			egen anno_shock_full=mean(temp_anno)
			bys codice_comune_new: egen anno_shock_treated=mean(anno_shock)
			
			** Select on the region
			
			if `same_region'==1 {
				keep if regione==regione_bys
			}
			
			if `same_region'==0 {
				* I keep all the treated units in the cell plus all the control
				*	units which are located in a region other than the one that
				*	defines the cell
				drop if (regione==regione_bys & treated==0) | ///
					(regione!=regione_bys & treated==1)
			}
				
			* I am selecting municipalities who have been alive for at least 3 years ///
			*	before the dismissal. I also impose they have to be alive in
			*	the year of the dismissal.
			gen b=1 if anno==anno_shock_full
			xtset
			gen a=.
			replace a=1 if F1.b==1
			replace a=1 if F2.b==1
			replace a=1 if F3.b==1
			bys codice_comune_new: egen aa=total(a)
			assert aa<=3
			
			** Select on the year
			* I keep the T units and the NT in each cell which have been alive for at 
			*	least 3 years before the dismissal and in the year of the dismissal.
			xtset
			gen to_keep =1 if treated==1 & anno_shock_full==anno_shock_treated & aa==3
			replace to_keep=1 if treated==0 & aa==3
							
			keep if to_keep==1
			
			** it can happen that there are no treated units who have been alive
			*	for at least three years in a cell, hence I can not run the pscore
			count if treated==1
			di "Number of treated obs `r(N)'"
			
			if `r(N)'==0 {
				di "no treated units in this cell"
				clear
				set obs 1
				gen codice_comune_new=.
				gen n_temp=.
				gen note="No T units"
				compress
				save "data/cell_muni/cell_muni_`g'.dta", replace
			
			}
			
			else {
				di "ELSE 1"
				
				** it can happen that there is only one treated unit in a given cell. 
				*	In such a case I can not run the pscore. hence I save the identifier
				bys codice_comune_new: gen nvals= _n==1 if treated==1
				replace nvals= sum(nvals)
				replace nvals= nvals[_N]
				
				sum nvals
				di "`r(mean)'"
				
				if `r(mean)'==1 {
					di "Only one treated unit"
					keep codice_comune_new treated
					keep if treated==1
					duplicates drop
					gen n_temp=.
					gen note="Only 1 T unit"
					compress
					save "data/cell_muni/cell_muni_`g'.dta", replace
				}
				
				else  {
				di "ELSE 2"
				
				* Build a Cross Section
				xtset
				
				gen wage_m1=ret_comp if F1.b==1
				gen dip_m1=dip if F1.b==1
				gen wage_m2=L1.ret_comp if F1.b==1
				gen dip_m2=L1.dip if F1.b==1
				gen ret_av_m1=ret_av if F1.b==1
				gen ret_av_m2=L1.ret_av if F1.b==1
				gen res_m1=residenti if F1.b==1
				gen res_m2=L1.residenti if F1.b==1
				gen ldip_m1=ln(dip_m1)
				gen ldip_m2=ln(dip_m2)
				gen lwage_m1=ln(wage_m1)
				
				keep if F1.b==1
				
				xtile wage_m1_q=wage_m1, n(4)
				xtile dip_m1_q=dip_m1, n(4)
				
				gen fake_y=rnormal(0, 260)
				
				sort codice_comune_new anno
				set seed 1234
				
				psmatch2 treated $covariates_matching, ///
					outcome(fake_y) caliper(0.25) neig(1) common noreplacement
				
				gen n_temp=_id if treated==0
				replace n_temp=_n1 if treated==1
				gen c=1
				bys n_temp: egen cc=total(c)
				tab cc
				
				* I keep the treated and the matched units
				keep if treated==1 | cc>=2
				keep codice_comune_new n_temp treated _pscore _pdif
				
				compress
				save "data/cell_muni/cell_muni_`g'.dta", replace
				}
	
			}
				
		restore	
		
	}	
	
	*					4) BUILD THE THE MATCHED SAMPLE
	clear
	gen cell=.
	
	local files : dir "data/cell_muni" files "*.dta"
	foreach file in `files' {
		di "`file'"
		* Estract "cell" from file name
		local l=length(`"`file'"')-4-10
		*di `l'
		local g= substr(`"`file'"',11,`l')
		di `g'
		append using "data/cell_muni/cell_muni_`g'.dta"
		replace cell=`g' if cell==.
		
		
	}
	compress
	save "data/matched_ids_step1_muni${d}_accardo_v3.dta", replace
	
	
	egen strata=group(cell n_temp), missing
	
	gen a=1 
	bys strata: egen aa=total(a)
	bys strata: egen tr_mean=mean(treated)
	
	compress
	save "data/matched_ids_muni${d}_accardo_v3.dta", replace
	
	* N of cells for which the code run
	codebook cell
	* N cells with no T units
	cap count if note=="No T units" // this does not occurr in the Universe
	* N of treated firms with only
	cap count if note=="Only 1 T unit" // this does not occurr in the Universe
	* N of treated incumbent firms
	codebook codice_comune_new if treated==1
	* N of treated incumbent firms which have been matched
	codebook codice_comune_new if treated==1 & tr_mean!=1
	* N of treated incumbent firms which have not been matched
	codebook codice_comune_new if treated==1 & tr_mean==1
	* N of control incumbent firms which have been matched
	codebook codice_comune_new if treated==0
	
	sum _pdif, d
	
	drop _pscore _pdif
	
	** I want to keep only the units that are matched
	* Drop cells that do not have any T unit
	cap drop if note=="No T units"
	* Drop T units that are not matched
	drop if tr_mean==1
	
	cap drop note // this does not occur in the Universe
	drop a aa tr_mean n_temp
	compress 
	save "data/matched_ids_only_matched_muni${d}_accardo_v3.dta", replace
	
	*** Reshape wide
	bys codice_comune_new: gen counter_strata=_n
	bys codice_comune_new: egen n_strata=max(counter_strata)
	reshape wide cell strata, i(codice_comune_new) j(counter_strata)
	compress
	save "data/matched_ids_only_matched_wide_muni${d}_accardo_v3.dta", replace
	
	*** Save _pscore
	use "data/matched_ids_muni${d}_accardo_v3.dta", clear
	
	* I want to keep only the units that are matched
	* Drop cells that do not have any T unit
	cap drop if note=="No T units"
	* Drop T units that are not matched
	drop if tr_mean==1
	
	keep codice_comune_new strata _pscore
	compress
	save "data/pscore_muni${d}_accardo_v3.dta", replace
	
	*** Merge back to original data
	use  "data/municipality_year_1983_2017_expanded.dta", clear
	
	merge m:1 codice_comune_new using "data/matched_ids_only_matched_wide_muni${d}_accardo_v3.dta"
	assert _merge!=2
	* keep only matched units
	keep if _merge==3
	drop _merge

	
	drop cell
	reshape long cell strata, i(codice_comune_new anno) j(counter_fake)
	
	drop if strata==.
	
	* merge in pscore
	merge m:1 codice_comune_new strata using "data/pscore_muni${d}_accardo_v3.dta"
	assert _merge==3
	drop _merge
	
	egen codice_comune_final=group(strata codice_comune_new)
	drop codice_comune_new
	rename codice_comune codice_comune_old
	rename codice_comune_num codice_comune_num_old
	
	xtset, clear
	xtset codice_comune_final anno
	
	* Checks
	bys codice_comune_final: egen dd=total(d0)
	assert dd==1 | dd==0
	assert dd==treated
	drop dd
	
	bys strata: egen anno_shock_strata=mean(anno_shock)
	
	* I define the event time for the matched units as well
	bys strata anno: egen d0_temp=mean(d0)
	bys strata: egen bb=sum(d0_temp)
	assert bb==2
	drop bb
	drop d0
	rename d0_temp d0
	
	replace d0=0 if d0==.
	xtset
	* Generate leads and lags of d0
	foreach num of numlist 1/34 {
		gen dm`num'=F`num'.d0
		replace dm`num'=0 if dm`num'==.
		gen dp`num'=L`num'.d0
		replace dp`num'=0 if dp`num'==.
	}
	
	egen a=rowtotal(d0 dm1 dp1 dm2 dp2 dm3 dp3 dm4 dp4 dm5 dp5 dm6 dp6 dm7 dp7 dm8 dp8 dm9 dp9 dm10 dp10 dm11 dp11 dm12 dp12 dm13 dp13 dm14 dp14 dm15 dp15 dm16 dp16 dm17 dp17 dm18 dp18 dm19 dp19 dm20 dp20 dm21 dp21 dm22 dp22 dm23 dp23 dm24 dp24 dm25 dp25 dm26 dp26 dm27 dp27 dm28 dp28 dm29 dp29 dm30 dp30 dm31 dp31 dm32 dp32 dm33 dp33 dm34 dp34 )
	assert a==1
	drop a
	
	compress
	save "data/dataset_base_all_shocks_only_matched_muni${d}_accardo_v3.dta", replace	
	
end

*------------------------------------------------------------------------------*
*			Matached Dataset for Municipalities -- Exclude Muni in a radium of X km from treated
*------------------------------------------------------------------------------*

capture program drop matched_muni_dropkm 
program define matched_muni_dropkm
	syntax, same_region(integer) km(integer)
	
	
	if `same_region'!=1 & `same_region'!=0 {
		ERROR IN REGION
	}
	
	*						1) DEFINE GLOBALS
	* List of variables used in the matching algorithm
	global covariates_matching "ldip_m1 ldip_m2 pop_1991 lwage_m1 fr_az_1d_at_1 fr_az_1d_at_2 fr_az_1d_at_3 fr_az_1d_at_4 fr_az_1d_at_5 fr_az_1d_at_6 fr_az_1d_at_7 fr_az_1d_at_8 fr_az_1d_at_9 fr_az_1d_at_10"
	
	* Desinenze for naming files correctly
	if `same_region'==1 {
		global d "_r`km'"
	
	}
	
	if `same_region'==0 {
		global d "_otherregion_r`km'"
	
	}

	*** Generate list of muni within X km of treated
	use "data\SPILLOVER_neighbors_within_radius_100_jan2017.dta", clear
	
	sum distance
	di "`km'"
	keep if distance<=`km'
	sum distance
	
	keep cod_cat_controllo
	rename cod_cat_controllo codice_comune
	duplicates drop
	
	compress
	save "data/list_muni_radius`km'.dta", replace	
	
	*					2) PERFORM THE MATCHING 
	use "data/municipality_year_1983_2017_expanded.dta", clear 
	
	* I drop the control muni that do not exist for the whole period
	gen k=1
	bys codice_comune_new: egen kk=total(k)
	drop if kk<35 & treated==0
	
	* drop the muni in a radius of X km
	merge m:1 codice_comune using "data/list_muni_radius`km'.dta", gen(m1)
	drop if m1==3 | m1 ==2
	drop m1
	
	* Erase all files in the folder
	local files : dir "data/cell_muni" files "*.dta"
	foreach file in `files' {
		di "`file'"
		rm "data/cell_muni/`file'"	
	}

	levels cell, local(gr)
	foreach g of local gr {
		preserve
			*** Select the cell (combination of Region and year shock)
			di "Iteration `g'"
			gen temp_reg=regione if cell==`g'
			egen regione_bys=mean(temp_reg)
			
			gen temp_anno=anno_shock if cell==`g'
			egen anno_shock_full=mean(temp_anno)
			bys codice_comune_new: egen anno_shock_treated=mean(anno_shock)
			
			** Select on the region
			
			if `same_region'==1 {
				keep if regione==regione_bys
			}
			
			if `same_region'==0 {
				* I keep all the treated units in the cell plus all the control
				*	units which are located in a region other than the one that
				*	defines the cell
				drop if (regione==regione_bys & treated==0) | ///
					(regione!=regione_bys & treated==1)
			}
				
			* I am selecting municipalities who have been alive for at least 3 years ///
			*	before the dismissal. I also impose they have to be alive in
			*	the year of the dismissal.
			gen b=1 if anno==anno_shock_full
			xtset
			gen a=.
			replace a=1 if F1.b==1
			replace a=1 if F2.b==1
			replace a=1 if F3.b==1
			bys codice_comune_new: egen aa=total(a)
			assert aa<=3
			
			** Select on the year
			* I keep the T units and the NT in each cell which have been alive for at 
			*	least 3 years before the dismissal and in the year of the dismissal.
			xtset
			gen to_keep =1 if treated==1 & anno_shock_full==anno_shock_treated & aa==3
			replace to_keep=1 if treated==0 & aa==3
							
			keep if to_keep==1
			
			count if treated==1
			di "Number of treated obs `r(N)'"
			
			if `r(N)'==0 {
				di "no treated units in this cell"
				clear
				set obs 1
				gen codice_comune_new=.
				gen n_temp=.
				gen note="No T units"
				compress
				save "data/cell_muni/cell_muni_`g'.dta", replace
			
			}
			
			else {
				di "ELSE 1"
				
				bys codice_comune_new: gen nvals= _n==1 if treated==1
				replace nvals= sum(nvals)
				replace nvals= nvals[_N]
				
				sum nvals
				di "`r(mean)'"
				
				if `r(mean)'==1 {
					di "Only one treated unit"
					keep codice_comune_new treated
					keep if treated==1
					duplicates drop
					gen n_temp=.
					gen note="Only 1 T unit"
					compress
					save "data/cell_muni/cell_muni_`g'.dta", replace
				}
				
				else  {
				di "ELSE 2"
				
				xtset
				
				gen wage_m1=ret_comp if F1.b==1
				gen dip_m1=dip if F1.b==1
				gen wage_m2=L1.ret_comp if F1.b==1
				gen dip_m2=L1.dip if F1.b==1
				gen ret_av_m1=ret_av if F1.b==1
				gen ret_av_m2=L1.ret_av if F1.b==1
				gen res_m1=residenti if F1.b==1
				gen res_m2=L1.residenti if F1.b==1
				gen ldip_m1=ln(dip_m1)
				gen ldip_m2=ln(dip_m2)
				gen lwage_m1=ln(wage_m1)
				
				keep if F1.b==1
				
				xtile wage_m1_q=wage_m1, n(4)
				xtile dip_m1_q=dip_m1, n(4)
				
				gen fake_y=rnormal(0, 260)
				
				sort codice_comune_new anno
				set seed 1234
				
				psmatch2 treated $covariates_matching, ///
					outcome(fake_y) caliper(0.25) neig(1) common noreplacement
				
				gen n_temp=_id if treated==0
				replace n_temp=_n1 if treated==1
				gen c=1
				bys n_temp: egen cc=total(c)
				tab cc
				
				* I keep the treated and the matched units
				keep if treated==1 | cc>=2
				keep codice_comune_new n_temp treated _pscore _pdif
				
				compress
				save "data/cell_muni/cell_muni_`g'.dta", replace
				}
	
			}
				
		restore	
		
	}	
	
	* 					3) BUILD THE THE MATCHED SAMPLE
	
	clear
	gen cell=.
	
	local files : dir "data/cell_muni" files "*.dta"
	foreach file in `files' {
		di "`file'"
		* Estract "cell" from file name
		local l=length(`"`file'"')-4-10
		*di `l'
		local g= substr(`"`file'"',11,`l')
		di `g'
		append using "data/cell_muni/cell_muni_`g'.dta"
		replace cell=`g' if cell==.
		
		
	}
	compress
	save "data/matched_ids_step1_muni${d}.dta", replace
	
	
	egen strata=group(cell n_temp), missing
	
	gen a=1 
	bys strata: egen aa=total(a)
	bys strata: egen tr_mean=mean(treated)
	

	compress
	save "data/matched_ids_muni${d}.dta", replace
	
	* N of cells for which the code run
	codebook cell
	* N cells with no T units
	cap count if note=="No T units" // this does not occurr in the Universe
	* N of treated firms with only
	cap count if note=="Only 1 T unit" // this does not occurr in the Universe
	* N of treated incumbent firms
	codebook codice_comune_new if treated==1
	* N of treated incumbent firms which have been matched
	codebook codice_comune_new if treated==1 & tr_mean!=1
	* N of treated incumbent firms which have not been matched
	codebook codice_comune_new if treated==1 & tr_mean==1
	* N of control incumbent firms which have been matched
	codebook codice_comune_new if treated==0
	
	sum _pdif, d
	
	drop _pscore _pdif
	
	** I want to keep only the units that are matched
	* Drop cells that do not have any T unit
	cap drop if note=="No T units"
	* Drop T units that are not matched
	drop if tr_mean==1
	
	cap drop note // this does not occur in the Universe
	drop a aa tr_mean n_temp
	compress 
	save "data/matched_ids_only_matched_muni${d}.dta", replace
	
	*** Reshape wide
	bys codice_comune_new: gen counter_strata=_n
	bys codice_comune_new: egen n_strata=max(counter_strata)
	reshape wide cell strata, i(codice_comune_new) j(counter_strata)
	compress
	save "data/matched_ids_only_matched_wide_muni${d}.dta", replace
	
	*** Save _pscore
	use "data/matched_ids_muni${d}.dta", clear
	
	* I want to keep only the units that are matched
	* Drop cells that do not have any T unit
	cap drop if note=="No T units"
	* Drop T units that are not matched
	drop if tr_mean==1
	
	keep codice_comune_new strata _pscore
	compress
	save "data/pscore_muni${d}.dta", replace
	
	*** Merge back to original data
	use  "data/municipality_year_1983_2017_expanded.dta", clear
	
	merge m:1 codice_comune_new using "data/matched_ids_only_matched_wide_muni${d}.dta"
	assert _merge!=2
	* keep only matched units
	keep if _merge==3
	drop _merge

	
	drop cell
	reshape long cell strata, i(codice_comune_new anno) j(counter_fake)
	
	drop if strata==.
	
	* merge in pscore
	merge m:1 codice_comune_new strata using "data/pscore_muni${d}.dta"
	assert _merge==3
	drop _merge
	
	egen codice_comune_final=group(strata codice_comune_new)
	drop codice_comune_new
	rename codice_comune codice_comune_old
	rename codice_comune_num codice_comune_num_old
	
	xtset, clear
	xtset codice_comune_final anno
	
	* Checks
	bys codice_comune_final: egen dd=total(d0)
	assert dd==1 | dd==0
	assert dd==treated
	drop dd
	
	bys strata: egen anno_shock_strata=mean(anno_shock)
	
	* I define the event time for the matched units as well
	bys strata anno: egen d0_temp=mean(d0)
	bys strata: egen bb=sum(d0_temp)
	assert bb==2
	drop bb
	drop d0
	rename d0_temp d0
	
	replace d0=0 if d0==.
	xtset
	* Generate leads and lags of d0
	foreach num of numlist 1/34 {
		gen dm`num'=F`num'.d0
		replace dm`num'=0 if dm`num'==.
		gen dp`num'=L`num'.d0
		replace dp`num'=0 if dp`num'==.
	}
	
	egen a=rowtotal(d0 dm1 dp1 dm2 dp2 dm3 dp3 dm4 dp4 dm5 dp5 dm6 dp6 dm7 dp7 dm8 dp8 dm9 dp9 dm10 dp10 dm11 dp11 dm12 dp12 dm13 dp13 dm14 dp14 dm15 dp15 dm16 dp16 dm17 dp17 dm18 dp18 dm19 dp19 dm20 dp20 dm21 dp21 dm22 dp22 dm23 dp23 dm24 dp24 dm25 dp25 dm26 dp26 dm27 dp27 dm28 dp28 dm29 dp29 dm30 dp30 dm31 dp31 dm32 dp32 dm33 dp33 dm34 dp34 )
	assert a==1
	drop a
	
	compress
	save "data/dataset_base_all_shocks_only_matched_muni${d}.dta", replace	
end

*------------------------------------------------------------------------------*
*		Matached Dataset for Municipalities - Relaxing the out of region restriction (out of a 20 km radius)
*------------------------------------------------------------------------------*

capture program drop matched_muni_km_noreg 
program define matched_muni_km_noreg
	syntax, km(integer)
	
	/*
	This program creates the matched sample and it is made up of the 
		following sections
		1) DEFINE GLOBALS
		2) PREP INTERMEDIATE DATA
		3) PERFORM THE MATCHING 
		4) BUILD THE THE MATCHED SAMPLE
	*/
	
	* 							1) DEFINE GLOBALS
	* This is the set of covariates I am matching over
	global covariates_matching "ldip_m1 ldip_m2 pop_1991 lwage_m1 fr_az_1d_at_1 fr_az_1d_at_2 fr_az_1d_at_3 fr_az_1d_at_4 fr_az_1d_at_5 fr_az_1d_at_6 fr_az_1d_at_7 fr_az_1d_at_8 fr_az_1d_at_9 fr_az_1d_at_10"
	
	global d "_r`km'_noregion"
	
	
	
	*							2) PREP INTERMEDIATE DATA
	use "E:\VisitInps1\afenizia\Importazioni\SPILLOVER_neighbors_within_radius_100_jan2017.dta", clear
	
	sum distance
	di "`km'"
	keep if distance<=`km'
	sum distance
	
	keep cod_cat_controllo
	rename cod_cat_controllo codice_comune
	duplicates drop
	
	compress
	save "data/list_muni_radius`km'.dta", replace	
	
	
	* 							3) PERFORM THE MATCHING 
	use "data/municipality_year_1983_2017_expanded.dta", clear 
	
	* I drop the control muni that do not exist for the whole period
	gen k=1
	bys codice_comune_new: egen kk=total(k)
	drop if kk<35 & treated==0
	
	* drop the muni in a radius of X km
	merge m:1 codice_comune using "data/list_muni_radius`km'.dta", gen(m1)
	drop if m1==3 | m1 ==2
	drop m1
	
	* Erase all files in the folder
	local files : dir "data/cell_muni" files "*.dta"
	foreach file in `files' {
		di "`file'"
		rm "data/cell_muni/`file'"	
	}

	levels cell, local(gr)
	foreach g of local gr { 
		preserve
			*** Select the cell (combination of Region and year shock)
			di "Iteration `g'"
			gen temp_reg=regione if cell==`g'
			egen regione_bys=mean(temp_reg)
			
			gen temp_anno=anno_shock if cell==`g'
			egen anno_shock_full=mean(temp_anno)
			bys codice_comune_new: egen anno_shock_treated=mean(anno_shock)
			
			* drop the treated units in other regions
			drop if (regione!=regione_bys & treated==1)
				
			* I am selecting municipalities who have been alive for at least 3 years ///
			*	before the dismissal. I also impose they have to be alive in
			*	the year of the dismissal.
			gen b=1 if anno==anno_shock_full
			xtset
			gen a=.
			replace a=1 if F1.b==1
			replace a=1 if F2.b==1
			replace a=1 if F3.b==1
			bys codice_comune_new: egen aa=total(a)
			assert aa<=3
			
			** Select on the year
			* I keep the T units and the NT in each cell which have been alive for at 
			*	least 3 years before the dismissal and in the year of the dismissal.
			xtset
			gen to_keep =1 if treated==1 & anno_shock_full==anno_shock_treated & aa==3
			replace to_keep=1 if treated==0 & aa==3
							
			keep if to_keep==1
			
			** it can happen that there are no treated units who have been alive
			*	for at least three years in a cell, hence I can not run the pscore
			count if treated==1
			di "Number of treated obs `r(N)'"
			
			if `r(N)'==0 {
				di "no treated units in this cell"
				clear
				set obs 1
				gen codice_comune_new=.
				gen n_temp=.
				gen note="No T units"
				compress
				save "data/cell_muni/cell_muni_`g'.dta", replace
			
			}
			
			else {
				di "ELSE 1"
				
				** it can happen that there is only one treated unit in a given cell. 
				*	In such a case I can not run the pscore. hence I save the identifier
				bys codice_comune_new: gen nvals= _n==1 if treated==1
				replace nvals= sum(nvals)
				replace nvals= nvals[_N]
				
				sum nvals
				di "`r(mean)'"
				
				if `r(mean)'==1 {
					di "Only one treated unit"
					keep codice_comune_new treated
					keep if treated==1
					duplicates drop
					gen n_temp=.
					gen note="Only 1 T unit"
					compress
					save "data/cell_muni/cell_muni_`g'.dta", replace
				}
				
				else  {
				di "ELSE 2"
				
				* Build a Cross Section
				xtset
				
				gen wage_m1=ret_comp if F1.b==1
				gen dip_m1=dip if F1.b==1
				gen wage_m2=L1.ret_comp if F1.b==1
				gen dip_m2=L1.dip if F1.b==1
				gen ret_av_m1=ret_av if F1.b==1
				gen ret_av_m2=L1.ret_av if F1.b==1
				gen res_m1=residenti if F1.b==1
				gen res_m2=L1.residenti if F1.b==1
				gen ldip_m1=ln(dip_m1)
				gen ldip_m2=ln(dip_m2)
				gen lwage_m1=ln(wage_m1)
				
				keep if F1.b==1
				
				xtile wage_m1_q=wage_m1, n(4)
				xtile dip_m1_q=dip_m1, n(4)
				
				gen fake_y=rnormal(0, 260)
				
				sort codice_comune_new anno
				set seed 1234
				
				psmatch2 treated $covariates_matching, ///
					outcome(fake_y) caliper(0.25) neig(1) common noreplacement
				
				
				gen n_temp=_id if treated==0
				replace n_temp=_n1 if treated==1
				gen c=1
				bys n_temp: egen cc=total(c)
				tab cc
				
				* I keep the treated and the matched units
				keep if treated==1 | cc>=2
				keep codice_comune_new n_temp treated _pscore _pdif
				
				compress
				save "data/cell_muni/cell_muni_`g'.dta", replace
				}
	
			}
				
		restore	
		
	}	
	
	* 					4) BUILD THE THE MATCHED SAMPLE
	clear
	gen cell=.
	
	local files : dir "data/cell_muni" files "*.dta"
	foreach file in `files' {
		di "`file'"
		* Estract "cell" from file name
		local l=length(`"`file'"')-4-10
		*di `l'
		local g= substr(`"`file'"',11,`l')
		di `g'
		append using "data/cell_muni/cell_muni_`g'.dta"
		replace cell=`g' if cell==.
		
		
	}
	compress
	save "data/matched_ids_step1_muni${d}.dta", replace
	
	
	egen strata=group(cell n_temp), missing
	
	gen a=1 
	bys strata: egen aa=total(a)
	bys strata: egen tr_mean=mean(treated)
		
	compress
	save "data/matched_ids_muni${d}.dta", replace
	
	* N of cells for which the code run
	codebook cell
	* N cells with no T units
	cap count if note=="No T units" // this does not occurr in the Universe
	* N of treated firms with only
	cap count if note=="Only 1 T unit" // this does not occurr in the Universe
	* N of treated incumbent firms
	codebook codice_comune_new if treated==1
	* N of treated incumbent firms which have been matched
	codebook codice_comune_new if treated==1 & tr_mean!=1
	* N of treated incumbent firms which have not been matched
	codebook codice_comune_new if treated==1 & tr_mean==1
	* N of control incumbent firms which have been matched
	codebook codice_comune_new if treated==0
	
	sum _pdif, d
	
	drop _pscore _pdif
	
	** I want to keep only the units that are matched
	* Drop cells that do not have any T unit
	cap drop if note=="No T units"
	* Drop T units that are not matched
	drop if tr_mean==1
	
	cap drop note // this does not occur in the Universe
	drop a aa tr_mean n_temp
	compress 
	save "data/matched_ids_only_matched_muni${d}.dta", replace
	
	*** Reshape wide
	bys codice_comune_new: gen counter_strata=_n
	bys codice_comune_new: egen n_strata=max(counter_strata)
	reshape wide cell strata, i(codice_comune_new) j(counter_strata)
	compress
	save "data/matched_ids_only_matched_wide_muni${d}.dta", replace
	
	*** Save _pscore
	use "data/matched_ids_muni${d}.dta", clear
	
	* I want to keep only the units that are matched
	* Drop cells that do not have any T unit
	cap drop if note=="No T units"
	* Drop T units that are not matched
	drop if tr_mean==1
	
	keep codice_comune_new strata _pscore
	compress
	save "data/pscore_muni${d}.dta", replace
	
	*** Merge back to original data
	use  "data/municipality_year_1983_2017_expanded.dta", clear
	
	merge m:1 codice_comune_new using "data/matched_ids_only_matched_wide_muni${d}.dta"
	assert _merge!=2
	* keep only matched units
	keep if _merge==3
	drop _merge

	
	drop cell
	reshape long cell strata, i(codice_comune_new anno) j(counter_fake)
	
	drop if strata==.
	
	* merge in pscore
	merge m:1 codice_comune_new strata using "data/pscore_muni${d}.dta"
	assert _merge==3
	drop _merge
	
	egen codice_comune_final=group(strata codice_comune_new)
	drop codice_comune_new
	rename codice_comune codice_comune_old
	rename codice_comune_num codice_comune_num_old
	
	xtset, clear
	xtset codice_comune_final anno
	
	* Checks
	bys codice_comune_final: egen dd=total(d0)
	assert dd==1 | dd==0
	assert dd==treated
	drop dd
	
	bys strata: egen anno_shock_strata=mean(anno_shock)
	
	* I define the event time for the matched units as well
	bys strata anno: egen d0_temp=mean(d0)
	bys strata: egen bb=sum(d0_temp)
	assert bb==2
	drop bb
	drop d0
	rename d0_temp d0
	
	replace d0=0 if d0==.
	xtset
	* Generate leads and lags of d0
	foreach num of numlist 1/34 {
		gen dm`num'=F`num'.d0
		replace dm`num'=0 if dm`num'==.
		gen dp`num'=L`num'.d0
		replace dp`num'=0 if dp`num'==.
	}
	
	egen a=rowtotal(d0 dm1 dp1 dm2 dp2 dm3 dp3 dm4 dp4 dm5 dp5 dm6 dp6 dm7 dp7 dm8 dp8 dm9 dp9 dm10 dp10 dm11 dp11 dm12 dp12 dm13 dp13 dm14 dp14 dm15 dp15 dm16 dp16 dm17 dp17 dm18 dp18 dm19 dp19 dm20 dp20 dm21 dp21 dm22 dp22 dm23 dp23 dm24 dp24 dm25 dp25 dm26 dp26 dm27 dp27 dm28 dp28 dm29 dp29 dm30 dp30 dm31 dp31 dm32 dp32 dm33 dp33 dm34 dp34 )
	assert a==1
	drop a
	
	compress
	save "data/dataset_base_all_shocks_only_matched_muni${d}.dta", replace	

end

*------------------------------------------------------------------------------*
*		Matached Dataset for Municipalities - Spillovers
*------------------------------------------------------------------------------*

capture program drop matched_muni_spill 
program define matched_muni_spill
	syntax, same_region(integer) radius(integer)
	
	
	if `same_region'!=1 & `same_region'!=0 {
		ERROR IN REGION
	}
	
	/*
	This program creates the matched sample and it is made up of the 
		following sections
		1) DEFINE GLOBALS
		2) PREP INTERMEDIATE DATA
		3) PERFORM THE MATCHING 
		4) BUILD THE THE MATCHED SAMPLE
	*/
	
	*					1) DEFINE GLOBALS
	
	* This is the set of covariates I am matching over
	global covariates_matching "ldip_m1 ldip_m2 pop_1991 lwage_m1 fr_az_1d_at_1 fr_az_1d_at_2 fr_az_1d_at_3 fr_az_1d_at_4 fr_az_1d_at_5 fr_az_1d_at_6 fr_az_1d_at_7 fr_az_1d_at_8 fr_az_1d_at_9 fr_az_1d_at_10"
	
	* Desinenze for naming files correctly
	if `same_region'==1 {
		global d ""
		global r "_r`radius'"
	
	}
	
	if `same_region'==0 {
		global d "_otherregion"
		global r "_r`radius'"
	
	}
	
	
	*					2) PREP INTERMEDIATE DATA
	** Select municipalities based on radius
	use "data_import\SPILLOVER_neighbors_within_radius_100_jan2017.dta", clear
	keep cod_cat_controllo year_shock distance
	keep if distance<`radius'	
	collapse (min) distance_min=distance, by(cod_cat_controllo year_shock)
	
	compress
	save "data\neighbors.dta", replace
 	
	** Expand 
	use "data/municipality_year_1983_2017.dta", clear
	
	gen fr_az_1d_at_1=fr_az_at07_1 +fr_az_at07_2+fr_az_at07_3 +fr_az_at07_4+ ///
		fr_az_at07_5 +fr_az_at07_31+ fr_az_at07_32
	gen fr_az_1d_at_2=fr_az_at07_6 +fr_az_at07_7+ fr_az_at07_8 
	gen fr_az_1d_at_3= fr_az_at07_9 +fr_az_at07_10 +fr_az_at07_11 +fr_az_at07_12 
	gen fr_az_1d_at_4=fr_az_at07_13+ fr_az_at07_14+ fr_az_at07_15+ fr_az_at07_16 +fr_az_at07_17 
	gen fr_az_1d_at_5=fr_az_at07_18 +fr_az_at07_19 
	gen fr_az_1d_at_6=fr_az_at07_20+ fr_az_at07_21 
	gen fr_az_1d_at_7=fr_az_at07_22 +fr_az_at07_23 
	gen fr_az_1d_at_8=fr_az_at07_24 +fr_az_at07_25 +fr_az_at07_26 
	gen fr_az_1d_at_9=fr_az_at07_27 +fr_az_at07_28+ fr_az_at07_29 +fr_az_at07_30  
	gen fr_az_1d_at_10=fr_az_at07_33
	
	* Generate Average Wage
	gen ret_av=ret_comp/dip
	label var ret_av "Average Wage"
	
	* drop the treated muni
	drop if treated==1
	drop treated n_shocks d0*
	
	rename codice_comune cod_cat_controllo
	gen year_shock=anno
	merge 1:1 cod_cat_controllo year_shock using "data\neighbors.dta"
	drop if _merge==2
	
	gen d0=1 if _merge==3
	drop _merge
	
	rename cod_cat_controllo codice_comune
	bys codice_comune: egen treated=total(d0)
	tab treated
	replace treated=1 if treated >=1
	
	replace d0=. if d0==0
	
	bys codice_comune_num (anno): gen counter_shock=sum(d0)
	
	* Expand
	bys codice_comune_num: egen n_shocks_localita=total(d0)
	expand n_shocks_localita
	
	bys codice_comune_num anno: gen counter=_n
	
	gen d0_temp=d0 if counter==counter_shock
	replace d0_temp=d0 if counter==counter_shock
	replace d0_temp=d0 if counter==counter_shock
	
	* Egen new muni id (after the expand)
	egen codice_comune_new=group(codice_comune_num counter)
	
	xtset, clear
	xtset codice_comune_new anno
	
	drop d0
	rename d0_temp d0
	
	* Here I am generating the cells as a combination of regione and anno shock
	assert regione!=.
	gen anno_temp=anno if d0==1
	bys codice_comune_new: egen anno_shock=mean(anno_temp)
	
	drop anno_temp
	egen cell=group(regione anno_shock)
	compress
	save "data/municipality_year_1983_2017_expanded_neighbors.dta", replace


	*						3) PERFORM THE MATCHING
	use "data/municipality_year_1983_2017_expanded_neighbors.dta", clear
	
	* I drop the control muni that do not exist for the whole period
	gen k=1
	bys codice_comune_new: egen kk=total(k)
	drop if kk<35 & treated==0
	
	* Erase all files in the folder
	local files : dir "data/cell_muni" files "*.dta"
	foreach file in `files' {
		di "`file'"
		rm "data/cell_muni/`file'"	
	}

	levels cell, local(gr)
	foreach g of local gr {
		preserve
			*** Select the cell (combination of Region and year shock)
			di "Iteration `g'"
			gen temp_reg=regione if cell==`g'
			egen regione_bys=mean(temp_reg)
			
			gen temp_anno=anno_shock if cell==`g'
			egen anno_shock_full=mean(temp_anno)
			bys codice_comune_new: egen anno_shock_treated=mean(anno_shock)
			
			** Select on the region
			
			if `same_region'==1 {
				keep if regione==regione_bys
			}
			
			if `same_region'==0 {
				* I keep all the treated units in the cell plus all the control
				*	units which are located in a region other than the one that
				*	defines the cell
				drop if (regione==regione_bys & treated==0) | ///
					(regione!=regione_bys & treated==1)
			}
				
			* I am selecting municipalities who have been alive for at least 3 years ///
			*	before the dismissal. I also impose they have to be alive in
			*	the year of the dismissal.
			gen b=1 if anno==anno_shock_full
			xtset
			gen a=.
			replace a=1 if F1.b==1
			replace a=1 if F2.b==1
			replace a=1 if F3.b==1
			bys codice_comune_new: egen aa=total(a)
			assert aa<=3
			
			** Select on the year
			* I keep the T units and the NT in each cell which have been alive for at 
			*	least 3 years before the dismissal and in the year of the dismissal.
			xtset
			gen to_keep =1 if treated==1 & anno_shock_full==anno_shock_treated & aa==3
			replace to_keep=1 if treated==0 & aa==3
							
			keep if to_keep==1
			
			** it can happen that there are no treated units who have been alive
			*	for at least three years in a cell, hence I can not run the pscore
			count if treated==1
			di "Number of treated obs `r(N)'"
			
			if `r(N)'==0 {
				di "no treated units in this cell"
				clear
				set obs 1
				gen codice_comune_new=.
				gen n_temp=.
				gen note="No T units"
				compress
				save "data/cell_muni/cell_muni_`g'.dta", replace
			
			}
			
			else {
				di "ELSE 1"
				
				** it can happen that there is only one treated unit in a given cell. 
				*	In such a case I can not run the pscore. hence I save the identifier
				bys codice_comune_new: gen nvals= _n==1 if treated==1
				replace nvals= sum(nvals)
				replace nvals= nvals[_N]
				
				sum nvals
				di "`r(mean)'"
				
				if `r(mean)'==1 {
					di "Only one treated unit"
					keep codice_comune_new treated
					keep if treated==1
					duplicates drop
					gen n_temp=.
					gen note="Only 1 T unit"
					compress
					save "data/cell_muni/cell_muni_`g'.dta", replace
				}
				
				else  {
				di "ELSE 2"
				
				* Build a Cross Section
				xtset
				
				gen wage_m1=ret_comp if F1.b==1
				gen dip_m1=dip if F1.b==1
				gen wage_m2=L1.ret_comp if F1.b==1
				gen dip_m2=L1.dip if F1.b==1
				gen ret_av_m1=ret_av if F1.b==1
				gen ret_av_m2=L1.ret_av if F1.b==1
				gen res_m1=residenti if F1.b==1
				gen res_m2=L1.residenti if F1.b==1
				gen ldip_m1=ln(dip_m1)
				gen ldip_m2=ln(dip_m2)
				gen lwage_m1=ln(wage_m1)
				
				keep if F1.b==1
				
				xtile wage_m1_q=wage_m1, n(4)
				xtile dip_m1_q=dip_m1, n(4)
				
				gen fake_y=rnormal(0, 260)
				
				sort codice_comune_new anno
				set seed 1234
				psmatch2 treated $covariates_matching, ///
					outcome(fake_y) caliper(0.25) neig(1) common noreplacement
				
				gen n_temp=_id if treated==0
				replace n_temp=_n1 if treated==1
				gen c=1
				bys n_temp: egen cc=total(c)
				tab cc
				
				* I keep the treated and the matched units
				keep if treated==1 | cc>=2
				keep codice_comune_new n_temp treated _pscore _pdif
				
				compress
				save "data/cell_muni/cell_muni_`g'.dta", replace
				}
	
			}
				
		restore	
		
	}	
	
	
	*				4) BUILD THE THE MATCHED SAMPLE
	clear
	gen cell=.
	
	local files : dir "data/cell_muni" files "*.dta"
	foreach file in `files' {
		di "`file'"
		* Estract "cell" from file name
		local l=length(`"`file'"')-4-10
		*di `l'
		local g= substr(`"`file'"',11,`l')
		di `g'
		append using "data/cell_muni/cell_muni_`g'.dta"
		replace cell=`g' if cell==.
		
		
	}
	compress
	save "data/matched_ids_step1_muni${d}_spillover${r}.dta", replace
	
	
	egen strata=group(cell n_temp), missing
	
	gen a=1 
	bys strata: egen aa=total(a)
	bys strata: egen tr_mean=mean(treated)
	
	compress
	save "data/matched_ids_muni${d}_spillover${r}.dta", replace
	
	* N of cells for which the code run
	codebook cell
	* N cells with no T units
	cap count if note=="No T units" // this does not occurr in the Universe
	* N of treated firms with only
	cap count if note=="Only 1 T unit" // this does not occurr in the Universe
	* N of treated incumbent firms
	codebook codice_comune_new if treated==1
	* N of treated incumbent firms which have been matched
	codebook codice_comune_new if treated==1 & tr_mean!=1
	* N of treated incumbent firms which have not been matched
	codebook codice_comune_new if treated==1 & tr_mean==1
	* N of control incumbent firms which have been matched
	codebook codice_comune_new if treated==0
	
	sum _pdif, d
	
	drop _pscore _pdif
	
	** I want to keep only the units that are matched
	* Drop cells that do not have any T unit
	cap drop if note=="No T units"
	* Drop T units that are not matched
	drop if tr_mean==1
	
	cap drop note // this does not occur in the Universe
	drop a aa tr_mean n_temp
	compress 
	save "data/matched_ids_only_matched_muni${d}_spillover${r}.dta", replace
	
	*** Reshape wide
	bys codice_comune_new: gen counter_strata=_n
	bys codice_comune_new: egen n_strata=max(counter_strata)
	reshape wide cell strata, i(codice_comune_new) j(counter_strata)
	compress
	save "data/matched_ids_only_matched_wide_muni${d}_spillover${r}.dta", replace
	
	*** Save _pscore
	use "data/matched_ids_muni${d}_spillover${r}.dta", clear
	
	* I want to keep only the units that are matched
	* Drop cells that do not have any T unit
	cap drop if note=="No T units"
	* Drop T units that are not matched
	drop if tr_mean==1
	
	keep codice_comune_new strata _pscore
	compress
	save "data/pscore_muni${d}_spillover${r}.dta", replace
	
	*** Merge back to original data
	use  "data/municipality_year_1983_2017_expanded_neighbors.dta", clear
	
	merge m:1 codice_comune_new using "data/matched_ids_only_matched_wide_muni${d}_spillover${r}.dta"
	assert _merge!=2
	* keep only matched units
	keep if _merge==3
	drop _merge

	
	drop cell
	reshape long cell strata, i(codice_comune_new anno) j(counter_fake)

	drop if strata==.
	
	* merge in pscore
	merge m:1 codice_comune_new strata using "data/pscore_muni${d}_spillover${r}.dta"
	assert _merge==3
	drop _merge
	
	egen codice_comune_final=group(strata codice_comune_new)
	drop codice_comune_new
	rename codice_comune codice_comune_old
	rename codice_comune_num codice_comune_num_old
	
	xtset, clear
	xtset codice_comune_final anno
	
	* Checks
	bys codice_comune_final: egen dd=total(d0)
	assert dd==1 | dd==0
	assert dd==treated
	drop dd
	
	bys strata: egen anno_shock_strata=mean(anno_shock)
	
	* I define the event time for the matched units as well
	bys strata anno: egen d0_temp=mean(d0)
	bys strata: egen bb=sum(d0_temp)
	assert bb==2
	drop bb
	drop d0
	rename d0_temp d0
	
	replace d0=0 if d0==.
	xtset
	* Generate leads and lags of d0
	foreach num of numlist 1/34 {
		gen dm`num'=F`num'.d0
		replace dm`num'=0 if dm`num'==.
		gen dp`num'=L`num'.d0
		replace dp`num'=0 if dp`num'==.
	}
	
	egen a=rowtotal(d0 dm1 dp1 dm2 dp2 dm3 dp3 dm4 dp4 dm5 dp5 dm6 dp6 dm7 dp7 dm8 dp8 dm9 dp9 dm10 dp10 dm11 dp11 dm12 dp12 dm13 dp13 dm14 dp14 dm15 dp15 dm16 dp16 dm17 dp17 dm18 dp18 dm19 dp19 dm20 dp20 dm21 dp21 dm22 dp22 dm23 dp23 dm24 dp24 dm25 dp25 dm26 dp26 dm27 dp27 dm28 dp28 dm29 dp29 dm30 dp30 dm31 dp31 dm32 dp32 dm33 dp33 dm34 dp34 )
	assert a==1
	drop a
	
	replace dist =. if d0!=1
	bys strata: egen distance=mean(distance_min)
	assert distance_min== distance if d0==1 & treated==1
	drop distance_min
	
	compress
	save "data/dataset_base_all_shocks_only_matched_muni${d}_spillover${r}.dta", replace	
		
end

*------------------------------------------------------------------------------*
*		Matached Dataset for Municipalities - CCDs unrealated to Mafia Infiltration
*------------------------------------------------------------------------------*

capture program drop matched_muni_comm 
program define matched_muni_comm
	syntax, same_region(integer)
	
	
	if `same_region'!=1 & `same_region'!=0 {
		ERROR IN REGION
	}
	
	/*
	This program creates the matched sample and it is made up of the 
		following sections
		1) DEFINE GLOBALS
		2) PREP INTERMEDIATE DATA
		3) PERFORM THE MATCHING 
		4) BUILD THE THE MATCHED SAMPLE
	*/

	*						1) DEFINE GLOBALS
	
	* This is the set of covariates I am matching over
	global covariates_matching "ldip_m1 ldip_m2 pop_1991 lwage_m1 fr_az_1d_at_1 fr_az_1d_at_2 fr_az_1d_at_3 fr_az_1d_at_4 fr_az_1d_at_5 fr_az_1d_at_6 fr_az_1d_at_7 fr_az_1d_at_8 fr_az_1d_at_9 fr_az_1d_at_10"
	
	* Desinenze for naming files correctly
	if `same_region'==1 {
		global d ""
	
	}
	
	if `same_region'==0 {
		global d "_otherregion"
	
	}
	
	
	*						2) PREP INTERMEDIATE DATA
	
	* Import comuni commissariati
	use "data_import\Comuni_commissariati_jan2017.dta", clear
	keep Codicecatastaledelcomune
	duplicates drop

	compress
	save "data\list_comm_mafia.dta", replace
	
	* Import comuni commissariati for all reasons (including mafia)
	use "data_import\sc1990-2015_comm.dta", clear
	drop if Codicecatastaledelcomune==""
	drop _merge

	merge m:1 Codicecatastaledelcomune using "data\list_comm_mafia.dta", gen(_merge)
	drop if _merge==2 | _merge==3 // drop treated
	drop _merge 
	
	rename Codicecatastaledelcomune codice_comune
	rename year anno
	keep codice_comune anno
	duplicates drop
	
	compress
	save "data\comuni_comm.dta", replace
 	
	* Expand
	use "data/municipality_year_1983_2017.dta", clear
	
	gen fr_az_1d_at_1=fr_az_at07_1 +fr_az_at07_2+fr_az_at07_3 +fr_az_at07_4+ ///
		fr_az_at07_5 +fr_az_at07_31+ fr_az_at07_32
	gen fr_az_1d_at_2=fr_az_at07_6 +fr_az_at07_7+ fr_az_at07_8 
	gen fr_az_1d_at_3= fr_az_at07_9 +fr_az_at07_10 +fr_az_at07_11 +fr_az_at07_12 
	gen fr_az_1d_at_4=fr_az_at07_13+ fr_az_at07_14+ fr_az_at07_15+ fr_az_at07_16 +fr_az_at07_17 
	gen fr_az_1d_at_5=fr_az_at07_18 +fr_az_at07_19 
	gen fr_az_1d_at_6=fr_az_at07_20+ fr_az_at07_21 
	gen fr_az_1d_at_7=fr_az_at07_22 +fr_az_at07_23 
	gen fr_az_1d_at_8=fr_az_at07_24 +fr_az_at07_25 +fr_az_at07_26 
	gen fr_az_1d_at_9=fr_az_at07_27 +fr_az_at07_28+ fr_az_at07_29 +fr_az_at07_30  
	gen fr_az_1d_at_10=fr_az_at07_33
	
	* Generate Average Wage
	gen ret_av=ret_comp/dip
	label var ret_av "Average Wage"
	
	* drop the treated muni
	drop if treated==1
	drop treated n_shocks d0*
	
	merge 1:1 codice_comune anno using "data\comuni_comm.dta"
	drop if _merge==2
	
	gen d0=1 if _merge==3
	drop _merge
	
	bys codice_comune: egen treated=total(d0)
	tab treated
	replace treated=1 if treated >=1
	
	replace d0=. if d0==0
	
	bys codice_comune_num (anno): gen counter_shock=sum(d0)
	
	bys codice_comune_num: egen n_shocks_localita=total(d0)
	expand n_shocks_localita
	
	bys codice_comune_num anno: gen counter=_n
	
	gen d0_temp=d0 if counter==counter_shock
	replace d0_temp=d0 if counter==counter_shock
	replace d0_temp=d0 if counter==counter_shock
	
	* Egen new muni id (after the expand)
	egen codice_comune_new=group(codice_comune_num counter)
	
	xtset, clear
	xtset codice_comune_new anno
	
	drop d0
	rename d0_temp d0
	
	* Here I am generating the cells as a combination of regione and anno shock
	assert regione!=.
	gen anno_temp=anno if d0==1
	bys codice_comune_new: egen anno_shock=mean(anno_temp)
	
	drop anno_temp
	egen cell=group(regione anno_shock)
	compress
	save "data/municipality_year_1983_2017_expanded_comm.dta", replace


	*					3) PERFORM THE MATCHING
	use "data/municipality_year_1983_2017_expanded_comm.dta", clear
	
	* I drop the control muni that do not exist for the whole period
	gen k=1
	bys codice_comune_new: egen kk=total(k)
	drop if kk<35 & treated==0
	
	* Erase all files in the folder
	local files : dir "data/cell_muni" files "*.dta"
	foreach file in `files' {
		di "`file'"
		rm "data/cell_muni/`file'"	
	}

	levels cell, local(gr)
	foreach g of local gr {
		preserve
			*** Select the cell (combination of Region and year shock)
			di "Iteration `g'"
			gen temp_reg=regione if cell==`g'
			egen regione_bys=mean(temp_reg)
			
			gen temp_anno=anno_shock if cell==`g'
			egen anno_shock_full=mean(temp_anno)
			bys codice_comune_new: egen anno_shock_treated=mean(anno_shock)
			
			** Select on the region
			
			if `same_region'==1 {
				keep if regione==regione_bys
			}
			
			if `same_region'==0 {
				* I keep all the treated units in the cell plus all the control
				*	units which are located in a region other than the one that
				*	defines the cell
				drop if (regione==regione_bys & treated==0) | ///
					(regione!=regione_bys & treated==1)
			}
				
			* I am selecting municipalities who have been alive for at least 3 years ///
			*	before the dismissal. I also impose they have to be alive in
			*	the year of the dismissal.
			gen b=1 if anno==anno_shock_full
			xtset
			gen a=.
			replace a=1 if F1.b==1
			replace a=1 if F2.b==1
			replace a=1 if F3.b==1
			bys codice_comune_new: egen aa=total(a)
			assert aa<=3
			
			** Select on the year
			* I keep the T units and the NT in each cell which have been alive for at 
			*	least 3 years before the dismissal and in the year of the dismissal.
			xtset
			gen to_keep =1 if treated==1 & anno_shock_full==anno_shock_treated & aa==3
			replace to_keep=1 if treated==0 & aa==3
							
			keep if to_keep==1
			
			** it can happen that there are no treated units who have been alive
			*	for at least three years in a cell, hence I can not run the pscore
			count if treated==1
			di "Number of treated obs `r(N)'"
			
			if `r(N)'==0 {
				di "no treated units in this cell"
				clear
				set obs 1
				gen codice_comune_new=.
				gen n_temp=.
				gen note="No T units"
				compress
				save "data/cell_muni/cell_muni_`g'.dta", replace
			
			}
			
			else {
				di "ELSE 1"
				
				** it can happen that there is only one treated unit in a given cell. 
				*	In such a case I can not run the pscore. hence I save the identifier
				bys codice_comune_new: gen nvals= _n==1 if treated==1
				replace nvals= sum(nvals)
				replace nvals= nvals[_N]
				
				sum nvals
				di "`r(mean)'"
				
				if `r(mean)'==1 {
					di "Only one treated unit"
					keep codice_comune_new treated
					keep if treated==1
					duplicates drop
					gen n_temp=.
					gen note="Only 1 T unit"
					compress
					save "data/cell_muni/cell_muni_`g'.dta", replace
				}
				
				else  {
				di "ELSE 2"
				
				* Build a Cross Section
				xtset
				
				gen wage_m1=ret_comp if F1.b==1
				gen dip_m1=dip if F1.b==1
				gen wage_m2=L1.ret_comp if F1.b==1
				gen dip_m2=L1.dip if F1.b==1
				gen ret_av_m1=ret_av if F1.b==1
				gen ret_av_m2=L1.ret_av if F1.b==1
				gen res_m1=residenti if F1.b==1
				gen res_m2=L1.residenti if F1.b==1
				gen ldip_m1=ln(dip_m1)
				gen ldip_m2=ln(dip_m2)
				gen lwage_m1=ln(wage_m1)
				
				keep if F1.b==1
				
				xtile wage_m1_q=wage_m1, n(4)
				xtile dip_m1_q=dip_m1, n(4)
				
				gen fake_y=rnormal(0, 260)
				
				sort codice_comune_new anno
				set seed 1234
				
				psmatch2 treated $covariates_matching, ///
					outcome(fake_y) caliper(0.25) neig(1) common noreplacement
				
				gen n_temp=_id if treated==0
				replace n_temp=_n1 if treated==1
				gen c=1
				bys n_temp: egen cc=total(c)
				tab cc
				
				* I keep the treated and the matched units
				keep if treated==1 | cc>=2
				keep codice_comune_new n_temp treated _pscore _pdif
				
				compress
				save "data/cell_muni/cell_muni_`g'.dta", replace
				}
	
			}
				
		restore	
		
	}	
	
	* 					4) BUILD THE THE MATCHED SAMPLE
	clear
	gen cell=.
	
	local files : dir "data/cell_muni" files "*.dta"
	foreach file in `files' {
		di "`file'"
		* Estract "cell" from file name
		local l=length(`"`file'"')-4-10
		*di `l'
		local g= substr(`"`file'"',11,`l')
		di `g'
		append using "data/cell_muni/cell_muni_`g'.dta"
		replace cell=`g' if cell==.
		
		
	}
	compress
	save "data/matched_ids_step1_muni${d}_comm.dta", replace
	
	
	egen strata=group(cell n_temp), missing
	
	gen a=1 
	bys strata: egen aa=total(a)
	bys strata: egen tr_mean=mean(treated)
	
	compress
	save "data/matched_ids_muni${d}_comm.dta", replace
	
	* N of cells for which the code run
	codebook cell
	* N cells with no T units
	cap count if note=="No T units" // this does not occurr in the Universe
	* N of treated firms with only
	cap count if note=="Only 1 T unit" // this does not occurr in the Universe
	* N of treated incumbent firms
	codebook codice_comune_new if treated==1
	* N of treated incumbent firms which have been matched
	codebook codice_comune_new if treated==1 & tr_mean!=1
	* N of treated incumbent firms which have not been matched
	codebook codice_comune_new if treated==1 & tr_mean==1
	* N of control incumbent firms which have been matched
	codebook codice_comune_new if treated==0
	
	sum _pdif, d
	
	drop _pscore _pdif
	
	** I want to keep only the units that are matched
	* Drop cells that do not have any T unit
	cap drop if note=="No T units"
	* Drop T units that are not matched
	drop if tr_mean==1
	
	cap drop note // this does not occur in the Universe
	drop a aa tr_mean n_temp
	compress 
	save "data/matched_ids_only_matched_muni${d}_comm.dta", replace
	
	*** Reshape wide
	bys codice_comune_new: gen counter_strata=_n
	bys codice_comune_new: egen n_strata=max(counter_strata)
	reshape wide cell strata, i(codice_comune_new) j(counter_strata)
	compress
	save "data/matched_ids_only_matched_wide_muni${d}_comm.dta", replace
	
	*** Save _pscore
	use "data/matched_ids_muni${d}_comm.dta", clear
	
	* I want to keep only the units that are matched
	* Drop cells that do not have any T unit
	cap drop if note=="No T units"
	* Drop T units that are not matched
	drop if tr_mean==1
	
	keep codice_comune_new strata _pscore
	compress
	save "data/pscore_muni${d}_comm.dta", replace
	
	*** Merge back to original data
	use  "data/municipality_year_1983_2017_expanded_comm.dta", clear
	
	merge m:1 codice_comune_new using "data/matched_ids_only_matched_wide_muni${d}_comm.dta"
	assert _merge!=2
	* keep only matched units
	keep if _merge==3
	drop _merge

	
	drop cell
	reshape long cell strata, i(codice_comune_new anno) j(counter_fake)
	
	drop if strata==.
	
	* merge in pscore
	merge m:1 codice_comune_new strata using "data/pscore_muni${d}_comm.dta"
	assert _merge==3
	drop _merge
	
	egen codice_comune_final=group(strata codice_comune_new)
	drop codice_comune_new
	rename codice_comune codice_comune_old
	rename codice_comune_num codice_comune_num_old
	
	xtset, clear
	xtset codice_comune_final anno
	
	* Checks
	bys codice_comune_final: egen dd=total(d0)
	assert dd==1 | dd==0
	assert dd==treated
	drop dd
	
	bys strata: egen anno_shock_strata=mean(anno_shock)
	
	* I define the event time for the matched units as well
	bys strata anno: egen d0_temp=mean(d0)
	bys strata: egen bb=sum(d0_temp)
	assert bb==2
	drop bb
	drop d0
	rename d0_temp d0
	
	replace d0=0 if d0==.
	xtset
	* Generate leads and lags of d0
	foreach num of numlist 1/34 {
		gen dm`num'=F`num'.d0
		replace dm`num'=0 if dm`num'==.
		gen dp`num'=L`num'.d0
		replace dp`num'=0 if dp`num'==.
	}
	
	egen a=rowtotal(d0 dm1 dp1 dm2 dp2 dm3 dp3 dm4 dp4 dm5 dp5 dm6 dp6 dm7 dp7 dm8 dp8 dm9 dp9 dm10 dp10 dm11 dp11 dm12 dp12 dm13 dp13 dm14 dp14 dm15 dp15 dm16 dp16 dm17 dp17 dm18 dp18 dm19 dp19 dm20 dp20 dm21 dp21 dm22 dp22 dm23 dp23 dm24 dp24 dm25 dp25 dm26 dp26 dm27 dp27 dm28 dp28 dm29 dp29 dm30 dp30 dm31 dp31 dm32 dp32 dm33 dp33 dm34 dp34 )
	assert a==1
	drop a
	
	compress
	save "data/dataset_base_all_shocks_only_matched_muni${d}_comm.dta", replace	

end


********************************************************************************
*				RUN MAIN PROGRAM
********************************************************************************
main
exit
