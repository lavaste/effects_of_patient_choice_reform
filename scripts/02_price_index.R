

#----------------------------------------------------------
# DOWNLOAD THE PRICE INDEX DATA AND SAVE IT AS .DTA
#----------------------------------------------------------

# Define API URL
  url <- "https://statfin.stat.fi/PxWeb/api/v1/en/StatFin_Passiivi/jmhi/statfinpas_jmhi_pxt_11me_2024.px"

# Define the query
  query <- list("Vuosi" = c("*"),
              "Tehtäväala" = c("122"),                        # 122 = Health care
              "Tiedot" = c(paste0("pojo_kunvt", base_year))
               )

# Download the data
  price_index <- pxweb_get(url = url,
                       query = query)

# Clean up
  price_index <- price_index |>
    # Make it a data.frame
      as.data.frame(column.name.type = "text",
                    variable.value.type = "text"
                    ) |>
    # Clean the names
      janitor::clean_names() |>
    # Rename pice index column
      rename(priceindex := !!sym(paste0("point_figure_", base_year, "_100"))) |>
    # Destring price index and year
      fmutate(priceindex = as.numeric(priceindex),
              year = as.numeric(year)) |>
    # Drop useless column
      select(-function_area)

# Save as .dta
  write_dta(price_index, here("data", tag, "processed", "price_index.dta"), version = 14)

