# Jennifer Selgrath
# Project Seahorse, UBC
# Multiple Stressors and Coral Reefs (Ch5)
# --------------------------------------------

# goal:  driver file to process potential ground truthing files to evaluate user and producer accuracy of habitat maps (done for habitat mapping paper but reviewer asked for more information)

# initials: 
# AN - Angie Nellas, former ZSL Philippines biologist
# BC - Brian Cabrera, former ZSL Philippines biologist

# acronyms: 
# lit - line intersect transect
# pq - photoquadrats
# fa = focal area for Jennifer Selgrath's PhD - a 19km x 22km area in the central Danajon Bank, Visayas, Philippines

# PSF LTM INFO -----------------
# s = shallow
# raw = total length for each category in PS LTM data
# ***********After 1999 the number != (does not equal) year, but is the season sampled - wet, dry + number of years ****************
# TRANSECTS
#   a,b,c,d - transects 
#     Handumon - a&d = inside; b&c=outside
#     Other sites - a&b = inside; c&d = outside
# Database folders are VERY raw and not cleaned by Iwao Fujii, other files are cleaned by Iwao as part of his MSc


#--------------------------------------------------------
library(ggplot2)
library(tidyverse)
library(sf)

# ------------------------------------------------------
remove(list=ls())


# ---------------------------------------------------------------------------------------------
setwd("C:/Users/jselg/Dropbox/research_x1/R_projects/stressors_and_coral_reefs_habitat_accuracy")


#---------------------------------------------------------------------------------------------
# PROJECT LTM LIT COORDINATES USED IN 2009 FOR GROUNDTRUTHING -------
#-----------------------------------------------------------

# projecting start and end point files of transects from work with Andy Nelson (at IRRI)
source ("./bin/ltm_coordinates_shp_2009_export.R")
# input:    ./gis/ltm_andy/export1.shp
#           ./gis/ltm_andy/Export3.shp
# output:   ./gis/ltm_coordinates/ltm_locations_2009.gpkg", layer="start"
#           ./gis/ltm_coordinates/ltm_locations_2009.gpkg", layer="end"


# ---------------------------------------------------------------------------------------------
# CLEAN AND PROJECT PSF/ ZSL PHILIPPINES LTM LIT DATA FROM ALL YEARS FROM DATA IWAO FUJII CLEANED DURING HIS MSc -------
#-----------------------------------------------------------


# clean transect names and coordinates ---------------------------------------------------
# link gps coordinates collected by PS in ~2010 with full transect names from AN
source("./bin/ltm_coordinates_clean.R")
# input:  
# full transect names from AN
#          ./data/ltm_coordinates/ltm_transects_updated_AN_20100928.csv  # AN sat down and made a full list for reference. other lists I have found are not complete
# coordinates from ~ 2010
#         ./data/ltm_coordinates/ltm_transect_coordinates_gps_20101206_cleaned.csv 

# coordinates Jenny had from BC in 2009 that were used to georeference some transects when she was at IRRI (their GIS head helped her)
#         ./data/ltm_coordinates/ltm_transect_coordinates_20091202.csv 

# output: 
#         ./results/ltm_coordinates_cleaned.csv  - all transects, some with missing coordinates
#         ./results/pq_coordinates_cleaned.csv   - photquad
#         ./results/ltm_coordinates_cleaned2.csv - only transects with full coordinates

# this output is put into ArcPro to make georeferenced lines and points along the transect line



# organize lit data: make habitat and meter data in long format ----------------------------------------

# this is just for one transect to build the base of the function

source("./bin/ltm_habitat.R")
# input:    ./handumon/handumon_in/hain_lit/hain_lit_b.csv # lit data
# output:   ./results/ha_in_lit_bs_long.csv
#           ./results/ha_in_lit_bs_long_3yrs.csv          # only 2010-2012 data


# organize lit data: make habitat and meter data in long format ----------------------------------------
# same as above but for all LIT data in focal area - note Jagoliao is in the focal area, but not in the data gina gave me in 2025. not worrying about it for now...
# this is a function that is run across all lit survey data in the focal area
source("./bin/ltm_habitat_f2.R")
# input:    ./handumon/handumon_in/hain_lit/hain_lit_X.csv
#           ./handumon/handumon_out/haout_lit/hain_lit_X.csv
#           ./jandayan_norte/jandayan_norte_in/...
#           ./jandayan_norte/jandayan_norte_out/...
#           ./pandanon/pandanon_in/...
#           ./pandanon/pandanon_out/...
#           ./putik_cs/putik_in/...
# output:   ./results/ltm_lit_all_long.csv
#           ./results/ltm_lit_2010_2011.csv


