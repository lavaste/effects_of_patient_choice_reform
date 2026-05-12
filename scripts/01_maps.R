

#----------------------------------------------------------
# RETRIEVE GEOMETRIES OF MUNICIPALITIES 
#----------------------------------------------------------

# Import the spatial data
  year_suffix <- substr(hospitaldistricts_year, 3, 4)
  municipalities <- suppressMessages(
                      st_read(here("data", "shapefiles", paste0("ku100_", hospitaldistricts_year), paste0("ku100_", year_suffix, "_p.shp")),
                              quiet = TRUE)
                      )
  # Check visually
    #ggplot(municipalities) + geom_sf()
    
# Clean up
  municipalities <- municipalities |>
  # Drop vars
    fselect(CODE, geometry) |>
  # Rename
    frename(municipality = CODE)
  # Rename geometry column
    st_geometry(municipalities) <- "geom"
  # Drop Åland
    aland_IDs <- c(478, 35, 318, 736, 76, 417, 62, 170, 941, 60, 43, 65, 438, 766, 771, 295)
    municipalities <- municipalities |>
      filter(!municipality %in% aland_IDs)

# Download map of 2013 (first year without sea areas)
  municipalities_2013 <- suppressMessages(get_municipalities(year = 2013,
                                                             scale = 4500)
                                         )

# Create union of all municipalities in 2013
  union_2013 <- st_union(municipalities_2013)

# Harmonize the coordinate systems
  municipalities <- st_transform(municipalities, st_crs(union_2013))

#Keep only the intersection of the 2013 and the desired year, i.e. remove sea areas
  municipalities <- st_intersection(municipalities, union_2013)
  # Check visually
    #ggplot(municipalities) + geom_sf()
  # Drop temporary tables
    rm(year_suffix, municipalities_2013, union_2013, aland_IDs)
    gc()


#----------------------------------------------------------
# ADD HOSPITAL DISTRICTS
#----------------------------------------------------------

# Import data on hospital districts
  districts <- read_excel(here("data", "hospital_district_key", "Shp_jäsenkunnat_2007.xls"), "kunta_shp", col_names = TRUE)
                          
# Clean up
  districts <- districts |>
    # Drop empty rows
      fsubset(!is.na(Kunta)) |>
    # Drop columns
      fselect(`Kunta-\nkoodi`, `shp:n koodi`) |>
    # Rename columns
      rename(
        municipality = `Kunta-\nkoodi`,
        hospitaldistrict = `shp:n koodi`
      ) |>
    # Destring
      fmutate(
        municipality = as.numeric(municipality),
        hospitaldistrict = as.numeric(hospitaldistrict)
      )

# Merge with municipality data
  municipalities <- left_join(municipalities, districts, by = "municipality")

# Remove temporary
  rm(districts)
  
  
#----------------------------------------------------------
# FIND HOSPITAL LOCATIONS
#----------------------------------------------------------

# Sources
  # https://www.julkari.fi/bitstream/handle/10024/120409/Lonkka-%20ja%20polviproteesit_suomi_ruotsi.pdf
  # https://www.julkari.fi/server/api/core/bitstreams/bc0c141b-3f58-40ed-80de-ccdd1e463ca3/content
  # Supplemented through internet sources and crossed checked with our data
  # NOTE: there are hospitals which use ajoint hospital ID and, hence, our data doesnot reveal the correct list of hospitals
  
