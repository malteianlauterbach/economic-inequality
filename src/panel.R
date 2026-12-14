# Panelanalyse: Two-Way Fixed Effects, CR1-Standardfehler, Robustheit und Diagnostik

FOCAL_PREDICTORS <- c("tertiary_pp", "migrant_pp", "democracy_01")
PANEL_CONTROLS <- c("log_gdp_per_capita", "urban_share", "log_population")

prepare_panel_data <- function(data) {
  data |>
    mutate(
      tertiary_pp = 100 * tertiary_population_share,
      migrant_pp = 100 * migrant_population_share,
      democracy_01 = 10 * democracy_index,
      gini_age = year - gini_source_year
    )
}

make_panel_sample <- function(panel_data, max_gini_age = 5, balanced = FALSE, distinct_gini = FALSE) {
  needed <- c("gini", FOCAL_PREDICTORS, PANEL_CONTROLS)
  ok <- Reduce(`&`, lapply(panel_data[needed], is.finite)) &
    is.finite(panel_data$gini_age) &
    panel_data$gini_age >= 0 &
    panel_data$gini_age <= max_gini_age
  s <- panel_data[ok, ]
  counts <- table(s$isod)
  min_obs <- if (balanced) 3L else 2L
  s <- s[s$isod %in% names(counts)[counts >= min_obs], ]
  if (distinct_gini) {
    keep <- tapply(s$gini_source_year, s$isod, function(x) length(unique(x)) >= 2L)
    s <- s[s$isod %in% names(keep)[keep], ]
  }
  s[order(s$isod, s$year), ]
}

cluster_vcov <- function(fit, cluster) {
  X <- model.matrix(fit)
  stopifnot(fit$rank == ncol(X), length(cluster) == nrow(X))
  scores <- rowsum(X * as.numeric(residuals(fit)), cluster, reorder = FALSE)
  G <- nrow(scores)
  N <- nrow(X)
  K <- ncol(X)
  stopifnot(G > 1L, N > K)
  bread <- summary(fit)$cov.unscaled
  bread %*% crossprod(scores) %*% bread * G / (G - 1) * (N - 1) / (N - K)
}

estimate_model <- function(sample, predictors, spec, sample_name, model_id) {
  terms <- predictors
  if (spec %in% c("country_fe", "twfe", "twfe_controls")) {
    terms <- c(terms, "factor(isod)")
  }
  if (spec %in% c("pooled_year", "twfe", "twfe_controls")) {
    terms <- c(terms, "factor(year)")
  }
  if (spec == "twfe_controls") {
    terms <- c(terms, PANEL_CONTROLS)
  }

  fit <- lm(reformulate(terms, response = "gini"), data = sample, na.action = na.fail)
  V <- cluster_vcov(fit, sample$isod)
  G <- length(unique(sample$isod))
  keep <- intersect(c(FOCAL_PREDICTORS, PANEL_CONTROLS), names(coef(fit)))
  b <- coef(fit)[keep]
  se <- sqrt(diag(V)[keep])
  crit <- qt(0.975, G - 1L)

  # Numerische Gegenprüfung: FE-Dummies müssen exakt der Within-Transformation entsprechen.
  if (spec != "pooled_year") {
    X <- model.matrix(fit)
    keep_x <- !grepl("^factor\\(isod\\)", colnames(X)) & colnames(X) != "(Intercept)"
    X <- X[, keep_x, drop = FALSE]
    within <- function(x) x - ave(x, sample$isod, FUN = mean)
    Xw <- apply(X, 2, within)
    bw <- lm.fit(Xw, within(sample$gini))$coefficients
    stopifnot(max(abs(bw[keep] - b)) < 1e-7)
  }

  n_obs_val <- nrow(sample)
  tibble(
    sample = sample_name,
    model = model_id,
    type = spec,
    term = keep,
    estimate = unname(b),
    std_error = unname(se),
    conf_low = unname(b - crit * se),
    conf_high = unname(b + crit * se),
    p_value = unname(2 * pt(-abs(b / se), G - 1L)),
    n_obs = n_obs_val,
    n_countries = G,
    df_t = G - 1L,
    n_parameters = fit$rank,
    r_squared_total = summary(fit)$r.squared
  )
}

