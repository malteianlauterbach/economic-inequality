# Datenimport und Zusammenführung auf Ebene Zielland-Jahr (2000, 2010, 2020)

load_migration <- function(path, years) {
  read_excel(path, sheet = "Data") |>
    select(
      CtryName_destination, isod, year,
      Tertiary_educated_migrants15,
      Non_tertiary_educated_migrants15,
      Children014
    ) |>
    filter(year %in% years) |>
    group_by(isod, CtryName_destination, year) |>
    summarise(
      Tertiary_educated_migrants15 = sum(Tertiary_educated_migrants15, na.rm = TRUE),
      Non_tertiary_educated_migrants15 = sum(Non_tertiary_educated_migrants15, na.rm = TRUE),
      children_0_14 = sum(Children014, na.rm = TRUE),
      .groups = "drop"
    ) |>
    mutate(
      migration_adult_15plus = Tertiary_educated_migrants15 + Non_tertiary_educated_migrants15,
      international_migrant_stock = migration_adult_15plus + children_0_14,
      tertiary_share = Tertiary_educated_migrants15 / migration_adult_15plus
    ) |>
    filter(is.finite(tertiary_share))
}

read_wdi <- function(path, years = NULL) {
  wide <- read_csv(path, skip = 4, show_col_types = FALSE, name_repair = "unique_quiet") |>
    rename(isod = `Country Code`)
  year_columns <- grep("^(19|20)[0-9]{2}$", names(wide), value = TRUE)
  if (!is.null(years)) {
    year_columns <- as.character(years)
  }
  wide |>
    select(isod, all_of(year_columns)) |>
    pivot_longer(
      cols = -isod,
      names_to = "year",
      values_to = "value",
      values_transform = list(value = as.numeric)
    ) |>
    mutate(year = as.integer(year))
}

load_gini <- function(path, years) {
  gini <- read_wdi(path) |>
    rename(gini_year = year, gini = value) |>
    filter(!is.na(gini), gini_year <= max(years))

  # Jeweils jüngste verfügbare Gini-Messung bis einschließlich Zieljahr übernehmen.
  bind_rows(lapply(years, function(target_year) {
    gini |>
      filter(gini_year <= target_year) |>
      group_by(isod) |>
      slice_max(gini_year, n = 1, with_ties = FALSE) |>
      ungroup() |>
      transmute(isod, year = target_year, gini, gini_source_year = gini_year)
  }))
}

load_vdem <- function(path, years) {
  input <- new.env(parent = emptyenv())
  load(path, envir = input)
  input$vdem |>
    filter(year %in% years) |>
    transmute(isod = country_text_id, year, democracy_index = v2x_libdem) |>
    filter(is.finite(democracy_index)) |>
    distinct(isod, year, .keep_all = TRUE)
}

load_analysis_data <- function(data_dir, years) {
  gini_file <- file.path(data_dir, "gini", "API_SI.POV.GINI_DS2_en_csv_v2_1424.csv")
  population <- read_wdi(file.path(data_dir, "population.csv"), years) |>
    rename(population = value)
  gdp <- read_wdi(file.path(data_dir, "gdp_per_capita.csv"), years) |>
    rename(gdp_per_capita = value)
  urban <- read_wdi(file.path(data_dir, "urban_population_share.csv"), years) |>
    rename(urban_share = value)
  key <- c("isod", "year")

  analysis_data <- load_migration(file.path(data_dir, "Migration mit Bildung.xlsx"), years) |>
    left_join(load_gini(gini_file, years), by = key, relationship = "many-to-one") |>
    left_join(load_vdem(file.path(data_dir, "vdem.RData"), years),
              by = key, relationship = "many-to-one") |>
    left_join(population, by = key, relationship = "many-to-one") |>
    left_join(gdp, by = key, relationship = "many-to-one") |>
    left_join(urban, by = key, relationship = "many-to-one") |>
    mutate(
      gini_age = year - gini_source_year,
      log_gdp_per_capita = log(gdp_per_capita),
      log_population = log(population),
      migrant_population_share = international_migrant_stock / population,
      tertiary_population_share = Tertiary_educated_migrants15 / population,
      migrant_share_over_100 = migrant_population_share > 1
    )

  if (anyDuplicated(analysis_data[key])) {
    stop("Die Analyse benötigt genau eine Beobachtung pro Zielland und Jahr.")
  }
  analysis_data
}