# join long LIT data with geographic coordinates to the nearest 0.01 m
source("./bin/ltm_habitat_coordinate_join.R")
# input:    ./results/ha_in_lit_bs_long_3yrs.csv
#           ./gis/ltm_coordinates_cleaned3_fa.shp # this is coordinates of transects projected in ArcPro and turned into points at 0.01m
# output:   ./gis/ltm_habitat_spatial/ltm_habitat.gpkg", layer="ltm_habitat_2010"
#          ./gis/ltm_habitat_spatial/ltm_habitat.gpkg", layer="ltm_habitat_2012"
#          ./results/habitats_2010.csv

# join habitat categories from 2010 with codes from psf
source("./bin/habitat_categories.R")
# input:   ./results/habitats_2010.csv
#          ./data/ltm_habitat_codes/BenthicCategories.csv 
# output:  ./results/habitat_categories.csv


# join codes and groups with spatial point data
source("./bin/ltm_habitat_coordinate_join_cat.R")
# input:   ./results/habitat_categories.csv
#          ./gis/ltm_habitat_spatial/ltm_habitat.gpkg, layer="ltm_habitat_2010"
#          ./gis/ltm_habitat_spatial/ltm_habitat.gpkg, layer="ltm_habitat_2012"
# output:  ./gis/ltm_habitat_spatial/ltm_habitat.gpkg, layer="ltm_habitat_2010_groups"
#          ./gis/ltm_habitat_spatial/ltm_habitat.gpkg, layer="ltm_habitat_2012_groups"

# In ArcPRo:
#      spatial join of output above with focal_area_habitat_RS_LEK_20160527.shp
#      geodesci near, within 1.5m (some transects were close to habitat but not on it)
#      closest geodesic within 1.5m
#      intersect 0.5m
#   ltm_habitat_2010_groups_map_1_5m.shp
#   exported table
#      output: ./results/ltm_habitat_2010_groups_map_1_5m.csv # and others


# accuracy tables for habiats with ArcPro output -  by year and distance measure
source("./bin/ltm_habitat_check.R")
# input:   ./results/arcpro_export_20250511/ltm_habitat_2010_groups_map_intersect_table.csv
#          ./results/arcpro_export_20250511/ltm_habitat_2012_groups_map_intersect_table.csv
#          ./results/arcpro_export_20250511/ltm_habitat_2010_groups_map_closest_table.csv
#          ./results/arcpro_export_20250511/ltm_habitat_2012_groups_map_closest_table.csv
# output:  ./results/ltm_habitat_2010_groups_map_intersect_table.csv
#          ./results/ltm_habitat_2012_groups_map_intersect_table.csv
#          ./results/ltm_habitat_2010_groups_map_closest_table.csv
#          ./results/ltm_habitat_2012_groups_map_closest_table.csv


# confusion matricese for habiats with ArcPro output - # output is all 2010, and by distance and geomorphology
# focused on 2010 because same year as remote sensing map and LEK maps
source("./bin/ltm_habitat_check2.R")
# input:   ./results/ltm_habitat_2010_groups_map_intersect_table.csv
#          ./results/ltm_habitat_2012_groups_map_intersect_table.csv
#          ./results/ltm_habitat_2010_groups_map_closest_table.csv
#          ./results/ltm_habitat_2012_groups_map_closest_table.csv
# output:  ./doc/confmatrix_ltm_2010_rs_flat_intersect.csv - and 2012 for all output
#          ./doc/confmatrix_ltm_2010_rs_slope_intersect.csv
#          ./doc/confmatrix_ltm_2010_rs_flat_close.csv
#          ./doc/confmatrix_ltm_2010_rs_slope_close.csv


# In Excel calculated truth tables in file:
# ./research_x1/R_projects/stressors_and_coral_reefs_hab_accuracy_2025/ltm_2010_rs_confmatrix_calc.xlsx

# change habitat classification based on confusion matrix
source("./bin/conf_matrix.R")
# input:   ./doc/confmatrix_ltm_2010_rs_flat_close.csv
#          ./doc/confmatrix_ltm_2010_rs_slope_close.csv