# List all the hospitals
  hospitals <- tribble(
    
    # Column names
    ~hospital,                                ~area_type,               ~hospital_type,        ~cluster,

    # Reform area hospitals
    "Vaasan keskussairaala",                  "Reform area hospitals",  "Central hospitals",   NA,
    "Päijät-Hämeen keskussairaala",           "Reform area hospitals",  "Central hospitals",   "Lahti region",
    "Seinäjoen keskussairaala",               "Reform area hospitals",  "Central hospitals",   NA,
    "Ähtärin sairaala",                       "Reform area hospitals",  "Regional hospitals",  NA,
    "Tays keskussairaala",                    "Reform area hospitals",  "University hospitals","Tampere region",
    "Valkeakosken sairaala",                  "Reform area hospitals",  "Regional hospitals",  NA,
    "Vammalan sairaala",                      "Reform area hospitals",  "Regional hospitals",  NA,
    "Sairaalantie 168, Mänttä",               "Reform area hospitals",  "Regional hospitals",  NA, # OSM doesnot find 'Mäntän-Vilppulan aluesairaala' by its name
    "Heinolan terveyskeskus",                 "Reform area hospitals",  "Regional hospitals",  NA,
    "Orimattilan sote-keskus",                "Reform area hospitals",  "Regional hospitals",  NA, # name in 2007: 'Orimattilan terveyskeskus'
    #"Nokian terveyskeskus",                  "Reform area hospitals",  "Regional hospitals",  NA, # Let's merge this under Tampere for visual reasons
    "Pietarsaaren sairaala",                  "Reform area hospitals",  "Regional hospitals",  NA,
    #"Lahden terveyskeskus",                  "Reform area hospitals",  "Regional hospitals",  "Lahti region",
    #'Hataanpään sairaala",                   "Reform area hospitals",  "Regional hospitals",  NA, # Source: https://web.archive.org/web/20050410175816/http://www.tampere.fi/terveyspalvelut/sairaalat/hatanpaa/kirurgia/ortopedia.html. This goes under Tampere
    "Bottenhavets sjukhus",                   "Reform area hospitals",  "Regional hospitals",  NA, # aka 'Selkämeren sairaala'

    # Control area hospitals
    "Meilahden sairaala",                     "Control area hospitals",  "University hospitals","Capital region",
    "Etelä-Karjalan keskussairaala",          "Control area hospitals",  "Central hospitals",  NA,
    "Keski-Suomen keskussairaala",            "Control area hospitals",  "Central hospitals",  NA,
    "Pohjois-Karjalan keskussairaala",        "Control area hospitals",  "Central hospitals",  NA,
    "Savonlinnan keskussairaala",             "Control area hospitals",  "Central hospitals",  NA,
    "Kanta-Hämeen keskussairaala",            "Control area hospitals",  "Central hospitals",  NA,
    "Länsi-Pohjan keskussairaala",            "Control area hospitals",  "Central hospitals",  NA,
    "Lapin keskussairaala",                   "Control area hospitals",  "Central hospitals",  NA,
    "Mikkelin keskussairaala",                "Control area hospitals",  "Central hospitals",  NA,
    "Satasairaala",                           "Control area hospitals",  "Central hospitals",  "Pori region", # aka 'Satakunnan keskussairaala'
    "Kymenlaakson keskussairaala",            "Control area hospitals",  "Central hospitals",  NA,
    "Mariankatu 16-20, 67200 Kokkola",        "Control area hospitals",  "Central hospitals",  NA, # OSM doesnot find 'Keski-Pohjanmaan keskussairaala' by its name
    "Kainuun keskussairaala",                 "Control area hospitals",  "Central hospitals",  NA,
    "Porvoon sairaala",                       "Control area hospitals",  "Regional hospitals", NA,
    "Rauman aluesairaala",                    "Control area hospitals",  "Regional hospitals", NA,
    "Iisalmen sairaala",                      "Control area hospitals",  "Regional hospitals", NA,
    "Pohjois-Kymen sairaala",                 "Control area hospitals",  "Regional hospitals", NA, # aka 'Kuusankosken aluesairaala'
    "Lohjan sairaala",                        "Control area hospitals",  "Regional hospitals", NA,
    "Loimaan sairaala",                       "Control area hospitals",  "Regional hospitals", NA,
    "Salon sairaala",                         "Control area hospitals",  "Regional hospitals", NA,
    "Varkauden sairaala",                     "Control area hospitals",  "Regional hospitals", NA,
    "Raaseporin sairaala",                    "Control area hospitals",  "Regional hospitals", NA, # aka 'Länsi-Uudenmaan sairaala' 
    "Oulaskankaan sairaala",                  "Control area hospitals",  "Regional hospitals", NA,
    "Vakka-Suomen sairaala",                  "Control area hospitals",  "Regional hospitals", NA,
    "Hyvinkään sairaala",                     "Control area hospitals",  "Regional hospitals", NA,
    "Turun yliopistollinen keskussairaala",   "Control area hospitals",  "University hospitals","Turku region",
    "Kuopion yliopistollinen sairaala",       "Control area hospitals",  "University hospitals",NA,
    "Oulun yliopistollinen sairaala",         "Control area hospitals",  "University hospitals",NA,
    "Riihimäen sairaala",                     "Control area hospitals",  "Regional hospitals", NA, # Source: https://web.archive.org/web/20260507111736/https://www.hameensanomat.fi/paikalliset/5128168
    #"Raision sairaala"                       "Control area hospitals",  "Regional hospitals", "Turku region", # Source:https://web.archive.org/web/20040730185458/http://www.tyks.fi/fi/1081
    "Kuusamon terveyskeskus",                 "Control area hospitals",  "Regional hospitals", NA,
    "Sairaala Lapponia",                      "Control area hospitals",  "Regional hospitals", NA, # aka 'Kemijärven sairaala'
    #"Porin kaupunginsairaala",               "Control area hospitals",  "Regional hospitals", "Pori region",
    "Forssan sairaala",                       "Control area hospitals",  "Regional hospitals", NA,
    "Raahen sairaala",                        "Control area hospitals",  "Regional hospitals", NA,
    "Pieksämäen sairaala",                    "Control area hospitals",  "Regional hospitals", NA,
    "Jokilaakson sairaala",                   "Control area hospitals",  "Regional hospitals", NA,
    "Haminan terveysasema",                   "Control area hospitals",  "Regional hospitals", NA,
    "Kuhmon terveysasema",                    "Control area hospitals",  "Regional hospitals", NA, # aka 'Kuhmon terveyskeskus'

  )
  
