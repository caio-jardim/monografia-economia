clear all
set seed 1234

********************************************************************************
*								MAIN PROGRAM
********************************************************************************

capture program drop main
program define main
	
	***** Build outcomes incumbent workers (baseline sample)
	build_inc
	
	***** Buid outcomes connected firms (baseline sample)
	build_app
	
	***** Buid additional outcomes
	build_add
	
end
	
********************************************************************************
*								SUB PROGRAMS
********************************************************************************

*------------------------------------------------------------------------------*
*			BUILD ADDITIONAL OUTCOMES INCUMBENT WORKERS (BASELINE SAMPLE)
*------------------------------------------------------------------------------*

capture program drop build_inc
program define build_inc
	
	*** 0) Build small datasets
	*** Generate list incumbent - codice_comune
	foreach num of numlist 1991/2016 {

		local num_m1=`num'-1
		use "data/dataset_base_all_shocks_only_matched_muni_otherregion.dta", clear
		keep if d0==1
		keep codice_comune_old anno
		rename anno year_shock
		rename codice_comune_old codice_comune
		
		gen year_shock_m1=year_shock-1
		rename year_shock_m1 anno
		keep if year_shock==`num'
		keep codice_comune anno year_shock
		duplicates drop
		compress
		save "data\list_comuni_year_shock_temp.dta", replace
		
		if `num'<=2005 {
			di "Pre 2005"
			use "data\visitinps_rapporti_lavoro_annuali_`num_m1'_corr.dta", clear
			
			tostring id_azienda, replace
			merge m:1 id_azienda using "data\visitinps_anagrafica_aziende.dta", keepusing(codice_comune)
			drop if _merge==2
			drop _merge
			keep id_lavoratore codice_comune
			duplicates drop
			merge m:1 codice_comune using "data\list_comuni_year_shock_temp.dta"
			keep if _merge==3
			drop _merge anno
			save "data\incumbent_list_cohort_`num'.dta", replace
		}
		
		if `num'>2005 {
			di "Post 2005"
			use "data\visitinps_rapporti_lavoro_annuali_`num_m1'.dta", clear
			rename comune_lavoro codice_comune
			keep id_lavoratore codice_comune
			duplicates drop
			merge m:1 codice_comune using "data\list_comuni_year_shock_temp.dta"
			keep if _merge==3
			drop _merge anno
			
			compress
			save "data\incumbent_list_cohort_`num'.dta", replace
		}
	}		

	*** 1) Build outcomes for incumbents as long as they stay in the municipality they were in at t-1. I build these outcomes separately for each cohort (I have one cohort for each year of dimissal)
	foreach year_shock of numlist 1991/2016 {
	
		* 1983 - 2004
		foreach num of numlist 1983/2004 {
			di "Anno: `num' - Year shock: `year_shock'"
			use "data\visitinps_rapporti_lavoro_annuali_`num'_corr.dta", clear
			gen anno=`num'
			
			merge m:1 id_azienda using "data\visitinps_anagrafica_aziende.dta", keepusing(codice_comune)
			drop if _merge==2
			drop _merge
				
			keep id_lavoratore codice_comune imponibile id_impresa anno id_azienda giorni_retribuiti
			destring imponibile, replace force
			destring giorni_retribuiti, replace force
			
			di "Anno: `num' - Year shock: `year_shock'"
			merge m:1 id_lavoratore codice_comune using "data\incumbent_list_cohort_`year_shock'.dta"
			keep if _merge==3
			count if _merge==3
			
			if `r(N)'==0 {
				di "Zero matches"
				set obs 1
				gen inc=.
			}
			if `r(N)'!=0 {
				di "Matches"
				bys id_lavoratore id_impresa: gen counter=_n
				gen inc=1 if counter==1
			}
			collapse (sum) inc ret_inc=imponibile giorni_retribuiti, by(id_lavoratore id_azienda codice_comune anno)
			gen wage_inc=ret_inc/giorni_retribuiti
			
			collapse (sum) inc ret_inc gg_inc=giorni_retribuiti (mean) wage_inc gg_av_inc=giorni_retribuiti, by(codice_comune anno)	
			gen ret_av_inc=ret_inc/inc
			compress
			save "data\incumbent_outcomes_`year_shock'cohort_anno`num'.dta", replace
			
		}
		
		* 2005 - 2020
		foreach num of numlist 2005/2020 {
			di "Anno: `num' - Year shock: `year_shock'"
			use "data\visitinps_rapporti_lavoro_annuali_`num'.dta", clear
			gen anno=`num'
			
			rename comune_lavoro codice_comune 
				
			keep id_lavoratore codice_comune imponibile id_impresa anno id_azienda giorni_retribuiti
			destring imponibile, replace force
			
			di "Anno: `num' - Year shock: `year_shock'"
			merge m:1 id_lavoratore codice_comune using "data\incumbent_list_cohort_`year_shock'.dta"
			keep if _merge==3
			count if _merge==3
			
			if `r(N)'==0 {
				di "Zero matches"
				set obs 1
				gen inc=.
			}
			
			if `r(N)'!=0 {
				di "Matches"
				bys id_lavoratore id_impresa: gen counter=_n
				gen inc=1 if counter==1
			}
			
			collapse (sum) inc ret_inc=imponibile giorni_retribuiti, by(id_lavoratore id_azienda codice_comune anno)
			gen wage_inc=ret_inc/giorni_retribuiti
			
			collapse (sum) inc ret_inc gg_inc=giorni_retribuiti (mean) wage_inc gg_av_inc=giorni_retribuiti, by(codice_comune anno)	
			gen ret_av_inc=ret_inc/inc
			
			compress
			save "data\incumbent_outcomes_`year_shock'cohort_anno`num'.dta", replace
			
		}
	}

	* Append
	clear
	gen anno=.
	gen year_shock=.
	foreach year_shock of numlist 1991/2016 {
		foreach num of numlist 1983/2020 {
		    append using "data\incumbent_outcomes_`year_shock'cohort_anno`num'.dta"
			replace anno=`num' if anno==.
			replace year_shock=`year_shock' if year_shock==.
		}
	}
	
	drop if codice_comune==""
	
	save "data\incumbent_outcomes_panel.dta", replace
	
	
	* Assemble
	use "data/dataset_base_all_shocks_only_matched_muni_otherregion.dta", clear
	keep if d0==1
	keep codice_comune_old anno codice_comune_final
	rename anno year_shock
	rename codice_comune_old codice_comune
	
	expand 38
	bys codice_comune_final year_shock: gen obs=_n
	gen anno=1982+obs
	drop obs
	
	merge m:1 codice_comune year_shock anno using  "data\incumbent_outcomes_panel.dta"
	assert _merge!=2
	drop _merge
	replace inc=0 if inc==.
	
	label var inc "N Incumbent Workers (in muni)"
	label var ret_inc "Wage Bill Incumbent Workers (in muni)"
	label var ret_av_inc "Av. Earnings Incumbent Workers (in muni)"
	label var wage_inc "Av. Daily Wage Incumbent Workers (in muni)"
	label var gg_av_inc "Av. Worked Days Incumbent Workers (in muni)"
	label var gg_inc "Worked Days Incumbent Workers (in muni)"
	
	compress
	save "data\inc_muni_otherregion.dta", replace
	
		*** 2) Build outcomes for incumbents as long as they stay in the admin data. I build these outcomes separately for each cohort (I have one cohort for each year of dimissal)
	foreach year_shock of numlist 1991/2016 {
	*
		use "data\incumbent_list_cohort_`year_shock'.dta", clear
		bys id_lavoratore (codice_comune): gen fake_time=_n
		reshape wide codice_comune, i(id_lavoratore) j(fake_time)
		keep id_lavoratore codice_comune*
		compress
		save "data\incumbent_list_cohort_`year_shock'_away.dta", replace
			
		* 1983 - 2004
		foreach num of numlist 1983/2004 {
			di "Anno: `num' - Year shock: `year_shock'"
			
			*
			use "data\visitinps_rapporti_lavoro_annuali_`num'_corr.dta", clear
				
			keep id_lavoratore imponibile id_impresa anno giorni_retribuiti
			destring imponibile, replace force
			destring giorni_retribuiti, replace force
			
			di "Anno: `num' - Year shock: `year_shock'"
			collapse (sum) imponibile giorni, by(id_lavoratore id_impresa)
			merge m:1 id_lavoratore using "data\incumbent_list_cohort_`year_shock'_away.dta"
			keep if _merge==3
			count if _merge==3
			
			if `r(N)'==0 {
				di "Zero matches"
				set obs 1
				gen inc_aw=.
			}
			if `r(N)'!=0 {
				di "Matches"
				
				reshape long codice_comune, i(id_lavoratore id_impresa) j(fake_time)	
				drop if codice_comune==""
				bys id_lavoratore id_impresa codice_comune: gen counter=_n
				gen inc_aw=1 if counter==1
			}
			
			gen anno=`num'
			gen wage_inc_aw=imponibile/giorni_retribuiti
			
			collapse (sum) inc_aw ret_inc_aw=imponibile gg_inc_aw=giorni_retribuiti (mean) wage_inc_aw gg_av_inc_aw=giorni_retribuiti, by(codice_comune anno)
			gen ret_av_inc_aw=ret_inc_aw/inc_aw
			compress
			save "data\incumbent_outcomes_`year_shock'cohort_anno_away`num'.dta", replace
			
		}
		
		* 2005 - 2020
		foreach num of numlist 2005/2020 {
			di "Anno: `num' - Year shock: `year_shock'"
			
			*
			use "data\visitinps_rapporti_lavoro_annuali_`num'.dta", clear
			
			rename comune_lavoro codice_comune 
				
			keep id_lavoratore codice_comune imponibile id_impresa anno giorni_retribuiti
			destring imponibile, replace force
			collapse (sum) imponibile giorni_retribuiti, by(id_lavoratore id_impresa)
			
			di "Anno: `num' - Year shock: `year_shock'"
			merge m:1 id_lavoratore using "data\incumbent_list_cohort_`year_shock'_away.dta"
			keep if _merge==3
			count if _merge==3
			
			if `r(N)'==0 {
				di "Zero matches"
				set obs 1
				gen inc_aw=.
			}
			if `r(N)'!=0 {
				di "Matches"
				reshape long codice_comune, i(id_lavoratore id_impresa) j(fake_time)	
				drop if codice_comune==""
				bys id_lavoratore id_impresa codice_comune: gen counter=_n
				gen inc_aw=1 if counter==1
			}
			
			gen anno=`num'
			gen wage_inc_aw=imponibile/giorni_retribuiti
			
			collapse (sum) inc_aw ret_inc_aw=imponibile gg_inc_aw=giorni_retribuiti (mean) wage_inc_aw gg_av_inc_aw=giorni_retribuiti, by(codice_comune anno)
			gen ret_av_inc_aw=ret_inc_aw/inc_aw
			compress
			save "data\incumbent_outcomes_`year_shock'cohort_anno_away`num'.dta", replace
			
		}
	}


	* Append
	clear
	gen anno=.
	gen year_shock=.
	foreach year_shock of numlist 1991/2016 {
		foreach num of numlist 1983/2020 {
		    append using "data\incumbent_outcomes_`year_shock'cohort_anno_away`num'.dta"
			replace anno=`num' if anno==.
			replace year_shock=`year_shock' if year_shock==.
		}
	}
	replace codice_comune=strtrim(codice_comune)
		drop if codice_comune==""
	
	save "data\incumbent_outcomes_panel_away.dta", replace
	
	use "data/dataset_base_all_shocks_only_matched_muni_otherregion.dta", clear
	keep if d0==1
	keep codice_comune_old anno codice_comune_final
	rename anno year_shock
	rename codice_comune_old codice_comune
	
	expand 38
	bys codice_comune_final year_shock: gen obs=_n
	gen anno=1982+obs
	drop obs
	
	merge m:1 codice_comune year_shock anno using  "data\incumbent_outcomes_panel_away.dta"
	assert _merge!=2
	drop _merge
	replace inc=0 if inc==.
	
	label var inc_aw "N Incumbent Workers (away)"
	label var ret_inc_aw "Wage Bill Incumbent Workers (away)"
	label var ret_av_inc_aw "Av. Earnings Incumbent Workers (away)"
	label var wage_inc_aw "Daily Wage Incumbent Workers (away)"
	label var gg_av_inc_aw "Av. Worked Days Incumbent Workers (away)"
	label var gg_inc_aw "Worked Days Incumbent Workers (away)"
	
	compress
	save "data\inc_muni_otherregion_away.dta", replace

	
	
	*** 3) Build outcomes for incumbents who work in the formal sector in the year prior to the shock and then are in the admin data for the next 10 years as long as they stay in the admin data. I build these outcomes separately for each cohort (I have one cohort for each year of dimissal)
	
	foreach year_shock of numlist 1991/2007 {
		
		global inizio=`year_shock'
		global fine=`year_shock'+9
		foreach num of numlist $inizio/$fine {
		di "`num'"
		
			if `num'<2005{
				di "Pre 2005: anno `num'"
				use "data\visitinps_rapporti_lavoro_annuali_`num'_corr.dta", clear
				merge m:1 id_lavoratore using "data\incumbent_list_cohort_`year_shock'_away.dta"
				keep if _merge==3
				keep id_lavoratore
				duplicates drop
				
				compress
				save "data\incumbent_list_temp_`year_shock'cohort_anno_away`num'.dta", replace
			}
			
			if `num'>=2005{
				di "Post 2005: anno `num'"
				use "data\visitinps_rapporti_lavoro_annuali_`num'.dta", clear
				merge m:1 id_lavoratore using "data\incumbent_list_cohort_`year_shock'_away.dta"
				keep if _merge==3
				keep id_lavoratore
				duplicates drop
				
				compress
				save "data\incumbent_list_temp_`year_shock'cohort_anno_away`num'.dta", replace
			}
		}		
	}

	** Append all years and look for incumbents who are always present
	foreach year_shock of numlist 1991/2007 {
		
		clear
		global inizio=`year_shock'
		global fine=`year_shock'+9
		foreach num of numlist $inizio/$fine {
		append using "data\incumbent_list_temp_`year_shock'cohort_anno_away`num'.dta", 
		}		
		gen a=1
		bys id_lavoratore: egen aa=total(a)
		keep if aa==10
		drop aa a
		duplicates drop 
		
		merge 1:1 id_lavoratore using "data\incumbent_list_cohort_`year_shock'_away.dta"
		assert _merge!=1
		keep if _merge==3
		drop _merge
		
		compress 
		save "data\incumbent_list_strict_cohort_`year_shock'_away.dta", replace
	}

	* Build outcomes
	foreach year_shock of numlist 1991/2016 {
			
	* 1983 - 2004
	foreach num of numlist 1983/2004 {
		di "Anno: `num' - Year shock: `year_shock'"
		
		*
		use "data\visitinps_rapporti_lavoro_annuali_`num'_corr.dta", clear
			
		keep id_lavoratore imponibile id_impresa anno giorni_retribuiti
		destring imponibile, replace force
		destring giorni_retribuiti, replace force
		
		di "Anno: `num' - Year shock: `year_shock'"
		collapse (sum) imponibile giorni, by(id_lavoratore id_impresa)
		merge m:1 id_lavoratore using "data\incumbent_list_strict_cohort_`year_shock'_away.dta"
		keep if _merge==3
		count if _merge==3
		
		if `r(N)'==0 {
			di "Zero matches"
			set obs 1
			gen inc_aw=.
		}
		if `r(N)'!=0 {
			di "Matches"
			
			reshape long codice_comune, i(id_lavoratore id_impresa) j(fake_time)	
			drop if codice_comune==""
			bys id_lavoratore id_impresa codice_comune: gen counter=_n
			gen inc_aw=1 if counter==1
		}
		
		gen anno=`num'
		gen wage_inc_aw=imponibile/giorni_retribuiti
		
		collapse (sum) inc_aw ret_inc_aw=imponibile (mean) wage_inc_aw, by(codice_comune anno)
		gen ret_av_inc_aws=ret_inc_aw/inc_aw
		
		rename inc_aw inc_aws
		rename ret_inc_aw ret_inc_aws
		rename wage_inc_aw wage_inc_aws
		compress
		save "data\incumbent_outcomes_strict_`year_shock'cohort_anno_away`num'.dta", replace
		
	}
	
	* 2005 - 2020
	foreach num of numlist 2005/2020 {
		di "Anno: `num' - Year shock: `year_shock'"
		
		*
		use "data\visitinps_rapporti_lavoro_annuali_`num'.dta", clear
		
		rename comune_lavoro codice_comune 
			
		keep id_lavoratore codice_comune imponibile id_impresa anno giorni_retribuiti
		destring imponibile, replace force
		collapse (sum) imponibile giorni_retribuiti, by(id_lavoratore id_impresa)
		
		di "Anno: `num' - Year shock: `year_shock'"
		merge m:1 id_lavoratore using "data\incumbent_list_strict_cohort_`year_shock'_away.dta"
		keep if _merge==3
		count if _merge==3
		
		if `r(N)'==0 {
			di "Zero matches"
			set obs 1
			gen inc_aw=.
		}
		if `r(N)'!=0 {
			di "Matches"
			reshape long codice_comune, i(id_lavoratore id_impresa) j(fake_time)	
			drop if codice_comune==""
			bys id_lavoratore id_impresa codice_comune: gen counter=_n
			gen inc_aw=1 if counter==1
		}
		
		gen anno=`num'
		gen wage_inc_aw=imponibile/giorni_retribuiti
		
		collapse (sum) inc_aw ret_inc_aw=imponibile (mean) wage_inc_aw, by(codice_comune anno)
		gen ret_av_inc_aws=ret_inc_aw/inc_aw
		
		rename inc_aw inc_aws
		rename ret_inc_aw ret_inc_aws
		rename wage_inc_aw wage_inc_aws
		
		compress
		save "data\incumbent_outcomes_strict_`year_shock'cohort_anno_away`num'.dta", replace
		
	}
}


	* Append
	clear
	gen anno=.
	gen year_shock=.
	foreach year_shock of numlist 1991/2007 { 
		foreach num of numlist 1983/2020 {
		    append using "data\incumbent_outcomes_strict_`year_shock'cohort_anno_away`num'.dta"
			replace anno=`num' if anno==.
			replace year_shock=`year_shock' if year_shock==.
		}
	}
	replace codice_comune=strtrim(codice_comune)
		drop if codice_comune==""
	
	save "data\incumbent_outcomes_strict_panel_away.dta", replace
	
	use "data/dataset_base_all_shocks_only_matched_muni_otherregion.dta", clear
	keep if d0==1 & anno<=2007
	keep codice_comune_old anno codice_comune_final
	rename anno year_shock
	rename codice_comune_old codice_comune
	
	expand 38
	bys codice_comune_final year_shock: gen obs=_n
	gen anno=1982+obs
	drop obs
	
	merge m:1 codice_comune year_shock anno using  "data\incumbent_outcomes_strict_panel_away.dta"
	assert _merge!=2
	drop _merge
	replace inc=0 if inc==.
	
	label var inc_aws "N Incumbent Workers (away)"
	label var ret_inc_aws "Wage Bill Incumbent Workers (away)"
	label var ret_av_inc_aws "Av. Earnings Incumbent Workers (away)"
	label var wage_inc_aws "Daily Wage Incumbent Workers (away)"

	compress
	save "data\inc_strict_muni_otherregion_away.dta", replace

	*** 4) Build outcomes for incumbents as long as they stay in the admin data filling in the zeros. I build these outcomes separately for each cohort (I have one cohort for each year of dimissal)
	foreach year_shock of numlist 1991/2016 {

	* 1983 - 2004
	foreach num of numlist 1983/2004 {
	
		di "Anno: `num' - Year shock: `year_shock'"	
		
		*
		if `num'<2000 {
			use "data\visitinps_rapporti_lavoro_annuali_`num'_corr.dta", clear
		}
		
		if `num'>=2000 {
			use "data\visitinps_rapporti_lavoro_annuali_`num'.dta", clear
		}	
			
		keep id_lavoratore imponibile id_impresa anno giorni_retribuiti
		destring imponibile, replace force
		destring giorni_retribuiti, replace force
		
		di "Anno: `num' - Year shock: `year_shock'"
		collapse (sum) imponibile giorni, by(id_lavoratore id_impresa)
		merge m:1 id_lavoratore using "data\incumbent_list_cohort_`year_shock'_away.dta"	
		
		* I do not fill in the years before the shock because the incumbents might not exist yet,
		* therefore I keep only the matches
		if `num'< `year_shock' {
		    keep if _merge==3
			count if _merge==3
		}
		* I fill in the years after the shock,
		* therefore I keep all incumbents
		if `num'>= `year_shock' {
			count if _merge==3
		}
		
		if `r(N)'==0 {
			di "Zero matches"
			set obs 1
			gen inc_aw=.
		}
		if `r(N)'!=0 {
			di "Matches"
			
			reshape long codice_comune, i(id_lavoratore id_impresa) j(fake_time)	
			drop if codice_comune==""
			bys id_lavoratore id_impresa codice_comune: gen counter=_n
		}
	
		replace imponibile=0 if imponibile==.
		replace giorni_retribuiti=0 if giorni_retribuiti==.
		
		gen anno=`num'
		gen wage_inc_awf=imponibile/giorni_retribuiti
		replace wage_inc_awf=0 if wage_inc_awf==.
		
		collapse (mean) ret_av_inc_awf=imponibile wage_inc_awf gg_av_inc_awf=giorni_retribuiti, by(codice_comune anno)
		compress
		save "data\incumbent_outcomes_`year_shock'cohort_anno_away_filed`num'.dta", replace
		
	}
	
	
	* 2005 - 2020
	foreach num of numlist 2005/2020 {
		di "Anno: `num' - Year shock: `year_shock'"
		
		*
		use "data\visitinps_rapporti_lavoro_annuali_`num'.dta", clear
		
		rename comune_lavoro codice_comune 
			
		keep id_lavoratore codice_comune imponibile id_impresa anno giorni_retribuiti
		destring imponibile, replace force
		collapse (sum) imponibile giorni_retribuiti, by(id_lavoratore id_impresa)
		
		di "Anno: `num' - Year shock: `year_shock'"
		merge m:1 id_lavoratore using "data\incumbent_list_cohort_`year_shock'_away.dta"
		keep if _merge==3
		count if _merge==3
		
		* I do not fill in the years before the shock because the incumbents might not exist yet,
		* therefore I keep only the matches
		if `num'< `year_shock' {
		    keep if _merge==3
			count if _merge==3
		}
		* I fill in the years after the shock,
		* therefore I keep all incumbents
		if `num'>= `year_shock' {
			count if _merge==3
		}
		
		if `r(N)'==0 {
			di "Zero matches"
			set obs 1
			gen inc_aw=.
		}
		if `r(N)'!=0 {
			di "Matches"
			reshape long codice_comune, i(id_lavoratore id_impresa) j(fake_time)	
			drop if codice_comune==""
			bys id_lavoratore id_impresa codice_comune: gen counter=_n
		}
		
		replace imponibile=0 if imponibile==.
		replace giorni_retribuiti=0 if giorni_retribuiti==.
		
		gen anno=`num'
		gen wage_inc_awf=imponibile/giorni_retribuiti
		replace wage_inc_awf=0 if wage_inc_awf==.
		
		collapse (mean) ret_av_inc_awf=imponibile wage_inc_awf gg_av_inc_awf=giorni_retribuiti, by(codice_comune anno)
		compress
		save "data\incumbent_outcomes_`year_shock'cohort_anno_away_filed`num'.dta", replace
		
	}
}


	* Append
	clear
	gen anno=.
	gen year_shock=.
	foreach year_shock of numlist 1991/2016 {
		foreach num of numlist 1983/2020 {
		    append using "data\incumbent_outcomes_`year_shock'cohort_anno_away_filed`num'.dta"
			replace anno=`num' if anno==.
			replace year_shock=`year_shock' if year_shock==.
		}
	}
	replace codice_comune=strtrim(codice_comune)
		drop if codice_comune==""
	
	save "data\incumbent_outcomes_panel_away_filled.dta", replace
	
	use "data/dataset_base_all_shocks_only_matched_muni_otherregion.dta", clear
	keep if d0==1
	keep codice_comune_old anno codice_comune_final
	rename anno year_shock
	rename codice_comune_old codice_comune
	
	expand 38
	bys codice_comune_final year_shock: gen obs=_n
	gen anno=1982+obs
	drop obs
	
	merge m:1 codice_comune year_shock anno using  "data\incumbent_outcomes_panel_away_filled.dta"
	assert _merge!=2
	drop _merge
	
	label var ret_av_inc_awf "Av. Earnings Incumbent Workers (away filled)"
	label var wage_inc_awf "Daily Wage Incumbent Workers (away filled)"
	label var gg_av_inc_awf "Av. Worked Days Incumbent Workers (away filled)"
	
	compress
	save "data\inc_muni_otherregion_away_filled.dta", replace
	
	
	*** 5) Erase intermediate datasets
	erase "data\list_comuni_year_shock_temp.dta"
	foreach num of numlist 1991/2016 {
		erase "data\incumbent_list_cohort_`num'.dta"
		erase "data\incumbent_list_cohort_`year_shock'_away.dta"
	}
	foreach year_shock of numlist 1991/2016 {
			foreach num of numlist 1983/2020 {
				erase "data\incumbent_outcomes_`year_shock'cohort_anno`num'.dta"
				erase "data\incumbent_outcomes_`year_shock'cohort_anno_away`num'.dta"
			}
		}
	erase "data\incumbent_outcomes_panel.dta"
	erase "data\incumbent_outcomes_panel_away.dta"
	erase "data\incumbent_outcomes_strict_panel_away.dta"

	foreach year_shock of numlist 1991/2007 {
		global inizio=`year_shock'
		global fine=`year_shock'+9
		foreach num of numlist $inizio/$fine {
		erase "data\incumbent_list_temp_`year_shock'cohort_anno_away`num'.dta" 
		}		
	}

	foreach year_shock of numlist 1991/2007 {
		erase "data\incumbent_list_strict_cohort_`year_shock'_away.dta"		
	}
	
	foreach year_shock of numlist 1991/2016 {
		foreach num of numlist 1983/2020 {
		    erase "data\incumbent_outcomes_`year_shock'cohort_anno_away_filed`num'.dta"

		}
	}

