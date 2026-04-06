#loading overton documents
#figuring out what they are 
#what do we need from them?


library(readxl)
library(dplyr)

#feb 23,2026: 1 policy to many article
overton_a1<- read.csv("1_biol498rawdata/1_overtonscholararticles-2026-02-23.csv")

overton_p1 <- read.csv("1_biol498rawdata/3_overton_greylitexport-2026-02-23_uecleaned.csv")


#MArch 20, 2026

# PART 1: ARTICLES -----
# Discover --> Search scholarly articles cited in policy 
# --> input "Urban Ecosystems" in search bar
# --> 476 journal articles
# SEE REPORT: https://app.overton.io/articles.php?journal=Urban+Ecosystems&sort=date&format=report&api_token=29706:a78702d5f7ea:e7b2cde65b6f

#articles and their citation numbers by policy 
# Button1: export first 25000 scholarly outputs to CSV
overton_a2a <- read.csv("1_biol498rawdata/articles-metadata-2026-03-20.csv")

# Button2: export policy cites for the first 1000 outputs to csv
# 1 policy to many article
# = to overton_atop
overton_a2b <- read.csv("1_biol498rawdata/articles-2026-03-20.csv")


#PART 2 POLICY ------

#Discover --> Search policy documents and grey literature 
# --> input "Urban Ecosystems" in search bar
# --> 1015 policy articles

# SEE REPORT: https://app.overton.io/documents.php?journals_cited=Urban+Ecosystems&sort=date&format=report&api_token=29706:554cceed3930:7e5b079a184d
#everything these documents cites to csv
overton_p2a <- read.csv("1_biol498rawdata/everythingthepolicycites-2026-03-20.csv")

# = overton_p1
overton_p2a_ue <- overton_p2a %>%
  filter(Cited.source.or.journal == "Urban Ecosystems")

write.csv(overton_p2a_ue, "1_biol498rawdata//overton_policytoarticle.csv")

#export all results to csv
overton_p2b <- read.csv("1_biol498rawdata/everythingpolicy_2026-03-20.csv")

#export all results to csv DELETE THIS CSV
overton_p2d <- read.csv("1_biol498rawdata/everythingpolicy2-2026-03-20.csv")

# export first 1200 results: metadata on the 1015 articles
overton_p2c <- read_excel("1_biol498rawdata/export-2026-03-20.xlsx", sheet = "Results")
