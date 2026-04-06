##
#BIOL 498 Pilot Code 1b
#2/24/2026
# Description: Using Bibliometricx to run a sankey graph on author keyword connections
###

## 1. DATA PREP & PHRASE EXTRACTION
library(dplyr)
library(tidytext)
library(bibliometrix)
library(stringr)

# 1. LOAD DATA
df_raw <- read.csv(here("1_data","1_cleandatav1.csv"), stringsAsFactors = FALSE)



# 2. CLEAN AND PREP
M <- df_raw %>%
  filter(!is.na(final_year), !is.na(Author.Keywords), Author.Keywords != "") %>%
  mutate(
    
    # clean out special characters
    Author.Keywords = iconv(Author.Keywords, from = "UTF-8", to = "ASCII", sub = ""),
    
    DE = str_trim(toupper(Author.Keywords)),
    
    
    # Use regex to replace variations
    # \\b ensures replacement of the whole word
    DE = str_replace_all(DE, "\\bURBANISATION\\b", "URBANIZATION"),
    DE = str_replace_all(DE, "\\bWETLANDS\\b", "WETLAND"),
    DE = str_replace_all(DE, "\\bNATURE BASED SOLUTIONS\\b", "NATURE-BASED SOLUTIONS"),
    DE = str_replace_all(DE, "\\bNATURE-BASED SOLUTION\\b", "NATURE-BASED SOLUTIONS"),
    
    # FILTERS BELOW: 
    # depending on how you filter, you are going to get different calculations and connections
    
    # Remove urban
    DE = str_replace_all(DE, "\\bURBAN\\b", ""),
    DE = str_replace_all(DE, "; ;", ";"),
    DE = str_trim(DE),
    
    # Consolidate terms
    DE = str_replace_all(DE, "\\bURBAN BIODIVERSITY\\b", "BIODIVERSITY"),
    
    # 4. Standardize Ecology
    #DE = str_replace_all(DE, "\\bURBAN ECOLOGY\\b", "ECOLOGY"),
    #DE = str_replace_all(DE, "\\bURBANIZATION ECOLOGY\\b", "ECOLOGY"),
    #DE = str_replace_all(DE, "\\bURBAN WILDLIFE\\b", "WILDLIFE"),
    #DE = str_replace_all(DE, "\\bURBAN BIRDS\\b", "BIRDS"),
    
    PY = as.numeric(final_year),
    TC = as.numeric(ifelse(is.na(openalex_cites), 0, openalex_cites)),
    DB = "GENERIC", AU = "UNKNOWN", TI = "UNKNOWN", SO = "UNKNOWN",
    SR = paste0("ID_", row_number()), 
    UT = paste0("ID_", row_number())
  ) %>%
  select(DE, PY, TC, DB, AU, TI, SO, SR, UT)

# Convert to the specific class bibliometrix needs
M <- as.data.frame(M)
class(M) <- c("bibliometrixDB", "data.frame")

## 3. BALANCED YEAR CUTOFFS
# Slice 1: Start to 2014 | Slice 2: 2015 to 2019 | Slice 3: 2020 to Present
my_cutoffs <- c(2014, 2019)

# Run evolution math
nexus <- thematicEvolution(M, 
                           field = "DE", 
                           years = my_cutoffs, 
                           n = 150,      # Number of Keywordss to consider per slice
                           minFreq = 2)  # Minimum frequency to be included in a cluster

## 1a plot: sankey diagram, evolution of topics
plotThematicEvolution(nexus$Nodes, nexus$Edges)


