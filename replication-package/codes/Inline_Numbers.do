*** Inline numbers

** Number of CCDs due to Mafia Infiltration
use "data/Comuni_commissariati_jan2017.dta", clear

count // 245 of CCDs due to Mafia Infiltration

gen n_shocks=1

collapse (sum) n_shocks, by(Codicecatastaledelcomune)

tab n_shocks // 151 municipalities experienced a CCD once, 35 twice, and 8 three times

** Number of regions
use "data/Basline_INPS.dta", clear
codebook region // 10 regions

** Number of municipalities that were investigated but not dismissed between 2010 and 2016
use "data/Comuni_Archiviati.dta", clear
count if anno_archiviazione>=2010 & anno_archiviazione<=2016
local n_investigated_not_dismissed=`r(N)'
di `n_investigated_not_dismissed' // 28 municipalities have been investigated but not dismissed

** Number of municipalities that experienced a CCD between 2010 and 2016 
use "data/Comuni_commissariati_jan2017.dta", clear
count if year_shock>=2010 & year_shock<=2016 
local ccds=`r(N)' 
di `ccds' // 69 CCDs

** Number of municipalities that were either investigated but not dismissed or dismissed
di `n_investigated_not_dismissed' + `ccds' // 97
