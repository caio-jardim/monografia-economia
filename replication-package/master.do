********************************************************************************
* REPLICATION OF :	
*"Organized Crime and Economic Growth: Evidence from Municipalities Infiltrated by the Mafia"

* Authors: Alessandra Fenizia, and Raffaele Saggio
********************************************************************************

/*
	This files builds the data and replicates the analysis reported in the published
	version of the paper. Replicator should put all original input data described in the
	README inside the folder "data". Publicly available datasets shared within the
	replication package are inside the folder data.
	
	User must set the cd to the path of the replication folder. 

*/


********************************************************************************
*									PREP
********************************************************************************
* Insert the path to the replication folder here
global root "XXX"
	cd "${root}/"

* Install packages
do "codes/Packages.do"
********************************************************************************
*									BUILD
********************************************************************************
* Build List of CCDs Unrelated to Mafia Infiltration
do "codes/Build_List_Other_CCDs.do"

* Build Public Procurement Data
do "codes/Build_Public_Procurement.do"

* Build Auxiliary Datasets
do "codes/Build_Auxiliary_Data.do"

* Build Social Security Data
do "codes/Build_INPS.do"
do "codes/Matching_INPS.do"
do "codes/Build_Additional_Outcomes_INPS.do"
do "codes/Build_INPS_Final.do"

* Build Data on Real Estate Prices
do "codes/Build_Real_Estate_Prices.do"
do "codes/Build_Prices.do"

* Build Data on Local Politicians
do "codes/Build_Politicians.do"

* Build Data on Ownership
do "codes/Build_Esponenti.do"
do "codes/Build_Corrotti.do"
do "codes/Build_Corrotti_Placebo.do"
do "codes/Build_Esponenti_Placebo.do"

* Build Data on Municipality Balance Sheet
do "codes/Build_Muni_Balance_Sheet.do"
do "codes/Build_Rev_Muni.do"
********************************************************************************
*							ANALYSIS: PAPER
********************************************************************************

*Figure 1
do "codes/Figure1"

*Figure 2
do "codes/Figure2"

*Figure 3
do "codes/Figure3"

*Figure 4
do "codes/Figure4_Table4"

*Figure 5
do "codes/Figure5"

*Figure 6
do "codes/Figure6"

*Figure 7
do "codes/Figure7a"
do "codes/Figure7b"

*Figure 8
do "codes/Figure8"

*Figure 9
do "codes/Figure9"

*Figure 10
do "codes/Figure10"

*Table 1
do "codes/Table1"

*Table 2
do "codes/Table2"

*Table 3
do "codes/Table3"

*Inline numbers
do "codes/Inline_Numbers" 

********************************************************************************
*					ANALYSIS: ONLINE APPENDIX
********************************************************************************
*Figure C1
do "codes/FigureC1"

*Table D1
do "codes/TableD1"

*Table E1
do "codes/TableE1"

*Figure E1
do "codes/FigureE1"

*Figure E2
do "codes/FigureE2"

*Figure E3
do "codes/FigureE3"

*Figure E4
do "codes/FigureE4"

*Figure E5
do "codes/FigureE5"

*Figure E6
do "codes/FigureE6"

*Figure E7
do "codes/FigureE7"

*Figure E8
do "codes/FigureE8"

*Figure E9
do "codes/FigureE9"

*Figure F1
do "codes/FigureF1abc"
do "codes/FigureF1def"
do "codes/FigureF1ghi"

*Figure G1
do "codes/FigureG1"

*Figure G2
do "codes/FigureG2"

*Figure G3
do "codes/FigureG3"

*Figure G4
do "codes/FigureG4a"
do "codes/FigureG4b"

*Table G1
do "codes/TableG1_PanelA_B"
do "codes/TableG1_PanelC"

*Table G2
do "codes/TableG2"

*Table G3
do "codes/TableG3_PanelA_B"
do "codes/TableG3_PanelC"

*Table G4
do "codes/TableG4"

*Table G5
do "codes/TableG5"

*Table G6
do "codes/TableG6"

