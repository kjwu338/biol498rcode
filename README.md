Scripts TOC

MAIN SCRIPTS/Workflow
---MERGE DATA----
1. biol498script1_mergedata.R
Fxn: Merging scopus and openalex exports
Input: openalex_final.csv, scopus_final.csv
Output: 3_outputs/1_oa_scopus_merged.csv

----MANUAL CLEANING ----
Input: 3_outputs/1_oa_scopus_merged.csv
Output: 4_manualedits/final_cleandatav1.xlsx

----ADD METADATA----
biol498script2_country_coord
Fxn: Add country for first author instituion
Input: 4_manualedits/final_cleandatav1.xlsx
Output: 

biol498script3_mergemetadata

biol498script4_addbiomes.R

---MANUAL ADD STUDY LOCATION USING LLM
