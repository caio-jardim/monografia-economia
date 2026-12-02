** Figure 1 Panel A

use "data/Comuni_commissariati_jan2017.dta", clear

set scheme s1mono

gen shock_b=1
collapse (sum) shock_b , by(year_shock)

graph twoway (line shock_b year_shock, lpattern(solid) lwidth(thick) color(black)) , ti("City Council Dismissals due to Mafia Infiltration") ///
	subtitle("1991-2016") legend(off) ytitle("") xtitle("")
graph export "figures/Figure1_PanelA.pdf", replace


** Figure 1 Panel B

* Create the stata files from the shape files
clear
cd "data"
shp2dta using CMProv2015_ED50_g, data("CMProv2015_ED50_g") coor("CMProv2015_ED50_g_coordinates") ///
 genid(prov_id) gencentroids(cc) replace
 
cd "${root}/" 

* Draw the map
use "data/Comuni_commissariati_jan2017.dta", clear

set scheme s1mono

gen shock_b=1
collapse (sum) shock_b , by(Sigladellaprovinciaprecedente)

rename Sigladellaprovinciaprecedente SIGLA
merge 1:1 SIGLA using "data/CMProv2015_ED50_g.dta"
rename shock_b n_shocks
	
spmap n_shocks using "data/CMProv2015_ED50_g_coordinates" ///
	, ///
	id(prov_id) clm(c) clb(0 1 4 7 48) fcolor(OrRd) ndfcolor(white) ndlabel(0)	
graph export "figures/Figure1_PanelB.pdf", replace	
