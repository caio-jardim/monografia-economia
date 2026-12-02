

clear all

*******************************************************************************
*					IMPORT LIST OF OTHER DISMISSALS
*******************************************************************************

*1990
clear all
import excel "data/dati scioglimenti dal 1990 al 2000.xlsx", sheet("1990") cellrange(A4:D33) first clear
rename *, lower
gen month = month(dpr)
gen day = day(dpr)
tostring month, replace
tostring day, replace
gen year=1990
save "data/sc1990.dta", replace

*1991
clear all
import excel "data/dati scioglimenti dal 1990 al 2000.xlsx", sheet("1991") cellrange(A4:D122) first clear
rename *, lower
gen month = month(dpr)
gen day = day(dpr)
tostring month, replace
tostring day, replace
gen year=1991
save "data/sc1991.dta", replace

*1992
clear all
import excel "data/dati scioglimenti dal 1990 al 2000.xlsx", sheet("1992") cellrange(A4:D187) first clear
rename *, lower
gen month = month(dpr)
gen day = day(dpr)
tostring month, replace
tostring day, replace
gen year=1992
save "data/sc1992.dta", replace

*1993
clear all
import excel "data/dati scioglimenti dal 1990 al 2000.xlsx", sheet("1993") cellrange(A4:D443) first clear
rename *, lower
gen month = month(dpr)
gen day = day(dpr)
tostring month, replace
tostring day, replace
gen year=1993
save "data/sc1993.dta", replace

*1994
clear all
import excel "data/dati scioglimenti dal 1990 al 2000.xlsx", sheet("1994") cellrange(A4:D360) first clear
rename *, lower
gen month = month(dpr)
gen day = day(dpr)
tostring month, replace
tostring day, replace
gen year=1994
save "data/sc1994.dta", replace

*1995
clear all
import excel "data/dati scioglimenti dal 1990 al 2000.xlsx", sheet("1995") cellrange(A4:D167) first clear
rename *, lower
gen month = month(dpr)
gen day = day(dpr)
tostring month, replace
tostring day, replace
gen year=1995
save "data/sc1995.dta", replace

*1996
clear all
import excel "data/dati scioglimenti dal 1990 al 2000.xlsx", sheet("1996") cellrange(A4:D229) first clear
rename *, lower
gen month = month(dpr)
gen day = day(dpr)
tostring month, replace
tostring day, replace
gen year=1996
save "data/sc1996.dta", replace

*1997
clear all
import excel "data/dati scioglimenti dal 1990 al 2000.xlsx", sheet("1997") cellrange(A4:D158) first clear
rename *, lower
gen month = month(dpr)
gen day = day(dpr)
tostring month, replace
tostring day, replace
gen year=1997
save "data/sc1997.dta", replace

*1998
clear all
import excel "data/dati scioglimenti dal 1990 al 2000.xlsx", sheet("1998") cellrange(A4:D179) first clear
rename *, lower
gen month = month(dpr)
gen day = day(dpr)
tostring month, replace
tostring day, replace
gen year=1998
save "data/sc1998.dta", replace

*1999
clear all
import excel "data/dati scioglimenti dal 1990 al 2000.xlsx", sheet("1999") cellrange(A4:D142) first clear
rename *, lower
gen month = month(dpr)
gen day = day(dpr)
tostring month, replace
tostring day, replace
gen year=1999
save "data/sc1999.dta", replace

*2000
clear all
import excel "data/dati scioglimenti dal 1990 al 2000.xlsx", sheet("2000") cellrange(A4:D188) first clear
rename *, lower
gen month = month(dpr)
gen day = day(dpr)
tostring month, replace
tostring day, replace
gen year=2000
save "data/sc2000.dta", replace

*2001
clear all
import excel "data/dati scioglimenti dal 2001 al 2010.xlsx", sheet("2001") cellrange(A4:D196) first clear
rename *, lower
gen month = month(dpr)
gen day = day(dpr)
tostring month, replace
tostring day, replace
gen year=2001
save "data/sc2001.dta", replace

*2002
clear all
import excel "data/dati scioglimenti dal 2001 al 2010.xlsx", sheet("2002") cellrange(A4:D162) first clear
rename *, lower
gen month = month(dpr)
gen day = day(dpr)
tostring month, replace
tostring day, replace
gen year=2002
save "data/sc2002.dta", replace

*2003
clear all
import excel "data/dati scioglimenti dal 2001 al 2010.xlsx", sheet("2003") cellrange(A4:D156) first clear
rename *, lower
gen month = month(dpr)
gen day = day(dpr)
tostring month, replace
tostring day, replace
gen year=2003
save "data/sc2003.dta", replace

*2004
clear all
import excel "data/dati scioglimenti dal 2001 al 2010.xlsx", sheet("2004") cellrange(A4:D147) first clear
rename *, lower
gen month = month(dpr)
gen day = day(dpr)
tostring month, replace
tostring day, replace
gen year=2004
save "data/sc2004.dta", replace

*2005
clear all
import excel "data/dati scioglimenti dal 2001 al 2010.xlsx", sheet("2005") cellrange(A4:D211) first clear
rename *, lower
gen month = month(dpr)
gen day = day(dpr)
tostring month, replace
tostring day, replace
gen year=2005
save "data/sc2005.dta", replace

*2006
clear all
import excel "data/dati scioglimenti dal 2001 al 2010.xlsx", sheet("2006") cellrange(A4:D150) first clear
rename *, lower
gen month = month(dpr)
gen day = day(dpr)
tostring month, replace
tostring day, replace
gen year=2006
save "data/sc2006.dta", replace

*2007
clear all
import excel "data/dati scioglimenti dal 2001 al 2010.xlsx", sheet("2007") cellrange(A4:D176) first clear
rename *, lower
gen month = month(dpr)
gen day = day(dpr)
tostring month, replace
tostring day, replace
gen year=2007
save "data/sc2007.dta", replace