end

*------------------------------------------------------------------------------*
*			BUILD OUTCOMES CONNECTED FIRMS (BASELINE SAMPLE)
*------------------------------------------------------------------------------*

capture program drop build_app
program define build_app

** THESE DATA ARE CONSTRUCTED FOR THE BASELINE SAMPLE. 

**** 0) Small dataset to be merged in
	use "data\visitinps_anagrafica_aziende_v6.dta", clear
	
	keep if id_azienda==id_azienda_madre
	* if there are multiple id_azienda, I keep the oldest
	tostring data_costituzione, replace
	gen anno_cost=substr(data_costituzione,1,4)
	destring anno_cost, replace
	
	bys id_impresa: egen min_cost=min(anno_cost)
	keep if anno_cost==min_cost
	
	keep forma_giuridica id_impresa codice_comune comune provincia_sede ateco_07 anno_cost
	duplicates drop
	
	bys id_impresa (forma ateco): gen obs=_n
	bys id_impresa (forma ateco): gen obs_M=_N
	
	keep if obs==obs_M
	drop obs*
	
	duplicates tag id_impresa, gen(t1)
	assert t1==0
	drop t1
	
	compress
	save "data\visitinps_anagrafica_aziende_v6_unique_id_impresa.dta", replace
	
	**** 1) Build data appaltatori

	*Gen set of shocks
	use "data/dataset_base_all_shocks_only_matched_muni_otherregion.dta", clear
	keep if d0==1

	keep if anno_shock_strata>=2000 // the procurement data starts in 2000

	keep codice_comune_old comune anno_shock_strata treated provincia_sede
	bys codice_comune_old (anno): gen counter_shock=_n
	bys codice_comune_old: egen n_shocks=max(counter_shock)

	rename provincia_sede provincia_comune

	replace comune=lower(comune)

	replace comune=strtrim(comune)
	replace comune="cascinette di ivrea" if comune=="cascinette d'ivrea"
	replace comune="leini'" if comune=="leini"
	replace comune="monte san giovanni campano" if comune=="monte san giovanni camp"
	replace comune="reggio calabria" if comune=="reggio di calabria"
	replace comune="rodengo saiano" if comune=="rodengo-saiano"
	replace comune="cava de tirreni" if comune=="cava de' tirreni"
	compress
	save "data/matched_muni_otherregion_list_muni_shocks.dta", replace

	reshape wide anno_shock_strata, i(comune codice_comune_old treated n_shocks provincia_comune) j(counter_shock)
	save "data/matched_muni_otherregion_list_muni.dta", replace

	* list appaltatori
	use "data\visitinps_dati_aggiudicazioni_cleaned_inps.dta", clear
	append using "data\visitinps_dati_aggiudicati_ante2008_clean_inps.dta"

	replace comune=strtrim(comune)

	merge m:1 comune using "data/matched_muni_otherregion_list_muni.dta",
	* I checked manually that those that do not match are muni in which there is
	*	no public tender
	drop if _merge==2

	gen lsf_l=(lsf=="Lavori")
	gen lsf_s=(lsf=="Servizi")
	gen lsf_f=(lsf=="Forniture")
	gen lsf_m=(lsf=="999")

	gen matched=1 if _merge==3	
	bys cf: egen matched_company=mean(matched)
	replace matched=0 if matched==.
	replace matched_company=0 if matched_company==.

	keep if matched_company==1

	gen mese=substr(data_aggiudicazione,1,2) if substr(data_aggiudicazione,3,1)=="/"
	replace mese=substr(data_aggiudicazione,1,1) if substr(data_aggiudicazione,2,1)=="/"
	replace mese=substr(data1,6,2) if substr(data1,5,1)=="/" & mese==""
	destring mese, replace
	gen anno_agg=substr(data_aggiudicazione,-4,4)
	destring anno_agg, replace
	gen giorno=substr(data_aggiudicazione,-7,2) if substr(data_aggiudicazione,-8,1)=="/"
	replace giorno=substr(data_aggiudicazione,-6,1) if substr(data_aggiudicazione,-7,1)=="/"
	replace giorno=substr(data1,9,2) if substr(data1,5,1)=="/" & giorno==""
	destring giorno, replace

	gen data_agg_clean=mdy(mese, giorno, anno_agg)
	format data_agg_clean %tdnn/dd/YY
	drop data_aggiudicazione
	rename data_agg_clean data_aggiudicazione

	drop if anno_agg<2000 | anno_agg>2016

	rename cf id_impresa
		drop _merge
		merge m:1 id_impresa using "data\visitinps_anagrafica_aziende_v6_unique_id_impresa.dta", gen(m_app)
		drop if m_app==2
		keep if m_app==3 
		drop m_app
		
	rename codice_comune codice_comune_ia
	rename provincia_sede provincia_ia	

	drop obs win

	save "data/temporary_appalti.dta", replace

	* The connected firms are defined as those who won in the municipality and who are located in the same province as the municipality
	use "data/temporary_appalti.dta", clear
	local list_muni "A195"

	levels codice_comune_old, local(gr)
	foreach g of local gr {
		
		di "`g'"
		
		preserve 
			
			count
			gen obs=_n
			sum n_shocks if codice_comune_old=="`g'"
			expand `r(mean)'
			count
			
			bys obs: gen counter_shock=_n
			
			rename codice_comune_old codice_comune_win
			gen codice_comune_old="`g'"
			
			drop anno_shock_strata* provincia_comune*
			merge m:1 codice_comune_old counter_shock using "data/matched_muni_otherregion_list_muni_shocks.dta", keepusing(anno_shock_strata provincia_comune)
			assert _merge!=1
			drop if _merge==2
			
			* win in the matched muni we analyzing in this iteration of the loop
			gen win_matched_muni=1 if codice_comune_win==codice_comune_old
			* win in the same province as the matched muni
			gen win_same_prov=1 if provincia_comune==provincia_ia
			* any win
			gen win=1
			
			* connected if won in the pre-period and are located in the same province
			gen connected_temp=1 if win_matched_muni==1 & anno_agg<anno_shock_strata & provincia_comune==provincia_ia
			bys id_impresa counter_shock: egen connected=mean(connected_temp)
			
			* non connected if did not win in the pre-period and are in the same province
			gen non_connected_temp=1 if connected==. & provincia_comune==provincia_ia
			bys id_impresa counter_shock: egen non_connected=mean(non_connected_temp)
			
			egen check=rowtotal(connected non_connected)
			assert check==0 | check==1
			drop connected_temp non_connected_temp check
			
			levelsof provincia_comune, local(prov)
			di "PROVINCIA:" `prov'	
			
			keep id_impresa anno_agg win_matched_muni win_same_prov win connected non_connected codice_comune_old counter_shock anno_shock_strata
			
			foreach var of varlist win_matched_muni win_same_prov win {
				gen `var'_c=`var' if connected==1
				gen `var'_nc=`var' if non_connected==1
			}

			drop win_matched_muni win_same_prov win

			collapse (sum) win* , by(id_impresa codice_comune_old anno_shock_strata connected non_connected anno_agg counter_shock)

			compress
			save "data/outcomes_firms_app_`g'.dta", replace
			count if connected==1
			if r(N)>0 {
				keep if connected==1
				keep id_impresa connected counter_shock
				duplicates drop
				save  "data/list_firms_connected_`g'.dta", replace
			}
			
			if r(N)==0 {
				keep id_impresa connected counter_shock
				keep in 1
				replace id_impresa="FAKEID" // I am substituing this with a fake id so that I cannot merge it in the next step
				save  "data/list_firms_connected_`g'.dta", replace
			}
			
		restore
	}

	* Append outcomes appaltatori
	use "data/temporary_appalti.dta", clear

	levels codice_comune_old, local(gr)
	clear	
	foreach g of local gr {
		append using "data/outcomes_firms_app_`g'.dta"
	}	

	collapse (mean) win_matched_muni_c win_same_prov_c win_c win_matched_muni_nc win_same_prov_nc win_nc (sum) win_matched_muni_c_sum=win_matched_muni_c win_same_prov_c_sum=win_same_prov_c win_c_sum=win_c win_matched_muni_nc_sum=win_matched_muni_nc win_same_prov_nc_sum=win_same_prov_nc win_nc_sum=win_nc, by(codice_comune_old counter_shock anno_agg)

	rename anno_agg anno

	compress
	save "data/outcomes_firms_app_appended.dta", replace


	**** 2) Build outcomes INPS data
	* List of muni that have at least one appalto
	use "data/temporary_appalti.dta", clear
	local list_muni "A195"

	*foreach g of local list_muni {
	levels codice_comune_old, local(gr)
	foreach g of local gr {
		di "`g'"	
		
		* Select povince
		use "data/temporary_appalti.dta", clear
		di "test"
		count
		count if codice_comune_old=="`g'"	
		levelsof provincia_comune if codice_comune_old=="`g'", local(prov)
			di "PROVINCIA:" `prov'	
		
		sum n_shocks if codice_comune_old=="`g'"
		local Nshocks= `r(mean)'
		di "N SHOCKS `Nshocks' "	
		
		*Ante 2005
		use "data\visitinps_aziende_annuali_ante_2005.dta", clear

		keep if anno >=2000

		merge m:1 id_impresa using "data\visitinps_anagrafica_aziende_v6_unique_id_impresa.dta", keepusing(provincia_sede)
		keep if _merge==3
		drop _merge
		keep if provincia_sede==`prov'
		
		count
		gen obs=_n
		expand `Nshocks'
		count
		bys obs: gen counter_shock=_n
			
		merge m:1 id_impresa counter_shock using "data/list_firms_connected_`g'.dta"
		drop if _merge==2
		
		gen dip_app_c=dipendenti if connected==1
		gen dip_app_nc=dipendenti if connected!=1
		gen ret_comp_app_c=retribuzione_complessiva if connected==1
		gen ret_comp_app_nc=retribuzione_complessiva if connected!=1
		
		gen n_app_connected=1 if connected==1
		gen g="`g'"
		collapse (mean) dip_app_c dip_app_nc ret_comp_app_c ret_comp_app_nc (sum) dip_app_c_sum=dip_app_c dip_app_nc_sum=dip_app_nc ret_comp_app_c_sum=ret_comp_app_c ret_comp_app_nc_sum=ret_comp_app_nc n_app_connected, by(g counter_shock anno)
		compress
		save  "data/outcomes_firm_app_INPSante2005_`g'.dta", replace	

		* 2005-2006
		foreach num of numlist 2005/2006 {
			use "data\visitinps_aziende_annuali_`num'.dta", clear
			merge m:1 id_impresa using "data\visitinps_anagrafica_aziende_v6_unique_id_impresa.dta", keepusing(provincia_sede)
			keep if _merge==3
			drop _merge
			keep if provincia_sede==`prov'
			
			count
			gen obs=_n
			expand `Nshocks'
			count
			bys obs: gen counter_shock=_n
				
			merge m:1 id_impresa counter_shock using "data/list_firms_connected_`g'.dta"
			drop if _merge==2
			
			gen dip_app_c=dipendenti if connected==1
			gen dip_app_nc=dipendenti if connected!=1
			gen ret_comp_app_c=retribuzione_complessiva if connected==1
			gen ret_comp_app_nc=retribuzione_complessiva if connected!=1
			
			gen n_app_connected=1 if connected==1
			
			gen g="`g'"
			collapse (mean) dip_app_c dip_app_nc ret_comp_app_c ret_comp_app_nc (sum) dip_app_c_sum=dip_app_c dip_app_nc_sum=dip_app_nc ret_comp_app_c_sum=ret_comp_app_c ret_comp_app_nc_sum=ret_comp_app_nc n_app_connected, by(g counter_shock anno)
			compress
			save  "data/outcomes_firm_app_INPS_`num'_`g'.dta", replace	

		}
		
		* 2007-2009
		foreach num of numlist 2007/2009 {
			use "data\visitinps_aziende_annuali_`num'.dta", clear
			merge m:1 id_impresa using "data\visitinps_anagrafica_aziende_v6_unique_id_impresa.dta", keepusing(provincia_sede)
			keep if _merge==3
			drop _merge
			keep if provincia_sede==`prov'
			
			count
			gen obs=_n
			expand `Nshocks'
			count
			bys obs: gen counter_shock=_n
				
			merge m:1 id_impresa counter_shock using "data/list_firms_connected_`g'.dta"
			drop if _merge==2
			
			gen dip_app_c=dipendenti if connected==1
			gen dip_app_nc=dipendenti if connected!=1
			gen ret_comp_app_c=retribuzione_complessiva if connected==1
			gen ret_comp_app_nc=retribuzione_complessiva if connected!=1
			
			gen n_app_connected=1 if connected==1
			
			gen g="`g'"
			collapse (mean) dip_app_c dip_app_nc ret_comp_app_c ret_comp_app_nc (sum) dip_app_c_sum=dip_app_c dip_app_nc_sum=dip_app_nc ret_comp_app_c_sum=ret_comp_app_c ret_comp_app_nc_sum=ret_comp_app_nc n_app_connected, by(g counter_shock anno)
			compress
			save  "data/outcomes_firm_app_INPS_`num'_`g'.dta", replace	

		}

		* 2010-2012
		foreach num of numlist 2010/2012 {
			use "data\visitinps_aziende_annuali_`num'.dta", clear
			merge m:1 id_impresa using "data\visitinps_anagrafica_aziende_v6_unique_id_impresa.dta", keepusing(provincia_sede)
			keep if _merge==3
			drop _merge
			keep if provincia_sede==`prov'
			
			count
			gen obs=_n
			expand `Nshocks'
			count
			bys obs: gen counter_shock=_n
				
			merge m:1 id_impresa counter_shock using "data/list_firms_connected_`g'.dta"
			drop if _merge==2
			
			gen dip_app_c=dipendenti if connected==1
			gen dip_app_nc=dipendenti if connected!=1
			gen ret_comp_app_c=retribuzione_complessiva if connected==1
			gen ret_comp_app_nc=retribuzione_complessiva if connected!=1
			
			gen n_app_connected=1 if connected==1
			
			gen g="`g'"
			collapse (mean) dip_app_c dip_app_nc ret_comp_app_c ret_comp_app_nc (sum) dip_app_c_sum=dip_app_c dip_app_nc_sum=dip_app_nc ret_comp_app_c_sum=ret_comp_app_c ret_comp_app_nc_sum=ret_comp_app_nc n_app_connected, by(g counter_shock anno)
			compress
			save  "data/outcomes_firm_app_INPS_`num'_`g'.dta", replace	

		}

		* 2013-2015
		foreach num of numlist 2013/2015 {
			use "data\visitinps_aziende_annuali_`num'.dta", clear
			merge m:1 id_impresa using "data\visitinps_anagrafica_aziende_v6_unique_id_impresa.dta", keepusing(provincia_sede)
			keep if _merge==3
			drop _merge
			keep if provincia_sede==`prov'
			
			count
			gen obs=_n
			expand `Nshocks'
			count
			bys obs: gen counter_shock=_n
				
			merge m:1 id_impresa counter_shock using "data/list_firms_connected_`g'.dta"
			drop if _merge==2
			
			gen dip_app_c=dipendenti if connected==1
			gen dip_app_nc=dipendenti if connected!=1
			gen ret_comp_app_c=retribuzione_complessiva if connected==1
			gen ret_comp_app_nc=retribuzione_complessiva if connected!=1
			
			gen n_app_connected=1 if connected==1
			
			gen g="`g'"
			collapse (mean) dip_app_c dip_app_nc ret_comp_app_c ret_comp_app_nc (sum) dip_app_c_sum=dip_app_c dip_app_nc_sum=dip_app_nc ret_comp_app_c_sum=ret_comp_app_c ret_comp_app_nc_sum=ret_comp_app_nc n_app_connected, by(g counter_shock anno)
			compress
			save  "data/outcomes_firm_app_INPS_`num'_`g'.dta", replace	

		}

		* 2016
		foreach num of numlist 2016 {
			use "data\visitinps_aziende_annuali_`num'.dta", clear
			merge m:1 id_impresa using "data\visitinps_anagrafica_aziende_v6_unique_id_impresa.dta", keepusing(provincia_sede)
			keep if _merge==3
			drop _merge
			keep if provincia_sede==`prov'
			
			count
			gen obs=_n
			expand `Nshocks'
			count
			bys obs: gen counter_shock=_n
				
			merge m:1 id_impresa counter_shock using "data/list_firms_connected_`g'.dta"
			drop if _merge==2
			
			gen dip_app_c=dipendenti if connected==1
			gen dip_app_nc=dipendenti if connected!=1
			gen ret_comp_app_c=retribuzione_complessiva if connected==1
			gen ret_comp_app_nc=retribuzione_complessiva if connected!=1
			
			gen n_app_connected=1 if connected==1
			
			gen g="`g'"
			collapse (mean) dip_app_c dip_app_nc ret_comp_app_c ret_comp_app_nc (sum) dip_app_c_sum=dip_app_c dip_app_nc_sum=dip_app_nc ret_comp_app_c_sum=ret_comp_app_c ret_comp_app_nc_sum=ret_comp_app_nc n_app_connected, by(g counter_shock anno)
			compress
			save  "data/outcomes_firm_app_INPS_`num'_`g'.dta", replace	

		}
		
	}

	* List of muni in the matched sample that have no appalti 
	local list_muni "A084 A314 B505 B508 B655 B966 C362 C954 E583 F207 F319 G471 G735"

	foreach g of local list_muni {
		di "`g'"	
		
		* Select povince
		use "data/dataset_base_all_shocks_only_matched_muni_otherregion.dta", clear
	keep if d0==1
		di "test"
		count
		count if codice_comune_old=="`g'"	
		levelsof provincia_sede if codice_comune_old=="`g'", local(prov)
			di "PROVINCIA:" `prov'	
		
		drop n_shocks
		gen a=1 
		bys codice_comune_old: egen n_shocks=total(a)
		sum n_shocks if codice_comune_old=="`g'"
		local Nshocks= `r(mean)'
		di "N SHOCKS `Nshocks' "	
		
		*Ante 2005
		use "data\visitinps_aziende_annuali_ante_2005.dta", clear

		keep if anno >=2000

		merge m:1 id_impresa using "data\visitinps_anagrafica_aziende_v6_unique_id_impresa.dta", keepusing(provincia_sede)
		keep if _merge==3
		drop _merge
		keep if provincia_sede==`prov'
		
		count
		gen obs=_n
		expand `Nshocks'
		count
		bys obs: gen counter_shock=_n
		
		* because this muni has no appalti, there are no imprese connesse
		gen connected=.
		
		gen dip_app_c=dipendenti if connected==1
		gen dip_app_nc=dipendenti if connected!=1
		gen ret_comp_app_c=retribuzione_complessiva if connected==1
		gen ret_comp_app_nc=retribuzione_complessiva if connected!=1
		
		gen g="`g'"
		collapse (mean) dip_app_c dip_app_nc ret_comp_app_c ret_comp_app_nc (sum) dip_app_c_sum=dip_app_c dip_app_nc_sum=dip_app_nc ret_comp_app_c_sum=ret_comp_app_c ret_comp_app_nc_sum=ret_comp_app_nc, by(g counter_shock anno)
		
		gen n_app_connected=0 // these muni have no connected firms
		
		compress
		
		save  "data/outcomes_firm_app_INPSante2005_`g'.dta", replace	

		* 2005-2006
		foreach num of numlist 2005/2006 {
			use "data\visitinps_aziende_annuali_`num'.dta", clear
			merge m:1 id_impresa using "data\visitinps_anagrafica_aziende_v6_unique_id_impresa.dta", keepusing(provincia_sede)
			keep if _merge==3
			drop _merge
			keep if provincia_sede==`prov'
			
			count
			gen obs=_n
			expand `Nshocks'
			count
			bys obs: gen counter_shock=_n
				
			* because this muni has no appalti, there are no imprese connesse
			gen connected=.
			
			gen dip_app_c=dipendenti if connected==1
			gen dip_app_nc=dipendenti if connected!=1
			gen ret_comp_app_c=retribuzione_complessiva if connected==1
			gen ret_comp_app_nc=retribuzione_complessiva if connected!=1
			
			gen g="`g'"
			collapse (mean) dip_app_c dip_app_nc ret_comp_app_c ret_comp_app_nc (sum) dip_app_c_sum=dip_app_c dip_app_nc_sum=dip_app_nc ret_comp_app_c_sum=ret_comp_app_c ret_comp_app_nc_sum=ret_comp_app_nc, by(g counter_shock anno)
			
			gen n_app_connected=0 // these muni have no connected firms
			
			compress
			save  "data/outcomes_firm_app_INPS_`num'_`g'.dta", replace	

		}
		
		* 2007-2009
		foreach num of numlist 2007/2009 {
			use "data\visitinps_aziende_annuali_`num'.dta", clear
			merge m:1 id_impresa using "data\visitinps_anagrafica_aziende_v6_unique_id_impresa.dta", keepusing(provincia_sede)
			keep if _merge==3
			drop _merge
			keep if provincia_sede==`prov'
			
			count
			gen obs=_n
			expand `Nshocks'
			count
			bys obs: gen counter_shock=_n
				
			gen connected=.
			
			gen dip_app_c=dipendenti if connected==1
			gen dip_app_nc=dipendenti if connected!=1
			gen ret_comp_app_c=retribuzione_complessiva if connected==1
			gen ret_comp_app_nc=retribuzione_complessiva if connected!=1
			
			gen g="`g'"
			collapse (mean) dip_app_c dip_app_nc ret_comp_app_c ret_comp_app_nc (sum) dip_app_c_sum=dip_app_c dip_app_nc_sum=dip_app_nc ret_comp_app_c_sum=ret_comp_app_c ret_comp_app_nc_sum=ret_comp_app_nc, by(g counter_shock anno)
			gen n_app_connected=0 // these muni have no connected firms
			
			compress
			save  "data/outcomes_firm_app_INPS_`num'_`g'.dta", replace	

		}

		* 2010-2012
		foreach num of numlist 2010/2012 {
			use "data\visitinps_aziende_annuali_`num'.dta", clear
			merge m:1 id_impresa using "data\visitinps_anagrafica_aziende_v6_unique_id_impresa.dta", keepusing(provincia_sede)
			keep if _merge==3
			drop _merge
			keep if provincia_sede==`prov'
			
			count
			gen obs=_n
			expand `Nshocks'
			count
			bys obs: gen counter_shock=_n
				
			gen connected=.
			
			gen dip_app_c=dipendenti if connected==1
			gen dip_app_nc=dipendenti if connected!=1
			gen ret_comp_app_c=retribuzione_complessiva if connected==1
			gen ret_comp_app_nc=retribuzione_complessiva if connected!=1
			
			gen g="`g'"
			collapse (mean) dip_app_c dip_app_nc ret_comp_app_c ret_comp_app_nc (sum) dip_app_c_sum=dip_app_c dip_app_nc_sum=dip_app_nc ret_comp_app_c_sum=ret_comp_app_c ret_comp_app_nc_sum=ret_comp_app_nc, by(g counter_shock anno)
			
			gen n_app_connected=0 // these muni have no connected firms
			
			compress
			save  "data/outcomes_firm_app_INPS_`num'_`g'.dta", replace	

		}

		* 2013-2015
		foreach num of numlist 2013/2015 {
			use "data\visitinps_aziende_annuali_`num'.dta", clear
			merge m:1 id_impresa using "data\visitinps_anagrafica_aziende_v6_unique_id_impresa.dta", keepusing(provincia_sede)
			keep if _merge==3
			drop _merge
			keep if provincia_sede==`prov'
			
			count
			gen obs=_n
			expand `Nshocks'
			count
			bys obs: gen counter_shock=_n
				
			gen connected=.
			
			gen dip_app_c=dipendenti if connected==1
			gen dip_app_nc=dipendenti if connected!=1
			gen ret_comp_app_c=retribuzione_complessiva if connected==1
			gen ret_comp_app_nc=retribuzione_complessiva if connected!=1
			
			gen g="`g'"
			collapse (mean) dip_app_c dip_app_nc ret_comp_app_c ret_comp_app_nc (sum) dip_app_c_sum=dip_app_c dip_app_nc_sum=dip_app_nc ret_comp_app_c_sum=ret_comp_app_c ret_comp_app_nc_sum=ret_comp_app_nc, by(g counter_shock anno)
			
			gen n_app_connected=0 // these muni have no connected firms
			
			compress
			save  "data/outcomes_firm_app_INPS_`num'_`g'.dta", replace	

		}

		* 2016
		foreach num of numlist 2016 {
			use "data\visitinps_aziende_annuali_`num'.dta", clear
			merge m:1 id_impresa using "data\visitinps_anagrafica_aziende_v6_unique_id_impresa.dta", keepusing(provincia_sede)
			keep if _merge==3
			drop _merge
			keep if provincia_sede==`prov'
			
			count
			gen obs=_n
			expand `Nshocks'
			count
			bys obs: gen counter_shock=_n
				
			gen connected=.
			
			gen dip_app_c=dipendenti if connected==1
			gen dip_app_nc=dipendenti if connected!=1
			gen ret_comp_app_c=retribuzione_complessiva if connected==1
			gen ret_comp_app_nc=retribuzione_complessiva if connected!=1
			
			gen g="`g'"
			collapse (mean) dip_app_c dip_app_nc ret_comp_app_c ret_comp_app_nc (sum) dip_app_c_sum=dip_app_c dip_app_nc_sum=dip_app_nc ret_comp_app_c_sum=ret_comp_app_c ret_comp_app_nc_sum=ret_comp_app_nc, by(g counter_shock anno)
			
			gen n_app_connected=0 // these muni have no connected firms
			
			compress
			save  "data/outcomes_firm_app_INPS_`num'_`g'.dta", replace	

		}
		
	}

	* Append outcomes INPS
	use "data/dataset_base_all_shocks_only_matched_muni_otherregion.dta", clear
	keep if d0==1

	keep if anno_shock_strata>=2000 // the procurement data starts in 2000

	*local list_muni "A064 A065 A195 A208 A720"
	levels codice_comune_old, local(gr)

	clear
	*foreach g of local list_muni {
	foreach g of local gr {
		di "`g' ante 2005"
		append using "data/outcomes_firm_app_INPSante2005_`g'.dta"
		
		foreach num of numlist 2005/2016 {
			di "`g' `num'"
			append using "data/outcomes_firm_app_INPS_`num'_`g'.dta"
		}
	}

	rename g codice_comune_old

	compress
	save "data/outcomes_firm_app_INPS_appended.dta", replace

	**** 3) Build outcomes Cerved data
	* Select list of provinces we are interested in
	use "data/dataset_base_all_shocks_only_matched_muni_otherregion.dta", clear
	rename provincia_sede sigla_provincia
	keep sigla_provincia
	duplicates drop
	compress
	save "data/lista_province_only_matched_muni_otherregion.dta", replace

	* Get ids from cerved in the provinces we are interested in
	use "data\cerved.dta", clear
	rename anno_bilancio anno
	drop if id_impresa==""
	keep if anno>=2000 & anno<=2016
	* select only firms in the provinces we are interested in
	merge m:1 sigla_provincia using "data/lista_province_only_matched_muni_otherregion.dta"
	keep if _merge==3
	keep id_impresa
	duplicates drop
	compress
	save "data/lista_id_cerved.dta", replace

	** Get dip 
	* ante 2005
	use "data\visitinps_aziende_annuali_ante_2005.dta", clear
	keep if anno >=2000
	merge m:1 id_impresa using "data/lista_id_cerved.dta"
	keep if _merge==3
	collapse (sum) dipendenti, by(id_impresa anno)
	rename dipendenti dip
	compress
	save "data/dip_inps_cerved_ante2005.dta", replace


	* 2005-2006
		foreach num of numlist 2005/2006 {
			use "data\visitinps_aziende_annuali_`num'.dta", clear
			merge m:1 id_impresa using "data/lista_id_cerved.dta"
			keep if _merge==3
			collapse (sum) dipendenti, by(id_impresa anno)
			rename dipendenti dip
			compress
			save "data/dip_inps_cerved_`num'.dta", replace

		}
		
		
		* 2007-2009
		foreach num of numlist 2007/2009 {
			use "data\visitinps_aziende_annuali_`num'.dta", clear
			merge m:1 id_impresa using "data/lista_id_cerved.dta"
			keep if _merge==3
			collapse (sum) dipendenti, by(id_impresa anno)
			rename dipendenti dip
			compress
			save "data/dip_inps_cerved_`num'.dta", replace	

		}

		* 2010-2012
		foreach num of numlist 2010/2012 {
			use "data\visitinps_aziende_annuali_`num'.dta", clear
			merge m:1 id_impresa using "data/lista_id_cerved.dta"
			keep if _merge==3
			collapse (sum) dipendenti, by(id_impresa anno)
			rename dipendenti dip
			compress
			save "data/dip_inps_cerved_`num'.dta", replace

		}

		* 2013-2015
		foreach num of numlist 2013/2015 {
			use "data\visitinps_aziende_annuali_`num'.dta", clear
			merge m:1 id_impresa using "data/lista_id_cerved.dta"
			keep if _merge==3
			collapse (sum) dipendenti, by(id_impresa anno)
			rename dipendenti dip
			compress
			save "data/dip_inps_cerved_`num'.dta", replace

		}

		* 2016
		foreach num of numlist 2016 {
			use "data\visitinps_aziende_annuali_`num'.dta", clear
			merge m:1 id_impresa using "data/lista_id_cerved.dta"
			keep if _merge==3
			collapse (sum) dipendenti, by(id_impresa anno)
			rename dipendenti dip
			compress
			save "data/dip_inps_cerved_`num'.dta", replace

		}

	*append
	use "data/dip_inps_cerved_ante2005.dta", clear
	foreach num of numlist 2005/2016 {	
		append using "data/dip_inps_cerved_`num'.dta"
	}
	save "data/dip_inps_cerved_2000_2016.dta", replace
		
	*** Gen info from cerved
	* list of muni in the matched sample that have at least one appalto
	use "data/temporary_appalti.dta", clear
	local list_muni "F448"
	levels codice_comune_old, local(gr)


	*foreach g of local list_muni {
	foreach g of local gr {
		di "`g'"	
		
		* Select povince
		use "data/temporary_appalti.dta", clear
		di "test"
		count
		count if codice_comune_old=="`g'"	
		levelsof provincia_comune if codice_comune_old=="`g'", local(prov)
			di "PROVINCIA:" `prov'	
		
		sum n_shocks if codice_comune_old=="`g'"
		local Nshocks= `r(mean)'
		di "N SHOCKS `Nshocks' "			
		
		use "data\cerved.dta", clear
		rename anno_bilancio anno

		drop if id_impresa==""
		
		keep if anno>=2000 & anno<=2016
		
		if `prov'!="BT"{
			keep if sigla_provincia==`prov'
		}
		
		* Barletta-Andria-Trani was created in 2009, before then, it was part of bari and foggia. Cerved data contains the old classification
		if `prov'=="BT"{
			keep if sigla_provincia=="FG" | sigla_provincia=="BA"
		}
		
		merge m:1 id_impresa anno using "data/dip_inps_cerved_2000_2016.dta"
		drop if _merge==2
		drop _merge
		
		bys id_impresa: egen mean_dip=mean(dip)
		replace dip=mean_dip if dip==.
		
		count
		gen obs=_n
		expand `Nshocks'
		count
		bys obs: gen counter_shock=_n
		
		* merge in connected
		merge m:1 id_impresa counter_shock using "data/list_firms_connected_`g'.dta"
		drop if _merge==2
		
		gen codice_comune_old="`g'"
		
		merge m:1 codice_comune_old counter_shock using "data/matched_muni_otherregion_list_muni_shocks.dta", keepusing(anno_shock_strata) gen(m2)
		assert m2!=1
		drop if m2==2
		drop m2
		
		keep id_impresa anno connected valore_aggiunto_operativo ricavi_esercizio utile_perdita_esercizio dip counter_shock anno_shock_strata risultato_ante_gestione_finanzia
		
		gen dip_temp=dip if anno==anno_shock_strata-1
		bys id_impresa counter_shock: egen dip_tm1=mean(dip_temp)
		
		gen temp=valore_aggiunto_operativo if anno==anno_shock_strata-1
		bys id_impresa counter_shock: egen valore_aggiunto_operativo_tm1=mean(temp)
		
		gen va_pw=valore_aggiunto_operativo/dip
		gen va_pw_lm1=valore_aggiunto_operativo/dip_tm1
		rename ricavi_esercizio ricavi
		rename utile_perdita_esercizio profits
		rename risultato_ante_gestione_finanzia profit_margin
		gen profit_pw=profits/dip
		gen profit_lm1=profits/dip_tm1
		gen profit_mar_pw=profit_margin/dip
		gen profit_mar_lm1=profit_margin/dip_tm1
		gen profit_mar_va=profit_margin/valore_aggiunto_operativo
		gen profit_mar_vam1=profit_margin/valore_aggiunto_operativo_tm1
		rename valore_aggiunto_operativo va
		
		sum va_pw_lm1
		if `r(N)'==0	{
			local var_list "va va_pw ricavi profits profit_pw profit_margin profit_mar_pw"
			foreach num of numlist 2000/2015 {
				foreach var of local var_list {
					* Winsorize at the 5th 95th p. (like Pat does in his paper on patents)
					sum `var' if anno==`num', d
					replace `var'=`r(p5)' if `var'<`r(p5)' & anno==`num'
					replace `var'=`r(p95)' if `var'>`r(p95)' & anno==`num'
				}
			}
			foreach var of local var_list {
			gen `var'_c=`var' if connected==1
			gen `var'_nc=`var' if connected!=1
			}
			
			gen va_pw_lm1_c=.
			gen va_pw_lm1_nc=.
			gen profit_lm1_c=.
			gen profit_lm1_nc=.
			gen profit_mar_lm1_c=.
			gen profit_mar_lm1_nc=.
			gen profit_mar_vam1_c=.
			gen profit_mar_vam1_nc=.
		}	

		sum va_pw_lm1
		if `r(N)'!=0	{
			local var_list "va va_pw ricavi profits va_pw_lm1 profit_pw profit_lm1 profit_margin profit_mar_pw profit_mar_lm1 profit_mar_vam1"
			foreach num of numlist 2000/2015 {
				foreach var of local var_list {
					* Winsorize at the 5th 95th p. (like Pat does in his paper on patents)
					sum `var' if anno==`num', d
					replace `var'=`r(p5)' if `var'<`r(p5)' & anno==`num'
					replace `var'=`r(p95)' if `var'>`r(p95)' & anno==`num'
				}
			}
			
			foreach var of local var_list {
				gen `var'_c=`var' if connected==1
				gen `var'_nc=`var' if connected!=1
			}
		}	
		
		gen g="`g'"
		collapse (mean) va_pw_c ricavi_c profits_c va_pw_lm1_c va_pw_nc ricavi_nc profits_nc va_pw_lm1_nc va_c profit_pw_c profit_lm1_c profit_margin_c profit_mar_pw_c profit_mar_lm1_c profit_mar_vam1_c va_nc profit_pw_nc profit_lm1_nc profit_margin_nc profit_mar_pw_nc profit_mar_lm1_nc profit_mar_vam1_nc (sum) va_pw_c_sum=va_pw_c ricavi_c_sum=ricavi_c profits_c_sum=profits_c va_pw_lm1_c_sum=va_pw_lm1_c va_pw_nc_sum=va_pw_nc ricavi_nc_sum=ricavi_nc profits_nc_sum=profits_nc va_pw_lm1_nc_sum=va_pw_lm1_nc va_sum_c=va_c profit_pw_sum_c=profit_pw_c profit_lm1_sum_c=profit_lm1_c profit_margin_sum_c=profit_margin_c profit_mar_pw_sum_c=profit_mar_pw_c profit_mar_lm1_sum_c=profit_mar_lm1_c profit_mar_vam1_sum_c=profit_mar_vam1_c va_sum_nc=va_nc profit_pw_sum_nc=profit_pw_nc profit_lm1_sum_nc=profit_lm1_nc profit_margin_sum_nc=profit_margin_nc profit_mar_pw_sum_nc=profit_mar_pw_nc profit_mar_lm1_sum_nc=profit_mar_lm1_nc profit_mar_vam1_sum_nc=profit_mar_vam1_nc, by(g counter_shock anno)
		compress
		save  "data/outcomes_cerved_app_`g'.dta", replace	
	}


	* List of muni in the matched sample that have no appalti 
	local list_muni "A084 A314 B505 B508 B655 B966 C362 C954 E583 F207 F319 G471 G735"

	foreach g of local list_muni {
		di "`g'"	
		
		* Select povince
		use "data/dataset_base_all_shocks_only_matched_muni_otherregion.dta", clear
	keep if d0==1
		di "test"
		count
		count if codice_comune_old=="`g'"	
		levelsof provincia_sede if codice_comune_old=="`g'", local(prov)
			di "PROVINCIA:" `prov'	
		
		drop n_shocks
		gen a=1 
		bys codice_comune_old: egen n_shocks=total(a)
		sum n_shocks if codice_comune_old=="`g'"
		local Nshocks= `r(mean)'
		di "N SHOCKS `Nshocks' "	
		
		use "data\cerved.dta", clear
		rename anno_bilancio anno

		drop if id_impresa==""
		
		keep if anno>=2000 & anno<=2016
		
		if `prov'!="BT"{
			keep if sigla_provincia==`prov'
		}
		
		* Barletta-Andria-Trani was created in 2009, before then, it was part of bari and foggia. Cerved data contains the old classification
		if `prov'=="BT"{
			keep if sigla_provincia=="FG" | sigla_provincia=="BA"
		}
		
		* merge in dip from inps
		merge m:1 id_impresa anno using "data/dip_inps_cerved_2000_2016.dta"
		drop if _merge==2
		drop _merge
		
		* there are many impresa- year that do not appear in INPS. I replace dip with media over all the other years with non missing values
		bys id_impresa: egen mean_dip=mean(dip)
		replace dip=mean_dip if dip==.
		
		count
		gen obs=_n
		expand `Nshocks'
		count
		bys obs: gen counter_shock=_n
		
		gen connected=.
		
		gen codice_comune_old="`g'"
		
		merge m:1 codice_comune_old counter_shock using "data/matched_muni_otherregion_list_muni_shocks.dta", keepusing(anno_shock_strata) gen(m2)
		assert m2!=1
		drop if m2==2
		drop m2
		
		keep id_impresa anno connected valore_aggiunto_operativo ricavi_esercizio utile_perdita_esercizio dip counter_shock anno_shock_strata risultato_ante_gestione_finanzia
		
		gen dip_temp=dip if anno==anno_shock_strata-1
		bys id_impresa counter_shock: egen dip_tm1=mean(dip_temp)
		
		gen temp=valore_aggiunto_operativo if anno==anno_shock_strata-1
		bys id_impresa counter_shock: egen valore_aggiunto_operativo_tm1=mean(temp)
		
		gen va_pw=valore_aggiunto_operativo/dip
		gen va_pw_lm1=valore_aggiunto_operativo/dip_tm1
		rename ricavi_esercizio ricavi
		rename utile_perdita_esercizio profits
		rename risultato_ante_gestione_finanzia profit_margin
		gen profit_pw=profits/dip
		gen profit_lm1=profits/dip_tm1
		gen profit_mar_pw=profit_margin/dip
		gen profit_mar_lm1=profit_margin/dip_tm1
		gen profit_mar_va=profit_margin/valore_aggiunto_operativo
		gen profit_mar_vam1=profit_margin/valore_aggiunto_operativo_tm1
		rename valore_aggiunto_operativo va
		
		local var_list "va va_pw ricavi profits va_pw_lm1 profit_pw profit_lm1 profit_margin profit_mar_pw profit_mar_lm1 profit_mar_vam1"
		foreach num of numlist 2000/2015 {
			foreach var of local var_list {
				* Winsorize at the 5th 95th p. (like Pat does in his paper on patents)
				sum `var' if anno==`num', d
				replace `var'=`r(p5)' if `var'<`r(p5)' & anno==`num'
				replace `var'=`r(p95)' if `var'>`r(p95)' & anno==`num'
			}
		}
		
		foreach var of local var_list {
			gen `var'_c=`var' if connected==1
			gen `var'_nc=`var' if connected!=1
		}
		
		gen g="`g'"
		collapse (mean) va_pw_c ricavi_c profits_c va_pw_lm1_c va_pw_nc ricavi_nc profits_nc va_pw_lm1_nc va_c profit_pw_c profit_lm1_c profit_margin_c profit_mar_pw_c profit_mar_lm1_c profit_mar_vam1_c va_nc profit_pw_nc profit_lm1_nc profit_margin_nc profit_mar_pw_nc profit_mar_lm1_nc profit_mar_vam1_nc (sum) va_pw_c_sum=va_pw_c ricavi_c_sum=ricavi_c profits_c_sum=profits_c va_pw_lm1_c_sum=va_pw_lm1_c va_pw_nc_sum=va_pw_nc ricavi_nc_sum=ricavi_nc profits_nc_sum=profits_nc va_pw_lm1_nc_sum=va_pw_lm1_nc va_sum_c=va_c profit_pw_sum_c=profit_pw_c profit_lm1_sum_c=profit_lm1_c profit_margin_sum_c=profit_margin_c profit_mar_pw_sum_c=profit_mar_pw_c profit_mar_lm1_sum_c=profit_mar_lm1_c profit_mar_vam1_sum_c=profit_mar_vam1_c va_sum_nc=va_nc profit_pw_sum_nc=profit_pw_nc profit_lm1_sum_nc=profit_lm1_nc profit_margin_sum_nc=profit_margin_nc profit_mar_pw_sum_nc=profit_mar_pw_nc profit_mar_lm1_sum_nc=profit_mar_lm1_nc profit_mar_vam1_sum_nc=profit_mar_vam1_nc, by(g counter_shock anno)
		compress
		save  "data/outcomes_cerved_app_`g'.dta", replace	
	}

	* append	
	use "data/dataset_base_all_shocks_only_matched_muni_otherregion.dta", clear
	keep if d0==1
	keep if anno_shock_strata>=2000 // the procurement data starts in 2000

	*local list_muni "A064 A065 A195"
	levels codice_comune_old, local(gr)

	clear
	*foreach g of local list_muni {
	foreach g of local gr {	
		append using "data/outcomes_cerved_app_`g'.dta"
		
	}	
		
	rename g codice_comune_old

	compress
	save "data/outcomes_cerved_app_2000_2016.dta", replace


	**** 4) Assemble

	* Balanced Panel
	use "data/matched_muni_otherregion_list_muni_shocks.dta", clear
	gen obs=_n 
	expand 17
	bys obs: gen anno=1999+_n
	drop obs

	* merge in INPS outcomes
	merge 1:1 codice_comune_old counter_shock anno using "data/outcomes_firm_app_INPS_appended.dta"
	assert _merge==3
	drop _merge

	* merge in outcomes appaltatori (these outcomes are defined only if there is a tender)
	merge 1:1 codice_comune_old counter_shock anno using "data/outcomes_firms_app_appended.dta", gen(m_app)
	assert m_app!=2

	* merge in CERVED outcomes
	merge 1:1 codice_comune_old counter_shock anno using "data/outcomes_cerved_app_2000_2016.dta"
	assert _merge==3
	drop _merge

	foreach var of varlist win_matched_muni_c win_same_prov_c win_c win_matched_muni_nc win_same_prov_nc win_nc win_matched_muni_c_sum win_same_prov_c_sum win_c_sum win_matched_muni_nc_sum win_same_prov_nc_sum win_nc_sum {
		replace `var'=0 if `var'==.
	}

	label var win_c "Av. N of contracts won by connected in a year"
	label var win_matched_muni_c "Av. N of contracts won by connected in the muni"
	label var win_same_prov_c "Av. N of contracts won by connected in the same prov"
	label var win_nc "Av. N of contracts won by non connected in a year"
	label var win_matched_muni_nc "Av. N of contracts won by non connected in the muni"
	label var win_same_prov_nc "Av. N of contracts won by non connected in the same prov"

	label var win_c_sum "N of contracts won by connected in a year"
	label var win_matched_muni_c_sum "N of contracts won by connected in the muni"
	label var win_same_prov_c_sum "N of contracts won by connected in the same prov"
	label var win_nc_sum "N of contracts won by non connected in a year"
	label var win_matched_muni_nc_sum "N of contracts won by non connected in the muni"
	label var win_same_prov_nc_sum "N of contracts won by non connected in the same prov"

	label var dip_app_c "Av. N Employees in connected firms"
	label var ret_comp_app_c "Av. Wage Bill in connected firms"
	label var dip_app_nc "Av. N Employees in non connected firms"
	label var ret_comp_app_nc "Av. Wage Bill in non connected firms"

	label var dip_app_c_sum "Sum N Employees in connected firms"
	label var ret_comp_app_c_sum "Sum Wage Bill in connected firms"
	label var dip_app_nc_sum "Sum N Employees in non connected firms"
	label var ret_comp_app_nc_sum "Sum Wage Bill in non connected firms"

	label var va_pw_c "Av. VA per worker in connected firms"
	label var ricavi_c "Av. ricavi in connected firms"
	label var profits_c "Av. profits in connected firms"
	label var va_pw_lm1_c "Av. VA per worker (tm1) in connected firms "

	label var va_pw_nc "Av. VA per worker in non connected firms"
	label var ricavi_nc "Av. ricavi in non connected firms"
	label var profits_nc "Av. profits in non connected firms"
	label var va_pw_lm1_nc "Av. VA per worker (tm1) in non connected firms "

	label var va_pw_c_sum "Sum VA per worker in connected firms"
	label var ricavi_c_sum "Sum ricavi in connected firms"
	label var profits_c_sum "Sum profits in connected firms"
	label var va_pw_lm1_c_sum "Sum VA per worker (tm1) in connected firms "

	label var va_pw_nc_sum "Sum VA per worker in non connected firms"
	label var ricavi_nc_sum "Sum ricavi in non connected firms"
	label var profits_nc_sum "Sum profits in non connected firms"
	label var va_pw_lm1_nc_sum "Sum VA per worker (tm1) in non connected firms "

	label var va_c "Av. VA in connected firms"
	label var profit_pw_c "Av. Profits per worker in connected firms"
	label var profit_lm1_c "Av. Profits per worker (tm1) in connected firms"
	label var profit_margin_c "Av. Profit Margin in connected firms"
	label var profit_mar_pw_c "Av. Profit Margin per worker in connected firms"
	label var profit_mar_lm1_c "Av. Profit Margin per worker (tm1) in connected firms"
	label var profit_mar_vam1_c "Av. Profit margin over VA in connected firms"
	label var va_sum_c "Sum VA in connected firms"
	label var profit_pw_sum_c "Sum Profits per worker in connected firms"
	label var profit_lm1_sum_c "Sum Profits per worker (tm1) in connected firms"
	label var profit_margin_sum_c "Sum Profit Margin in connected firms"
	label var profit_mar_pw_sum_c "Sum Profit Margin per worker in connected firms"
	label var profit_mar_lm1_sum_c "Sum Profit Margin per worker (tm1) in connected firms"
	label var profit_mar_vam1_sum_c "Sum Profit margin over VA in connected firms"

	label var va_nc "Av. VA in connected firms"
	label var profit_pw_nc "Av. Profits per worker in non connected firms"
	label var profit_lm1_nc "Av. Profits per worker (tm1) in non connected firms"
	label var profit_margin_nc "Av. Profit Margin in non connected firms"
	label var profit_mar_pw_nc "Av. Profit Margin per worker in non connected firms"
	label var profit_mar_lm1_nc "Av. Profit Margin per worker (tm1) in non connected firms"
	label var profit_mar_vam1_nc "Av. Profit margin over VA in non connected firms"
	label var va_sum_nc "Sum VA in non connected firms"
	label var profit_pw_sum_nc "Sum Profits per worker in non connected firms"
	label var profit_lm1_sum_nc "Sum Profits per worker (tm1) in non connected firms"
	label var profit_margin_sum_nc "Sum Profit Margin in non connected firms"
	label var profit_mar_pw_sum_nc "Sum Profit Margin per worker in non connected firms"
	label var profit_mar_lm1_sum_nc "Sum Profit Margin per worker (tm1) in non connected firms"
	label var profit_mar_vam1_sum_nc "Sum Profit margin over VA in non connected firms"


	drop counter_shock provincia_comune comune treated n_shocks

	duplicates drop
	duplicates tag codice_comune_old anno_shock_strata anno, gen(t1)
	bys codice_comune_old anno_shock_strata anno: gen obs=_n
	drop if obs==2
	drop t1 obs

	compress
	save "data/outcomes_appaltatori_connected.dta", replace