#Geocode all hospitals using Open Street Map API
  coordinates <- tidygeocoder::geocode(hospitals, 
                                           address = hospital, 
                                           method = "osm")

# Transform coordinates from WGS84 to ETRS-TM35FIN
  coordinates <- suppressWarnings(
    coordinates |> 
    st_as_sf(coords = c("long", "lat"), crs = 4326) |>
    st_transform(crs = 3067)
  )
  coordinates <- coordinates |>
    fmutate(easting = st_coordinates(coordinates)[,1],
           northing = st_coordinates(coordinates)[,2]) |>
    st_drop_geometry()


#----------------------------------------------------------
# SMALL ADDITIONS
#----------------------------------------------------------

# Create indicators
  municipalities <- municipalities |>
      fmutate(
        # Reform area indicator
          reform = fifelse(hospitaldistrict == 15 | hospitaldistrict == 7 | hospitaldistrict == 6 | hospitaldistrict == 16, 1, 0),
        # Indicator for all hospitals
          all = 1,
        # Indicator for excluded areas
          excluded = fifelse(municipality %in% c(287, 151, 218, 231, 545, 232, 846),
                               "Excluded area",
                               "Reform area"),
          excluded = fifelse(reform == 0, "Control area", excluded)
      )

# Replace area_type with cluster
  coordinates <- coordinates |>
    fmutate(area_type = fifelse(!is.na(cluster), cluster, area_type))