*2008
clear all
import excel "data/dati scioglimenti dal 2001 al 2010.xlsx", sheet("2008") cellrange(A4:D157) first clear
rename *, lower
gen month = month(dpr)
gen day = day(dpr)
tostring month, replace
tostring day, replace
gen year=2008
save "data/sc2008.dta", replace

*2009
clear all
import excel "data/dati scioglimenti dal 2001 al 2010.xlsx", sheet("2009") cellrange(A4:D159) first clear
rename *, lower
gen month = month(dpr)
gen day = day(dpr)
tostring month, replace
tostring day, replace
gen year=2009
save "data/sc2009.dta", replace

*2010
clear all
import excel "data/dati scioglimenti dal 2001 al 2010.xlsx", sheet("2010") cellrange(A4:D170) first clear
rename *, lower
gen month = month(dpr)
gen day = day(dpr)
tostring month, replace
tostring day, replace
gen year=2010
save "data/sc2010.dta", replace

*2011
clear all
import excel "data/dati scioglimenti dal 2011 al 2015.xlsx", sheet("2011") cellrange(A1:D167) first clear
rename *, lower
rename dpr dpr2011
gen l = length(dpr)
tab l

gen day = substr(dpr,1,2)
replace day="1" if day=="01"
replace day="2" if day=="02"
replace day="3" if day=="03"
replace day="4" if day=="04"
replace day="5" if day=="05"
replace day="6" if day=="06"
replace day="7" if day=="07"
replace day="8" if day=="08"
replace day="9" if day=="09"

gen month = substr(dpr,4,3)
replace month="1" if month=="gen"
replace month="2" if month=="feb"
replace month="3" if month=="mar"
replace month="4" if month=="apr"
replace month="5" if month=="mag"
replace month="6" if month=="giu"
replace month="7" if month=="lug"
replace month="8" if month=="ago"
replace month="9" if month=="set"
replace month="10" if month=="ott"
replace month="11" if month=="nov"
replace month="12" if month=="dic"

gen year=2011
save "data/sc2011.dta", replace

*2012
clear all
import excel "data/dati scioglimenti dal 2011 al 2015.xlsx", sheet("2012") cellrange(A1:E202) first clear
rename *, lower
rename dpr dpr2012
drop note 
gen l = length(dpr)
tab l

gen day = substr(dpr,1,2)
replace day="1" if day=="01"
replace day="2" if day=="02"
replace day="3" if day=="03"
replace day="4" if day=="04"
replace day="5" if day=="05"
replace day="6" if day=="06"
replace day="7" if day=="07"
replace day="8" if day=="08"
replace day="9" if day=="09"

gen month = substr(dpr,4,3)
replace month="1" if month=="gen"
replace month="2" if month=="feb"
replace month="3" if month=="mar"
replace month="4" if month=="apr"
replace month="5" if month=="mag"
replace month="6" if month=="giu"
replace month="7" if month=="lug"
replace month="8" if month=="ago"
replace month="9" if month=="set"
replace month="10" if month=="ott"
replace month="11" if month=="nov"
replace month="12" if month=="dic"

gen year = 2012
save "data/sc2012.dta", replace

*2013
clear all
import excel "data/dati scioglimenti dal 2011 al 2015.xlsx", allstring sheet("2013") cellrange(A1:D236) first clear
rename *, lower
rename dpr dpr2013
gen l = length(dpr)
tab l

gen day = substr(dpr,1,2)
replace day="1" if day=="01"
replace day="2" if day=="02"
replace day="3" if day=="03"
replace day="4" if day=="04"
replace day="5" if day=="05"
replace day="6" if day=="06"
replace day="7" if day=="07"
replace day="8" if day=="08"
replace day="9" if day=="09"

gen month_fake = substr(dpr,3,3) if l==9
replace month_fake = substr(dpr,4,2) if l==10
gen month="1" if month_fake=="jan"
replace month="1" if month_fake=="01"
replace month="2" if month_fake=="feb"
replace month="2" if month_fake=="02"
replace month="3" if month_fake=="mar"
replace month="3" if month_fake=="03"
replace month="4" if month_fake=="apr"
replace month="4" if month_fake=="04"
replace month="5" if month_fake=="may"
replace month="5" if month_fake=="05"
replace month="6" if month_fake=="jun"
replace month="6" if month_fake=="06"
replace month="7" if month_fake=="jul"
replace month="7" if month_fake=="07"
replace month="8" if month_fake=="aug"
replace month="8" if month_fake=="08"
replace month="9" if month_fake=="sep"
replace month="9" if month_fake=="09"
replace month="10" if month_fake=="oct"
replace month="10" if month_fake=="10"
replace month="11" if month_fake=="nov"
replace month="11" if month_fake=="11"
replace month="12" if month_fake=="dec"
replace month="12" if month_fake=="12"

gen year=2013
drop month_fake
save "data/sc2013.dta", replace

*2014
clear all
import excel "data/dati scioglimenti dal 2011 al 2015.xlsx", sheet("2014") cellrange(A1:D148) first clear
rename *, lower
rename dpr dpr2014
gen l = length(dpr)
tab l

gen day = substr(dpr,4,2) if l==10
replace day = substr(dpr,3,2) if l==9
replace day="1" if day=="01"
replace day="2" if day=="02"
replace day="3" if day=="03"
replace day="4" if day=="04"
replace day="5" if day=="05"
replace day="6" if day=="06"
replace day="7" if day=="07"
replace day="8" if day=="08"
replace day="9" if day=="09"