compute_fwl_residuals <- function(main_sample, expected_slope) {
  nuisance <- c(PANEL_CONTROLS, "factor(isod)", "factor(year)")
  cloud <- tibble(
    isod = main_sample$isod,
    country = main_sample$CtryName_destination,
    year = main_sample$year,
    x = residuals(lm(reformulate(nuisance, "tertiary_pp"), data = main_sample)),
    y = residuals(lm(reformulate(nuisance, "gini"), data = main_sample))
  )
  slope <- unname(coef(lm(y ~ 0 + x, data = cloud)))
  stopifnot(abs(slope - expected_slope) < 1e-8)

  german_names <- c(
    AUS = "Australien", BGR = "Bulgarien", BOL = "Bolivien",
    CAN = "Kanada", DEU = "Deutschland", ISR = "Israel",
    LUX = "Luxemburg", LVA = "Lettland", MWI = "Malawi", NGA = "Nigeria"
  )
  translated <- german_names[cloud$isod]
  cloud$country[!is.na(translated)] <- translated[!is.na(translated)]

  cloud |>
    mutate(
      labelled_outlier = abs(x) > 3 * sd(x) | abs(y) > 3 * sd(y),
      label = if_else(labelled_outlier, paste(country, year, sep = " · "), "")
    )
}

run_panel_analysis <- function(data) {
  panel_data <- prepare_panel_data(data)
  main <- make_panel_sample(panel_data, max_gini_age = 5)
  stopifnot(nrow(main) > 100L, all(table(main$isod) >= 2L))

  specs <- c("pooled_year", "country_fe", "twfe", "twfe_controls")
  ladder <- bind_rows(lapply(FOCAL_PREDICTORS, function(v) {
    bind_rows(lapply(specs, function(sp) {
      estimate_model(main, v, sp, "main_age5", paste(v, sp, sep = "_"))
    }))
  }))

  joint <- bind_rows(lapply(c("tertiary_pp", "migrant_pp"), function(v) {
    estimate_model(main, c(v, "democracy_01"), "twfe_controls", "main_age5", paste0("joint_", v))
  }))

  robust_specs <- list(
    exact_year = make_panel_sample(panel_data, max_gini_age = 0),
    age3 = make_panel_sample(panel_data, max_gini_age = 3),
    age10 = make_panel_sample(panel_data, max_gini_age = 10),
    age_unlimited = make_panel_sample(panel_data, max_gini_age = Inf),
    balanced_age5 = make_panel_sample(panel_data, max_gini_age = 5, balanced = TRUE),
    distinct_gini = make_panel_sample(panel_data, max_gini_age = Inf, distinct_gini = TRUE)
  )
  robust <- bind_rows(lapply(names(robust_specs), function(sname) {
    bind_rows(lapply(FOCAL_PREDICTORS, function(v) {
      estimate_model(robust_specs[[sname]], v, "twfe_controls", sname, paste0(v, "_twfe_controls"))
    }))
  }))

  coefficients <- bind_rows(ladder, joint, robust)

  needed <- c("gini", FOCAL_PREDICTORS, PANEL_CONTROLS)
  complete_common <- panel_data[Reduce(`&`, lapply(panel_data[needed], is.finite)), ]
  complete_age5 <- complete_common[
    is.finite(complete_common$gini_age) &
      complete_common$gini_age >= 0 &
      complete_common$gini_age <= 5,
  ]
  stages <- list(
    all_country_years = panel_data,
    complete_common_variables = complete_common,
    complete_and_age5 = complete_age5,
    main_age5 = main
  )
  sample_audit <- bind_rows(lapply(names(stages), function(sname) {
    s <- stages[[sname]]
    tibble(
      stage = sname,
      n_obs = nrow(s),
      n_countries = length(unique(s$isod)),
      n_2000 = sum(s$year == 2000L),
      n_2010 = sum(s$year == 2010L),
      n_2020 = sum(s$year == 2020L)
    )
  }))

  within_variation <- bind_rows(lapply(c("gini", FOCAL_PREDICTORS, PANEL_CONTROLS), function(v) {
    within <- main[[v]] - ave(main[[v]], main$isod, FUN = mean)
    varying <- tapply(main[[v]], main$isod, function(x) diff(range(x)) > 1e-10)
    tibble(
      variable = v,
      overall_sd = sd(main[[v]]),
      within_sd = sqrt(sum(within^2) / (nrow(main) - length(unique(main$isod)))),
      countries_with_change = sum(varying)
    )
  }))

  leave_one_country_out <- bind_rows(lapply(FOCAL_PREDICTORS, function(v) {
    bind_rows(lapply(unique(main$isod), function(country) {
      s <- main[main$isod != country, ]
      fit <- lm(reformulate(c(v, PANEL_CONTROLS, "factor(isod)", "factor(year)"), "gini"), data = s)
      tibble(term = v, omitted_country = country, estimate = unname(coef(fit)[v]))
    }))
  }))

  main_tert_est <- coefficients |>
    filter(sample == "main_age5", model == "tertiary_pp_twfe_controls", term == "tertiary_pp") |>
    pull(estimate)
  fwl_residuals <- compute_fwl_residuals(main, main_tert_est)

  list(
    main_sample = main,
    coefficients = coefficients,
    sample_audit = sample_audit,
    within_variation = within_variation,
    leave_one_country_out = leave_one_country_out,
    fwl_residuals = fwl_residuals
  )
}