# Add information on how many hospitals there are in locations which have multiple hospitals. These numbers will bedisplayed as numebrs within the large squaresin the map.
  coordinates <- coordinates |>
    fmutate(label = fcase(
      cluster == "Capital region", "9",
      cluster == "Turku region", "4",
      cluster == "Tampere region", "3",
      cluster == "Pori region", "2",
      cluster == "Lahti region", "2",
      default = ""
    ))


#----------------------------------------------------------
# DRAW THE GRAPHS
#----------------------------------------------------------

#---- MAIN GRAPH ----#
  
# Draw
  map_main <- ggplot(data = municipalities) +
    # Draw the map with reform and control areas
      geom_sf(aes(fill = factor(reform)), color="transparent") +
    # Add hospital district boundaries
      geom_sf(fill = "transparent", color = "black", linewidth = .5, 
            data = . %>% group_by(hospitaldistrict) %>% summarise()
            ) +
    # Add hospital locations
      geom_point(data = coordinates, 
                 aes(y = northing, 
                     x = easting, 
                     size = area_type, 
                     color = area_type, 
                     shape = area_type)
                 ) +
    # Add numbers that indicate how many hospitals the large regions have
      geom_text(data = coordinates, 
                aes(y = northing, 
                    x = easting, 
                    label = label), 
                size = 3.5,
                #family = font,
                color = "white") +
    # Improve looks by using map theme
      theme_map() +
    # Some manual modifications the theme
      theme(
        #text = element_text(family = font),
        axis.line = element_blank(),
        axis.text.x = element_blank(),
        axis.text.y = element_blank(),
        axis.ticks.x = element_blank(),
        axis.ticks.y = element_blank(),
        axis.title.x = element_blank(),
        axis.title.y = element_blank(),
        plot.background = element_blank(),
        plot.tag.position = c(0, 1),
        plot.margin = margin(0, 0, 0, 0)
      ) +
    # Modify legend
      theme(
        legend.position = "right",
        legend.title=element_text(size=14), 
        legend.text=element_text(size=12),
        legend.justification = c(0.5, 0.5)
      ) +
    # Change area colours
      scale_fill_manual(values = c("transparent", "gray", "gray50"), 
                        labels = c("Control area", "Reform area"), 
                        name = "Areas"
                        ) +
      guides(color = guide_legend(override.aes = aes(color = "black"))) +
    # Change coordinate point colours
      scale_color_manual(
        values = c("Capital region" = "gray50", 
                  "Control area hospitals" = "gray50",
                  "Lahti region" = "gray32",
                  "Pori region" = "gray50",
                  "Reform area hospitals" = "gray32",
                  "Tampere region" = "gray32",
                  "Turku region" = "gray50"), 
        breaks = c("Control area hospitals", "Reform area hospitals"),
        name = "Hospitals"
      ) +
    # Change coordinate point shapes
      scale_shape_manual(
        values=c("Capital region" = 15, 
                  "Control area hospitals" = 15,
                  "Lahti region" = 19,
                  "Pori region" = 15,
                  "Reform area hospitals" = 19,
                  "Tampere region" = 19,
                  "Turku region" = 15), 
        breaks = c("Control area hospitals", "Reform area hospitals"),
        name = "Hospitals"
      ) +
    # Change coordinate point sizes
      scale_size_manual(
        values = c("Capital region" = 5, 
                  "Control area hospitals" = 2,
                  "Lahti region" = 5,
                  "Pori region" = 5,
                  "Reform area hospitals" = 2,
                  "Tampere region" = 5,
                  "Turku region" = 5), 
        breaks = c("Control area hospitals", "Reform area hospitals"),
        name = "Hospitals"
      ) +
    # Add scalebar
      annotation_scale(location = "br",           # Bottom-right
                       width_hint = 0.4,
                       height = unit(0.4, "cm"),
                       line_width = 1,
                       plot_unit = "m",
                       style = "ticks",
                       unit_category = "metric",
                       #text_family = font
                       text_cex = .9,
                       )

# Display
  print(map_main)