gen month = substr(dpr,1,2) if l==10
replace month = substr(dpr,1,1) if l==9
replace month="1" if month=="01"
replace month="2" if month=="02"
replace month="3" if month=="03"
replace month="4" if month=="04"
replace month="5" if month=="05"
replace month="6" if month=="06"
replace month="7" if month=="07"
replace month="8" if month=="08"
replace month="9" if month=="09"

drop if comune==""
gen year=2014
save "data/sc2014.dta", replace

*2015
clear all
import excel "data/dati scioglimenti dal 2011 al 2015.xlsx", sheet("2015") cellrange(A1:D158) first clear
rename *, lower
rename dpr dpr2015
gen l = length(dpr)
tab l

gen day = substr(dpr,4,2) if l==10
replace day = substr(dpr,1,2) if l==9
replace day="1" if day=="01"
replace day="2" if day=="02"
replace day="3" if day=="03"
replace day="4" if day=="04"
replace day="5" if day=="05"
replace day="6" if day=="06"
replace day="7" if day=="07"
replace day="8" if day=="08"
replace day="9" if day=="09"

gen month = substr(dpr,1,2) if l==10
replace month = substr(dpr,4,3) if l==9
replace month="1" if month=="01"
replace month="1" if month=="gen"
replace month="2" if month=="02"
replace month="3" if month=="03"
replace month="4" if month=="04"
replace month="5" if month=="05"
replace month="6" if month=="06"
replace month="7" if month=="07"
replace month="8" if month=="08"
replace month="9" if month=="09"

gen year=2015
save "data/sc2015.dta", replace

***** Append
clear all
foreach num of numlist 1991/2015 {
	di "`num'"
	append using "data/sc`num'.dta"
}

** creating different categories per motivo
gen category_motivo = "1" if motivo == "Art.53/decadenza"
replace category_motivo = "1" if motivo == "Art.53/decadenza sindaco"
replace category_motivo = "1" if motivo == "Decadenza sindaco"
replace category_motivo = "1" if motivo == "L.81/decad"
replace category_motivo = "2" if motivo == "Art.53/decesso"
replace category_motivo = "2" if motivo == "Art.53/decesso sindaco"
replace category_motivo = "2" if motivo == "L.81/decesso"
replace category_motivo = "2" if motivo == "L.81/decesso sindaco"
replace category_motivo = "2" if motivo == "Decesso sindaco"
replace category_motivo = "3" if motivo == "Art.53/dimissioni"
replace category_motivo = "3" if motivo == "Art.53/dimissioni sindaco"
replace category_motivo = "3" if motivo == "Dimissioni sindaco"
replace category_motivo = "3" if motivo == "Art.53/impedimento"
replace category_motivo = "3" if motivo == "Art.53/impedimento sindaco"
replace category_motivo = "3" if motivo == "L.81/dimiss"
replace category_motivo = "4" if motivo == "L.81/incom"
replace category_motivo = "6" if motivo == "L.81/inele"
replace category_motivo = "7" if motivo == "L.81/rimoz"
replace category_motivo = "7" if motivo == "Art.53/rimozione"
replace category_motivo = "8" if motivo == "L.81/sfiducia"
replace category_motivo = "8" if motivo == "Mozione di sfiducia"
replace category_motivo = "9" if motivo == "Bilancio"
replace category_motivo = "9" if motivo == "Mancata approvazione bilancio"
replace category_motivo = "9" if motivo == "Mancata approvazione di bilancio"
replace category_motivo = "9" if motivo == "Rendiconto gest."
replace category_motivo = "10" if motivo == "Dim.+ org."
replace category_motivo = "10" if motivo == "Dimissioni"
replace category_motivo = "10" if motivo == "Dimissioni consiglieri"
replace category_motivo = "11" if motivo == "Mafia"
replace category_motivo = "12" if motivo == "Mozione sfiducia"
replace category_motivo = "13" if motivo == "Organi"
replace category_motivo = "14" if motivo == "Ord.pubbl."
replace category_motivo = "15" if motivo == "Statuto"
replace category_motivo = "16" if motivo == "Viol. Legge"
replace category_motivo = "17" if motivo == "Decadenza presidente"
replace category_motivo = "18" if motivo == "Fine mandato"


gen category_motivo_agg = "1" if motivo == "Art.53/decadenza"
replace category_motivo_agg = "1" if motivo == "Art.53/decadenza sindaco"
replace category_motivo_agg = "1" if motivo == "L.81/decad"
replace category_motivo_agg = "1" if motivo == "Art.53/decesso"
replace category_motivo_agg = "1" if motivo == "Art.53/decesso sindaco"
replace category_motivo_agg = "1" if motivo == "L.81/decesso"
replace category_motivo_agg = "1" if motivo == "L.81/dimiss"
replace category_motivo_agg = "1" if motivo == "L.81/incom"
replace category_motivo_agg = "1" if motivo == "L.81/inele"
replace category_motivo_agg = "1" if motivo == "L.81/rimoz"
replace category_motivo_agg = "1" if motivo == "L.81/sfiducia"
replace category_motivo_agg = "2" if motivo == "Art.53/dimissioni"
replace category_motivo_agg = "2" if motivo == "Art.53/dimissioni sindaco"
replace category_motivo_agg = "2" if motivo == "Art.53/impedimento"
replace category_motivo_agg = "2" if motivo == "Art.53/impedimento sindaco"
replace category_motivo_agg = "2" if motivo == "Art.53/rimozione"
replace category_motivo_agg = "2" if motivo == "Decadenza presidente"
replace category_motivo_agg = "2" if motivo == "Decadenza sindaco"
replace category_motivo_agg = "2" if motivo == "Decesso sindaco"
replace category_motivo_agg = "3" if motivo == "Bilancio"
replace category_motivo_agg = "3" if motivo == "Mancata approvazione bilancio"
replace category_motivo_agg = "3" if motivo == "Mancata approvazione di bilancio"
replace category_motivo_agg = "3" if motivo == "Rendiconto gest."
replace category_motivo_agg = "4" if motivo == "Dim.+ org."
replace category_motivo_agg = "4" if motivo == "Dimissioni"
replace category_motivo_agg = "4" if motivo == "Dimissioni consiglieri"
replace category_motivo_agg = "4" if motivo == "Dimissioni sindaco"
replace category_motivo_agg = "4" if motivo == "Mozione di sfiducia"
replace category_motivo_agg = "4" if motivo == "Mozione sfiducia"
replace category_motivo_agg = "4" if motivo == "Organi"
replace category_motivo_agg = "5" if motivo == "Ord.pubbl."
replace category_motivo_agg = "5" if motivo == "Statuto"
replace category_motivo_agg = "5" if motivo == "Viol. Legge"
replace category_motivo_agg = "6" if motivo == "Mafia"
replace category_motivo_agg = "7" if motivo == "Fine mandato"

