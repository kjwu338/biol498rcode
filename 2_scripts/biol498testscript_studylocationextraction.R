#biol498testscript1: getting study location
#testing ways to get study location----
# conclusion is to use LLM

#ATTEMPT 1: Parsing with existing city list--- medium effiency ----
library(maps)
data(world.cities)
# Create a list of all countries and large cities
city_list <- unique(c(world.cities$name, world.cities$country.etc))

# Search abstracts for any word that exists in the world city list: interesting
M$MATCHED_CITY <- sapply(M$AB, function(x) {
  words <- unlist(str_extract_all(x, "[A-Z][a-z]+"))
  found <- intersect(words, city_list)
  if(length(found) > 0) return(paste(found, collapse = "; "))
  return("None Found")
})

#Attempt 2: Finding proper nouns-doesnt work----
library(stringr)

# This looks for "in" or "across" followed by 1 to 3 capitalized words
# Example: "in Western Australia" or "across the Boreal Forest"
M$EXTRACTED_LOC <- str_extract(M$AB, "(?i)(?<=in |across |throughout |at |within )[A-Z][a-z]+( [A-Z][a-z]+){0,2}")

# Let's see what it caught
table(M$EXTRACTED_LOC)
#Attempt 3: --Not great either

library(stringr)
library(dplyr)
library(maps)

# 1. Load a global "Dictionary" of places
data(world.cities)
places_db <- unique(c(world.cities$name, world.cities$country.etc, "Arctic", "Boreal", "Amazon"))

# 2. Define the extraction function
extract_study_site <- function(title, abstract) {
  # Combine text and isolate the first 2 sentences for higher accuracy
  full_text <- paste(title, abstract)
  first_bite <- str_extract(full_text, "^([^.]+\\.){1,2}") 
  if(is.na(first_bite)) first_bite <- full_text
  
  # Method A: Preposition + Capitalized word (e.g., "in Alberta")
  prep_match <- str_extract_all(first_bite, "(?i)(?<=in |across |throughout |at |within )[A-Z][a-z]+") %>% unlist()
  
  # Method B: Dictionary match against world cities/countries
  words <- unlist(str_extract_all(full_text, "[A-Z][a-z]+"))
  dict_match <- intersect(words, places_db)
  
  # Combine and clean
  all_matches <- unique(c(prep_match, dict_match))
  
  # Remove common false positives (words often capitalized but not places)
  false_positives <- c("We", "The", "This", "Our", "Study", "Abstract", "Method")
  final_list <- setdiff(all_matches, false_positives)
  
  if(length(final_list) == 0) return("General/Global")
  return(paste(final_list, collapse = "; "))
}

# 3. Apply to your dataset M
M$FINAL_LOCATION <- mapply(extract_study_site, M$TI, M$AB)

# 4. OUTPUT: See your results
location_output <- M %>% select(SR, FINAL_LOCATION)
print(location_output)