# Save
  ggsave(here("output", tag, paste0("map_main.pdf")),
         map_main,
         width = 130,
         height = 150,
         units = "mm",
         device = "pdf",
         dpi = 300)


#---- SHAPES BY HOSPITAL TYPE ----#

# Draw
  map_bytype <- ggplot(data = municipalities) +
    # Draw the map with reform and control areas
      geom_sf(aes(fill = factor(reform)), color="transparent") +
    # Add hospital district boundaries
      geom_sf(fill = "transparent", color = "black", linewidth = .5, 
            data = . %>% group_by(hospitaldistrict) %>% summarise()
            ) +
    # Add hospital locations
      geom_point(data = coordinates, 
                 aes(y = northing, 
                     x = easting, 
                     size = hospital_type, 
                     color = hospital_type, 
                     shape = hospital_type)
                 ) +
    # Add numbers that indicate how many hospitals the large regions have
      geom_text(data = coordinates, 
                aes(y = northing, 
                    x = easting, 
                    label = label), 
                size = 3,
                #family = font,
                color = "white") +
    # Improve looks by using map theme
      theme_map() +
    # Some manual modifications the theme
      theme(
        #text = element_text(family = font),
        axis.line = element_blank(),
        axis.text.x = element_blank(),
        axis.text.y = element_blank(),
        axis.ticks.x = element_blank(),
        axis.ticks.y = element_blank(),
        axis.title.x = element_blank(),
        axis.title.y = element_blank(),
        plot.background = element_blank(),
        plot.tag.position = c(0, 1),
        plot.margin = margin(0, 0, 0, 0)
      ) +
    # Modify legend
      theme(
        legend.position = "right",
        legend.title=element_text(size = 14), 
        legend.text=element_text(size = 12),
        legend.justification = c(0.5, 0.5)
      ) +
    # Change area colours
      scale_fill_manual(values = c("transparent", "gray", "gray50"), 
                        labels = c("Control area", "Reform area"), 
                        name = "Areas"
                        ) +
      guides(color = guide_legend(override.aes = aes(color = "black"))) +
    # Change coordinate point colours
      scale_color_manual(
        values=c("University hospitals" = "gray32", 
                  "Central hospitals" = "gray50", 
                  "Regional hospitals" = "gray50"), 
        name = "Hospitals",
        breaks = c("University hospitals", "Central hospitals", "Regional hospitals")
      ) +
    # Change coordinate point shapes
      scale_shape_manual(
        values = c("University hospitals" = 15, 
                  "Central hospitals" = 16, 
                  "Regional hospitals" = 17), 
        name = "Hospitals",
        breaks = c("University hospitals", "Central hospitals", "Regional hospitals")
      ) +
    # Change coordinate point sizes
      scale_size_manual(
        values = c("University hospitals" = 4.5, 
                  "Central hospitals" = 4.5, 
                  "Regional hospitals" = 2.5), 
        name = "Hospitals",
        breaks = c("University hospitals", "Central hospitals", "Regional hospitals")
      ) +
    # Add scalebar
      annotation_scale(location = "br",           # Bottom-right
                       width_hint = 0.4,
                       height = unit(0.4, "cm"),
                       line_width = 1,
                       plot_unit = "m",
                       style = "ticks",
                       unit_category = "metric",
                       #text_family = font
                       text_cex = .9,
                       )

# Display
  print(map_bytype)

# Save
  ggsave(here("output", tag, paste0("map_bytype.pdf")),
         map_bytype,
         width = 130,
         height = 150,
         units = "mm",
         device = "pdf",
         dpi = 300)


#---- EXCLUDED AREAS ----#
  
# Description: One reform area hospital closed down in the pre-reform period. Hence, our baseline estimation sample excludes all patients who lived near that hospital during the observations period. The graph displays which areas are excluded due to this restriction. 

# Keep only the reform area
  reform_area <- subset(municipalities, reform == 1)