gen Comm = "0" if motivo == "Art.53/decadenza"
replace Comm = "0" if motivo == "Art.53/impedimento"
replace Comm = "0" if motivo == "Art.53/impedimento sindaco"
replace Comm = "0" if motivo == "Art.53/rimozione"
replace Comm = "0" if motivo == "L.81/decad"
replace Comm = "0" if motivo == "Art.53/decesso"
replace Comm = "0" if motivo == "Art.53/decesso sindaco"
replace Comm = "0" if motivo == "Art.53/decadenza sindaco"
replace Comm = "0" if motivo == "Decadenza sindaco"
replace Comm = "0" if motivo == "Decesso sindaco"
replace Comm = "0" if motivo == "L.81/decesso"
replace Comm = "0" if motivo == "L.81/dimiss"
replace Comm = "0" if motivo == "L.81/incom"
replace Comm = "0" if motivo == "L.81/inele"
replace Comm = "0" if motivo == "L.81/rimoz"
replace Comm = "0" if motivo == "L.81/sfiducia"
replace Comm = "0" if motivo == "Fine mandato"
replace Comm = "1" if motivo == "Art.53/dimissioni"
replace Comm = "1" if motivo == "Art.53/dimissioni sindaco"
replace Comm = "1" if motivo == "Dimissioni sindaco"
replace Comm = "1" if motivo == "Dimissioni consiglieri"
replace Comm = "1" if motivo == "Bilancio"
replace Comm = "1" if motivo == "Mancata approvazione di bilancio"
replace Comm = "1" if motivo == "Mancata approvazione bilancio"
replace Comm = "1" if motivo == "Rendiconto gest."
replace Comm = "1" if motivo == "Dim.+ org."
replace Comm = "1" if motivo == "Dimissioni"
replace Comm = "1" if motivo == "Mozione sfiducia"
replace Comm = "1" if motivo == "Mozione di sfiducia"
replace Comm = "1" if motivo == "Organi"
replace Comm = "1" if motivo == "Ord.pubbl."
replace Comm = "1" if motivo == "Statuto"
replace Comm = "1" if motivo == "Viol. Legge"
replace Comm = "1" if motivo == "Mafia"

codebook Comm

drop if motivo == "Decadenza presidente"
drop if motivo=="Mafia"

save "data/sc1990-2015.dta", replace


*******************************************************************************
*					CLEAN LIST OF OTHER DISMISSALS
*******************************************************************************

*** Generate a xwalk name and codice catastale

* List of comuni to merge
use "data/sc1990-2015.dta", clear
keep comune l
replace comune=substr(comune, 6,l) if substr(comune,1,4)=="A.P."
drop l
replace comune=upper(comune)
replace comune=strtrim(comune) 
gen l=length(comune)

