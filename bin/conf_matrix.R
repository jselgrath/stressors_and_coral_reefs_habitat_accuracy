# Jennifer Selgrath
# Project Seahorse, UBC
# Multiple Stressors and Coral Reefs (Ch5) - People and Nature 2025
# --------------------------------------------

# goal: assess confusion matrix

##########################
library(ggplot2)
library(tidyverse)
library(sf)

# ------------------------------------------------------
remove(list=ls())

# setwd("C:/Users/jennifer.selgrath/Documents/research/R_projects/phd/ltm")
setwd("C:/Users/jselg/Dropbox/research_x1/R_projects/stressors_and_coral_reefs_habitat_accuracy/")

# ------------------------------------------------------
# read confusion matrix (without calc)
# close is points within 1.5m
d1<-read_csv("./doc/confmatrix_ltm_2010_rs_flat_close.csv")%>%glimpse()
d2<-read_csv("./doc/confmatrix_ltm_2010_rs_slope_close.csv")%>%glimpse()

# calculated confusion matrix in excel ------------------------------
# Producer's Accuracy = (Number of correctly classified reference points for a class) / (Total number of reference points for that class). 

# User's Accuracy is calculating by taking the total number of correct classifications for a particular class and dividing it by the row total

# The total accuracy is then calculated by dividing the sum of the correctly classified samples (along the major diagonal of the matrix) by the total number of samples in the matrix. 

d1

# TOTAL Reef Flat ----------------
d1_total_row <- d1 %>%
  summarise(
    across(where(is.numeric), ~sum(., na.rm = TRUE)), # Sum all numeric columns, handling NA values
    Hab1="Total", Hab_Paper = "Total" # Assign a label for the non-numeric column in the total row
  )%>%
  select(Hab1,Hab_Paper,Coral:Total)
d1_total_row

d1b<-bind_rows(d1, d1_total_row)



# TOTAL Reef Slope ----------------
d2

# TOTAL Reef Flat
d2_total_row <- d2 %>%
  summarise(
    across(where(is.numeric), ~sum(., na.rm = TRUE)), # Sum all numeric columns, handling NA values
    Hab1="Total", Hab_Paper = "Total" # Assign a label for the non-numeric column in the total row
  )%>%
  select(Hab1,Hab_Paper,Coral:Total)
d2_total_row

d2b<-bind_rows(d2, d2_total_row)
glimpse(d2b)

# PRODUCERS ACCURACY - Manual ------------------------------
# FLAT
d1_prod<-c((d1b$Coral[1]/d1b$Coral[4]),
           
           (d1b$Dead_coral[2]/d1b$Dead_coral[4]),
           (d1b$Algae[2]/d1b$Algae[4]),
           (d1b$Rubble[2]/d1b$Rubble[4]),
           
           (d1b$SandSilt[3]/d1b$SandSilt[4]))
d1_prod<-round(d1_prod,2)
d1_prod

# SLOPE
d2_prod<-c((d2b$Coral[1]/d2b$Coral[6]),
           
           ((d2b$Dead_coral[2]+d2b$Dead_coral[4])/d2b$Dead_coral[6]),
           ((d2b$Algae[2]+d2b$Algae[4])/d2b$Algae[6]),
           ((d2b$Rubble[2]+d2b$Rubble[4])/d2b$Rubble[6]),
           
           (d2b$SandSilt[3]/d2b$SandSilt[6]))

d2_prod<-round(d2_prod,2)
d2_prod



# USERs ACCURACY - Manual ------------------------------
# FLAT - dead coral, algae, rubble are one category on map
d1_user<-c((d1b$Coral[1]/d1b$Total[1]),
           ((d1b$Dead_coral[2]+d1b$Algae[2]+d1b$Rubble[2])/d1b$Total[2]),
           (d1b$SandSilt[3]/d1b$Total[3]))
d1_user<-round(d1_user,2)
d1_user

# SLOPE
d2_user<-c((d2b$Coral[1]/d2b$Total[1]),
           
           ((d2b$Dead_coral[2]+d2b$Algae[2]+d2b$Rubble[2]+   
            d2b$Dead_coral[4]+d2b$Algae[4]+d2b$Rubble[4])
            /(d2b$Total[2]+d2b$Total[4])),

           ((d2b$SandSilt[3]+d2b$SandSilt[5])/(d2b$Total[3]+d2b$Total[5])))

d2_user<-round(d2_user,2)
d2_user

# ---------------------------------------------------------------
# Reclassify to Improve Class Accuracy ---------------------------
# did by flat/slope since depth changes light optics

# flat
d1c<-d1b
d1c$Hab_Paper[d1c$Hab_Paper=="Coral"]<-"Rubble"

# slope
d2c<-d2b
d2c$Hab_Paper[d2c$Hab1=="Rubble Coral"]<-"Coral"
d2c$Hab_Paper[d2c$Hab1=="SandTerrestrial"]<-"Coral"



# ---------------------------------------------------------------
# combine depths and recalc accuracy ------------------------------------------------
# flat 
d1d<-d1c%>%
  group_by(Hab_Paper)%>%
  summarise(
    across(where(is.numeric), ~sum(., na.rm = TRUE)))%>%
  glimpse()
d1d

# slope
d2d<-d2c%>%
  group_by(Hab_Paper)%>%
  summarise(
    across(where(is.numeric), ~sum(., na.rm = TRUE)))%>%
  glimpse()
d2d

# combine ----------------------------
d3<-d1d%>%
  rbind(d2d)%>%
  group_by(Hab_Paper)%>%
  summarise(
    across(where(is.numeric), ~sum(., na.rm = TRUE)))%>%
  glimpse()
d3



# CALC ACCURACY ------------------------------------------------------------------

# PRODUCERS ACCURACY ------------------------
d3_prod<-c((d3$Coral[1]/d3$Coral[4]),
           
           (d3$Dead_coral[2]/d3$Dead_coral[4]),
           (d3$Algae[2]/d3$Algae[4]),
           (d3$Rubble[2]/d3$Rubble[4]),
           
           (d3$SandSilt[3]/d3$SandSilt[4]))
d3_prod<-round(d3_prod,2)
temp<-c("Producer",d3_prod,NA)
d4<-d3%>%
  rbind(temp)
d4

# User's Accuracy
d2_user<-c((d3$Coral[1]/d3$Total[1]),
           
           ((d3$Dead_coral[2]+d3$Algae[2]+d3$Rubble[2]+   
               d3$Dead_coral[4]+d3$Algae[4]+d3$Rubble[4])
            /(d3$Total[2]+d3$Total[4])),
           
           ((d3$SandSilt[3]+d3$SandSilt[5])/(d3$Total[3]+d3$Total[5])))

d2_user<-round(d2_user,2)
d2_user

