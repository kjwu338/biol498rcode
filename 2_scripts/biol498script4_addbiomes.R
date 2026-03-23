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

# 1. Load
ecoregions <- st_read("1_biol498rawdata/Ecoregions2017/Ecoregions2017.shp")
df <- read.csv("4_manualedits/1_2_piloting.csv")

df_cleaned <- df %>%
  # 1. Ensure coordinates are numeric (fixes the warning)
  mutate(
    long_studyloc = as.numeric(long_studyloc),
    lat_studyloc = as.numeric(lat_studyloc)
  ) %>%
  # 2. Remove any rows where longitude or latitude is NA (fixes the error)
  filter(!is.na(long_studyloc) & !is.na(lat_studyloc))

# 2. Convert your df to an sf object
# Longitude MUST come first in the coords vector
df_sf <- st_as_sf(df_cleaned, 
                  coords = c("long_studyloc", "lat_studyloc"), 
                  crs = 4326) # 4326 is the standard for GPS/WGS84

# 3. Align Coordinate Reference Systems (CRS) -> ensures the points and polygons overlap 
ecoregions <- st_transform(ecoregions, st_crs(df_sf))
ecoregions <- st_make_valid(ecoregions) #fix any spatial errors
ecoregions_subset <- ecoregions %>%
  select(BIOME_NAME)

# 4. Perform the spatial join
df_with_biomes <- st_join(df_sf, ecoregions_subset, join = st_intersects)

# 5. Clean up -> convert dataframe back
final_df <- df_with_biomes %>% st_drop_geometry()

write.csv(final_df, "3_outputs/final_data.csv")

###

