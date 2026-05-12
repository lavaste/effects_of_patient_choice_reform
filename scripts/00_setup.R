

#----------------------------------------------------------
# SETUP
#----------------------------------------------------------

# Set encoding
  Sys.setlocale("LC_ALL", "fi_FI.UTF-8")

#Packages
  # To retrieve spatial data from Statistics Finland
    library(geofi)
    library(httr)
    library(jsonlite)
  # To retrieve other data from Statistics Finland
    library(pxweb)
  # Data manipulation
    library(tidyverse)
    library(fastverse)
    library(fastplyr)
    library(janitor)
  # Import data
    library(readxl)
    library(haven)
  # Spatial data
    library(sf)
    #library(raster)
  # Geocoding
    library(tidygeocoder)
  # Graph visuals
    library(ggthemes)
    library(ggrepel)
    library(ggspatial)
  # Fonts
    library(extrafont)
      #extrafont::font_install("fontcm")    # Install 'Computer Modern' font
      extrafont::loadfonts(quiet = TRUE)
  # Package bibliography
    library(grateful)
  # Ability to run Stata
    library(Statamarkdown)
      find_stata()

# Retrieve date for folder naming
  tag <- paste0(format(Sys.Date(), "%Y-%m-%d"))

# Create folders
  # Data
    dir.create(here("data", tag, "raw"), recursive = TRUE, showWarnings = FALSE)
    dir.create(here("data", tag, "processed"), recursive = TRUE, showWarnings = FALSE)
    dir.create(here("data", tag, "final"), recursive = TRUE, showWarnings = FALSE)
  # Output
    dir.create(here("output", tag), recursive = TRUE, showWarnings = FALSE)

# Select uniform font family
  font <- "CM Roman"

  