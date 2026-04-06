###
#BIOL498 Script 2: Countries/Geography
#Last Updated: 2/1/2026
#Author: Kelly Wu
#-------
#DESCRIPTION
# 1. Remove all non-primary empirical articles
# 2. Perform first author institution countries join
###

# Load libraries
library(openalexR)
library(dplyr)
library(tidyr)
library(stringr)
library(purrr)

df <- read.csv(here("1_data", "1_cleandatav1.csv"))
# stringsAsFactors keeps things as strings as opposed to categories/factors

#PART 1: Filtering

df_clean <- df %>%
  filter(is_deleted == "TRUE") %>%
  select(-notes)

#PART 2: Countries

# 1. prepare Institution IDs
#assume'openalex_inst_id' has  strings like "I27837315" or full URLs like "https://openalex.org/I27837315"

unique_inst_ids <- df %>%
  # Separate if there are multiple IDs in one cell (e.g., "ID1; ID2")
  separate_rows(authorships.institutions.id, sep = "; ") %>%
  filter(!is.na(authorships.institutions.id) & authorships.institutions.id != "") %>%
  distinct(authorships.institutions.id) %>%
  pull(authorships.institutions.id)

# 2. get countries from openalex
# oa_fetch is efficient; it will request these in bulk
inst_metadata <- oa_fetch(
  entity = "institutions",
  identifier = unique_inst_ids
)

# 3. clean/rework nested OpenAlex list "Flattening"
# OpenAlex returns a nested 'geo' list; 
# must pull city and coordinates out
inst_geo_clean <- inst_metadata %>%
  # "hoist" pulls specific elements out of the 'geo' list
  hoist(geo, 
        "city" = "city", 
        "lat" = "latitude", 
        "lon" = "longitude", 
        "country" = "country") %>%
  # Clean up the ID for merging
  mutate(inst_id_clean = str_extract(id, "I[0-9]+")) %>%
  select(inst_id_clean, city, lat, lon, country, ror)

# Target fetch for the problematic IDs
#test_results <- oa_fetch(
#  entity = "institutions", identifier = c("I4210095130", "I4210116133"), verbose = TRUE)
#Université de Montpellier	I159885104	Montpellier	43.6125	3.8666
#Pontificia Univ. Católica de Valparaíso	I130474213	Valparaíso	-33.0445	-71.6133

# 4. join openalex country data to original dataframe
# Define any known ghost IDs that were causing issues
ghost_ids <- c("I4210095130", "I4210116133")

final_geo_df <- df_clean %>%
  mutate(
    #pull all ids
    all_ids = str_extract_all(authorships.institutions.id, "I[0-9]+"),
    
    primary_inst_id = sapply(all_ids, function(x) {
      if (length(x) == 0) return(NA_character_) # no institution id than NA
      if (x[1] %in% ghost_ids && length(x) > 1) return(x[2]) # if ghost id
      return(x[1])
    })
  ) %>%
  # Join only once
  left_join(inst_geo_clean, by = c("primary_inst_id" = "inst_id_clean")) %>%
  # Clean up: remove the helper columns before saving
  select(-all_ids)

# remove empty rows
#final_geo_df_clean <- final_geo_df %>% # remove 8 rows/1870
#  drop_na(primary_inst_id)

# 5. Export the Geodata
write.csv(final_geo_df, "3_outputs/2_addaffiliations.csv", row.names = FALSE)
