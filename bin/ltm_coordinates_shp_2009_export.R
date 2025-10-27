# Jennifer Selgrath
# Project Seahorse, UBC
# Multiple Stressors and Coral Reefs - People and Nature 2025
# --------------------------------------------

# goal:  evaluate accuracy of maps using long term monitoring (ltm) data from the project seahorse foundation (now zsl philippines)
# projecting start and end point files of transects from work with Andy Nelson (at IRRI)

##########################
library(ggplot2)
library(tidyverse)
library(sf)
library(foreign)

# ------------------------------------------------------
remove(list=ls())

# setwd("C:/Users/jennifer.selgrath/Documents/research/R_projects/phd/iwao")
setwd("C:/Users/jselg/Dropbox/research_x1/R_projects/stressors_and_coral_reefs_habitat_accuracy")

# ------------------------------------------------------
# start points - from data available in 2009 only
d1<-st_read("./gis/ltm_andy/export1.shp")%>% #LTM_habitat sections_7Jan10.shp")%>%
  glimpse()

d1
st_bbox(d1)   
st_crs(d1) <- 32651  # WGS 84 / UTM zone 51N
st_is_longlat(d1)   # should be FALSE (projected)
st_crs(d1)$input    # should say "EPSG:32651"

d1_ll <- st_transform(d1, 4326)
st_bbox(d1_ll)
plot(st_geometry(d1_ll))  # should land around the central Philippines (≈ 122–125°E, 10–14°N)

# end points
d2<-st_read("./gis/ltm_andy/Export3.shp")%>% #LTM_habitat sections_7Jan10.shp")%>%
  glimpse()
st_bbox(d2)   
st_crs(d2) <- 32651  # WGS 84 / UTM zone 51N


plot(d1)
plot(d2)


# save
st_write(d1,"./gis/ltm_coordinates/ltm_locations_2009.gpkg", layer="start", append=F)
st_write(d2,"./gis/ltm_coordinates/ltm_locations_2009.gpkg", layer="end", append=F)
