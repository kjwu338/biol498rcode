install.packages("ggalluvial")

# --- DATA WRANGLING & THEMATIC EVOLUTION PIPELINE ---
library(tidyverse)
library(ggalluvial)

# 1. LOAD DATA
raw_data <- read.csv("3_outputs/1_oa_scopus_merged.csv", stringsAsFactors = FALSE)

# 2. SELECT & CLEAN (The "Wrangling" part)
# We isolate the keywords and years, handling missing values and separators
M_clean <- raw_data %>%
  select(DE = Author.Keywords, PY = final_year) %>%
  filter(!is.na(PY), DE != "", !is.na(DE)) %>%
  mutate(
    PY = as.numeric(PY),
    DE = toupper(as.character(DE)),
    # Standardize separator to semicolon if commas were used
    DE = gsub(",", ";", DE) 
  )

# 3. PREPARE LONG FORMAT FOR SANKEY
# This takes your 1824 entries and splits them for the flow math
evolution_data <- M_clean %>%
  separate_rows(DE, sep = ";") %>%
  mutate(DE = trimws(DE)) %>%
  filter(DE != "") %>%
  # Assigning your 4 specific periods (1997-2004, 2005-2011, 2012-2018, 2019-2025)
  mutate(Period = case_when(
    PY <= 2004 ~ "1997-2004",
    PY <= 2011 ~ "2005-2011",
    PY <= 2018 ~ "2012-2018",
    PY <= 2025 ~ "2019-2025",
    TRUE       ~ "Post-2025"
  )) %>%
  # Count frequency of each keyword per period
  count(Period, DE)

# 4. FILTER FOR INTERPRETABILITY
# We only want the Top 8 most frequent keywords per period to avoid "spaghetti" lines
top_themes <- evolution_data %>%
  group_by(Period) %>%
  slice_max(n, n = 8, with_ties = FALSE) %>%
  ungroup()

# 5. GENERATE THEMATIC EVOLUTION SANKEY
ggplot(top_themes,
       aes(x = Period, y = n, stratum = DE, alluvium = DE, fill = DE)) +
  # Create the "Flows"
  geom_alluvium(alpha = .6, width = 1/3, color = "white", knot.prop = 0.4) +
  # Create the "Blocks" (Strata)
  geom_stratum(width = 1/3, fill = "white", color = "slategray") +
  # Add labels to the blocks
  geom_text(stat = "stratum", aes(label = after_stat(stratum)), size = 3) +
  # Use a professional color palette
  scale_fill_viridis_d(option = "mako") + 
  theme_minimal() +
  labs(
    title = "Thematic Evolution: Keyword Shifting (1997-2025)",
    subtitle = paste("Analysis based on", nrow(M_clean), "validated records"),
    y = "Frequency of Mention",
    x = "Time Period"
  ) +
  theme(
    legend.position = "none",
    axis.text.x = element_text(face = "bold", size = 10),
    panel.grid.major.x = element_blank(),
    panel.grid.minor = element_blank()
  )