* Note: the way we modify this string depends on the version of STATA you use (here we used version 15). 	
replace comune="ACQUAVIVA DELLE FONTI" if comune=="ACTUAVIVA DELLE FONTI"
replace comune="ALLUVIONI CAMBIO'" if substr(comune,1,15)=="ALLUVIONI CAMBI"
replace comune="BASTIA MONDOVI'" if substr(comune,1,13)=="BASTIA MONDOV"
replace comune="BASTIDA DE' DOSSI" if substr(comune,1,9)=="BASTIDA D"
replace comune="BIANZE'" if substr(comune,1,5)=="BIANZ"
replace comune="BEURA-CARDEZZA" if comune=="BEURA CARDEZZA"
replace comune="BIDONI'" if substr(comune,1,5)=="BIDON"
replace comune="BOLZANO*BOZEN" if comune=="BOLZANO"
replace comune="BOTTANUCO" if substr(comune,1,9)=="BOTTANUCO"
replace comune="BREMBATE DI SOPRA" if comune=="BREMBATE SOPRA"
replace comune="CALASCA-CASTIGLIONE" if comune=="CALASCA CASTIGLIONE"
replace comune="CAMPOCHIARO" if substr(comune,1,11)=="CAMPOCHIARO"
replace comune="CARRE'" if substr(comune,1,4)=="CARR" & l==5 & comune!="CARRO"
replace comune="CASSANO ALLO IONIO" if comune=="CASSANO ALL'IONIO"
replace comune="CASSINA DE' PECCHI" if substr(comune,-6,6)=="PECCHI"
replace comune="CASTIGLIONE DEL GENOVESI" if comune=="CASTIGLIONE DEI GENOVESI"
replace comune="CASTRIGNANO DE' GRECI" if comune=="CASTRIGNANO DEI GRECI"
replace comune="CASTROCARO TERME E TERRA DEL SOLE" if comune=="CASTROCARO TERME"
replace comune="CAVA DE' TIRRENI" if comune=="CAVA DEI TIRRENI"
replace comune="CIRO'" if  substr(comune,1,3)=="CIR" & l==4
replace comune="CIRO' MARINA" if substr(comune,1,3)=="CIR" & substr(comune,-6,6)=="MARINA"
replace comune="CINISELLO BALSAMO" if comune=="CISINELLO BALSAMO"
replace comune="CITTA' DI CASTELLO" if substr(comune,-11,11)=="DI CASTELLO"
replace comune="CITTA' SANT'ANGELO" if substr(comune,-11,11)=="SANT'ANGELO" & substr(comune,1,4)=="CITT"
replace comune="CIVITELLA IN VAL DI CHIANA" if comune=="CIVITELLA VAL DI CHIANA"
replace comune="CONCA CASALE" if substr(comune,1,12)=="CONCA CASALE"
replace comune="CORTE DE' FRATI" if substr(comune,-5,5)=="FRATI" & l==14
replace comune="COSIO DI ARROSCIA" if comune=="COSIO D'ARROSCIA"
replace comune="CUORGNE'" if substr(comune,1,6)=="CUORGN"
replace comune="DASA'" if substr(comune,1,3)=="DAS" & l==4
replace comune="FONTANETTO PO" if substr(comune,1,13)=="FONTANETTO PO"
replace comune="FORIO" if comune=="FORIO D'ISCHIA"
replace comune="FORLI' DEL SANNIO" if substr(comune,-10,10)=="DEL SANNIO" & substr(comune,1,3)=="FOR"
replace comune="FOSSO'" if substr(comune,1,4)=="FOSS" & l==5
replace comune="FRANCAVILLA AL MARE" if substr(comune,1,19)=="FRANCAVILLA AL MARE"
replace comune="GALTELLI" if substr(comune,1,7)=="GALTELL"
replace comune="GAMBOLO'" if substr(comune,1,6)=="GAMBOL"
replace comune="GODEGA DI SANT'URBANO" if comune=="GODEGA SANT'URBANO"
replace comune="GUARDIA LOMBARDI" if comune=="GUARDIA DEI LOMBARDI"
replace comune="ISOLA DI CAPO RIZZUTO" if comune=="ISOLA CAPO RIZZUTO"
replace comune="ISOLA DEL GRAN SASSO D'ITALIA" if comune=="ISOLA DEL GRAN SASSO"
replace comune="LEINI"  if substr(comune,1,4)=="LEIN"
replace comune="LODE'" if substr(comune,1,3)=="LOD" & comune!="LODI"
replace comune="LUSIGLIE'"  if substr(comune,1,7)=="LUSIGLI"
replace comune="MAIERA'" if substr(comune,1,5)=="MAIER" & l==6
replace comune="MASERA' DI PADOVA" if substr(comune,1,5)=="MASER" & l==16
replace comune="MASSA" if comune=="MASSA CAR"
replace comune="MELICUCCA'" if substr(comune,1,8)=="MELICUCC"
replace comune="MONDOVI'" if substr(comune,1,6)=="MONDOV"
replace comune="MONTE COMPATRI" if comune=="MONTECOMPATRI"
replace comune="MONTU' BECCARIA" if comune=="MONTU BECCARIA"
replace comune="MOTTA DE' CONTI" if substr(comune,1,7)=="MOTTA D" & l==14
replace comune="NARDO'" if substr(comune,1,4)=="NARD"
replace comune="NUGHEDU DI SAN NICOLO'" if substr(comune,1,20)=="NUGHEDU DI SAN NICOL"
replace comune="NOCERA TERINESE" if comune=="NOCERA TIRINESE"
replace comune="ORIA" if substr(comune,1,4)=="ORIA"
replace comune="PETRONA'" if substr(comune,1,6)=="PETRON"
replace comune="PINO SULLA SPONDA DEL LAGO MAGGIORE" if comune=="PINO SULLA SPONDA  LAGO MAGG."
replace comune="PIOLTELLO" if substr(comune,1,9)=="PIOLTELLO"
replace comune="PIOVA' MASSAIA" if substr(comune,-7,7)=="MASSAIA"
replace comune="PLATI'" if substr(comune,1,4)=="PLAT" & l==5
replace comune="PONT CANAVESE" if comune=="PONT-CANAVESE"
replace comune="PONTREMOLI" if substr(comune,1,10)=="PONTREMOLI" 
replace comune="PREMOSELLO-CHIOVENDA" if comune=="PREMOSELLO CHIOVENDA"
replace comune="PRELA'" if substr(comune,1,4)=="PREL" & l==5
replace comune="RECOARO TERME" if comune=="RECOAROTERME"
replace comune="REDONDESCO" if substr(comune,1,10)=="REDONDESCO"
replace comune="REGGIO DI CALABRIA" if comune=="REGGIO CALABRIA"
replace comune="REGGIO NELL'EMILIA" if comune=="REGGIO EMILIA"
replace comune="RIVANAZZANO TERME" if comune=="RIVANAZZANO"
replace comune="ROCCA DE' GIORGI" if substr(comune,-6,6)=="GIORGI"
replace comune="ROCCAFORTE MONDOVI'" if substr(comune,1,17)=="ROCCAFORTE MONDOV"
replace comune="ROMA" if comune=="ROMA CAPITALE"
replace comune="SANT'EGIDIO DEL MONTE ALBINO" if comune=="S. EGIDIO DEL MONTE ALBINO"
replace comune="SANT'ANDREA APOSTOLO DELLO IONIO" if comune=="S.ANDREA APOSTOLO D. IONIO"
replace comune="SAN NICANDRO GARGANICO" if comune=="SA NICANDRO GARGANICO"
replace comune="SAN DEMETRIO NE' VESTINI" if comune=="SAN DEMETRIO NP VESTINI"
replace comune="SAN DONA' DI PIAVE" if substr(comune,1,7)=="SAN DON" &  substr(comune,-8,8)=="DI PIAVE"
replace comune="SAN GIORGIO DELLA RICHINVELDA" if comune=="SAN GIORGIO D. RICHINVELDA"
replace comune="SAN MARTINO DALL'ARGINE" if comune=="SAN MARTINO DELL'ARGINE"
replace comune="SAN MICHELE MONDOVI'" if substr(comune,1,18)=="SAN MICHELE MONDOV"
replace comune="SAN PAOLO DI CIVITATE" if comune=="SAN PAOLO CIVITATE"
replace comune="SAN PIETRO DI CARIDA'" if substr(comune,1,19)=="SAN PIETRO DI CARID"
replace comune="SAN POLOMATESE" if comune=="SAN POLO MATESE"
replace comune="SAN VALENTINO IN ABRUZZO CITERIORE" if comune=="SAN VALENTINO IN ABRUZZO"
replace comune="SANREMO" if comune=="SAN REMO"
replace comune="SANNAZZARO DE' BURGONDI" if substr(comune,1,10)=="SANNAZZARO" &  substr(comune,-8,8)=="BURGONDI"
replace comune="SANT'AGATA DE' GOTI" if substr(comune,1,10)=="SANT'AGATA" &  substr(comune,-4,4)=="GOTI"
replace comune="SANT'ANGELO DEI LOMBARDI" if comune=="SANT'ANGELO DEL LOMBARDI"
replace comune="SANT'EGIDIO DEL MONTE ALBINO" if comune=="SANT'EGIDIO D. MONTE ALBINO"
replace comune="SANT'OMOBONO TERME" if comune=="SANT'OMOBONO IMAGNA"
replace comune="SANT'OMOBONO TERME" if comune=="SANT'OMOBONO TERME"
replace comune="SANT'ANASTASIA" if comune=="SANTA ANASTASIA"
replace comune="SANTA MARIA LA CARITA'" if substr(comune,1,20)=="SANTA MARIA LA CARIT"
replace comune="SANTHIA'" if substr(comune,1,6)=="SANTHI"
replace comune="SAN STINO DI LIVENZA" if comune=="SANTO STINO DI LIVENZA"
replace comune="SCORZE'" if substr(comune,1,5)=="SCORZ"
replace comune="SENORBI'" if substr(comune,1,6)=="SENORB"
replace comune="SESTO FIORENTINO" if comune=="SESTO )IORENTINO"
replace comune="SGURGOLA" if substr(comune,1,8)=="SGURGOLA"
replace comune="SOMMA LOMBARDO" if comune=="SOMMA LOMBARDA"
replace comune="SORGA'" if substr(comune,1,4)=="SORG" & l==5
replace comune="SOVERZENE" if substr(comune,1,9)=="SOVERZENE"
replace comune="SPEZZANO ALBANESE" if comune=="SPEZZANO ALBANASE"
replace comune="TOCCO DA CASAURIA" if comune=="TOCCO DI CASAURIA"
replace comune="TORPE'" if substr(comune,1,4)=="TORP" & l==5
replace comune="VARANO DE' MELEGARI" if substr(comune,1,6)=="VARANO" &  substr(comune,-8,8)=="MELEGARI"
replace comune="VIBO VALENTIA" if comune=="VIBO VALE"
replace comune="VICO EQUENSE" if comune=="VICO ETUENSE"
replace comune="VILLANOVA MONDOVI'" if substr(comune,1,16)=="VILLANOVA MONDOV"
replace comune="ZERBOLO'" if substr(comune,1,6)=="ZERBOL"
replace comune="ZOPPE' DI CADORE" if substr(comune,1,4)=="ZOPP" &  substr(comune,-6,6)=="CADORE"

