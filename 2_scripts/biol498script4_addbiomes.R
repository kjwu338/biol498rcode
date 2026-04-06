###
# BIOL498 Script 4: Add Biomes to study region 
# Last Updated: 2/12/2026
# Author: Kelly Wu
# Purpose of script:
# Standardize country as key for joining income levels
# --> Merge income, urbanisation levels and ecoregion via country
###

library(sf)
library(dplyr)
library(here)

# 1. Load
ecoregions <- st_read(here("1_data", "Ecoregions2017", "Ecoregions2017.shp"))
df <- read.csv(here("3_outputs","3_addstudyloc.csv"))

df_cleaned <- final_df %>%
  # convert coordinates to numeric
  mutate(
    lon = as.numeric(lon),
    lat = as.numeric(lat)
  ) %>%
  # remove any rows where longitude or latitude is NA 
  filter(!is.na(lon) & !is.na(lat))

# convert your df to an sf object
# Longitude MUST come first in the coords vector
df_sf <- st_as_sf(df_cleaned, 
                  coords = c("lon", "lat"), 
                  crs = 4326, 
                  remove = FALSE) # 4326 is the standard for GPS/WGS84

# 3. Align Coordinate Reference Systems (CRS) -> ensures the points and polygons overlap 
ecoregions <- st_transform(ecoregions, st_crs(df_sf))
ecoregions <- st_make_valid(ecoregions) #fix any spatial errors
ecoregions_subset <- ecoregions %>%
  select(BIOME_NAME)

# 4. Perform the spatial join
df_with_biomes <- st_join(df_sf, ecoregions_subset, join = st_intersects)

# 5. Clean up -> convert dataframe back
final_df <- df_with_biomes %>% st_drop_geometry()

#write.csv(final_df, "3_outputs/final_data.csv")

###

