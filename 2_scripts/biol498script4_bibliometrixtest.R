###
#BIOL498 Script 4: bibliometrix code
#Last Updated: 2/8/2026
#Author: Kelly Wu
#Purpose of script:
#Test bibliometrix program
#
###

#Load packages
library(bibliometrix)
library(dplyr)

#biblioshiny() <- looks specifically for raw outputs

# Load your CSV file
df <- read.csv("1_biol498rawdata/1_2_oa_scopus_cleanishtest.csv")

#Clean df
M <- df %>%
  rename(TI=final_title, AU=final_authors, PY=final_year, SO=final_source, 
         AB=final_abstract, DE=Author.Keywords, ID=Index.Keywords, 
         TC=scopus_cites, DI=DOI, SC=openalex_topic, AU_CO=final_countries) %>%
  mutate(
    AU = toupper(gsub("\\.| AND ", "", AU)), # Clean periods and 'and'
    PY = as.numeric(PY), # year to numeric
    TC = as.numeric(TC), #country to numeric
    DB = "scopus" #biblioanalysis requires source defined
  )

#Assign class and run analysis
class(M) <- c("bibliometrix", "data.frame") #assign bibliometric data class to df
results <- biblioAnalysis(M, sep = ";") #basic metrics eg. most cited and others

#Summary
S <- summary(results, k = 10)

#Testing more bibiometrix functions-----
# Simple Keyword Network
M$SR <- paste(sub(",.*", "", M$AU), M$PY, M$SO, sep = ", ")
keywordNetMatrix <- biblioNetwork(M, analysis = "co-occurrences", network = "keywords", sep = ";")
keywordnet <- networkPlot(keywordNetMatrix, n = 30, type = "fruchterman", size = T, labelsize = 0.7)

keywordnet$cluster_res

#citation analysis but I dont have citations??
#histResults <- histNetwork(M, min.citations = 1, sep = ";")
#histPlot(histResults, n = 15, size = 10, labelsize = 5)

#country collab map
countryNetMatrix <- biblioNetwork(M, analysis = "collaboration", network = "countries", sep = ";")
countrynet <- networkPlot(countryNetMatrix, type = "circle", size = TRUE)


# Adjust the fields to whatever you find most interesting (e.g., Authors, Keywords, Sources)
#threeFieldsPlot(M, fields = c("AU", "DE", "SO"), n = c(15, 15, 15))

# Bradford's Law
#BR <- bradford(M)
#plot(BR$graph)