drop l
duplicates drop

save "data/lista_comuni.dta", replace

* Import the file containing codice catastale
import excel "data/tabella_comuni.xlsx", clear sheet("Foglio1") firstrow
keep Codicecatastaledelcomune Denominazionecomune Denominazioneprovincia Denominazioneattualedelcomune

drop if Codicecatastaledelcomune=="E331"
drop if Codicecatastaledelcomune=="G828"
drop if Codicecatastaledelcomune=="H611"
drop if Codicecatastaledelcomune=="M244"
drop if Codicecatastaledelcomune=="H754"
drop if Codicecatastaledelcomune=="I349"

rename Denominazionecomune comune
duplicates tag comune, gen(t)
drop if t==1 
drop t

merge 1:1 comune using  "data/lista_comuni.dta"
keep if _m==3
drop _m

compress
save "data/xwalk_codice_cat.dta", replace

*** Merge Comuni Commissariati to codice catastale
use "data/sc1990-2015.dta", clear // this file was generated using "Build2017Feb1_Ale.do"

replace month="2" if month=="Feb"
replace month="4" if month=="qpr"
replace day="8" if day=="'8"

destring month, replace
destring day, replace

gen dpr_temp = mdy(month, day, year)
format dpr_temp %tdnn/dd/YY
assert dpr_temp== dpr if dpr !=.

drop dpr dpr2011 dpr2012 dpr2013 dpr2014 dpr2015 
rename dpr_temp dpr

* prep for merge codice cat
replace comune=substr(comune, 6,l) if substr(comune,1,4)=="A.P."
drop l
replace comune=upper(comune)
replace comune=strtrim(comune) 
gen l=length(comune)