# Keep only reform area hospitals
  coordinates_excluded <- subset(coordinates,
                                 area_type %in% c("Reform area hospitals", "Tampere region", "Lahti region")
                                )

# Add new label for the closed hospital
  coordinates_excluded <- coordinates_excluded |>
    fmutate(area_type = fifelse(hospital == "Bottenhavets sjukhus",
                           "Hospital closed in 2006",
                           area_type)
            )

# Draw
  map_excluded <- ggplot(data = reform_area) +
    # Draw the map of reform area with excluded and non-excluded areas
      geom_sf(aes(fill = factor(excluded)), color="transparent") +
    # Add hospital district boundaries
      geom_sf(fill = "transparent", color = "black", linewidth = .5, 
            data = . %>% group_by(hospitaldistrict) %>% summarise()
            ) +
    # Add hospital locations
      geom_point(data = coordinates_excluded, 
                 aes(y = northing, 
                     x = easting, 
                     size = area_type, 
                     color = area_type, 
                     shape = area_type)
                 ) +
    # Add numbers that indicate how many hospitals the large regions have
      geom_text(data = coordinates_excluded, 
                aes(y = northing, 
                    x = easting, 
                    label = label), 
                size = 6,
                #family = font,
                color = "white") +
    # Improve looks by using map theme
      theme_map() +
    # Some manual modifications the theme
      theme(
        #text = element_text(family = font),
        axis.line = element_blank(),
        axis.text.x = element_blank(),
        axis.text.y = element_blank(),
        axis.ticks.x = element_blank(),
        axis.ticks.y = element_blank(),
        axis.title.x = element_blank(),
        axis.title.y = element_blank(),
        plot.background = element_blank(),
        plot.tag.position = c(0, 1),
        plot.margin = margin(0, 0, 0, 0)
      ) +
    # Modify legend
      theme(
        legend.position = "right",
        legend.title=element_text(size=14), 
        legend.text=element_text(size=12),
        legend.justification = c(0.5, 0.5)
      ) +
    # Change area colours
      scale_fill_manual(values = c("Reform area" = "transparent", "Excluded area" = "gray"),
                        breaks = c("Reform area","Excluded area"),
                        name = "Areas"
                        ) +
      guides(color = guide_legend(override.aes = aes(color = "black"))) +
    # Change coordinate point colours
      scale_color_manual(
        values=c("Hospital closed in 2006"="gray32", 
                  "Reform area hospitals"="gray32",
                  "Tampere region"="gray32",
                  "Lahti region"="gray32"), 
        breaks=c("Reform area hospitals", "Hospital closed in 2006"),
        name="Hospitals"
      ) +
    # Change coordinate point shapes
      scale_shape_manual(
        values=c("Hospital closed in 2006"=17, 
                  "Reform area hospitals"=19,
                  "Tampere region"=19,
                  "Lahti region"=19),
        breaks=c("Reform area hospitals", "Hospital closed in 2006"),
        name="Hospitals"
      ) +
    # Change coordinate point sizes
      scale_size_manual(
        values=c("Hospital closed in 2006"=4, 
                  "Reform area hospitals"=4,
                  "Tampere region"=8,
                  "Lahti region"=8), 
        breaks=c("Reform area hospitals", "Hospital closed in 2006"),
        name="Hospitals"
      ) +
    # Add scalebar
      annotation_scale(location = "br",           # Bottom-right
                       width_hint = 0.4,
                       height = unit(0.4, "cm"),
                       line_width = 1,
                       plot_unit = "m",
                       style = "ticks",
                       unit_category = "metric",
                       #text_family = font
                       text_cex = .9,
                       )

# Display
  print(map_excluded)

# Save
  ggsave(here("output", tag, paste0("map_excluded.pdf")),
         map_excluded,
         width = 150,
         height = 130,
         units = "mm",
         device = "pdf",
         dpi = 300)

