g codice_cognome=substr(codice_fiscale_esponente,1,3)
g codice_nome=substr(codice_fiscale_esponente,4,3) 

split(nominativo_esponente), g(name)

unab namevars: name*
local name `namevars'
local namearg : subinstr local name "name" "", all
local namelist : subinstr local namearg " " ",", all
local max=max(`namelist')
******************************************************************************************************************************************************
******************************************************************************************************************************************************
**These loops tell apart names and last names based on comparison with fiscal code. Useful for cases with multiple names or multiple/composite last names
** NOTE: Run with previous section to avoid syntax error due to blank macros


quietly forv i=1/`max'{   
	egen concat`i'=concat(name`i'- name`max')
	egen left_concat`i'=concat(name1-name`i')
	local unwantedcharacters ' - , . ; # & 1 2 3 4 5 6 7 8 9 
	foreach u of local unwantedcharacters{
	    replace concat`i'=subinstr(concat`i',"`u'","",.) /* Remove unwanted characters; there don't seem to be accents in the dataset, all accents are already substituted by apostrophes */
		replace left_concat`i'=subinstr(left_concat`i',"`u'","",.)
	}
	replace concat`i'=subinstr(concat`i',"0","O",.)
	replace left_concat`i'=subinstr(left_concat`i',"0","O",.)/* A few names are incorrectly spelled with 0 instead of O */
	g generated_fiscalcode`i'=concat`i'
	g left_generated_fiscalcode`i'=left_concat`i'
	local vowels A E I O U
	foreach v of local vowels{
	replace generated_fiscalcode`i'=subinstr(generated_fiscalcode`i',"`v'","",.) /* Keep consonants */
	replace left_generated_fiscalcode`i'=subinstr(left_generated_fiscalcode`i',"`v'","",.)
}
    g generated_fiscalcode2`i'=substr(generated_fiscalcode`i',1,1)
	g generated_fiscalcode3`i'=substr(generated_fiscalcode`i',3,2)
	egen generated_fiscalcode4`i'=concat(generated_fiscalcode2`i' generated_fiscalcode3`i')
    replace generated_fiscalcode4`i'=generated_fiscalcode`i' if length(generated_fiscalcode4`i')<3
	local alphabet `c(ALPHA)'
	local consonants: list alphabet - vowels
	g generated_fiscalcode5`i'=concat`i'
	g left_generated_fiscalcode2`i'=left_concat`i'
	foreach c of local consonants{
	replace generated_fiscalcode5`i'=subinstr(generated_fiscalcode5`i',"`c'","",.)
	replace left_generated_fiscalcode2`i'=subinstr(left_generated_fiscalcode2`i',"`c'","",.)
}
	g F_generated_fiscalcode`i'=generated_fiscalcode4`i'+generated_fiscalcode5`i'+"X"
	g F_left_generated_fiscalcode`i'=left_generated_fiscalcode`i'+left_generated_fiscalcode2`i'+"X"
	replace F_generated_fiscalcode`i'=substr(F_generated_fiscalcode`i',1,3)
	replace F_left_generated_fiscalcode`i'=substr(F_left_generated_fiscalcode`i',1,3)
	drop concat`i' generated_fiscalcode*`i' left_concat`i' left_generated_fiscalcode*`i'
}


quietly forv i=1/`=`max'-1'{
    egen generated_cognome`i'=concat(name1 - name`i') if codice_nome==F_generated_fiscalcode`=`i'+1' & codice_cognome==F_left_generated_fiscalcode`i', punct(" ") /* Require both last name and first name correspond to the fiscal code */
	replace generated_cognome1=generated_cognome`i' if generated_cognome1=="" & generated_cognome`i'!="" 
}

/* In very few cases (~ 0.02%) the algorithm doesn't work. This is mostly because the reported name in the data is incompatible with the fiscal code. In this case I just require the last name to correspond to codice_cognome in the fiscal code*/
quietly forv i=1/`max'{
    egen generated_cognome2`i'=concat(name1 - name`i') if codice_cognome==F_left_generated_fiscalcode`i', punct(" ")
	replace generated_cognome1=generated_cognome2`i' if generated_cognome1=="" & generated_cognome2`i'!=""
}

rename generated_cognome1 cognome
drop generated* name* codice_nome codice_cognome F* 
