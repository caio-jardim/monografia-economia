
********************************************************************************
***							SNIPPET FOR RAFFA
********************************************************************************

/*
QUESTO CODICE GENERA TRE VARIABILI PER MERGIARE SUI CODICI FISCALI
1) TRE LETTERE DEL COGNOME
2) TRE LETTERE DEL NOME
3) DATA DI NASCITA
*/
*** variable for the 3 letters of the last name

replace Last_name=lower(Last_name) // lowercase

gen last_temp=Last_name

* remove spurious characters from the last name
replace last_temp = subinstr(last_temp, " ", "",.) // blank space
replace last_temp = subinstr(last_temp, "''", "",.) // accents
replace last_temp = subinstr(last_temp, "'", "",.) // accents
replace last_temp = subinstr(last_temp, "`", "",.) // accents
replace last_temp = subinstr(last_temp, ".", "",.) // dots
replace last_temp = subinstr(last_temp, "-", "",.) // dash
replace last_temp = subinstr(last_temp, "_", "",.) // dash


* remove vowels from the last name
gen last_temp_cons=last_temp
local vowels "a e i o u"
foreach v of local vowels {
	replace last_temp_cons = subinstr(last_temp_cons, "`v'", "",.)  // vowels
}

* remove consonants from the last name
gen last_temp_vow=last_temp
local consonants "q w r t y p s d f g h c j k l z x v b n m"
foreach v of local consonants {
	replace last_temp_vow = subinstr(last_temp_vow, "`v'", "",.)  // consonants
}

* construct a variable with the first three consonants of the last name. If there are no three consonants then
*	we include the first 1-3 vowels
gen l_last_cons=length(last_temp_cons)
gen l_last_vow=length(last_temp_vow)

gen last3=substr(last_temp_cons,1,3) if l_last_cons>=3
replace last3=last_temp_cons+substr(last_temp_vow,1,1) if l_last_cons==2 & l_last_vow>=1
replace last3=last_temp_cons+"x" if l_last_cons==2 & l_last_vow<1
replace last3=last_temp_cons+substr(last_temp_vow,1,2) if l_last_cons==1 & l_last_vow>=2
replace last3=last_temp_cons+substr(last_temp_vow,1,2)+"x" if l_last_cons==1 & l_last_vow==1
replace last3=last_temp_cons+"xx" if l_last_cons==1 & l_last_vow==0

replace last3=last_temp_cons+substr(last_temp_vow,1,3) if l_last_cons==0 & l_last_vow>=3
replace last3=last_temp_cons+substr(last_temp_vow,1,2)+"x" if l_last_cons==0 & l_last_vow==2
replace last3=last_temp_cons+substr(last_temp_vow,1,1)+"xx" if l_last_cons==0 & l_last_vow==1
replace last3=last_temp_cons+"xxx" if l_last_cons==0 & l_last_vow==0

*br Last_name last_temp last_temp_cons last_temp_vow l_last_cons l_last_vow last3

*** variable for the 3 letters of the first name

replace First_name=lower(First_name) // lowercase

gen first_temp=First_name

* remove spurious characters from the first name
replace first_temp = subinstr(first_temp, " ", "",.) // blank space
replace first_temp = subinstr(first_temp, "''", "",.) // accents
replace first_temp = subinstr(first_temp, "'", "",.) // accents
replace first_temp = subinstr(first_temp, "`", "",.) // accents
replace first_temp = subinstr(first_temp, ".", "",.) // dots
replace first_temp = subinstr(first_temp, "-", "",.) // dash
replace first_temp = subinstr(first_temp, "_", "",.) // dash


* remove vowels from the last name
gen first_temp_cons=first_temp
local vowels "a e i o u"
foreach v of local vowels {
	replace first_temp_cons = subinstr(first_temp_cons, "`v'", "",.)  // vowels
}

* remove consonants from the last name
gen first_temp_vow=first_temp
local consonants "q w r t y p s d f g h c j k l z x v b n m"
foreach v of local consonants {
	replace first_temp_vow = subinstr(first_temp_vow, "`v'", "",.)  // consonants
}

* construct a variable with the first, third, and fourth consonants of the first name. If there are no three consonants then
*	we include the first 1-3 vowels
gen l_first_cons=length(first_temp_cons)
gen l_first_vow=length(first_temp_vow)

gen first3=substr(first_temp_cons,1,1)+substr(first_temp_cons,3,1)+substr(first_temp_cons,4,1) if l_first_cons>=4
replace first3=substr(first_temp_cons,1,3) if l_first_cons==3
replace first3=substr(first_temp_cons,1,2)+substr(first_temp_vow,1,1) if l_first_cons==2
replace first3=substr(first_temp_cons,1,1)+substr(first_temp_vow,1,2) if l_first_cons==1 & l_first_vow>=2
replace first3=substr(first_temp_cons,1,1)+substr(first_temp_vow,1,1)+"x" if l_first_cons==1 & l_first_vow==1
replace first3=substr(first_temp_cons,1,1)+"xx" if l_first_cons==1 & l_first_vow==0
replace first3=substr(first_temp_vow,1,3) if l_first_cons==0 & l_first_vow>=3
replace first3=substr(first_temp_vow,1,3)+"x" if l_first_cons==0 & l_first_vow==2
replace first3=substr(first_temp_vow,1,3)+"xx" if l_first_cons==0 & l_first_vow==1

drop last_temp last_temp_cons last_temp_vow l_last_cons l_last_vow first_temp first_temp_cons first_temp_vow l_first_cons l_first_vow

*keep First_name Last_name Gender Date_of_birth Age last3 first3 // keep the smallest subset of variables

*duplicates drop

gen birth_year=substr(Date_of_birth,9,2)
gen birth_month=substr(Date_of_birth,4,2)
gen birth_day=substr(Date_of_birth,1,2)


*last touches
	replace first3 = upper(first3)
	replace last3  = upper(last3)

* una lettera per il mese (A = Gennaio, B, C, D, E, H, L, M, P, R, S, T = Dicembre)
	gen 		lettera_riferimento = ""
	replace     lettera_riferimento = "A" if birth_month=="01"
	replace     lettera_riferimento = "B" if birth_month=="02"
	replace     lettera_riferimento = "C" if birth_month=="03"
	replace     lettera_riferimento = "D" if birth_month=="04"
	replace     lettera_riferimento = "E" if birth_month=="05"
	replace     lettera_riferimento = "H" if birth_month=="06"
	replace     lettera_riferimento = "L" if birth_month=="07"
	replace     lettera_riferimento = "M" if birth_month=="08"
	replace     lettera_riferimento = "P" if birth_month=="09"
	replace     lettera_riferimento = "R" if birth_month=="10"
	replace     lettera_riferimento = "S" if birth_month=="11"
	replace     lettera_riferimento = "T" if birth_month=="12"
	
*crea codice fiscale
	gen codice_fiscale_merge = last3 + first3 + birth_year + lettera_riferimento + birth_day
	