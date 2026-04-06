#2a> geography

library(ggplot2)
library(dplyr)

#yearly output by country----
# 1. Prepare the data: Filter for the Top 10 most productive countries overall
top_countries <- df_with_biomes %>%
  count(country) %>%
  top_n(10, n) %>%
  pull(country)

# 2. Summarize yearly counts for these top countries
country_trends <- df_with_biomes %>%
  filter(country %in% top_countries, !is.na(final_year)) %>%
  group_by(final_year, country) %>%
  summarise(Publications = n(), .groups = 'drop')

# 3. Create the Multi-series Line Graph
ggplot(country_trends, aes(x = final_year, y = Publications, color = country)) +
  geom_line(size = 1.2, alpha = 0.8) +
  geom_point(size = 2) +
  labs(
    title = "Longitudinal Trends in Research Output by Top Countries",
    subtitle = "Tracking regional growth spikes (1997-2025)",
    x = "Year",
    y = "Number of Publications",
    color = "Country"
  ) +
  theme_minimal() +
  scale_color_brewer(palette = "Paired") + # Distinct colors for lines
  theme(
    legend.position = "right",
    plot.title = element_text(face = "bold", size = 14)
  )

#BIOME COUNT-----
# 1. Prepare the data: Count occurrences per biome
biome_counts <- df_with_biomes %>%
  filter(!is.na(BIOME_NAME)) %>%
  count(BIOME_NAME) %>%
  arrange(desc(n))

# 2. Create the Bar Graph
ggplot(biome_counts, aes(x = reorder(BIOME_NAME, n), y = n, fill = n)) +
  geom_bar(stat = "identity", show.legend = FALSE) +
  coord_flip() +  # Flip to make long biome names readable
  scale_fill_gradient(low = "lightgreen", high = "darkgreen") +
  labs(
    title = "Total Research Output by Ecological Biome (1997-2025)",
    x = "Biome",
    y = "Number of Publications",
    caption = "Source: Scopus/OpenAlex data extracted via NotebookLM"
  ) +
  theme_minimal() +
  theme(
    axis.text.y = element_text(size = 10),
    plot.title = element_text(face = "bold")
  )

#BIOME overtime-----
library(ggplot2)
library(dplyr)

# 1. Prepare the temporal data
biome_trends <- df_with_biomes %>%
  filter(!is.na(BIOME_NAME), !is.na(final_year)) %>%
  group_by(final_year, BIOME_NAME) %>%
  summarise(count = n(), .groups = 'drop')

# 2. Plot the trends over time
ggplot(biome_trends, aes(x = final_year, y = count, color = BIOME_NAME)) +
  geom_line(size = 1) +
  geom_point(alpha = 0.5) + # Adds dots to show actual data points
  labs(
    title = "Research Trends by Biome (1997-2025)",
    subtitle = "Tracking the growth of publications per ecological zone",
    x = "Year",
    y = "Number of Publications",
    color = "Biome Name"
  ) +
  theme_minimal() +
  scale_color_viridis_d(option = "turbo") + # Distinct colors for many biomes
  theme(legend.position = "bottom", 
        legend.text = element_text(size = 8))
#Connection vs country and biome-----
library(ggalluvial)
library(dplyr)
library(ggplot2)

# 1. Prepare data: Focus on top author countries for legibility
# 'country' = Author Affiliation, 'study_country' = Where research happened
top_author_countries <- df_with_biomes %>%
  count(country) %>%
  top_n(12, n) %>%
  pull(country)

alluvial_data_3way <- df_with_biomes %>%
  filter(country %in% top_author_countries, 
         !is.na(Country), 
         !is.na(BIOME_NAME)) %>%
  count(country, Country, BIOME_NAME)

# 2. Create the 3-Axis Alluvial Plot
ggplot(alluvial_data_3way,
       aes(y = n, 
           axis1 = country, 
           axis2 = Country, 
           axis3 = BIOME_NAME)) +
  geom_alluvium(aes(fill = BIOME_NAME), width = 1/12, alpha = 0.6) +
  geom_stratum(width = 1/12, fill = "grey95", color = "grey") +
  # Adding labels for all three strata
  geom_text(stat = "stratum", aes(label = after_stat(stratum)), size = 2.5) +
  # Setting axis labels
  scale_x_discrete(limits = c("Author Affiliation", "Study Location", "Biome"), 
                   expand = c(.1, .1)) +
  scale_fill_viridis_d(option = "viridis") + 
  labs(
    title = "The Flow of Global Urban Ecology Research",
    subtitle = "Affiliation to Location to Biome (1997-2025)",
    y = "Number of Publications"
  ) +
  theme_minimal() +
  theme(
    legend.position = "none",
    panel.grid = element_blank(),
    axis.text.y = element_blank(),
    axis.text.x = element_text(face = "bold", size = 10)
  )