* Note: the way we modify this string depends on the version of STATA you use (here we used version 15). 	
replace comune="ACQUAVIVA DELLE FONTI" if comune=="ACTUAVIVA DELLE FONTI"
replace comune="ALLUVIONI CAMBIO'" if substr(comune,1,15)=="ALLUVIONI CAMBI"
replace comune="BASTIA MONDOVI'" if substr(comune,1,13)=="BASTIA MONDOV"
replace comune="BASTIDA DE' DOSSI" if substr(comune,1,9)=="BASTIDA D"
replace comune="BIANZE'" if substr(comune,1,5)=="BIANZ"
replace comune="BEURA-CARDEZZA" if comune=="BEURA CARDEZZA"
replace comune="BIDONI'" if substr(comune,1,5)=="BIDON"
replace comune="BOLZANO*BOZEN" if comune=="BOLZANO"
replace comune="BOTTANUCO" if substr(comune,1,9)=="BOTTANUCO"
replace comune="BREMBATE DI SOPRA" if comune=="BREMBATE SOPRA"
replace comune="CALASCA-CASTIGLIONE" if comune=="CALASCA CASTIGLIONE"
replace comune="CAMPOCHIARO" if substr(comune,1,11)=="CAMPOCHIARO"
replace comune="CARRE'" if substr(comune,1,4)=="CARR" & l==5 & comune!="CARRO"
replace comune="CASSANO ALLO IONIO" if comune=="CASSANO ALL'IONIO"
replace comune="CASSINA DE' PECCHI" if substr(comune,-6,6)=="PECCHI"
replace comune="CASTIGLIONE DEL GENOVESI" if comune=="CASTIGLIONE DEI GENOVESI"
replace comune="CASTRIGNANO DE' GRECI" if comune=="CASTRIGNANO DEI GRECI"
replace comune="CASTROCARO TERME E TERRA DEL SOLE" if comune=="CASTROCARO TERME"
replace comune="CAVA DE' TIRRENI" if comune=="CAVA DEI TIRRENI"
replace comune="CIRO'" if  substr(comune,1,3)=="CIR" & l==4
replace comune="CIRO' MARINA" if substr(comune,1,3)=="CIR" & substr(comune,-6,6)=="MARINA"
replace comune="CINISELLO BALSAMO" if comune=="CISINELLO BALSAMO"
replace comune="CITTA' DI CASTELLO" if substr(comune,-11,11)=="DI CASTELLO"
replace comune="CITTA' SANT'ANGELO" if substr(comune,-11,11)=="SANT'ANGELO" & substr(comune,1,4)=="CITT"
replace comune="CIVITELLA IN VAL DI CHIANA" if comune=="CIVITELLA VAL DI CHIANA"
replace comune="CONCA CASALE" if substr(comune,1,12)=="CONCA CASALE"
replace comune="CORTE DE' FRATI" if substr(comune,-5,5)=="FRATI" & l==14
replace comune="COSIO DI ARROSCIA" if comune=="COSIO D'ARROSCIA"
replace comune="CUORGNE'" if substr(comune,1,6)=="CUORGN"
replace comune="DASA'" if substr(comune,1,3)=="DAS" & l==4
replace comune="FONTANETTO PO" if substr(comune,1,13)=="FONTANETTO PO"
replace comune="FORIO" if comune=="FORIO D'ISCHIA"
replace comune="FORLI' DEL SANNIO" if substr(comune,-10,10)=="DEL SANNIO" & substr(comune,1,3)=="FOR"
replace comune="FOSSO'" if substr(comune,1,4)=="FOSS" & l==5
replace comune="FRANCAVILLA AL MARE" if substr(comune,1,19)=="FRANCAVILLA AL MARE"
replace comune="GALTELLI" if substr(comune,1,7)=="GALTELL"
replace comune="GAMBOLO'" if substr(comune,1,6)=="GAMBOL"
replace comune="GODEGA DI SANT'URBANO" if comune=="GODEGA SANT'URBANO"
replace comune="GUARDIA LOMBARDI" if comune=="GUARDIA DEI LOMBARDI"
replace comune="ISOLA DI CAPO RIZZUTO" if comune=="ISOLA CAPO RIZZUTO"
replace comune="ISOLA DEL GRAN SASSO D'ITALIA" if comune=="ISOLA DEL GRAN SASSO"
replace comune="LEINI"  if substr(comune,1,4)=="LEIN"
replace comune="LODE'" if substr(comune,1,3)=="LOD" & comune!="LODI"
replace comune="LUSIGLIE'"  if substr(comune,1,7)=="LUSIGLI"
replace comune="MAIERA'" if substr(comune,1,5)=="MAIER" & l==6
replace comune="MASERA' DI PADOVA" if substr(comune,1,5)=="MASER" & l==16
replace comune="MASSA" if comune=="MASSA CAR"
replace comune="MELICUCCA'" if substr(comune,1,8)=="MELICUCC"
replace comune="MONDOVI'" if substr(comune,1,6)=="MONDOV"
replace comune="MONTE COMPATRI" if comune=="MONTECOMPATRI"
replace comune="MONTU' BECCARIA" if comune=="MONTU BECCARIA"
replace comune="MOTTA DE' CONTI" if substr(comune,1,7)=="MOTTA D" & l==14
replace comune="NARDO'" if substr(comune,1,4)=="NARD"
replace comune="NUGHEDU DI SAN NICOLO'" if substr(comune,1,20)=="NUGHEDU DI SAN NICOL"
replace comune="NOCERA TERINESE" if comune=="NOCERA TIRINESE"
replace comune="ORIA" if substr(comune,1,4)=="ORIA"
replace comune="PETRONA'" if substr(comune,1,6)=="PETRON"
replace comune="PINO SULLA SPONDA DEL LAGO MAGGIORE" if comune=="PINO SULLA SPONDA  LAGO MAGG."
replace comune="PIOLTELLO" if substr(comune,1,9)=="PIOLTELLO"
replace comune="PIOVA' MASSAIA" if substr(comune,-7,7)=="MASSAIA"
replace comune="PLATI'" if substr(comune,1,4)=="PLAT" & l==5
replace comune="PONT CANAVESE" if comune=="PONT-CANAVESE"
replace comune="PONTREMOLI" if substr(comune,1,10)=="PONTREMOLI" 
replace comune="PREMOSELLO-CHIOVENDA" if comune=="PREMOSELLO CHIOVENDA"
replace comune="PRELA'" if substr(comune,1,4)=="PREL" & l==5
replace comune="RECOARO TERME" if comune=="RECOAROTERME"
replace comune="REDONDESCO" if substr(comune,1,10)=="REDONDESCO"
replace comune="REGGIO DI CALABRIA" if comune=="REGGIO CALABRIA"
replace comune="REGGIO NELL'EMILIA" if comune=="REGGIO EMILIA"
replace comune="RIVANAZZANO TERME" if comune=="RIVANAZZANO"
replace comune="ROCCA DE' GIORGI" if substr(comune,-6,6)=="GIORGI"
replace comune="ROCCAFORTE MONDOVI'" if substr(comune,1,17)=="ROCCAFORTE MONDOV"
replace comune="ROMA" if comune=="ROMA CAPITALE"
replace comune="SANT'EGIDIO DEL MONTE ALBINO" if comune=="S. EGIDIO DEL MONTE ALBINO"
replace comune="SANT'ANDREA APOSTOLO DELLO IONIO" if comune=="S.ANDREA APOSTOLO D. IONIO"
replace comune="SAN NICANDRO GARGANICO" if comune=="SA NICANDRO GARGANICO"
replace comune="SAN DEMETRIO NE' VESTINI" if comune=="SAN DEMETRIO NP VESTINI"
replace comune="SAN DONA' DI PIAVE" if substr(comune,1,7)=="SAN DON" &  substr(comune,-8,8)=="DI PIAVE"
replace comune="SAN GIORGIO DELLA RICHINVELDA" if comune=="SAN GIORGIO D. RICHINVELDA"
replace comune="SAN MARTINO DALL'ARGINE" if comune=="SAN MARTINO DELL'ARGINE"
replace comune="SAN MICHELE MONDOVI'" if substr(comune,1,18)=="SAN MICHELE MONDOV"
replace comune="SAN PAOLO DI CIVITATE" if comune=="SAN PAOLO CIVITATE"
replace comune="SAN PIETRO DI CARIDA'" if substr(comune,1,19)=="SAN PIETRO DI CARID"
replace comune="SAN POLOMATESE" if comune=="SAN POLO MATESE"
replace comune="SAN VALENTINO IN ABRUZZO CITERIORE" if comune=="SAN VALENTINO IN ABRUZZO"
replace comune="SANREMO" if comune=="SAN REMO"
replace comune="SANNAZZARO DE' BURGONDI" if substr(comune,1,10)=="SANNAZZARO" &  substr(comune,-8,8)=="BURGONDI"
replace comune="SANT'AGATA DE' GOTI" if substr(comune,1,10)=="SANT'AGATA" &  substr(comune,-4,4)=="GOTI"
replace comune="SANT'ANGELO DEI LOMBARDI" if comune=="SANT'ANGELO DEL LOMBARDI"
replace comune="SANT'EGIDIO DEL MONTE ALBINO" if comune=="SANT'EGIDIO D. MONTE ALBINO"
replace comune="SANT'OMOBONO TERME" if comune=="SANT'OMOBONO IMAGNA"
replace comune="SANT'OMOBONO TERME" if comune=="SANT'OMOBONO TERME"
replace comune="SANT'ANASTASIA" if comune=="SANTA ANASTASIA"
replace comune="SANTA MARIA LA CARITA'" if substr(comune,1,20)=="SANTA MARIA LA CARIT"
replace comune="SANTHIA'" if substr(comune,1,6)=="SANTHI"
replace comune="SAN STINO DI LIVENZA" if comune=="SANTO STINO DI LIVENZA"
replace comune="SCORZE'" if substr(comune,1,5)=="SCORZ"
replace comune="SENORBI'" if substr(comune,1,6)=="SENORB"
replace comune="SESTO FIORENTINO" if comune=="SESTO )IORENTINO"
replace comune="SGURGOLA" if substr(comune,1,8)=="SGURGOLA"
replace comune="SOMMA LOMBARDO" if comune=="SOMMA LOMBARDA"
replace comune="SORGA'" if substr(comune,1,4)=="SORG" & l==5
replace comune="SOVERZENE" if substr(comune,1,9)=="SOVERZENE"
replace comune="SPEZZANO ALBANESE" if comune=="SPEZZANO ALBANASE"
replace comune="TOCCO DA CASAURIA" if comune=="TOCCO DI CASAURIA"
replace comune="TORPE'" if substr(comune,1,4)=="TORP" & l==5
replace comune="VARANO DE' MELEGARI" if substr(comune,1,6)=="VARANO" &  substr(comune,-8,8)=="MELEGARI"
replace comune="VIBO VALENTIA" if comune=="VIBO VALE"
replace comune="VICO EQUENSE" if comune=="VICO ETUENSE"
replace comune="VILLANOVA MONDOVI'" if substr(comune,1,16)=="VILLANOVA MONDOV"
replace comune="ZERBOLO'" if substr(comune,1,6)=="ZERBOL"
replace comune="ZOPPE' DI CADORE" if substr(comune,1,4)=="ZOPP" &  substr(comune,-6,6)=="CADORE"


* merge in codice cat
merge m:1 comune using "data/xwalk_codice_cat.dta"

assert _m!=2

keep if Comm=="1" // keep only comuni sciolti e commissariati 

drop l

compress

save "data/sc1990-2015_comm.dta", replace


** Erase intermediate files
erase "data/xwalk_codice_cat.dta"
erase "data/lista_comuni.dta"

