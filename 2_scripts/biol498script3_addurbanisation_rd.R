###
# BIOL498 Script 3: Merged with other metadata: 1) urbanization level; 2) R&D budget
# Last Updated: 2/12/2026
# Author: Kelly Wu
# Purpose of script:
# Standardize country as key for joining income levels
# --> Merge income, urbanisation levels and ecoregion via country
###

#load packages
library(dplyr)
library(stringr)
library(readxl)
library(tidyr)

#load data
#df <- read.csv("3_outputs/2_pilotingcountries.csv")

gnipercapita <- read.csv("0_dataexploration/gnipercapita_ppp/API_NY.GNP.PCAP.PP.CD_DS2_en_csv_v2_2809.csv")

# 1. Income (GDP or GNI): Categories-----
###
#Income notes: 
# a). Gross Domestic Product (GDP) measures the value of goods and services produced within a country's borders, 
# b). Gross National Income (GNI) measures the total income earned by a country's residents and businesses, regardless of where the production occurs
# GNI = GDP + Net Income from abroad
# Developed nations often have a higher GNI than GDP due to significant foreign investments. 
# Developing nations with high foreign ownership may have a lower GNI than GDP.
# c). PPP
# Using categorical vs numeric data for income??
####

# clean gni data
names(gnipercapita) <- gnipercapita[4,] #column header assigned to 4th row
cleangni <- gnipercapita[-c(1:4), c(1, ncol(gnipercapita))] #pre-comma is rows, post_comma is columns
 
# left join: only keep the values for the first df frame
a_gni <-  rename(cleangni, "ginipercapita" = "2024") 

a_gnijoin<-left_join(df_with_biomes,
            a_gni, 
            by = c("country" = "Country Name")
            )
                          
head(a_gnijoin)

# 2. Income Group----
class <- read_excel("0_dataexploration/CLASS_2025_10_07.xlsx", sheet = "List of economies" )
cleanclass <- class[, c("Economy", "Income group")]

b_classjoin <- left_join(a_gnijoin, cleanclass, by = c("country" = "Economy")) %>%
  mutate(country = replace_na(country, "Germany"))

# 3. HDI human developement index----
#summary measure of average achievement in key dimensions of human development
# metrics include: a long and healthy life, knowledge, decent standard of living 
# Only goes til 2023
# decouples society health with income
# we are looking at present day HDI --> observe correlation between HDI overtime and output?
hdi <- read_excel("0_dataexploration/HDR25_Statistical_Annex_HDI_Table.xlsx", sheet = "Table 1. HDI")

#write.csv(b_classjoin, "3_outputs/class.csv")

names(hdi) <- hdi[5,] #column header assigned to 4th row
cleanhdi <- hdi[-c(1:7), c("Country", "Value")] %>%
  rename("HDI" = "Value")

c_hdijoin <- left_join(b_classjoin, cleanhdi, by = c("country" = "Country"))

# 4. Urbanisation indices
#Population count or population percentage in urban areas
#% population percentages

pop <- read_excel("0_dataexploration/WUP2025-F02-Degree-of-Urbanization_percPop_by_category.xlsx",
                  sheet = "Cities and Towns")

cleanpop <- pop[,c("Location", "2025")] %>%
  rename("%Pop" = "2025") %>%
  mutate(Location = case_when(
    Location == "United States of America" ~ "United States",
    Location == "Iran (Islamic Republic of)" ~ "Iran",
    Location == "Netherlands" ~ "The Netherlands",
    Location == "Russian Federation" ~ "Russia",
    Location == "China, Hong Kong SAR" ~ "Hong Kong", 
    TRUE ~ Location
  ))
  

#write.csv(cleanpop, "3_outputs/pop.csv")
#write.csv(c_hdijoin, "3_outputs/hdijoin.csv")

d_popjoin <- left_join(c_hdijoin, cleanpop, by = c("country" = "Location"))

write.csv(d_popjoin, "3_outputs/semi_final_missingbiomes.csv")
