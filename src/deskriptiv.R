# Deskriptive Statistik und bivariate Querschnittskorrelationen (2000, 2010, 2020, gepoolt)

descriptive_statistics <- function(data, years) {
  variables <- c(
    "tertiary_population_share", "migrant_population_share",
    "tertiary_share", "gini", "democracy_index",
    "gdp_per_capita", "urban_share", "population"
  )
  bind_rows(lapply(variables, function(variable) {
    bind_rows(lapply(c(years, NA_integer_), function(target_year) {
      subset <- if (is.na(target_year)) data else filter(data, year == target_year)
      values <- subset[[variable]]
      values <- values[is.finite(values)]
      n_valid <- length(values)
      tibble(
        variable = variable,
        year = if (is.na(target_year)) "pooled" else as.character(target_year),
        n = n_valid,
        missing = nrow(subset) - n_valid,
        mean = if (n_valid) mean(values) else NA_real_,
        median = if (n_valid) median(values) else NA_real_,
        sd = if (n_valid > 1) sd(values) else NA_real_,
        min = if (n_valid) min(values) else NA_real_,
        p25 = if (n_valid) unname(quantile(values, .25)) else NA_real_,
        p75 = if (n_valid) unname(quantile(values, .75)) else NA_real_,
        max = if (n_valid) max(values) else NA_real_
      )
    }))
  }))
}

pair_statistics <- function(x, y) {
  keep <- is.finite(x) & is.finite(y)
  x <- x[keep]
  y <- y[keep]
  if (length(x) < 3L || length(unique(x)) < 2L || length(unique(y)) < 2L) {
    return(NULL)
  }
  pearson <- cor.test(x, y, method = "pearson")
  spearman <- cor.test(x, y, method = "spearman", exact = FALSE)
  tibble(
    n = length(x),
    pearson_r = unname(pearson$estimate),
    pearson_p = pearson$p.value,
    spearman_rho = unname(spearman$estimate),
    spearman_p = spearman$p.value
  )
}

cross_section_correlations <- function(data, years) {
  predictors <- c("tertiary_population_share", "migrant_population_share", "democracy_index")
  bind_rows(lapply(predictors, function(x) {
    bind_rows(lapply(c(years, NA_integer_), function(target_year) {
      subset <- if (is.na(target_year)) data else filter(data, year == target_year)
      stats <- pair_statistics(subset[[x]], subset$gini)
      if (is.null(stats)) return(NULL)
      bind_cols(
        tibble(
          x = x,
          y = "gini",
          year = if (is.na(target_year)) "pooled" else as.character(target_year)
        ),
        stats
      )
    }))
  }))
}