end

*------------------------------------------------------------------------------*
*						BUILD ADDITIONAL OUTCOMES
*------------------------------------------------------------------------------*

capture program drop build_add
program define build_add
	
	
	**** 1) GENERATE N new_entrant and first year at large and by AGE and SEX
	* Small dataset
	use "data\visitinps_anagrafica_aziende.dta", clear 
	keep id_azienda codice_comune
	duplicates drop
	compress
	save "data\codice_comune_id_az.dta", replace
	
	* Big dataset
	foreach num of numlist 1983/2004 {
		use "data\visitinps_rapporti_lavoro_annuali_`num'_corr.dta", clear
		keep id_lavoratore id_azienda imponibile giorni_retribuiti
		destring imponibile, replace force
		destring giorni_retribuiti, replace force
		collapse (sum) imponibile giorni_retribuiti, by(id_azienda id_lavoratore)
		gen wage=imponibile/giorni_retribuiti

		merge m:1 id_azienda using "data\codice_comune_id_az.dta"
		keep if _merge==3
		
		collapse (sum) imponibile (mean) wage, by(id_lavoratore codice_comune)
		
		gen id_soggetto=id_lavoratore
		merge m:1 id_soggetto using "data\visitinps_anagrafica.dta", keepusing(anno_nascita sesso)
		drop if _merge==2
		drop _merge
		drop id_soggetto
		
		egen median_anno=median(anno_nascita)
		replace anno_nascita=median_anno if anno_nascita==.
		drop median_anno
		
		gen anno=`num'
		gen age=anno-anno_nascita
		compress
		save "data\id_lav_anno_`num'.dta", replace
		
	}
	
	foreach num of numlist 2005/2020 {
		use "data\visitinps_rapporti_lavoro_annuali_`num'.dta", clear
		
		rename comune_lavoro  codice_comune
		
		keep id_lavoratore codice_comune imponibile giorni_retribuiti id_azienda
		destring imponibile, replace force
		
		collapse (sum) imponibile giorni_retribuiti, by(id_azienda id_lavoratore codice_comune)
		gen wage=imponibile/giorni_retribuiti
		
		collapse (sum) imponibile (mean) wage, by(id_lavoratore codice_comune)
		
		
		gen id_soggetto=id_lavoratore
		merge m:1 id_soggetto using "data\visitinps_anagrafica.dta", keepusing(anno_nascita sesso)
		drop if _merge==2
		drop _merge
		drop id_soggetto
		
		egen median_anno=median(anno_nascita)
		replace anno_nascita=median_anno if anno_nascita==.
		drop median_anno
		
		gen anno=`num'
		gen age=anno-anno_nascita
		compress
		save "data\id_lav_anno_`num'.dta", replace
	}
	** Append 
	use "data\id_lav_anno_1983.dta", clear
	
	foreach num of numlist 1984/2020 {
		append using "data\id_lav_anno_`num'.dta"
	}
	
	* Generate an indicator if the worker was employed in the previous year.
	*	In the rare cases in which a worker is not employed at t-1 and becomes 
	*	employed at t in two different municipalities, I assign a 1 to both.
	bys id_lavoratore (anno): gen prev_empl=1 if anno==anno[_n-1]+1
	bys id_lavoratore anno: egen prev_empl_final=mean(prev_empl)
	
	* Indicator for new_entrant (namely someone who was not employed in the previous
	*	period)
	gen prev_not_empl=1 if prev_empl_final==.
	
	gen prev_not_empl30=1 if prev_empl_final==. & age<=30
	gen prev_not_empl3140=1 if prev_empl_final==. & age>30 & age<=40
	gen prev_not_empl4150=1 if prev_empl_final==. & age>40 & age<=50
	gen prev_not_empl51=1 if prev_empl_final==. & age>50
	
	gen prev_not_empl30M=1 if prev_empl_final==. & age<=30 & sesso=="M"
	gen prev_not_empl3140M=1 if prev_empl_final==. & age>30 & age<=40 & sesso=="M"
	gen prev_not_empl4150M=1 if prev_empl_final==. & age>40 & age<=50 & sesso=="M"
	gen prev_not_empl51M=1 if prev_empl_final==. & age>50 & sesso=="M"
	
	bys id_lavoratore: egen min_anno=min(anno)
	gen first_e=1 if anno==min_anno
	
	gen first_e30=1 if anno==min_anno & age<=30
	gen first_e3140=1 if anno==min_anno & age>30 & age<=40 
	gen first_e4150=1 if anno==min_anno & age>40 & age<=50
	gen first_e51=1 if anno==min_anno & age>50 
	
	gen first_e30M=1 if anno==min_anno & age<=30 & sesso=="M"
	gen first_e3140M=1 if anno==min_anno & age>30 & age<=40 & sesso=="M"
	gen first_e4150M=1 if anno==min_anno & age>40 & age<=50 & sesso=="M"
	gen first_e51M=1 if anno==min_anno & age>50 & sesso=="M"
	
	gen long ret_prev_not=imponibile if prev_not_empl==1
	gen long ret_prev=imponibile if prev_not_empl!=1
	
	gen wage_prev_not=wage if prev_not_empl==1
	gen wage_prev=wage if prev_not_empl!=1
	
	gen dip_micro=1
	
	replace codice_comune=strtrim(codice_comune)
	drop if codice_comune==""
	collapse (sum) first_e* prev_not_empl* ret_prev* ret_micro=imponibile prev_empl_final dip_micro (mean) wage*, by(codice_comune anno)
	
	rename prev_empl_final prev_empl
	assert dip_micro==prev_empl+prev_not_empl
	assert prev_not_empl==prev_not_empl30+prev_not_empl3140+prev_not_empl4150+prev_not_empl51
	assert first_e==first_e30+first_e3140+first_e4150+first_e51
	assert ret_micro==ret_prev_not+ret_prev
	
	gen ret_av_micro=ret_micro/dip_micro
	gen ret_av_prev_not =ret_prev_not/prev_not_empl
	gen ret_av_prev =ret_prev/prev_empl
	
	label var dip_micro "N Employees (prev not empl + prev empl)"
	label var prev_empl "N of Prev. Employed"
	label var prev_not_empl "N of Prev. Not Employed"
	label var first_e "N of New Entrants"
	label var ret_prev_not "Wage Bill - Prev. Not Employed"
	label var ret_prev "Wage Bill - Prev. Employed"
	label var ret_micro "Wage Bill (microdata)"
	label var ret_av_prev_not "Av. Earnings - Prev. Not Employed"
	label var ret_av_prev "Av. Earnings - Prev. Employed"
	label var ret_av_micro "Av. Earnings (microdata)"
	label var wage_prev_not "Wage - Prev. Not Employed"
	label var wage_prev "Wage - Prev. Employed"
	
	compress
	save "data/counts_new_entrants_vJ2021.dta", replace 
	
	** Erase intermediate datasets
	foreach num of numlist 1983/2017 {
		erase "data\id_lav_anno_`num'.dta"
	}
	erase "data\codice_comune_id_az.dta"
	
		**** 2) GENERATE new entrants in newly established firm
		
	* Select new id_azienda
	use "data\visitinps_anagrafica_aziende_v6.dta", clear

	tostring data_costituzione, replace
	gen anno_cost=substr(data_costituzione, 1,4)
	destring anno_cost, replace
	keep if anno_cost>=1983 & anno_cost<=2020
	keep id_azienda anno_cost codice_comune

	gen id_azienda_num=id_azienda
	destring id_azienda_num, replace

	compress

	save "data\list_new_id_az_1983_2020.dta", replace

	* 1983
	use "data\visitinps_rapporti_lavoro_annuali_1983_corr.dta", clear
	gen anno_cost=anno_riferimento
	cap destring anno_cost, replace
	rename id_azienda id_azienda_num
	merge m:1 id_azienda_num anno_cost using "data\list_new_id_az_1983_2020.dta"
	keep if _merge==3
	drop _merge

	rename id_lavoratore id_soggetto
	merge m:1 id_soggetto using "data\visitinps_anagrafica_v6.dta", keepusing(anno_inizio*)
	drop if _merge==2

	rename id_soggetto id_lavoratore

	gen first_eI=1 if anno_cost==anno_inizio_lavoro_dipendente
	gen prev_notemplI=. 
	rename anno_cost anno

	keep id_lavoratore first_eI prev_notemplI codice_comune anno
		duplicates drop
		
	collapse (sum) first_eI prev_notemplI, by(codice_comune anno)
	replace codice_comune=strtrim(codice_comune)
	drop if codice_comune==""
		
	compress
	save "data\new_entrants_new_firm_1983.dta", replace

	* 1984-2004
	foreach num of numlist 1984/2004 {
		use "data\visitinps_rapporti_lavoro_annuali_`num'_corr.dta", clear
		
		local annotm1=`num'-1
		di "tm1: `annotm1'"
		
		gen anno_cost=anno_riferimento
		cap destring anno_cost, replace force
		rename id_azienda id_azienda_num
		merge m:1 id_azienda_num anno_cost using "data\list_new_id_az_1983_2020.dta"
		keep if _merge==3
		drop _merge

		rename id_lavoratore id_soggetto
		merge m:1 id_soggetto using "data\visitinps_anagrafica_v6.dta", keepusing(anno_inizio*)
		drop if _merge==2
		
		rename id_soggetto id_lavoratore
		 

		gen first_eI=1 if anno_cost==anno_inizio_lavoro_dipendente
		rename anno_cost anno
		
		cap drop a
		gen a=1
		drop id_azienda*
		append using "data\visitinps_rapporti_lavoro_annuali_`annotm1'_corr.dta", force
		replace a=0 if a==.
		
		bys id_lavoratore: egen aa=total(a)
		drop if aa==0 
		
		bys id_lavoratore: egen mean_a=mean(a) 
		gen prev_notemplI=1 if mean_a==1
		
		keep id_lavoratore first_eI prev_notemplI codice_comune anno
		duplicates drop
		
		collapse (sum) first_eI prev_notemplI, by(codice_comune anno)
		replace codice_comune=strtrim(codice_comune)
		drop if codice_comune==""
			
		compress
		save "data\new_entrants_new_firm_`num'.dta", replace
	}

	* 2005-2020
	foreach num of numlist 2005/2020 {
		use "data\visitinps_rapporti_lavoro_annuali_`num'.dta", clear
		
		local annotm1=`num'-1
		di "tm1: `annotm1'"
		
		gen anno_cost=anno_riferimento
		cap destring anno_cost, replace
		destring id_azienda, replace
		rename id_azienda id_azienda_num
		merge m:1 id_azienda_num anno_cost using "data\list_new_id_az_1983_2020.dta"
		keep if _merge==3
		drop _merge

		rename id_lavoratore id_soggetto
		merge m:1 id_soggetto using "data\visitinps_anagrafica_v6.dta", keepusing(anno_inizio*)
		drop if _merge==2
		
		rename id_soggetto id_lavoratore
		 

		gen first_eI=1 if anno_cost==anno_inizio_lavoro_dipendente
		rename anno_cost anno
		
		cap drop a
		gen a=1
		drop id_azienda* data*
		
		if `num'==2005 {
		   append using "data\visitinps_rapporti_lavoro_annuali_`annotm1'_corr.dta", force 
		}
		
		if `num'>2005 {
		   append using "data\visitinps_rapporti_lavoro_annuali_`annotm1'.dta" 
		}
		
		replace a=0 if a==.
		
		bys id_lavoratore: egen aa=total(a)
		drop if aa==0 
		
		bys id_lavoratore: egen mean_a=mean(a)
		gen prev_notemplI=1 if mean_a==1
		
		keep id_lavoratore first_eI prev_notemplI codice_comune anno
		duplicates drop
		
		collapse (sum) first_eI prev_notemplI, by(codice_comune anno)
		replace codice_comune=strtrim(codice_comune)
		drop if codice_comune==""
			
		compress
		save "data\new_entrants_new_firm_`num'.dta", replace
	}

	* Append
	use "data\new_entrants_new_firm_1983.dta", clear
	foreach num of numlist 1984/2020 {
		append using "data\new_entrants_new_firm_`num'.dta"
	}
	label var prev_notemplI "N of Prev. Not Employed in a New Firm"
	label var first_eI "N of New Entrants in a New Firm"

	replace prev_notemplI=. if anno==1983 
	compress
	save "data\new_entrants_new_firm_1983_2020.dta", replace

	* Erase
	erase "data\list_new_id_az_1983_2020.dta"
	foreach num of numlist 1983/2020 {
		erase "data\new_entrants_new_firm_`num'.dta"
	}
	
		**** 3) GENERATE employment connected vs non connected
			
	* Import Etilda
	import excel "data\Etilda_weights export.xlsx", sheet("Rank Etilda") cellrange(A7:L104) clear

	rename A branche
	rename B branche_des
	rename C e1
	rename D e2
	rename E e3
	rename F e4
	rename I e1_cost
	rename J e2_cost

	xtile conn=e2, n(2)
	recode conn (2=1) (1=0)
	
	xtile tconn=e2, n(3)
	xtile qconn=e2, n(4)
	
	drop if branche==.

	save "data\etilda.dta", replace

	*****
	* anagrafica
	use "data\visitinps_anagrafica_aziende_v6.dta", clear
	keep id_azienda ateco_07
	rename ateco_07 ateco_07_anag
	destring id_azienda, replace force
	compress
	save "data\anagrafica_v6_id_az_string.dta", replace
	
	* anagrafica
	use "data\visitinps_anagrafica_aziende_v6.dta", clear
	keep id_azienda ateco_07
	rename ateco_07 ateco_07_anag
	compress
	save "data\anagrafica_v6_id_az_num.dta", replace
	
	* 1983-2004
	use "data\visitinps_aziende_annuali_ante_2005.dta", clear
	* some of the invalid atecos have a valid ateco in the anagrafica
	merge m:1 id_azienda using "data\anagrafica_v6_id_az_string.dta", keepusing(ateco_07) gen(m2)
	drop if m2==2
		
	tostring ateco_07, replace
	replace ateco_07=ateco_07_anag if ateco_07=="999999" | ateco_07=="0" | ateco_07=="." | ateco_07==""
	
	
	gen ateco_07_3d=substr(ateco_07,1,3)
	destring ateco_07_3d, replace
	gen ateco_07_4d=substr(ateco_07,1,4)
	destring ateco_07_4d, replace

	gen cod_etilda=1 if ateco_07_3d>=11 & ateco_07_3d<14
	replace cod_etilda=2 if ateco_07_3d>=14 & ateco_07_3d<20
	replace cod_etilda=3 if ateco_07_3d>=20 & ateco_07_3d<30
	replace cod_etilda=4 if ateco_07_3d>=30 & ateco_07_3d<33
	replace cod_etilda=5 if ateco_07_3d>=60 & ateco_07_3d<70
	replace cod_etilda=6 if (ateco_07_3d>=50 & ateco_07_3d<60) | (ateco_07_3d>=70 & ateco_07_3d<100)
	replace cod_etilda=7 if ateco_07_3d>=100 & ateco_07_3d<102
	replace cod_etilda=8 if (ateco_07_3d>=102 & ateco_07_3d<103) | (ateco_07_3d>=108 & ateco_07_3d<109)
	replace cod_etilda=9 if ateco_07_3d>=103 & ateco_07_3d<105
	replace cod_etilda=10 if ateco_07_3d>=105 & ateco_07_3d<106
	replace cod_etilda=11 if ateco_07_3d>=106 & ateco_07_3d<108
	replace cod_etilda=13 if ateco_07_3d>=110 & ateco_07_3d<130
	replace cod_etilda=12 if ateco_07_3d>=109 & ateco_07_3d<110
	replace cod_etilda=14 if ateco_07_3d>=130 & ateco_07_3d<139
	replace cod_etilda=15 if ateco_07_3d>=139 & ateco_07_3d<140
	replace cod_etilda=16 if ateco_07_3d>=140 & ateco_07_3d<150
	replace cod_etilda=17 if ateco_07_3d>=150 & ateco_07_3d<152
	replace cod_etilda=18 if ateco_07_3d>=152 & ateco_07_3d<160
	replace cod_etilda=19 if ateco_07_3d>=160 & ateco_07_3d<170
	replace cod_etilda=20 if ateco_07_3d>=170 & ateco_07_3d<180
	replace cod_etilda=21 if ateco_07_3d>=180 & ateco_07_3d<190
	replace cod_etilda=22 if ateco_07_3d>=190 & ateco_07_3d<200
	replace cod_etilda=23 if ateco_07_3d>=200 & ateco_07_3d<202
	replace cod_etilda=24 if ateco_07_3d>=202 & ateco_07_3d<206
	replace cod_etilda=25 if ateco_07_3d>=210 & ateco_07_3d<220
	replace cod_etilda=26 if ateco_07_3d>=206 & ateco_07_3d<210
	replace cod_etilda=27 if ateco_07_3d>=220 & ateco_07_3d<222
	replace cod_etilda=28 if ateco_07_3d>=222 & ateco_07_3d<230
	replace cod_etilda=29 if ateco_07_3d>=230 & ateco_07_3d<233
	replace cod_etilda=30 if ateco_07_3d>=233 & ateco_07_3d<235
	replace cod_etilda=31 if ateco_07_3d>=235 & ateco_07_3d<239
	replace cod_etilda=32 if ateco_07_3d>=239 & ateco_07_3d<240
	replace cod_etilda=33 if ateco_07_3d>=240 & ateco_07_3d<250
	replace cod_etilda=34 if ateco_07_3d>=250 & ateco_07_3d<254
	replace cod_etilda=35 if ateco_07_3d>=254 & ateco_07_3d<260
	replace cod_etilda=36 if (ateco_07_3d>=280 & ateco_07_3d<283) | (ateco_07_3d>=284 & ateco_07_3d<290) | (ateco_07_3d>=330 & ateco_07_3d<349)
	replace cod_etilda=37 if ateco_07_3d>=283 & ateco_07_3d<284
	replace cod_etilda=38 if ateco_07_3d>=270 & ateco_07_3d<280
	replace cod_etilda=39 if ateco_07_4d>=2823 & ateco_07_4d<2824
	replace cod_etilda=40 if ateco_07_3d>=270 & ateco_07_3d<272
	replace cod_etilda=41 if ateco_07_3d>=27.2 & ateco_07_3d<28
	replace cod_etilda=42 if ateco_07_3d>=260 & ateco_07_3d<263
	replace cod_etilda=43 if ateco_07_3d>=263 & ateco_07_3d<264
	replace cod_etilda=44 if ateco_07_3d>=264 & ateco_07_3d<265
	replace cod_etilda=45 if ateco_07_3d>=266 & ateco_07_3d<270
	replace cod_etilda=46 if ateco_07_3d>=265 & ateco_07_3d<266
	replace cod_etilda=47 if ateco_07_3d>=290 & ateco_07_3d<300
	replace cod_etilda=48 if ateco_07_3d>=309 & ateco_07_3d<310
	replace cod_etilda=49 if ateco_07_3d>=300 & ateco_07_3d<302
	replace cod_etilda=50 if ateco_07_3d>=302 & ateco_07_3d<303
	replace cod_etilda=51 if ateco_07_3d>=303 & ateco_07_3d<309
	replace cod_etilda=52 if (ateco_07_3d>=310 & ateco_07_3d<320) | (ateco_07_3d>=322 & ateco_07_3d<323)
	replace cod_etilda=53 if ateco_07_3d>=321 & ateco_07_3d<322
	replace cod_etilda=54 if ateco_07_3d>=323 & ateco_07_3d<330
	replace cod_etilda=55 if (ateco_07_3d>=380 & ateco_07_3d<382) | (ateco_07_3d>=383 & ateco_07_3d<390)
	replace cod_etilda=56 if ateco_07_3d>=350 & ateco_07_3d<352
	replace cod_etilda=57 if ateco_07_3d>=352 & ateco_07_3d<360
	replace cod_etilda=58 if ateco_07_3d>=360 & ateco_07_3d<380
	replace cod_etilda=59 if ateco_07_3d>=410 & ateco_07_3d<450
	replace cod_etilda=60 if (ateco_07_3d>=450 & ateco_07_3d<452) | (ateco_07_3d>=454 & ateco_07_3d<460)
	replace cod_etilda=61 if ateco_07_3d>=452 & ateco_07_3d<454
	replace cod_etilda=63 if ateco_07_3d>=460 & ateco_07_3d<470
	replace cod_etilda=64 if ateco_07_3d>=471 & ateco_07_3d<472
	replace cod_etilda=65 if ateco_07_3d>=472 & ateco_07_3d<473
	replace cod_etilda=66 if ateco_07_3d>=473 & ateco_07_3d<490
	replace cod_etilda=67 if ateco_07_3d>=550 & ateco_07_3d<560
	replace cod_etilda=68 if ateco_07_3d>=560 & ateco_07_3d<580
	replace cod_etilda=69 if ateco_07_3d>=490 & ateco_07_3d<493
	replace cod_etilda=70 if ateco_07_3d>=494 & ateco_07_3d<500
	replace cod_etilda=71 if ateco_07_3d>=493 & ateco_07_3d<494
	replace cod_etilda=72 if ateco_07_3d>=500 & ateco_07_3d<510
	replace cod_etilda=73 if ateco_07_3d>=510 & ateco_07_3d<520
	replace cod_etilda=74 if ateco_07_3d>=790 & ateco_07_3d<800
	replace cod_etilda=75 if ateco_07_3d>=520 & ateco_07_3d<530
	replace cod_etilda=76 if ateco_07_3d>=530 & ateco_07_3d<550
	replace cod_etilda=77 if ateco_07_3d>=610 & ateco_07_3d<620
	replace cod_etilda=78 if ateco_07_3d>=640 & ateco_07_3d<650
	replace cod_etilda=79 if ateco_07_3d>=650 & ateco_07_3d<660
	replace cod_etilda=80 if ateco_07_3d>=660 & ateco_07_3d<680
	replace cod_etilda=81 if ateco_07_3d>=680 & ateco_07_3d<690 | (ateco_07_3d>=770 & ateco_07_3d<780)
	replace cod_etilda=82 if ateco_07_3d>=620 & ateco_07_3d<640
	replace cod_etilda=83 if ateco_07_3d>=720 & ateco_07_3d<730
	replace cod_etilda=84 if ateco_07_3d>=730 & ateco_07_3d<770 | (ateco_07_3d>=780 & ateco_07_3d<790) | (ateco_07_3d>=800 & ateco_07_3d<840)
	replace cod_etilda=85 if ateco_07_3d>=840 & ateco_07_3d<850
	replace cod_etilda=86 if ateco_07_3d>=850 & ateco_07_3d<860
	replace cod_etilda=87 if ateco_07_3d>=860 & ateco_07_3d<900
	replace cod_etilda=88 if (ateco_07_3d>=390 & ateco_07_3d<410) | (ateco_07_3d>=382 & ateco_07_3d<383)
	replace cod_etilda=89 if ateco_07_3d>=949 & ateco_07_3d<950
	replace cod_etilda=90 if ateco_07_3d>=900 & ateco_07_3d<940
	replace cod_etilda=91 if (ateco_07_3d>=940 & ateco_07_3d<949) | (ateco_07_3d>=950 & ateco_07_3d<970) | (ateco_07_3d>=580 & ateco_07_3d<610) | (ateco_07_3d>=690 & ateco_07_3d<719)
	replace cod_etilda=92 if ateco_07_3d>=970 & ateco_07_3d<999

	rename cod_etilda branche

	merge m:1 branche using "data\etilda.dta"
	drop if _m ==2

	gen dip_conn=dipendenti if conn==1
	gen dip_notconn= dipendenti if conn==0
	gen dip_conn_m= dipendenti if conn==. // these are ateco ==99 and missing ateco
	gen dip_connt1=dipendenti if tconn==1
	gen dip_connt2=dipendenti if tconn==2
	gen dip_connt3=dipendenti if tconn==3
	gen dip_connq1=dipendenti if qconn==1
	gen dip_connq2=dipendenti if qconn==2
	gen dip_connq3=dipendenti if qconn==3
	gen dip_connq4=dipendenti if qconn==4
	
	bys id_impresa anno: gen obs=_n
	gen n_imp_conn=1 if obs==1 & conn==1
	gen n_imp_notconn=1 if obs==1 & conn==0
	gen n_imp_conn_m=1 if obs==1 & conn==.
	
	gen ret_comp_conn=retribuzione_complessiva if conn==1
	gen ret_comp_notconn=retribuzione_complessiva if conn==0
	gen ret_comp_conn_m=retribuzione_complessiva if conn==.

	egen a=rowtotal(dip_conn dip_notconn dip_conn_m)
	assert a==dipendenti if dipendenti!=.

	collapse (sum) *conn*, by(codice_comune anno)
	
	gen ret_av_conn=ret_comp_conn/dip_conn
	gen ret_av_notconn=ret_comp_notconn/dip_notconn
	gen ret_av_conn_m=ret_comp_conn_m/dip_conn_m
	
	label variable dip_conn "N Employees in Connected Sectors"
	label variable dip_notconn "N Employees in Not Connected Sectors"
	label variable dip_conn_m "N Employees Missing Connected Sectors"
	
	label variable n_imp_conn "N Firms in Connected Sectors"
	label variable n_imp_notconn "N Firms in Not Connected Sectors"
	label variable n_imp_conn_m "N Firms Missing Connected Sectors"
	
	label variable ret_comp_conn "Wage Bill in Connected Sectors"
	label variable ret_comp_notconn "Wage Bill in Not Connected Sectors"
	label variable ret_comp_conn_m "Wage Bill Missing Connected Sectors"
	label variable ret_av_conn "Av. Wage in Connected Sectors"
	label variable ret_av_notconn "Av. Wage in Not Connected Sectors"
	label variable ret_av_conn_m "Av. Wage Missing Connected Sectors"
	

	foreach var of varlist dip_conn dip_conn_m dip_notconn n_imp_conn n_imp_notconn n_imp_conn_m ret_comp_conn ret_comp_notconn ret_comp_conn_m ret_av_conn ret_av_notconn ret_av_conn_m dip_connt1 dip_connt2 dip_connt3 dip_connq1 dip_connq2 dip_connq3 dip_connq4 {
		gen l`var'=ln(`var')
		local l`var' : variable label `var'
		label variable l`var' "Ln(`l`var'')"
	}

	compress
	save "data\dip_conn_1983_2004.dta", replace

	* 2015-2020

	foreach num of numlist 2005/2020 {
		use "data\visitinps_aziende_annuali_`num'.dta", clear
		destring id_azienda, replace
		* some of the invalid atecos have a valid ateco in the anagrafica
		merge m:1 id_azienda using "data\anagrafica_v6_id_az_string.dta", keepusing(ateco_07) gen(m2)
		drop if m2==2
		
		tostring ateco_07, replace
		replace ateco_07=ateco_07_anag if ateco_07=="999999" | ateco_07=="0" | ateco_07=="." | ateco_07==""
		
		gen ateco_07_3d=substr(ateco_07,1,3)
		destring ateco_07_3d, replace
		gen ateco_07_4d=substr(ateco_07,1,4)
		destring ateco_07_4d, replace

		gen cod_etilda=1 if ateco_07_3d>=11 & ateco_07_3d<14
		replace cod_etilda=2 if ateco_07_3d>=14 & ateco_07_3d<20
		replace cod_etilda=3 if ateco_07_3d>=20 & ateco_07_3d<30
		replace cod_etilda=4 if ateco_07_3d>=30 & ateco_07_3d<33
		replace cod_etilda=5 if ateco_07_3d>=60 & ateco_07_3d<70
		replace cod_etilda=6 if (ateco_07_3d>=50 & ateco_07_3d<60) | (ateco_07_3d>=70 & ateco_07_3d<100)
		replace cod_etilda=7 if ateco_07_3d>=100 & ateco_07_3d<102
		replace cod_etilda=8 if (ateco_07_3d>=102 & ateco_07_3d<103) | (ateco_07_3d>=108 & ateco_07_3d<109)
		replace cod_etilda=9 if ateco_07_3d>=103 & ateco_07_3d<105
		replace cod_etilda=10 if ateco_07_3d>=105 & ateco_07_3d<106
		replace cod_etilda=11 if ateco_07_3d>=106 & ateco_07_3d<108
		replace cod_etilda=13 if ateco_07_3d>=110 & ateco_07_3d<130
		replace cod_etilda=12 if ateco_07_3d>=109 & ateco_07_3d<110
		replace cod_etilda=14 if ateco_07_3d>=130 & ateco_07_3d<139
		replace cod_etilda=15 if ateco_07_3d>=139 & ateco_07_3d<140
		replace cod_etilda=16 if ateco_07_3d>=140 & ateco_07_3d<150
		replace cod_etilda=17 if ateco_07_3d>=150 & ateco_07_3d<152
		replace cod_etilda=18 if ateco_07_3d>=152 & ateco_07_3d<160
		replace cod_etilda=19 if ateco_07_3d>=160 & ateco_07_3d<170
		replace cod_etilda=20 if ateco_07_3d>=170 & ateco_07_3d<180
		replace cod_etilda=21 if ateco_07_3d>=180 & ateco_07_3d<190
		replace cod_etilda=22 if ateco_07_3d>=190 & ateco_07_3d<200
		replace cod_etilda=23 if ateco_07_3d>=200 & ateco_07_3d<202
		replace cod_etilda=24 if ateco_07_3d>=202 & ateco_07_3d<206
		replace cod_etilda=25 if ateco_07_3d>=210 & ateco_07_3d<220
		replace cod_etilda=26 if ateco_07_3d>=206 & ateco_07_3d<210
		replace cod_etilda=27 if ateco_07_3d>=220 & ateco_07_3d<222
		replace cod_etilda=28 if ateco_07_3d>=222 & ateco_07_3d<230
		replace cod_etilda=29 if ateco_07_3d>=230 & ateco_07_3d<233
		replace cod_etilda=30 if ateco_07_3d>=233 & ateco_07_3d<235
		replace cod_etilda=31 if ateco_07_3d>=235 & ateco_07_3d<239
		replace cod_etilda=32 if ateco_07_3d>=239 & ateco_07_3d<240
		replace cod_etilda=33 if ateco_07_3d>=240 & ateco_07_3d<250
		replace cod_etilda=34 if ateco_07_3d>=250 & ateco_07_3d<254
		replace cod_etilda=35 if ateco_07_3d>=254 & ateco_07_3d<260
		replace cod_etilda=36 if (ateco_07_3d>=280 & ateco_07_3d<283) | (ateco_07_3d>=284 & ateco_07_3d<290) | (ateco_07_3d>=330 & ateco_07_3d<349)
		replace cod_etilda=37 if ateco_07_3d>=283 & ateco_07_3d<284
		replace cod_etilda=38 if ateco_07_3d>=270 & ateco_07_3d<280
		replace cod_etilda=39 if ateco_07_4d>=2823 & ateco_07_4d<2824
		replace cod_etilda=40 if ateco_07_3d>=270 & ateco_07_3d<272
		replace cod_etilda=41 if ateco_07_3d>=27.2 & ateco_07_3d<28
		replace cod_etilda=42 if ateco_07_3d>=260 & ateco_07_3d<263
		replace cod_etilda=43 if ateco_07_3d>=263 & ateco_07_3d<264
		replace cod_etilda=44 if ateco_07_3d>=264 & ateco_07_3d<265
		replace cod_etilda=45 if ateco_07_3d>=266 & ateco_07_3d<270
		replace cod_etilda=46 if ateco_07_3d>=265 & ateco_07_3d<266
		replace cod_etilda=47 if ateco_07_3d>=290 & ateco_07_3d<300
		replace cod_etilda=48 if ateco_07_3d>=309 & ateco_07_3d<310
		replace cod_etilda=49 if ateco_07_3d>=300 & ateco_07_3d<302
		replace cod_etilda=50 if ateco_07_3d>=302 & ateco_07_3d<303
		replace cod_etilda=51 if ateco_07_3d>=303 & ateco_07_3d<309
		replace cod_etilda=52 if (ateco_07_3d>=310 & ateco_07_3d<320) | (ateco_07_3d>=322 & ateco_07_3d<323)
		replace cod_etilda=53 if ateco_07_3d>=321 & ateco_07_3d<322
		replace cod_etilda=54 if ateco_07_3d>=323 & ateco_07_3d<330
		replace cod_etilda=55 if (ateco_07_3d>=380 & ateco_07_3d<382) | (ateco_07_3d>=383 & ateco_07_3d<390)
		replace cod_etilda=56 if ateco_07_3d>=350 & ateco_07_3d<352
		replace cod_etilda=57 if ateco_07_3d>=352 & ateco_07_3d<360
		replace cod_etilda=58 if ateco_07_3d>=360 & ateco_07_3d<380
		replace cod_etilda=59 if ateco_07_3d>=410 & ateco_07_3d<450
		replace cod_etilda=60 if (ateco_07_3d>=450 & ateco_07_3d<452) | (ateco_07_3d>=454 & ateco_07_3d<460)
		replace cod_etilda=61 if ateco_07_3d>=452 & ateco_07_3d<454
		replace cod_etilda=63 if ateco_07_3d>=460 & ateco_07_3d<470
		replace cod_etilda=64 if ateco_07_3d>=471 & ateco_07_3d<472
		replace cod_etilda=65 if ateco_07_3d>=472 & ateco_07_3d<473
		replace cod_etilda=66 if ateco_07_3d>=473 & ateco_07_3d<490
		replace cod_etilda=67 if ateco_07_3d>=550 & ateco_07_3d<560
		replace cod_etilda=68 if ateco_07_3d>=560 & ateco_07_3d<580
		replace cod_etilda=69 if ateco_07_3d>=490 & ateco_07_3d<493
		replace cod_etilda=70 if ateco_07_3d>=494 & ateco_07_3d<500
		replace cod_etilda=71 if ateco_07_3d>=493 & ateco_07_3d<494
		replace cod_etilda=72 if ateco_07_3d>=500 & ateco_07_3d<510
		replace cod_etilda=73 if ateco_07_3d>=510 & ateco_07_3d<520
		replace cod_etilda=74 if ateco_07_3d>=790 & ateco_07_3d<800
		replace cod_etilda=75 if ateco_07_3d>=520 & ateco_07_3d<530
		replace cod_etilda=76 if ateco_07_3d>=530 & ateco_07_3d<550
		replace cod_etilda=77 if ateco_07_3d>=610 & ateco_07_3d<620
		replace cod_etilda=78 if ateco_07_3d>=640 & ateco_07_3d<650
		replace cod_etilda=79 if ateco_07_3d>=650 & ateco_07_3d<660
		replace cod_etilda=80 if ateco_07_3d>=660 & ateco_07_3d<680
		replace cod_etilda=81 if ateco_07_3d>=680 & ateco_07_3d<690 | (ateco_07_3d>=770 & ateco_07_3d<780)
		replace cod_etilda=82 if ateco_07_3d>=620 & ateco_07_3d<640
		replace cod_etilda=83 if ateco_07_3d>=720 & ateco_07_3d<730
		replace cod_etilda=84 if ateco_07_3d>=730 & ateco_07_3d<770 | (ateco_07_3d>=780 & ateco_07_3d<790) | (ateco_07_3d>=800 & ateco_07_3d<840)
		replace cod_etilda=85 if ateco_07_3d>=840 & ateco_07_3d<850
		replace cod_etilda=86 if ateco_07_3d>=850 & ateco_07_3d<860
		replace cod_etilda=87 if ateco_07_3d>=860 & ateco_07_3d<900
		replace cod_etilda=88 if (ateco_07_3d>=390 & ateco_07_3d<410) | (ateco_07_3d>=382 & ateco_07_3d<383)
		replace cod_etilda=89 if ateco_07_3d>=949 & ateco_07_3d<950
		replace cod_etilda=90 if ateco_07_3d>=900 & ateco_07_3d<940
		replace cod_etilda=91 if (ateco_07_3d>=940 & ateco_07_3d<949) | (ateco_07_3d>=950 & ateco_07_3d<970) | (ateco_07_3d>=580 & ateco_07_3d<610) | (ateco_07_3d>=690 & ateco_07_3d<719)
		replace cod_etilda=92 if ateco_07_3d>=970 & ateco_07_3d<999

		rename cod_etilda branche

		merge m:1 branche using "data\etilda.dta"
		drop if _m ==2

		gen dip_conn=dipendenti if conn==1
		gen dip_notconn= dipendenti if conn==0
		gen dip_conn_m= dipendenti if conn==. // these are ateco ==99 and missing ateco
		
		gen dip_connt1=dipendenti if tconn==1
		gen dip_connt2=dipendenti if tconn==2
		gen dip_connt3=dipendenti if tconn==3
		gen dip_connq1=dipendenti if qconn==1
		gen dip_connq2=dipendenti if qconn==2
		gen dip_connq3=dipendenti if qconn==3
		gen dip_connq4=dipendenti if qconn==4
		
		bys id_impresa anno: gen obs=_n
	gen n_imp_conn=1 if obs==1 & conn==1
	gen n_imp_notconn=1 if obs==1 & conn==0
	gen n_imp_conn_m=1 if obs==1 & conn==.
	
	gen ret_comp_conn=retribuzione_complessiva if conn==1
	gen ret_comp_notconn=retribuzione_complessiva if conn==0
	gen ret_comp_conn_m=retribuzione_complessiva if conn==.

	egen a=rowtotal(dip_conn dip_notconn dip_conn_m)
	assert a==dipendenti

	collapse (sum) *conn*, by(codice_comune anno)
	
	gen ret_av_conn=ret_comp_conn/dip_conn
	gen ret_av_notconn=ret_comp_notconn/dip_notconn
	gen ret_av_conn_m=ret_comp_conn_m/dip_conn_m
	
	label variable dip_conn "N Employees in Connected Sectors"
	label variable dip_notconn "N Employees in Not Connected Sectors"
	label variable dip_conn_m "N Employees Missing Connected Sectors"
	
	label variable n_imp_conn "N Firms in Connected Sectors"
	label variable n_imp_notconn "N Firms in Not Connected Sectors"
	label variable n_imp_conn_m "N Firms Missing Connected Sectors"
	
	label variable ret_comp_conn "Wage Bill in Connected Sectors"
	label variable ret_comp_notconn "Wage Bill in Not Connected Sectors"
	label variable ret_comp_conn_m "Wage Bill Missing Connected Sectors"
	label variable ret_av_conn "Av. Wage in Connected Sectors"
	label variable ret_av_notconn "Av. Wage in Not Connected Sectors"
	label variable ret_av_conn_m "Av. Wage Missing Connected Sectors"
	

	foreach var of varlist dip_conn dip_conn_m dip_notconn n_imp_conn n_imp_notconn n_imp_conn_m ret_comp_conn ret_comp_notconn ret_comp_conn_m ret_av_conn ret_av_notconn ret_av_conn_m dip_connt1 dip_connt2 dip_connt3 dip_connq1 dip_connq2 dip_connq3 dip_connq4 {
		gen l`var'=ln(`var')
		local l`var' : variable label `var'
		label variable l`var' "Ln(`l`var'')"
	}
	
		compress
		save "data\dip_conn_`num'.dta", replace
	}

	* Append
	use "data\dip_conn_1983_2004.dta", clear
	foreach num of numlist 2005/2020 {
		append using "data\dip_conn_`num'.dta"
	}
	
	replace codice_comune=strtrim(codice_comune)
	drop if codice_comune==""
	drop conn tconn qconn
	
	compress
	save "data\dip_conn_1983_2020.dta", replace

	* Erase
	erase "data\dip_conn_1983_2004.dta"
	foreach num of numlist 2005/2020 {
		erase "data\dip_conn_`num'.dta"
	}	
	erase "data\anagrafica_v6_id_az_string.dta"
	erase "data\anagrafica_v6_id_az_num.dta"
	
		**** 4) GENERATE percentilies of wage
			
	* Small dataset
	use "data\visitinps_anagrafica_aziende.dta", clear 
	keep id_azienda codice_comune
	duplicates drop
	compress
	save "data\codice_comune_id_az.dta", replace
	
	* 1983 - 2004
	foreach num of numlist 1983/2004 {
		use "data\visitinps_rapporti_lavoro_annuali_`num'_corr.dta", clear
		
		keep id_lavoratore id_azienda id_impresa anno_riferimento imponibile comune_lavoro
		
		merge m:1 id_azienda using "data\codice_comune_id_az.dta"
			keep if _merge==3	
			
		destring imponibile, replace
		collapse (sum) imponibile, by(id_lavoratore id_impresa anno_riferimento codice_comune)
		
		bys codice_comune: egen ret_p10=pctile(imponibile), p(10)
		bys codice_comune: egen ret_p25=pctile(imponibile), p(25)
		bys codice_comune: egen ret_p50=pctile(imponibile), p(50)
		bys codice_comune: egen ret_p75=pctile(imponibile), p(75)
		bys codice_comune: egen ret_p90=pctile(imponibile), p(90)
		
		rename anno_riferimento anno 
		destring anno, replace force
		drop if anno==.
		
		replace codice_comune=strtrim(codice_comune)
		drop if codice_comune==""
	
		keep ret_p* anno codice_comune
		duplicates drop
		
		duplicates tag codice_comune, gen(t1)
		assert t1==0
		drop t1
		
		foreach j of numlist 10 25 50 75 90 {
		    label variable ret_p`j' "`j'th pct Wage"
			gen lret_p`j'=ln(ret_p`j')
			label variable lret_p`j' "Ln(`j'th pct Wage)"
		}
		
		
		compress
		save "data\percentili_wage`num'.dta", replace
	}
	
	
	* 2005 - 2020
	foreach num of numlist 2005/2020 {
		use "data\visitinps_rapporti_lavoro_annuali_`num'.dta", clear
		
		keep id_lavoratore id_azienda id_impresa anno_riferimento imponibile comune_lavoro
		
		destring imponibile, replace
		collapse (sum) imponibile, by(id_lavoratore id_impresa anno_riferimento comune_lavoro)
		
		replace comune_lavoro=strtrim(comune_lavoro)
		drop if comune_lavoro=="0"
		
		bys comune_lavoro: egen ret_p10=pctile(imponibile), p(10)
		bys comune_lavoro: egen ret_p25=pctile(imponibile), p(25)
		bys comune_lavoro: egen ret_p50=pctile(imponibile), p(50)
		bys comune_lavoro: egen ret_p75=pctile(imponibile), p(75)
		bys comune_lavoro: egen ret_p90=pctile(imponibile), p(90)
		
		rename anno_riferimento anno 
		rename comune_lavoro codice_comune 
		replace codice_comune=strtrim(codice_comune)
		drop if codice_comune==""
	
		keep ret_p* anno codice_comune
		duplicates drop
		
		duplicates tag codice_comune, gen(t1)
		assert t1==0
		drop t1
		
		foreach j of numlist 10 25 50 75 90 {
		    label variable ret_p`j' "`j'th pct Wage"
			gen lret_p`j'=ln(ret_p`j')
			label variable lret_p`j' "Ln(`j'th pct Wage)"
		}
		
		
		compress
		save "data\percentili_wage`num'.dta", replace
	}
	

	* Append
	use "data\percentili_wage1983.dta", clear
	foreach num of numlist 1984/2020 {
		append using "data\percentili_wage`num'.dta"
	}
	
	replace codice_comune=strtrim(codice_comune)
	drop if codice_comune==""
	
	compress
	save "data\percentili_wage_1983_2020.dta", replace

	* Erase
	foreach num of numlist 1983/2020 {
		erase "data\percentili_wage`num'.dta"
	}
	erase  "data\codice_comune_id_az.dta"
	
	**** 5) GENERATE moving average
		
	use "data\visitinps_aziende_annuali_ante_2005.dta", clear
	
	keep dipendenti anno* codice_comune retribuzione_complessiva data*
