##
#BIOL498 Script 1: Merging OpenAlex and Scopus
#Last Updated: 2/1/2026
#Author: Kelly Wu
#Purpose of script:
#1.Standardize doi on scopus and open alex
#2.Merge by doi and clean
#3. Select rows wanted: 
#DOI, EID, final_title, final_abstract, final_authors, final_inst, final_countries,
#final_year, final_pub_date, final_source, final_issn, final_funding, final_type, 
#final_lang, final_oa, scopus_cites, openalex_cites, fwci, `Index.Keywords`,
#Author.Keywords`, openalex_topic
###

# Load necessary library
library(dplyr)
library(stringr)

#1.Load data-----
oa_data <- read.csv("1_biol498rawdata/openalex_final.csv", stringsAsFactors = FALSE)
scopus_data <- read.csv("1_biol498rawdata/scopus_final.csv", stringsAsFactors = FALSE)

#2.Clean data-----
##Standardize OpenAlex DOI column
oa_data_clean <- oa_data %>%
  mutate(doi = str_to_lower(str_replace(doi, "https://doi.org/", "")),
         primary_location.source.issn_l = as.character(primary_location.source.issn_l))%>%
  ##Replace "|" with "; " in ALL columns
  mutate(across(everything(), ~ str_replace_all(as.character(.), fixed("|"), "; ")))

##Standardize scopus doi column
scopus_data_clean <- scopus_data %>%
  mutate(
    DOI = str_to_lower(DOI),
    ISSN = as.character(ISSN)
  )
#3.Join --> Keeps everything from both tables-----
merged_df <- full_join(scopus_data_clean, oa_data_clean, by = c("DOI" = "doi"))

#4.Clean merged dataframe-----
merged_df_clean <- merged_df %>%
  mutate(
    # prioritizes scopus. If Scopus is NA, it takes OpenAlex.
    final_title    = coalesce(Title, display_name),
    final_abstract = coalesce(Abstract, abstract),
    final_source   = coalesce(`Source.title`, primary_location.source.display_name),
    final_issn     = coalesce(ISSN, primary_location.source.issn_l),
    final_authors  = coalesce(Authors, authorships.author.display_name),
    final_inst     = coalesce(Affiliations, authorships.institutions.display_name),
    final_type     = coalesce(`Document.Type`, type),
    final_lang     = coalesce(`Language.of.Original.Document`, language),
    
    # prioritizes open alex
    final_oa       = coalesce(`open_access.is_oa`, `Open.Access`),
    final_year     = coalesce(as.integer(publication_year), as.integer(Year)),
    
    # SPECIAL CASE: Keep both citation counts as requested
    scopus_cites   = as.numeric(`Cited.by`),
    openalex_cites = as.numeric(cited_by_count),
    # --- INCLUDED EXTRA COLUMNS ---
    final_countries      = authorships.countries,
    final_pub_date       = publication_date,
    openalex_topic       = primary_topic.display_name
) 
#5.Select for rows wanted from df----
final_df <- merged_df_clean %>%
  select(
    DOI, final_title, final_abstract, final_authors, final_inst, final_countries,
    final_year, final_pub_date, final_oa, openalex_cites, scopus_cites, fwci, authorships.institutions.id,
    `Author.Keywords`, openalex_topic
  )

#6. Export----
write.csv(final_df, "3_outputs/1_oa_scopus_merged.csv", row.names = FALSE)