foreach num of numlist 2005/2020 {
		append using "data\visitinps_aziende_annuali_`num'.dta"
		keep dipendenti anno* codice_comune retribuzione_complessiva data*
	}
	
	tostring data_costituzione, replace
	gen anno_cost=substr(data_costituzione, 1, 4)
	destring anno_cost, replace
	
	
	foreach i of numlist 1/10 {
		gen anno_tm`i'=anno-`i'
	}
	
	gen dip_m0_n=dipendenti if anno_cost==anno
	gen dip_m0_o=dipendenti if anno_cost!=anno	
	
	gen dip_m1_n=dipendenti if anno_cost==anno | anno_cost==anno_tm1
	gen dip_m1_o=dipendenti if anno_cost!=anno & anno_cost!=anno_tm1
	
	gen dip_m2_n=dipendenti if anno_cost==anno | anno_cost==anno_tm1 | anno_cost==anno_tm2
	gen dip_m2_o=dipendenti if anno_cost!=anno & anno_cost!=anno_tm1 & anno_cost!=anno_tm2
	
	gen dip_m3_n=dipendenti if anno_cost==anno | anno_cost==anno_tm1 | anno_cost==anno_tm2 | anno_cost==anno_tm3
	gen dip_m3_o=dipendenti if anno_cost!=anno & anno_cost!=anno_tm1 & anno_cost!=anno_tm2 & anno_cost!=anno_tm3
	
	gen dip_m4_n=dipendenti if anno_cost==anno | anno_cost==anno_tm1 | anno_cost==anno_tm2 | anno_cost==anno_tm3 | anno_cost==anno_tm4
	gen dip_m4_o=dipendenti if anno_cost!=anno & anno_cost!=anno_tm1 & anno_cost!=anno_tm2 & anno_cost!=anno_tm3 & anno_cost!=anno_tm4
	
	gen dip_m5_n=dipendenti if anno_cost==anno | anno_cost==anno_tm1 | anno_cost==anno_tm2 | anno_cost==anno_tm3 | anno_cost==anno_tm4 | anno_cost==anno_tm5
	gen dip_m5_o=dipendenti if anno_cost!=anno & anno_cost!=anno_tm1 & anno_cost!=anno_tm2 & anno_cost!=anno_tm3 & anno_cost!=anno_tm4 & anno_cost!=anno_tm5
	
	gen dip_m9_n=dipendenti if anno_cost==anno | anno_cost==anno_tm1 | anno_cost==anno_tm2 | anno_cost==anno_tm3 | anno_cost==anno_tm4 | anno_cost==anno_tm5 | anno_cost==anno_tm6 | anno_cost==anno_tm7 | anno_cost==anno_tm8 | anno_cost==anno_tm9
	gen dip_m9_o=dipendenti if anno_cost!=anno & anno_cost!=anno_tm1 & anno_cost!=anno_tm2 & anno_cost!=anno_tm3 & anno_cost!=anno_tm4 & anno_cost!=anno_tm5 & anno_cost!=anno_tm6 & anno_cost!=anno_tm7 & anno_cost!=anno_tm8 & anno_cost!=anno_tm9
	 
	 gen ret_tot_m0_n=retribuzione_complessiva if anno_cost==anno
	gen ret_tot_m0_o=retribuzione_complessiva if anno_cost!=anno	
	
	gen ret_tot_m1_n=retribuzione_complessiva if anno_cost==anno | anno_cost==anno_tm1
	gen ret_tot_m1_o=retribuzione_complessiva if anno_cost!=anno & anno_cost!=anno_tm1
	
	gen ret_tot_m2_n=retribuzione_complessiva if anno_cost==anno | anno_cost==anno_tm1 | anno_cost==anno_tm2
	gen ret_tot_m2_o=retribuzione_complessiva if anno_cost!=anno & anno_cost!=anno_tm1 & anno_cost!=anno_tm2
	
	gen ret_tot_m3_n=retribuzione_complessiva if anno_cost==anno | anno_cost==anno_tm1 | anno_cost==anno_tm2 | anno_cost==anno_tm3
	gen ret_tot_m3_o=retribuzione_complessiva if anno_cost!=anno & anno_cost!=anno_tm1 & anno_cost!=anno_tm2 & anno_cost!=anno_tm3
	
	gen ret_tot_m4_n=retribuzione_complessiva if anno_cost==anno | anno_cost==anno_tm1 | anno_cost==anno_tm2 | anno_cost==anno_tm3 | anno_cost==anno_tm4
	gen ret_tot_m4_o=retribuzione_complessiva if anno_cost!=anno & anno_cost!=anno_tm1 & anno_cost!=anno_tm2 & anno_cost!=anno_tm3 & anno_cost!=anno_tm4
	
	gen ret_tot_m5_n=retribuzione_complessiva if anno_cost==anno | anno_cost==anno_tm1 | anno_cost==anno_tm2 | anno_cost==anno_tm3 | anno_cost==anno_tm4 | anno_cost==anno_tm5
	gen ret_tot_m5_o=retribuzione_complessiva if anno_cost!=anno & anno_cost!=anno_tm1 & anno_cost!=anno_tm2 & anno_cost!=anno_tm3 & anno_cost!=anno_tm4 & anno_cost!=anno_tm5
	
	gen ret_tot_m9_n=retribuzione_complessiva if anno_cost==anno | anno_cost==anno_tm1 | anno_cost==anno_tm2 | anno_cost==anno_tm3 | anno_cost==anno_tm4 | anno_cost==anno_tm5 | anno_cost==anno_tm6 | anno_cost==anno_tm7 | anno_cost==anno_tm8 | anno_cost==anno_tm9
	gen ret_tot_m9_o=retribuzione_complessiva if anno_cost!=anno & anno_cost!=anno_tm1 & anno_cost!=anno_tm2 & anno_cost!=anno_tm3 & anno_cost!=anno_tm4 & anno_cost!=anno_tm5 & anno_cost!=anno_tm6 & anno_cost!=anno_tm7 & anno_cost!=anno_tm8 & anno_cost!=anno_tm9
	
	collapse (sum) dip2=dipendenti dip_m* ret_tot_m*, by(codice_comune anno)
	replace codice_comune=strtrim(codice_comune)
	drop if codice_comune==""
	
	foreach num of numlist 1/5 9 {
	assert dip_m0_n +dip_m0_o==dip2
}

	local desinenze "m0_n m0_o m1_n m1_o m2_n m2_o m3_n m3_o m4_n m4_o m5_n m5_o m9_n m9_o"
	foreach q of local desinenze  {
		gen ret_av_`q'=ret_tot_`q'/dip_`q'
	}
	
	
	label var dip_m0_n "N Employees in firms born in that year"
	label var dip_m0_o "N Employees in firms not born in that year"
	label var dip_m1_n "N Employees in firms born in that year or the prev. year"
	label var dip_m1_o "N Employees in firms not born in that year or the prev. year"
	label var dip_m2_n "N Employees in firms born in that year or the prev. 2 years"
	label var dip_m2_o "N Employees in firms not born in that year or the prev. 2 years"
	label var dip_m3_n "N Employees in firms born in that year or the prev. 3 years"
	label var dip_m3_o "N Employees in firms not born in that year or the prev. 3 years"
	label var dip_m4_n "N Employees in firms born in that year or the prev. 4 years"
	label var dip_m4_o "N Employees in firms not born in that year or the prev. 4 years"
	label var dip_m5_n "N Employees in firms born in that year or the prev. 5 years"
	label var dip_m5_o "N Employees in firms not born in that year or the prev. 5 years"
	label var dip_m9_n "N Employees in firms born in that year or the prev. 9 years"
	label var dip_m9_o "N Employees in firms not born in that year or the prev. 9 years"
	label var ret_tot_m0_n "Wage Bill in firms born in that year"
	label var ret_tot_m0_o "Wage Bill in firms not born in that year"
	label var ret_tot_m1_n "Wage Bill in firms born in that year or the prev. year"
	label var ret_tot_m1_o "Wage Bill in firms not born in that year or the prev. year"
	label var ret_tot_m2_n "Wage Bill in firms born in that year or the prev. 2 years"
	label var ret_tot_m2_o "Wage Bill in firms not born in that year or the prev. 2 years"
	label var ret_tot_m3_n "Wage Bill in firms born in that year or the prev. 3 years"
	label var ret_tot_m3_o "Wage Bill in firms not born in that year or the prev. 3 years"
	label var ret_tot_m4_n "Wage Bill in firms born in that year or the prev. 4 years"
	label var ret_tot_m4_o "Wage Bill in firms not born in that year or the prev. 4 years"
	label var ret_tot_m5_n "Wage Bill in firms born in that year or the prev. 5 years"
	label var ret_tot_m5_o "Wage Bill in firms not born in that year or the prev. 5 years"
	label var ret_tot_m9_n "Wage Bill in firms born in that year or the prev. 9 years"
	label var ret_tot_m9_o "Wage Bill in firms not born in that year or the prev. 9 years"
	label var ret_av_m0_n "Av. Earnings in firms born in that year"
	label var ret_av_m0_o "Av. Earnings in firms not born in that year"
	label var ret_av_m1_n "Av. Earnings in firms born in that year or the prev. year"
	label var ret_av_m1_o "Av. Earnings in firms not born in that year or the prev. year"
	label var ret_av_m2_n "Av. Earnings in firms born in that year or the prev. 2 years"
	label var ret_av_m2_o "Av. Earnings in firms not born in that year or the prev. 2 years"
	label var ret_av_m3_n "Av. Earnings in firms born in that year or the prev. 3 years"
	label var ret_av_m3_o "Av. Earnings in firms not born in that year or the prev. 3 years"
	label var ret_av_m4_n "Av. Earnings in firms born in that year or the prev. 4 years"
	label var ret_av_m4_o "Av. Earnings in firms not born in that year or the prev. 4 years"
	label var ret_av_m5_n "Av. Earnings in firms born in that year or the prev. 5 years"
	label var ret_av_m5_o "Av. Earnings in firms not born in that year or the prev. 5 years"
	label var ret_av_m9_n "Av. Earnings in firms born in that year or the prev. 9 years"
	label var ret_av_m9_o "Av. Earnings in firms not born in that year or the prev. 9 years"
	
	compress
	save "data\dip_ret_new_old.dta", replace 

	
	**** 6) GENERATE daily wage
	* Small dataset
	use "data\visitinps_anagrafica_aziende.dta", clear 
	keep id_azienda codice_comune
	duplicates drop
	compress
	save "data\codice_comune_id_az.dta", replace
	
	* Big dataset
	foreach num of numlist 1983/2004 {
		use "data\visitinps_rapporti_lavoro_annuali_`num'_corr.dta", clear
		keep id_lavoratore id_azienda imponibile giorni_retribuiti
		destring imponibile, replace force
		destring giorni_retribuiti, replace force
		collapse (sum) imponibile giorni_retribuiti, by(id_azienda id_lavoratore)
		
		merge m:1 id_azienda using "data\codice_comune_id_az.dta"
		keep if _merge==3
		
		gen wage=imponibile/giorni_retribuiti
		collapse (mean) wage, by(codice_comune)
		
		gen anno=`num'

		compress
		save "data\wage_`num'.dta", replace
		
	}
	
	foreach num of numlist 2005/2020 {
		use "data\visitinps_rapporti_lavoro_annuali_`num'.dta", clear
		
		rename comune_lavoro  codice_comune
		
		keep id_lavoratore codice_comune imponibile giorni_retribuiti id_azienda
		collapse (sum) imponibile giorni_retribuiti, by(id_azienda id_lavoratore codice_comune)
		
		gen wage=imponibile/giorni_retribuiti
		collapse (mean) wage, by(codice_comune)
		
		gen anno=`num'
		compress
		save "data\wage_`num'.dta", replace
	}
	** Append 
	use "data\wage_1983.dta", clear
	
	foreach num of numlist 1984/2020 {
		append using "data\wage_`num'.dta"
	}
	
	label var wage "Av. Daily Wage"
	compress
	save "data/daily_wage_1983_2020.dta", replace 
	
	** Erase intermediate datasets
	foreach num of numlist 1983/2020 {
		erase "data\wage_`num'.dta"
	}
	erase "data\codice_comune_id_az.dta"
	
	**** 7) GENERATE giorni retribuiti

	* Small dataset
	use "data\visitinps_anagrafica_aziende.dta", clear 
	keep id_azienda codice_comune
	duplicates drop
	compress
	save "data\codice_comune_id_az.dta", replace
	
	* Big dataset
	foreach num of numlist 1983/2004 {
		use "data\visitinps_rapporti_lavoro_annuali_`num'_corr.dta", clear
		keep giorni_retribuiti id_azienda
		destring giorni_retribuiti, replace force
		
		merge m:1 id_azienda using "data\codice_comune_id_az.dta"
		keep if _merge==3
		
		collapse (sum) giorni_retribuiti, by(codice_comune)
		
		gen anno=`num'
		compress
		save "data\giorni_anno_`num'.dta", replace
		
	}
	
	foreach num of numlist 2005/2020 {
		use "data\visitinps_rapporti_lavoro_annuali_`num'.dta", clear
		
		rename comune_lavoro  codice_comune	
		keep codice_comune giorni_retribuiti
		
		collapse (sum) giorni_retribuiti, by(codice_comune)
	
		gen anno=`num'
		
		compress
		save "data\giorni_anno_`num'.dta", replace
	}
	** Append 
	use "data\giorni_anno_1983.dta", clear
	
	foreach num of numlist 1984/2020 {
		append using "data\giorni_anno_`num'.dta"
	}
	
	label var giorni_retribuiti "Days Worked"
	
	compress
	save "data/giorni_retribuiti.dta", replace 
	
	** Erase intermediate datasets
	foreach num of numlist 1983/2017 {
		erase "data\giorni_anno_`num'.dta"
	}
	erase "data\codice_comune_id_az.dta"
	
		
	**** 8) GENERATE truncaded daily wage for lee bounds (baseline sample)
	
	* Small dataset shocks
	use "data/dataset_base_all_shocks_only_matched_muni_otherregion.dta", clear 

	keep if treated==1 & d0==1
	keep codice_comune_old anno counter_shock
	
	rename codice_comune_old codice_comune
	
	compress
	save "data/shocks_baseline.dta", replace
	
	bys codice_comune: egen max_counter=max(counter)
	keep if max_counter==counter_shock
	drop counter_shock anno
	
	save "data/shocks_baseline_shortlist.dta", replace
	
	* Small dataset
	use "data\visitinps_anagrafica_aziende.dta", clear 
	keep id_azienda codice_comune
	duplicates drop
	compress
	save "data\codice_comune_id_az.dta", replace
	
	* Big dataset
	foreach num of numlist 1991/2004 {
		
		if `num'<2000 {
			use "data\visitinps_rapporti_lavoro_annuali_`num'_corr.dta", clear
		}
		
		if `num'>=2000 {
			use "data\visitinps_rapporti_lavoro_annuali_`num'.dta", clear
		}	
		
		keep id_lavoratore id_azienda imponibile giorni_retribuiti
		destring imponibile, replace force
		destring giorni_retribuiti, replace force
		collapse (sum) imponibile giorni_retribuiti, by(id_azienda id_lavoratore)
		
		merge m:1 id_azienda using "data\codice_comune_id_az.dta"
		keep if _merge==3
		drop _merge
		
		merge m:1 codice_comune using "data/shocks_baseline_shortlist.dta"
		keep if _merge==3
		drop _merge
				
		gen fake_counter=_n
		expand max_counter
		bys fake_counter: gen counter_shock=_n
		
		gen wage=imponibile/giorni_retribuiti
		
		merge m:1 codice_comune counter_shock using "data/shocks_baseline.dta"
		keep if _merge==3
		drop _merge
		
		rename anno anno_shock
		gen anno=`num'
	
		gen event_time=0 if anno==anno_shock
		foreach i of numlist 1/40{
			replace event_time=`i' if anno==anno_shock+`i'
		}
		
		drop if event_time==.
		
		compress
		save "data\wage_tr_`num'.dta", replace
		
	}
	
	foreach num of numlist 2005/2020 {
		use "data\visitinps_rapporti_lavoro_annuali_`num'.dta", clear
		
		rename comune_lavoro  codice_comune
		
		keep id_lavoratore codice_comune imponibile giorni_retribuiti id_azienda
		collapse (sum) imponibile giorni_retribuiti, by(id_azienda id_lavoratore codice_comune)
				
		merge m:1 codice_comune using "data/shocks_baseline_shortlist.dta"
		keep if _merge==3
		drop _merge
				
		gen fake_counter=_n
		expand max_counter
		bys fake_counter: gen counter_shock=_n
		
		gen wage=imponibile/giorni_retribuiti
		
		merge m:1 codice_comune counter_shock using "data/shocks_baseline.dta"
		keep if _merge==3
		drop _merge
		
		rename anno anno_shock
		gen anno=`num'
		
		gen event_time=0 if anno==anno_shock
		foreach i of numlist 1/40{
			replace event_time=`i' if anno==anno_shock+`i'
		}
		
		drop if event_time==.
		
		compress
		save "data\wage_tr_`num'.dta", replace
	}
	
	** Append 
	use "data\wage_tr_1991.dta", clear
	drop id_azienda
	
	foreach num of numlist 1992/2020 {
		append using "data\wage_tr_`num'.dta"
		drop id_azienda
	}
	
	gen cpi=.
	replace cpi=32.57902 if anno==1983
	replace cpi=36.09576 if anno==1984
	replace cpi=39.41873 if anno==1985
	replace cpi=41.7143 if anno==1986
	replace cpi=43.6946 if anno==1987
	replace cpi=45.90478 if anno==1988
	replace cpi=48.77834 if anno==1989

	replace cpi=51.92776 if anno==1990
	replace cpi=55.17325 if anno==1991
	replace cpi=58.08121 if anno==1992
	replace cpi=60.76847 if anno==1993
	replace cpi=63.23071 if anno==1994
	replace cpi=66.54111 if anno==1995
	replace cpi=69.2074 if anno==1996
	replace cpi=70.62138 if anno==1997
	replace cpi=72.00208 if anno==1998
	replace cpi=73.19981 if anno==1999

	replace cpi=75.05739 if anno==2000
	replace cpi=77.14787 if anno==2001
	replace cpi=79.0498 if anno==2002
	replace cpi=81.16246 if anno==2003
	replace cpi=82.9535 if anno==2004
	replace cpi=84.60037 if anno==2005
	replace cpi=86.36923 if anno==2006
	replace cpi=87.94956 if anno==2007
	replace cpi=90.89397 if anno==2008
	replace cpi=91.59818 if anno==2009

	replace cpi=92.99553 if anno==2010
	replace cpi=95.5814 if anno==2011
	replace cpi=98.48837 if anno==2012
	replace cpi=99.68993 if anno==2013
	replace cpi=99.93023 if anno==2014
	replace cpi=99.96899 if anno==2015
	replace cpi=99.875 if anno==2016
	replace cpi=101.1 if anno==2017
	replace cpi=102.25 if anno==2018
	replace cpi=102.875 if anno==2019
	replace cpi=102.7333 if anno==2020
	assert cpi!=.
	
	* real earngings
	foreach var of varlist wage imponibile {
		replace `var'=`var'*100/cpi
	}
	
	gen wage_tr=.
	gen ret_av_tr=.
	
	sum event_time
	local up_event= `r(max)'
	foreach num of numlist 0/`up_event' {
		
		* These numbers are the effect sizes on log employment for the baseline specification (with weights)
		if `num'==0 {
			global ppp=2 // effect size: 0.019
		}
		
		if `num'==1 {
			global ppp=2 // effect size: 0.022
		}
		
		if `num'==2 {
			global ppp=2 // effect size: 0.024
		}
		
		if `num'==3 {
			global ppp=7 // effect size: 0.07
		}
		
		if `num'==4 {
			global ppp=10 // effect size: 0.096
		}
		
		if `num'==5 {
			global ppp=12 // effect size: 0.117
		}
		
		if `num'==6 {
			global ppp=14 // effect size: 0.144
		}
		
		if `num'==7 {
			global ppp=16 // effect size: 0.164
		}
		
		if `num'==8 {
			global ppp=16 // effect size: 0.162
		}
		
		if `num'>=9 {
			global ppp=17 // effect size: 0.169
		}
		
		_pctile(wage) if event_time==`num', p(${ppp})
		local pct=`r(r1)'
		di "WAGE NUM:`num'. PCT: `r(r1)'==`pct'"
		replace wage_tr= wage if wage>`pct' & event_time==`num'
		
		_pctile(imponibile) if event_time==`num', p(${ppp})
		local pct=`r(r1)'
		di "IMPONIBILE NUM:`num'. PCT: `r(r1)'==`pct'"
		replace ret_av_tr= imponibile if imponibile>`pct' & event_time==`num'
	}
	
	collapse (mean) wage_check=wage ret_av_tr wage_tr, by(codice_comune counter_shock event_time)
	
	label var wage_tr "Av. Daily Wage (truncated)"
	label var ret_av_tr "Av. Earnings (truncated)"
	
	rename codice_comune codice_comune_old
	rename counter_shock counter
	
	compress
	save "data/daily_wage_tr_1983_2020.dta", replace 
	
	use "data/daily_wage_tr_1983_2020.dta", clear
	rename counter counter_shock
	rename  codice_comune_old codice_comune
	merge m:1 counter_shock codice_comune using "data/shocks_baseline.dta"
	assert _merge==3
	drop _merge
	bys codice_comune (counter_shock event_time): gen obs=_n
	rename anno anno_shock
	gen anno=anno_shock+ event_time
	drop event_time obs
	
	drop counter*
	compress
	save "data/daily_wage_tr_1983_2020_anno.dta", replace
	

	** Erase intermediate datasets
	foreach num of numlist 1983/2020 {
		erase "data\wage_tr_`num'.dta"
	}
	erase "data\codice_comune_id_az.dta"
	
		**** 9) GENERATE Workers' Exits and sex by AGE
	* Small dataset
	use "data\visitinps_anagrafica_aziende.dta", clear 
	keep id_azienda codice_comune
	duplicates drop
	compress
	save "data\codice_comune_id_az.dta", replace
	
	* Big dataset
	foreach num of numlist 1983/1999 {
	
		use "data\visitinps_rapporti_lavoro_annuali_`num'_corr.dta", clear
		keep id_lavoratore id_azienda imponibile giorni_retribuiti
		destring imponibile, replace force
		destring giorni_retribuiti, replace force
		collapse (sum) imponibile giorni_retribuiti, by(id_azienda id_lavoratore)
		gen wage=imponibile/giorni_retribuiti
	
		merge m:1 id_azienda using "data\codice_comune_id_az.dta"
		keep if _merge==3
		
		collapse (sum) imponibile (mean) wage, by(id_lavoratore codice_comune)
		
		gen id_soggetto=id_lavoratore
		merge m:1 id_soggetto using "data\visitinps_anagrafica.dta", keepusing(anno_nascita sesso)
		drop if _merge==2
		drop _merge
		drop id_soggetto
		
		egen median_anno=median(anno_nascita)
		replace anno_nascita=median_anno if anno_nascita==.
		drop median_anno
		
		gen anno=`num'
		gen age=anno-anno_nascita 
		compress
		save "data\id_lav_anno_`num'.dta", replace
		
	}
	
	foreach num of numlist 2000/2020 { 
		
		use "data\visitinps_rapporti_lavoro_annuali_`num'.dta", clear
		
		rename comune_lavoro  codice_comune
		
		keep id_lavoratore codice_comune imponibile giorni_retribuiti id_azienda
		destring imponibile, replace force
		
		collapse (sum) imponibile giorni_retribuiti, by(id_azienda id_lavoratore codice_comune)
		gen wage=imponibile/giorni_retribuiti
		
		collapse (sum) imponibile (mean) wage, by(id_lavoratore codice_comune)
		
		
		gen id_soggetto=id_lavoratore
		merge m:1 id_soggetto using "data\visitinps_anagrafica.dta", keepusing(anno_nascita sesso)
		drop if _merge==2
		drop _merge
		drop id_soggetto
		
		egen median_anno=median(anno_nascita)
		replace anno_nascita=median_anno if anno_nascita==.
		drop median_anno
		
		gen anno=`num'
		gen age=anno-anno_nascita 
		compress
		save "data\id_lav_anno_`num'.dta", replace
	}
	
	** Append 
	use "data\id_lav_anno_1983.dta", clear
	
	foreach num of numlist 1984/2020 {
		append using "data\id_lav_anno_`num'.dta"
	}
	
	* Generate an indicator for the last year the worker was employed. If the last
	* time a worker appears in INPS has two jobs in two different municipalities,
	* I code both as 1
	bys id_lavoratore: egen max_year=max(anno)
	gen last_e=1 if anno==max_year
	
	bys id_lavoratore: egen check=total(last_e)
	assert check>=1
	drop check
	
	replace last_e=. if anno==2020 
	
	preserve
		keep if last_e==1
		drop last_e anno_nascita
		compress
		save "data/workers_last_year.dta", replace
	restore
	
	gen last_e30=1 if last_e==1 & age<=30
	gen last_e3140=1 if last_e==1 & age>30 & age<=40
	gen last_e4150=1 if last_e==1 & age>40 & age<=50
	gen last_e51=1 if last_e==1 & age>50
	
	gen last_eM=1 if last_e==1 & sesso=="M"
	gen last_e30M=1 if last_e==1 & age<=30 & sesso=="M"
	gen last_e3140M=1 if last_e==1 & age>30 & age<=40 & sesso=="M"
	gen last_e4150M=1 if last_e==1 & age>40 & age<=50 & sesso=="M"
	gen last_e51M=1 if last_e==1 & age>50 & sesso=="M"
	
	
	gen long ret_last=imponibile if last_e==1
	gen long ret_not_last=imponibile if last_e!=1
	
	gen wage_last=wage if last_e==1
	gen wage_not_last=wage if last_e!=1
	
	gen age_last=age if last_e==1
	gen age_not_last=age if last_e!=1
	
	gen male=(sesso=="M")
	gen male_last=male if last_e==1
	gen male_not_last=male if last_e!=1
	
	drop wage
	
	replace codice_comune=strtrim(codice_comune)
	drop if codice_comune==""
	collapse (sum) last* ret* (mean) wage* age_* male_*, by(codice_comune anno)
	
	assert last_e ==last_e30 +last_e3140 +last_e4150 +last_e51
	
	gen ret_av_last =ret_last/last_e
	
	label var last_e "N of Workers' Exits"
	label var ret_av_last "Av. Earnings Last Year"
	label var ret_last "Wage Bill Last Year"
	
	compress
	save "data/counts_exits.dta", replace 


	** Erase intermediate datasets
	foreach num of numlist 1983/2017 {
		erase "data\id_lav_anno_`num'.dta"
	}
	erase "data\codice_comune_id_az.dta"
	
	**** 10) GENERATE employment for different sectors
	
	* anagrafica
	use "data\visitinps_anagrafica_aziende_v6.dta", clear
	keep id_azienda ateco_07
	rename ateco_07 ateco_07_anag
	destring id_azienda, replace force
	compress
	save "data\anagrafica_v6_id_az_string.dta", replace
	
	
	* 1983-2004
	use "data\visitinps_aziende_annuali_ante_2005.dta", clear
	merge m:1 id_azienda using "data\anagrafica_v6_id_az_string.dta", keepusing(ateco_07) gen(m2)
	drop if m2==2
		
	tostring ateco_07, replace
	replace ateco_07=ateco_07_anag if ateco_07=="999999" | ateco_07=="0" | ateco_07=="." | ateco_07==""
	
	
	gen ateco_07_3d=substr(ateco_07,1,3)
	destring ateco_07_3d, replace
	gen ateco_07_4d=substr(ateco_07,1,4)
	destring ateco_07_4d, replace
	
	gen dip_AB=dipendenti if ateco_07_3d>=11 & ateco_07_3d<100 // ateco A & B
	gen dip_C=dipendenti if ateco_07_3d>=100 & ateco_07_3d<350 // ateco Connected
	gen dip_DE=dipendenti if ateco_07_3d>=350 & ateco_07_3d<410 // ateco D & E
	gen dip_F=dipendenti if ateco_07_3d>=410 & ateco_07_3d<450 // ateco F
	gen dip_G=dipendenti if ateco_07_3d>=450 & ateco_07_3d<490 // ateco G
	gen dip_H=dipendenti if ateco_07_3d>=490 & ateco_07_3d<550 // ateco H
	gen dip_JKLMN=dipendenti if ateco_07_3d>=550 & ateco_07_3d<840 // ateco J,K,L,M,N
	gen dip_OPQ=dipendenti if ateco_07_3d>=840 & ateco_07_3d<900 // ateco O,P,Q
	gen dip_RSTU=dipendenti if ateco_07_3d>=900 & ateco_07_3d<1000 // ateco R,S,T,U
	gen dip_Miss=dipendenti if ateco_07_3d==. // 
	
	* check
	egen dd=total(dipendenti)
	egen d2=rowtotal(dip_AB dip_C dip_DE dip_F dip_G dip_H dip_JKLMN dip_OPQ dip_RSTU dip_Miss)
	egen dd2=total(d2)
	assert dd==dd2
	drop dd dd2 d2
	
	bys id_impresa anno (id_azienda): gen obs=_n		
	gen n_imp=1 if obs==1
	gen n_imp_AB=1 if obs==1 & ateco_07_3d>=11 & ateco_07_3d<100 // ateco A & B
	gen n_imp_C=1 if obs==1 & ateco_07_3d>=100 & ateco_07_3d<350 // ateco Connected
	gen n_imp_DE=1 if obs==1 & ateco_07_3d>=350 & ateco_07_3d<410 // ateco D & E
	gen n_imp_F=1 if obs==1 & ateco_07_3d>=410 & ateco_07_3d<450 // ateco F
	gen n_imp_G=1 if obs==1 & ateco_07_3d>=450 & ateco_07_3d<490 // ateco G
	gen n_imp_H=1 if obs==1 & ateco_07_3d>=490 & ateco_07_3d<550 // ateco H
	gen n_imp_JKLMN=1 if obs==1 & ateco_07_3d>=550 & ateco_07_3d<840 // ateco J,K,L,M,N
	gen n_imp_OPQ=1 if obs==1 & ateco_07_3d>=840 & ateco_07_3d<900 // ateco O,P,Q
	gen n_imp_RSTU=1 if obs==1 & ateco_07_3d>=900 & ateco_07_3d<1000 // ateco R,S,T,U
	gen n_imp_Miss=1 if obs==1 & ateco_07_3d==. //
	
	*check
	gen a=1 if obs==1
	egen dd=total(a)
	egen d2=rowtotal(n_imp_AB n_imp_C n_imp_DE n_imp_F n_imp_G n_imp_H n_imp_JKLMN n_imp_OPQ n_imp_RSTU n_imp_Miss)
	egen dd2=total(d2)
	assert dd==dd2
	drop dd dd2 d2 a
	
	gen ret_comp_AB=retribuzione_complessiva if ateco_07_3d>=11 & ateco_07_3d<100 // ateco A & B
	gen ret_comp_C=retribuzione_complessiva if ateco_07_3d>=100 & ateco_07_3d<350 // ateco Connected
	gen ret_comp_DE=retribuzione_complessiva if ateco_07_3d>=350 & ateco_07_3d<410 // ateco D & E
	gen ret_comp_F=retribuzione_complessiva if ateco_07_3d>=410 & ateco_07_3d<450 // ateco F
	gen ret_comp_G=retribuzione_complessiva if ateco_07_3d>=450 & ateco_07_3d<490 // ateco G
	gen ret_comp_H=retribuzione_complessiva if ateco_07_3d>=490 & ateco_07_3d<550 // ateco H
	gen ret_comp_JKLMN=retribuzione_complessiva if ateco_07_3d>=550 & ateco_07_3d<840 // ateco J,K,L,M,N
	gen ret_comp_OPQ=retribuzione_complessiva if ateco_07_3d>=840 & ateco_07_3d<900 // ateco O,P,Q
	gen ret_comp_RSTU=retribuzione_complessiva if ateco_07_3d>=900 & ateco_07_3d<1000 // ateco R,S,T,U
	gen ret_comp_Miss=retribuzione_complessiva if ateco_07_3d==. // 
	
	* check
	egen dd=total(retribuzione_complessiva)
	egen d2=rowtotal(ret_comp_AB ret_comp_C ret_comp_DE ret_comp_F ret_comp_G ret_comp_H ret_comp_JKLMN ret_comp_OPQ ret_comp_RSTU ret_comp_Miss)
	egen dd2=total(d2)
	assert dd==dd2
	drop dd dd2 d2

	gen mafia=1 if ateco_07_3d>=410 & ateco_07_3d<450 // construction
	replace mafia=1 if ateco_07_3d>=380 & ateco_07_3d<410 // waste disposal
	replace mafia=1 if ateco_07_3d>=920 & ateco_07_3d<930 // gioco d'azzardo
	replace mafia=1 if ateco_07_3d>=236 & ateco_07_3d<237 // calcestruzzo
	replace mafia=1 if ateco_07_3d>=773 & ateco_07_3d<774 // nolo a freddo di macchinari
	replace mafia=1 if ateco_07=="259930" // lavorati in ferro
	replace mafia=1 if ateco_07_3d>=494 & ateco_07_3d<495 // trasporti merci
	replace mafia=1 if ateco_07_3d>=502 & ateco_07_3d<503 // trasporti merci
	
	gen dip_mafia=dipendenti if mafia==1
	gen dip_nomafia=dipendenti if mafia!=1
	gen n_imp_mafia=1 if obs==1 & mafia==1
	gen n_imp_nomafia=1 if obs==1 & mafia!=1
	gen ret_comp_mafia=retribuzione_complessiva if mafia==1
	gen ret_comp_nomafia=retribuzione_complessiva if mafia!=1
	
	* check
	egen dd=total(dipendenti)
	egen d2=rowtotal(dip_mafia dip_nomafia)
	egen dd2=total(d2)
	assert dd==dd2
	drop dd dd2 d2
	
	egen dd=total(retribuzione_complessiva)
	egen d2=rowtotal(ret_comp_mafia ret_comp_nomafia)
	egen dd2=total(d2)
	assert dd==dd2
	drop dd dd2 d2
	
	gen a=1 if obs==1
	egen dd=total(a)
	egen d2=rowtotal(n_imp_mafia n_imp_nomafia)
	egen dd2=total(d2)
	assert dd==dd2
	drop dd dd2 d2 a
	
	collapse (sum) dipendenti dip_* n_imp n_imp_* ret_comp*, by(codice_comune anno)
		
		local desinenze "AB C DE F G H JKLMN OPQ RSTU Miss mafia nomafia"
		foreach d of local desinenze {
			gen ret_av_`d'= ret_comp_`d'/dip_`d'
			label var ret_av_`d' "Av. Wage Bill in Sec `d'"
			label var ret_comp_`d' "Wage Bill in Sec `d'"
			label var n_imp_`d' "N Firms in Sec `d'"
			label var dip_`d' "N Employees in Sec `d'"
		}
		
		rename dipendent dip_tot_shares
		egen d2=rowtotal(dip_AB dip_C dip_DE dip_F dip_G dip_H dip_JKLMN dip_OPQ dip_RSTU dip_Miss)
		egen d3=rowtotal(dip_mafia dip_nomafia)
		assert d2==d3
		assert dip_tot_shares==d2
		drop d2 d3

		rename n_imp n_imp_tot_shares
		egen d2=rowtotal(n_imp_AB n_imp_C n_imp_DE n_imp_F n_imp_G n_imp_H n_imp_JKLMN n_imp_OPQ n_imp_RSTU n_imp_Miss)
		egen d3=rowtotal(n_imp_mafia n_imp_nomafia)
		assert d2==d3
		assert n_imp_tot_shares==d2
		drop d2 d3
		
		foreach var of varlist dip_AB- ret_av_nomafia {
			gen l`var'=ln(`var')
			local l`var' : variable label `var'
			label variable l`var' "Ln(`l`var'')"
		}
	
	compress
	save "data\sectors_1983_2004.dta", replace

	* 2005-2020

	foreach num of numlist 2005/2020 {
		
		if inrange(`num',2005,2006) {
			global dati_annuali "data\visitinps_aziende_annuali_2005_2006"
		}
		
		if inrange(`num',2007,2009) {
			global dati_annuali "data\visitinps_aziende_annuali_2007_2008_2009"
		}
		
		if inrange(`num',2010,2012) {
			global dati_annuali "data\visitinps_aziende_annuali_2010_2011_2012"
		}
		
		if inrange(`num',2013,2015) {
			global dati_annuali "data\visitinps_aziende_annuali_2013_2014_2015"
		}
		
		if inrange(`num',2016,2018) {
			global dati_annuali "data\visitinps_aziende_annuali_2016_2017_2018"
		}
		
		if inrange(`num',2019,2021) {
			global dati_annuali "data\visitinps_aziende_annuali_2019_2020_2021"
		}
		
		use "data\visitinps_aziende_annuali_`num'.dta", clear
				
		destring id_azienda, replace
		merge m:1 id_azienda using "data\anagrafica_v6_id_az_string.dta", keepusing(ateco_07) gen(m2)
		drop if m2==2
		
		tostring ateco_07, replace
		replace ateco_07=ateco_07_anag if ateco_07=="999999" | ateco_07=="0" | ateco_07=="." | ateco_07==""
		
		gen ateco_07_3d=substr(ateco_07,1,3)
		destring ateco_07_3d, replace
		gen ateco_07_4d=substr(ateco_07,1,4)
		destring ateco_07_4d, replace

		gen dip_AB=dipendenti if ateco_07_3d>=11 & ateco_07_3d<100 // ateco A & B
		gen dip_C=dipendenti if ateco_07_3d>=100 & ateco_07_3d<350 // ateco Connected
		gen dip_DE=dipendenti if ateco_07_3d>=350 & ateco_07_3d<410 // ateco D & E
		gen dip_F=dipendenti if ateco_07_3d>=410 & ateco_07_3d<450 // ateco F
		gen dip_G=dipendenti if ateco_07_3d>=450 & ateco_07_3d<490 // ateco G
		gen dip_H=dipendenti if ateco_07_3d>=490 & ateco_07_3d<550 // ateco H
		gen dip_JKLMN=dipendenti if ateco_07_3d>=550 & ateco_07_3d<840 // ateco J,K,L,M,N
		gen dip_OPQ=dipendenti if ateco_07_3d>=840 & ateco_07_3d<900 // ateco O,P,Q
		gen dip_RSTU=dipendenti if ateco_07_3d>=900 & ateco_07_3d<1000 // ateco R,S,T,U
		gen dip_Miss=dipendenti if ateco_07_3d==. //
		
		* check
		egen dd=total(dipendenti)
		egen d2=rowtotal(dip_AB dip_C dip_DE dip_F dip_G dip_H dip_JKLMN dip_OPQ dip_RSTU dip_Miss)
		egen dd2=total(d2)
		assert dd==dd2
		drop dd dd2 d2
		
		bys id_impresa anno (id_azienda): gen obs=_n		
		gen n_imp=1 if obs==1
		gen n_imp_AB=1 if obs==1 & ateco_07_3d>=11 & ateco_07_3d<100 // ateco A & B
		gen n_imp_C=1 if obs==1 & ateco_07_3d>=100 & ateco_07_3d<350 // ateco Connected
		gen n_imp_DE=1 if obs==1 & ateco_07_3d>=350 & ateco_07_3d<410 // ateco D & E
		gen n_imp_F=1 if obs==1 & ateco_07_3d>=410 & ateco_07_3d<450 // ateco F
		gen n_imp_G=1 if obs==1 & ateco_07_3d>=450 & ateco_07_3d<490 // ateco G
		gen n_imp_H=1 if obs==1 & ateco_07_3d>=490 & ateco_07_3d<550 // ateco H
		gen n_imp_JKLMN=1 if obs==1 & ateco_07_3d>=550 & ateco_07_3d<840 // ateco J,K,L,M,N
		gen n_imp_OPQ=1 if obs==1 & ateco_07_3d>=840 & ateco_07_3d<900 // ateco O,P,Q
		gen n_imp_RSTU=1 if obs==1 & ateco_07_3d>=900 & ateco_07_3d<1000 // ateco R,S,T,U
		gen n_imp_Miss=1 if obs==1 & ateco_07_3d==. // 
		
		*check
		gen a=1 if obs==1
		egen dd=total(a)
		egen d2=rowtotal(n_imp_AB n_imp_C n_imp_DE n_imp_F n_imp_G n_imp_H n_imp_JKLMN n_imp_OPQ n_imp_RSTU n_imp_Miss)
		egen dd2=total(d2)
		assert dd==dd2
		drop dd dd2 d2 a
		
		gen ret_comp_AB=retribuzione_complessiva if ateco_07_3d>=11 & ateco_07_3d<100 // ateco A & B
		gen ret_comp_C=retribuzione_complessiva if ateco_07_3d>=100 & ateco_07_3d<350 // ateco Connected
		gen ret_comp_DE=retribuzione_complessiva if ateco_07_3d>=350 & ateco_07_3d<410 // ateco D & E
		gen ret_comp_F=retribuzione_complessiva if ateco_07_3d>=410 & ateco_07_3d<450 // ateco F
		gen ret_comp_G=retribuzione_complessiva if ateco_07_3d>=450 & ateco_07_3d<490 // ateco G
		gen ret_comp_H=retribuzione_complessiva if ateco_07_3d>=490 & ateco_07_3d<550 // ateco H
		gen ret_comp_JKLMN=retribuzione_complessiva if ateco_07_3d>=550 & ateco_07_3d<840 // ateco J,K,L,M,N
		gen ret_comp_OPQ=retribuzione_complessiva if ateco_07_3d>=840 & ateco_07_3d<900 // ateco O,P,Q
		gen ret_comp_RSTU=retribuzione_complessiva if ateco_07_3d>=900 & ateco_07_3d<1000 // ateco R,S,T,U
		gen ret_comp_Miss=retribuzione_complessiva if ateco_07_3d==. //
		
		* check
		egen dd=total(retribuzione_complessiva)
		egen d2=rowtotal(ret_comp_AB ret_comp_C ret_comp_DE ret_comp_F ret_comp_G ret_comp_H ret_comp_JKLMN ret_comp_OPQ ret_comp_RSTU ret_comp_Miss)
		egen dd2=total(d2)
		assert dd==dd2
		drop dd dd2 d2
		
		gen mafia=1 if ateco_07_3d>=410 & ateco_07_3d<450 // construction
		replace mafia=1 if ateco_07_3d>=380 & ateco_07_3d<410 // waste disposal
		replace mafia=1 if ateco_07_3d>=920 & ateco_07_3d<930 // gioco d'azzardo
		replace mafia=1 if ateco_07_3d>=236 & ateco_07_3d<237 // calcestruzzo
		replace mafia=1 if ateco_07_3d>=773 & ateco_07_3d<774 // nolo a freddo di macchinari
		replace mafia=1 if ateco_07=="259930" // lavorati in ferro
		replace mafia=1 if ateco_07_3d>=494 & ateco_07_3d<495 // trasporti merci
		replace mafia=1 if ateco_07_3d>=502 & ateco_07_3d<503 // trasporti merci
		
		gen dip_mafia=dipendenti if mafia==1
		gen dip_nomafia=dipendenti if mafia!=1
		gen n_imp_mafia=1 if obs==1 & mafia==1
		gen n_imp_nomafia=1 if obs==1 & mafia!=1
		gen ret_comp_mafia=retribuzione_complessiva if mafia==1
		gen ret_comp_nomafia=retribuzione_complessiva if mafia!=1
		
		* check
		egen dd=total(dipendenti)
		egen d2=rowtotal(dip_mafia dip_nomafia)
		egen dd2=total(d2)
		assert dd==dd2
		drop dd dd2 d2
		
		egen dd=total(retribuzione_complessiva)
		egen d2=rowtotal(ret_comp_mafia ret_comp_nomafia)
		egen dd2=total(d2)
		assert dd==dd2
		drop dd dd2 d2
		
		gen a=1 if obs==1
		egen dd=total(a)
		egen d2=rowtotal(n_imp_mafia n_imp_nomafia)
		egen dd2=total(d2)
		assert dd==dd2
		drop dd dd2 d2 a
	
		collapse (sum) dipendenti dip_* n_imp n_imp_* ret_comp*, by(codice_comune anno)
		
		local desinenze "AB C DE F G H JKLMN OPQ RSTU Miss mafia nomafia"
		foreach d of local desinenze {
			gen ret_av_`d'= ret_comp_`d'/dip_`d'
			label var ret_av_`d' "Av. Wage Bill in Sec `d'"
			label var ret_comp_`d' "Wage Bill in Sec `d'"
			label var n_imp_`d' "N Firms in Sec `d'"
			label var dip_`d' "N Employees in Sec `d'"
		}
		
		rename dipendent dip_tot_shares
		egen d2=rowtotal(dip_AB dip_C dip_DE dip_F dip_G dip_H dip_JKLMN dip_OPQ dip_RSTU dip_Miss)
		egen d3=rowtotal(dip_mafia dip_nomafia)
		assert d2==d3
		assert dip_tot_shares==d2
		drop d2 d3
		rename n_imp n_imp_tot_shares
		egen d2=rowtotal(n_imp_AB n_imp_C n_imp_DE n_imp_F n_imp_G n_imp_H n_imp_JKLMN n_imp_OPQ n_imp_RSTU n_imp_Miss)
		egen d3=rowtotal(n_imp_mafia n_imp_nomafia)
		assert d2==d3
		assert n_imp_tot_shares==d2
		drop d2 d3
		
		foreach var of varlist dip_AB- ret_av_nomafia {
			gen l`var'=ln(`var')
			local l`var' : variable label `var'
			label variable l`var' "Ln(`l`var'')"
		}

		compress
		save "data\sectors_`num'.dta", replace
	}


	* Append
	use "data\sectors_1983_2004.dta", clear
	foreach num of numlist 2005/2020 {
		append using "data\sectors_`num'.dta"
	}
	
	replace codice_comune=strtrim(codice_comune)
	drop if codice_comune==""
	
	compress
	save "data\sectors_1983_2020.dta", replace

	* Erase
	erase "data\sectors_1983_2004.dta"
	foreach num of numlist 2005/2020 {
		erase "data\sectors_`num'.dta"
	}	
	erase "data\anagrafica_v6_id_az_string.dta"
	
	**** 11) GENERATE outcomes appaltatori (baseline sample)
	* Small Dataset with list of all shocks
	use "data_import/Comuni_commissariati_jan2017.dta", clear
	
	rename year_shock anno
	rename Codicecatastaledelcomune codice_comune
	
	* My data on appaltatori ends in 2016
	keep if anno<=2016
	replace comune="leini'" if comune=="Leini"
	replace comune="reggio calabria" if comune=="Reggio di Calabria"
	
	replace comune=lower(comune)
	
	keep if anno>=2000 & anno<=2016
	gen a=1 
	bys codice_comune: egen n_shocks=total(a)
	drop a
	
	* Small dataset with one line per muni for the shocks between 2000 and 2016
	bys comune: egen first_shock=min(anno)
	keep comune n_shocks first_shock
	duplicates drop
	
	compress
	save "data/Comuni_commissariati_jan2017_small_app_list_2000_2016.dta", replace
	
	* Small dataset anagrafica imprese
	use "G:\Dati_Visitinps\1.anagrafiche\anagrafica aziende\visitinps_anagrafica_aziende_v6\visitinps_anagrafica_aziende_v6.dta", clear
	
	keep if id_azienda==id_azienda_madre
	* if there are multiple id_azienda, I keep the oldest
	tostring data_costituzione, replace
	gen anno_cost=substr(data_costituzione,1,4)
	destring anno_cost, replace
	
	bys id_impresa: egen min_cost=min(anno_cost)
	keep if anno_cost==min_cost
	
	keep forma_giuridica id_impresa codice_comune comune provincia_sede ateco_07 anno_cost
	duplicates drop
	
	bys id_impresa (forma ateco): gen obs=_n
	bys id_impresa (forma ateco): gen obs_M=_N
	
	keep if obs==obs_M
	drop obs*
	
	duplicates tag id_impresa, gen(t1)
	assert t1==0
	drop t1
	
	compress
	save "data\visitinps_anagrafica_aziende_v6_unique_id_impresa.dta", replace
	
	* List of muni in matched sample between 2000 and 2016
	use "data/dataset_base_all_shocks_only_matched_muni_otherregion.dta", clear
	replace comune=lower(comune)
	
	keep if d0==1 & anno>=2000 & anno<=2016
	keep comune treated anno
	duplicates drop
	
	bys comune: egen anno_max=max(anno)
	keep if anno==anno_max
	
	replace comune=strtrim(comune)
	replace comune="cascinette di ivrea" if comune=="cascinette d'ivrea"
	replace comune="leini'" if comune=="leini"
	replace comune="monte san giovanni campano" if comune=="monte san giovanni camp"
	replace comune="reggio calabria" if comune=="reggio di calabria"
	replace comune="rodengo saiano" if comune=="rodengo-saiano"
	
	rename anno first_shock
	compress
	save "data/lista_comuni_anno_2000_2016_otherregion.dta", replace

	
	*** Outcomes for IMPRESE APPALTATRICI 
	use "data\visitinps_dati_aggiudicazioni_cleaned_inps.dta", clear
	append using "data\visitinps_dati_aggiudicati_ante2008_clean_inps.dta"
	
	replace comune=strtrim(comune)

	
	merge m:1 comune using "data/lista_comuni_anno_2000_2016_otherregion.dta"
	drop if _merge==2
	
	gen lsf_l=(lsf=="Lavori")
	gen lsf_s=(lsf=="Servizi")
	gen lsf_f=(lsf=="Forniture")
	gen lsf_m=(lsf=="999")
	
	gen matched=1 if _merge==3	
	bys cf: egen matched_company=mean(matched)
	replace matched=0 if matched==.
	replace matched_company=0 if matched_company==.
	
	gen mese=substr(data_aggiudicazione,1,2) if substr(data_aggiudicazione,3,1)=="/"
	replace mese=substr(data_aggiudicazione,1,1) if substr(data_aggiudicazione,2,1)=="/"
	replace mese=substr(data1,6,2) if substr(data1,5,1)=="/" & mese==""
	destring mese, replace
	gen anno_agg=substr(data_aggiudicazione,-4,4)
	destring anno_agg, replace
	gen giorno=substr(data_aggiudicazione,-7,2) if substr(data_aggiudicazione,-8,1)=="/"
	replace giorno=substr(data_aggiudicazione,-6,1) if substr(data_aggiudicazione,-7,1)=="/"
	replace giorno=substr(data1,9,2) if substr(data1,5,1)=="/" & giorno==""
	destring giorno, replace
	
	gen data_agg_clean=mdy(mese, giorno, anno_agg)
	format data_agg_clean %tdnn/dd/YY
	drop data_aggiudicazione
	rename data_agg_clean data_aggiudicazione
	
	drop if anno_agg<2000 | anno_agg>2016
	
	drop fake_time
	bys comune cf (data_aggiudicazione): gen fake_time=_n	
	sort comune cf fake_time
	
	
	gen a=1 if matched==1 & anno_agg<first_shock
	gen won_pre_temp=1 if matched==1 & anno_agg<first_shock
	bys cf: egen won_pre=total(won_pre_temp)
	replace won_pre=1 if won_pre>1
	drop won_pre_temp
	gen won_post_temp=1 if matched==1 & anno_agg>=first_shock
	bys cf: egen won_post=total(won_post_temp)
	replace won_post=1 if won_post>1
	drop won_post_temp
	
	* How many times a firm won in a specific treated municipality in the pre-period
	bys cf: egen times_firm_won_pre=total(a)
	
	gen win_any=1 
	gen win_T_muni=1 if treated==1
	gen win_M_muni=1 if matched==1
	gen win_NM_muni=1 if matched==0
	
	rename importo_aggiudicazione imp_agg
	replace imp_agg=imp_agg/10^6
	gen c=1
	bys cig: egen Nappaltatori=total(c)
	gen imp_lotto_N=importo_lotto/Nappaltatori
	rename importo_lotto imp_lotto
	drop c
		
	rename cf id_impresa
	drop _merge
	merge m:1 id_impresa using "data\visitinps_anagrafica_aziende_v6_unique_id_impresa.dta", gen(m_app)
	drop if m_app==2
	
	gen same_province=(provincia==provincia_sede)
	
	gen age=anno_agg-anno_cost
	
	* Winzorize age
	local var_list "age"
	foreach var of local var_list {
		sum `var', d
		replace `var'=`r(p1)' if `var'<`r(p1)'
		replace `var'=`r(p99)' if `var'>`r(p99)' & `var'!=.
	}
	
	replace ateco_07="" if ateco_07=="999999" | ateco_07=="0" | ateco_07=="."
	
	gen ateco_07_3d=substr(ateco_07,1,3)
	destring ateco_07_3d, replace
	gen ateco_07_4d=substr(ateco_07,1,4)
	destring ateco_07_4d, replace
	
	gen at_AB=(ateco_07_3d>=11 & ateco_07_3d<100) // ateco A & B
	gen at_C=(ateco_07_3d>=100 & ateco_07_3d<350) // ateco C
	gen at_DE=(ateco_07_3d>=350 & ateco_07_3d<410) // ateco D & E
	gen at_F=(ateco_07_3d>=410 & ateco_07_3d<450) // ateco F
	gen at_G=(ateco_07_3d>=450 & ateco_07_3d<490) // ateco G
	gen at_H=(ateco_07_3d>=490 & ateco_07_3d<550) // ateco H
	gen at_JKLMN=(ateco_07_3d>=550 & ateco_07_3d<840) // ateco J,K,L,M,N
	gen at_OPQ=(ateco_07_3d>=840 & ateco_07_3d<900) // ateco O,P,Q
	gen at_RSTU=(ateco_07_3d>=900 & ateco_07_3d<1000) // ateco R,S,T,U
	gen at_Miss=(ateco_07_3d==.) //
	
	preserve
		drop if forma_giuridica==""
		keep id_impresa forma_giuridica
		duplicates drop
		save "data\forma giuridica.dta", replace
	restore
	
	preserve 
		keep if matched==1 
		keep id_impresa anno
		duplicates drop
		compress
		save "data\app_id.dta", replace
	restore
	
	preserve 
		keep if matched==1 & won_pre==1
		keep id_impresa treated first_shock
		duplicates drop
		bys id_impresa: egen ffirst_shock=min(first_shock)
		keep if ffirst_shock==first_shock 
		drop ffirst_shock
		duplicates tag id_impresa, gen(t1)
		drop if t1==1 & treated==0 
		compress
		save "data\app_id_won_pre.dta", replace
	restore
	
	compress
	save "data\app_temp.dta", replace
	
	**** Build time varying outcomes
	* 2000 to 2004
	global dati_annuali "data\visitinps_aziende_annuali_ante_2005"
	use "data\visitinps_aziende_annuali_ante_2005.dta", clear
	keep if anno>=2000
	
	keep id_impresa anno dipendenti retribuzione_complessiva
	
	collapse (sum) dip=dipendenti ret_comp=retribuzione_complessiva, by(id_impresa anno)
	gen ret_av=ret_comp/dip
	
	merge m:1 id_impresa anno using "data\app_id.dta"
	keep if _merge==3
	drop _merge
	compress 	
	save "data\app_timevarying_2000_2004.dta", replace
	
	* 2005-2016
	foreach num of numlist 2005/2016 {
		
		if inrange(`num',2005,2006) {
			global dati_annuali "data\visitinps_aziende_annuali_2005_2006"
		}
		
		if inrange(`num',2007,2009) {
			global dati_annuali "data\visitinps_aziende_annuali_2007_2008_2009"
		}
		
		if inrange(`num',2010,2012) {
			global dati_annuali "data\visitinps_aziende_annuali_2010_2011_2012"
		}
		
		if inrange(`num',2013,2015) {
			global dati_annuali "data\visitinps_aziende_annuali_2013_2014_2015"
		}
		
		if inrange(`num',2016,2018) {
			global dati_annuali "data\visitinps_aziende_annuali_2016_2017_2018"
		}
		
		if inrange(`num',2019,2021) {
			global dati_annuali "data\visitinps_aziende_annuali_2019_2020_2021"
		}
		
		use "data\visitinps_aziende_annuali_`num'.dta"
		keep id_impresa anno dipendenti retribuzione_complessiva
	
		collapse (sum) dip=dipendenti ret_comp=retribuzione_complessiva, by(id_impresa anno)
		gen ret_av=ret_comp/dip
		
		merge m:1 id_impresa anno using "data\app_id.dta"
		keep if _merge==3
		drop _merge
		compress 	
		save "data\app_timevarying_`num'.dta", replace
	}
	
	* Append
	use "data\app_timevarying_2000_2004.dta", clear
	foreach num of numlist 2005/2016 {
		append using "data\app_timevarying_`num'.dta"
	}
	
	gen cpi=.
	replace cpi=32.57902 if anno==1983
	replace cpi=36.09576 if anno==1984
	replace cpi=39.41873 if anno==1985
	replace cpi=41.7143 if anno==1986
	replace cpi=43.6946 if anno==1987
	replace cpi=45.90478 if anno==1988
	replace cpi=48.77834 if anno==1989

	replace cpi=51.92776 if anno==1990
	replace cpi=55.17325 if anno==1991
	replace cpi=58.08121 if anno==1992
	replace cpi=60.76847 if anno==1993
	replace cpi=63.23071 if anno==1994
	replace cpi=66.54111 if anno==1995
	replace cpi=69.2074 if anno==1996
	replace cpi=70.62138 if anno==1997
	replace cpi=72.00208 if anno==1998
	replace cpi=73.19981 if anno==1999

	replace cpi=75.05739 if anno==2000
	replace cpi=77.14787 if anno==2001
	replace cpi=79.0498 if anno==2002
	replace cpi=81.16246 if anno==2003
	replace cpi=82.9535 if anno==2004
	replace cpi=84.60037 if anno==2005
	replace cpi=86.36923 if anno==2006
	replace cpi=87.94956 if anno==2007
	replace cpi=90.89397 if anno==2008
	replace cpi=91.59818 if anno==2009

	replace cpi=92.99553 if anno==2010
	replace cpi=95.5814 if anno==2011
	replace cpi=98.48837 if anno==2012
	replace cpi=99.68993 if anno==2013
	replace cpi=99.93023 if anno==2014
	replace cpi=99.96899 if anno==2015
	replace cpi=99.875 if anno==2016
	replace cpi=101.1 if anno==2017
	replace cpi=102.25 if anno==2018
	replace cpi=102.875 if anno==2019
	replace cpi=102.7333 if anno==2020
	assert cpi!=.
	
	* real earngings
	foreach var of varlist ret_comp ret_av {
		replace `var'=`var'*100/cpi
	}
	
	compress
	save "data\app_timevarying.dta", replace
	
		
	**** Cerved
	use "data\cerved.dta", clear
	rename anno_bilancio anno
	keep if anno>=2000 & anno<=2016
	
	keep valore_aggiunto id_impresa anno
	
	merge m:1 id_impresa anno using "data\app_id.dta"
	keep if _merge==3
	drop _merge
	
	gen cpi=.
	replace cpi=32.57902 if anno==1983
	replace cpi=36.09576 if anno==1984
	replace cpi=39.41873 if anno==1985
	replace cpi=41.7143 if anno==1986
	replace cpi=43.6946 if anno==1987
	replace cpi=45.90478 if anno==1988
	replace cpi=48.77834 if anno==1989

	replace cpi=51.92776 if anno==1990
	replace cpi=55.17325 if anno==1991
	replace cpi=58.08121 if anno==1992
	replace cpi=60.76847 if anno==1993
	replace cpi=63.23071 if anno==1994
	replace cpi=66.54111 if anno==1995
	replace cpi=69.2074 if anno==1996
	replace cpi=70.62138 if anno==1997
	replace cpi=72.00208 if anno==1998
	replace cpi=73.19981 if anno==1999

	replace cpi=75.05739 if anno==2000
	replace cpi=77.14787 if anno==2001
	replace cpi=79.0498 if anno==2002
	replace cpi=81.16246 if anno==2003
	replace cpi=82.9535 if anno==2004
	replace cpi=84.60037 if anno==2005
	replace cpi=86.36923 if anno==2006
	replace cpi=87.94956 if anno==2007
	replace cpi=90.89397 if anno==2008
	replace cpi=91.59818 if anno==2009

	replace cpi=92.99553 if anno==2010
	replace cpi=95.5814 if anno==2011
	replace cpi=98.48837 if anno==2012
	replace cpi=99.68993 if anno==2013
	replace cpi=99.93023 if anno==2014
	replace cpi=99.96899 if anno==2015
	replace cpi=99.875 if anno==2016
	replace cpi=101.1 if anno==2017
	replace cpi=102.25 if anno==2018
	replace cpi=102.875 if anno==2019
	replace cpi=102.7333 if anno==2020
	assert cpi!=.
	
	* real earngings
	foreach var of varlist valore_aggiunto {
		replace `var'=`var'*100/cpi
	}
	
	compress 	
	save "data\app_timevarying_cerved.dta", replace
	
	**** Build outcomes at the muni level for imprese appaltatrici (baseline sample)
	use "data\app_temp.dta", clear
	
	merge m:1 id_impresa anno using "data\app_timevarying.dta", gen(m_temp)
	assert m_temp!=2
	
	foreach var of varlist dip ret_comp ret_av {
		replace `var'=0 if `var'==. & m_app==3
	}
	
		
	merge m:1 id_impresa anno using "data\app_timevarying_cerved.dta"
	assert _merge!=2
	gen Nappaltatori_Cerved=1 if _merge==3
	drop _merge
	
	drop Nappaltatori
	gen Nappaltatori=1 
	
	
	* Winzorize 
	local var_list "dip ret_comp ret_av imp_lotto imp_lotto_N imp_agg Nappaltatori times_firm_won_pre win_any win_T_muni win_M_muni win_NM_muni valore_aggiunto"
	foreach var of local var_list {
		sum `var', d
		replace `var'=`r(p1)' if `var'<`r(p1)'
		replace `var'=`r(p99)' if `var'>`r(p99)' & `var'!=.
	}
	
	egen n_contracts= rowtotal(win_M_muni win_NM_muni)
	
	gen va_pw=valore_aggiunto/dip
	
	replace codice_comune=strtrim(codice_comune)
	drop if codice_comune=="" | anno==.
	
	collapse (mean) age same_province dip_app=dip ret_av_app=ret_av ret_comp_app=ret_comp va_pw  ///
		(sum) Nappaltatori Nappaltatori_Cerved imp_lotto* imp_agg n_contracts win_T_muni win_M_muni win_NM_muni lsf_*, ///
			by(codice_comune anno)
	
	gen sh_appalt_Cerved=Nappaltatori_Cerved/Nappaltatori
	
	label var imp_lotto "Importo Lotto totale"
	label var imp_lotto_N "Importo Lotto spartito"
	label var imp_agg "Importo Aggiudicazione (Million)"
	label var lsf_l "Lavori"
	label var lsf_s "Servizi"
	label var lsf_f "Forniture"
	label var lsf_m "LSF Missing"
	label var age "Firm Age"
	label var Nappaltatori "N Appaltatori"
	label var n_contracts "N Public Procurement Contracts"
	label var win_T_muni "N Public Procurement Contracts in T Muni"
	label var win_M_muni "N Public Procurement Contracts in M Muni"
	label var win_NM_muni "N Public Procurement Contracts in NM Muni"
	label var dip "N Employees"
	label var ret_comp "Wage Bill (Million)"
	label var ret_av "Av. Earnings"
	label var same_province "Firm same province as Muni"
	label var va_pw "VA per Worker"
	label var sh_appalt_Cerved "Share Appaltatori in Cerved"
	
	compress 	
	save "data\outcome_appaltatori.dta", replace
	
	**** 12) GENERATE av. wage by sector
	
	* anagrafica
	use "data\visitinps_anagrafica_aziende_v6.dta", clear
	keep id_azienda ateco_07 codice_comune
	gen id_azienda_string=id_azienda
	destring id_azienda, replace force
	compress
	save "data\anagrafica_v6_id_az_string.dta", replace
	
	* Big dataset
	foreach num of numlist 1983/2004 {
		
		if `num'<2000 {
			use "data\visitinps_rapporti_lavoro_annuali_`num'_corr.dta", clear
		}
		
		if `num'>=2000 {
			use "data\visitinps_rapporti_lavoro_annuali_`num'.dta", clear
		}	
		
		keep id_lavoratore id_azienda imponibile giorni_retribuiti
		destring imponibile, replace force
		destring giorni_retribuiti, replace force
		collapse (sum) imponibile giorni_retribuiti, by(id_azienda id_lavoratore)
		
		merge m:1 id_azienda using "data\anagrafica_v6_id_az_string.dta"
		keep if _merge==3
		drop _merge
		
		tostring ateco_07, replace
	
		gen ateco_07_3d=substr(ateco_07,1,3)
		destring ateco_07_3d, replace
		gen ateco_07_4d=substr(ateco_07,1,4)
		destring ateco_07_4d, replace
		
		gen wage=imponibile/giorni_retribuiti
		
		gen wage_AB=wage if ateco_07_3d>=11 & ateco_07_3d<100 // ateco A & B
		gen wage_C=wage if ateco_07_3d>=100 & ateco_07_3d<350 // ateco Connected
		gen wage_DE=wage if ateco_07_3d>=350 & ateco_07_3d<410 // ateco D & E
		gen wage_F=wage if ateco_07_3d>=410 & ateco_07_3d<450 // ateco F
		gen wage_G=wage if ateco_07_3d>=450 & ateco_07_3d<490 // ateco G
		gen wage_H=wage if ateco_07_3d>=490 & ateco_07_3d<550 // ateco H
		gen wage_JKLMN=wage if ateco_07_3d>=550 & ateco_07_3d<840 // ateco J,K,L,M,N
		gen wage_OPQ=wage if ateco_07_3d>=840 & ateco_07_3d<900 // ateco O,P,Q
		gen wage_RSTU=wage if ateco_07_3d>=900 & ateco_07_3d<1000 // ateco R,S,T,U
		gen wage_Miss=wage if ateco_07_3d==. // 
				
		collapse (mean) wage*, by(codice_comune)
		
		gen anno=`num'

		compress
		save "data\wage_sector_`num'.dta", replace
		
	}
	
	foreach num of numlist 2005/2020 {
		use "data\visitinps_rapporti_lavoro_annuali_`num'.dta", clear
		
		rename comune_lavoro  codice_comune
		
		keep id_lavoratore codice_comune imponibile giorni_retribuiti id_azienda
		collapse (sum) imponibile giorni_retribuiti, by(id_azienda id_lavoratore codice_comune)
				
		rename id_azienda id_azienda_string
		merge m:1 id_azienda_string using "data\anagrafica_v6_id_az_string.dta", keepusing(ateco_07)
		drop if _merge==2
		
		tostring ateco_07, replace
	
		gen ateco_07_3d=substr(ateco_07,1,3)
		destring ateco_07_3d, replace
		gen ateco_07_4d=substr(ateco_07,1,4)
		destring ateco_07_4d, replace
		
		gen wage=imponibile/giorni_retribuiti
		
		gen wage_AB=wage if ateco_07_3d>=11 & ateco_07_3d<100 // ateco A & B
		gen wage_C=wage if ateco_07_3d>=100 & ateco_07_3d<350 // ateco Connected
		gen wage_DE=wage if ateco_07_3d>=350 & ateco_07_3d<410 // ateco D & E
		gen wage_F=wage if ateco_07_3d>=410 & ateco_07_3d<450 // ateco F
		gen wage_G=wage if ateco_07_3d>=450 & ateco_07_3d<490 // ateco G
		gen wage_H=wage if ateco_07_3d>=490 & ateco_07_3d<550 // ateco H
		gen wage_JKLMN=wage if ateco_07_3d>=550 & ateco_07_3d<840 // ateco J,K,L,M,N
		gen wage_OPQ=wage if ateco_07_3d>=840 & ateco_07_3d<900 // ateco O,P,Q
		gen wage_RSTU=wage if ateco_07_3d>=900 & ateco_07_3d<1000 // ateco R,S,T,U
		
		gen wage_Miss=wage if ateco_07_3d==. // 
		
		collapse (mean) wage*, by(codice_comune)
		
		gen anno=`num'
		compress
	
		compress
		save "data\wage_sector_`num'.dta", replace
	}
	
	** Append 
	use "data\wage_sector_1983.dta", clear
	
	foreach num of numlist 1984/2020 {
		append using "data\wage_sector_`num'.dta"
	}
	
	rename wage wage_check2
	
	compress
	save "data/daily_wage_sector_1983_2020.dta", replace
	

end
********************************************************************************
*								RUN MAIN PROGRAM
********************************************************************************
main
exit
