# Fünf zentrale Ergebnisgrafiken (alle Kennzahlen dynamisch aus den Daten)

fmt_de <- function(x, digits = 2) {
  formatC(x, format = "f", digits = digits, decimal.mark = ",")
}

signed_de <- function(x, digits = 2) {
  paste0(ifelse(x > 0, "+", ""), fmt_de(x, digits))
}

theme_projekt <- function(base_size = 12) {
  theme_minimal(base_size = base_size) +
    theme(
      plot.title = element_text(face = "bold", size = base_size + 4, color = "#213442"),
      plot.subtitle = element_text(size = base_size, color = "#44515b", margin = margin(b = 10)),
      plot.caption = element_text(hjust = 0, size = base_size - 2.5, color = "#626f78", margin = margin(t = 10)),
      panel.grid.major = element_line(color = "#dfe6ea", linewidth = 0.35),
      panel.grid.minor = element_blank(),
      strip.text = element_text(face = "bold", size = base_size - 0.5, color = "#213442"),
      plot.margin = margin(16, 20, 16, 16)
    )
}

plot_querschnitt_tertiaer <- function(analysis_data, correlations) {
  cross <- analysis_data |>
    filter(year %in% c(2000L, 2010L, 2020L),
           is.finite(gini), is.finite(tertiary_population_share)) |>
    mutate(
      tertiary_pct = 100 * tertiary_population_share,
      is_germany = isod == "DEU"
    ) |>
    group_by(year) |>
    group_modify(function(df, key) {
      mod <- lm(gini ~ tertiary_pct, data = df)
      res <- residuals(mod)
      bounds <- quantile(res, c(0.05, 0.95), names = FALSE)
      max_g <- df$gini == max(df$gini, na.rm = TRUE)
      df |>
        mutate(
          max_gini = max_g,
          highlight_type = case_when(
            is_germany ~ "Deutschland",
            max_gini ~ "Maximaler Gini",
            res < bounds[1] ~ "Negativ auffällig",
            res > bounds[2] ~ "Positiv auffällig",
            TRUE ~ "Übrige Länder"
          )
        )
    }) |>
    ungroup() |>
    mutate(year_f = factor(year, levels = c(2000L, 2010L, 2020L)))

  short_names <- c(
    "Iran, Islamic Republic of" = "Iran",
    "Korea, Republic of" = "South Korea",
    "Micronesia, Federated States of" = "Micronesia",
    "United States of America" = "United States",
    "Egypt, Arab Republic of" = "Egypt"
  )
  cross_labels <- cross |>
    filter(highlight_type != "Übrige Länder", tertiary_pct <= 20) |>
    mutate(
      country_label = coalesce(unname(short_names[CtryName_destination]), CtryName_destination)
    )

  annotations <- correlations |>
    filter(x == "tertiary_population_share", year %in% c("2000", "2010", "2020")) |>
    mutate(
      year_f = factor(as.integer(year), levels = c(2000L, 2010L, 2020L)),
      box_label = paste0("r = ", fmt_de(pearson_r, 3), "\nN = ", n)
    )

  ggplot(cross, aes(tertiary_pct, gini)) +
    geom_smooth(method = "lm", formula = y ~ x, se = TRUE,
                color = "#3b82f6", fill = "#b9c8d2", linewidth = 1, alpha = 0.55) +
    geom_point(aes(color = highlight_type), alpha = 0.82, size = 2.0) +
    geom_label_repel(
      data = cross_labels,
      aes(label = country_label, color = highlight_type),
      size = 2.4, fill = "white", linewidth = 0.15,
      box.padding = 0.45, point.padding = 0.25,
      min.segment.length = 0, segment.color = "#9aa7ad",
      max.overlaps = Inf, seed = 42, show.legend = FALSE
    ) +
    geom_label(
      data = annotations,
      aes(x = 19.0, y = 70, label = box_label),
      inherit.aes = FALSE, hjust = 1, vjust = 1,
      size = 3.8, color = "#213442", fill = "white", linewidth = 0.25
    ) +
    scale_color_manual(
      name = "Länder-Ausreißer",
      values = c(
        "Übrige Länder" = "#7a8791",
        "Negativ auffällig" = "#2c7fb8",
        "Positiv auffällig" = "#d73027",
        "Deutschland" = "#f39c12",
        "Maximaler Gini" = "#8c4aa8"
      ),
      breaks = c("Übrige Länder", "Negativ auffällig", "Positiv auffällig",
                 "Deutschland", "Maximaler Gini")
    ) +
    facet_wrap(~ year_f, ncol = 3) +
    coord_cartesian(xlim = c(0, 20), ylim = c(20, 75), expand = FALSE) +
    scale_x_continuous(breaks = c(0, 5, 10, 15), labels = function(x) paste0(fmt_de(x, 0), " %")) +
    scale_y_continuous(breaks = c(20, 40, 60), labels = function(x) fmt_de(x, 0)) +
    labs(
      title = "Tertiäre Migrant:innen und ökonomische Ungleichheit im Querschnitt",
      subtitle = "Tertiär gebildete Migrant:innen als Anteil der Gesamtbevölkerung (2000, 2010, 2020)",
      x = "Tertiär gebildete Migrant:innen (% der Gesamtbevölkerung)",
      y = "Gini-Koeffizient (0 = gleich, 100 = ungleich)",
      caption = paste0(
        "Blaue Linie: lineare Regressionslinie. x-Achse aus Darstellungsgründen bei 20 % abgeschnitten; ",
        "r und Regressionslinie nutzen die vollständige Stichprobe.\n",
        "Querschnittsbefunde belegen keine Kausalität."
      )
    ) +
    theme_projekt(12) +
    theme(legend.position = "bottom", legend.title = element_text(face = "bold"))
}

plot_modellleiter <- function(coefficients) {
  lab_model <- c(
    pooled_year = "Querschnitt\n(gepoolt + Jahre)",
    country_fe = "+ Ländereffekte",
    twfe = "+ Länder- &\nJahreseffekte",
    twfe_controls = "+ Kontrollen\n(Hauptmodell)"
  )
  a <- coefficients |>
    filter(
      sample == "main_age5",
      term %in% c("tertiary_pp", "migrant_pp"),
      model == paste0(term, "_", type),
      type %in% names(lab_model)
    ) |>
    mutate(
      Modell = factor(lab_model[type], levels = lab_model),
      Indikator = if_else(
        term == "tertiary_pp",
        "Tertiär gebildete Migrant:innen / Bevölkerung",
        "Gesamter Migrant:innenanteil / Bevölkerung"
      ),
      sig = if_else(p_value < 0.05, "p < 0,05", "nicht signifikant")
    )

  n_obs <- unique(a$n_obs)[1]
  n_ctry <- unique(a$n_countries)[1]

  ggplot(a, aes(Modell, estimate, colour = Indikator, group = Indikator)) +
    geom_hline(yintercept = 0, linetype = "dashed", colour = "grey40") +
    geom_errorbar(aes(ymin = conf_low, ymax = conf_high),
                  width = 0.15, position = position_dodge(0.45), linewidth = 0.8) +
    geom_point(aes(shape = sig), size = 3.4, position = position_dodge(0.45)) +
    geom_text(
      aes(label = fmt_de(estimate, 2)),
      position = position_dodge(0.45), hjust = -0.35, size = 3.6, fontface = "bold",
      show.legend = FALSE
    ) +
    scale_shape_manual(values = c("p < 0,05" = 16, "nicht signifikant" = 1), name = NULL) +
    scale_colour_manual(
      values = c(
        "Tertiär gebildete Migrant:innen / Bevölkerung" = "#C0392B",
        "Gesamter Migrant:innenanteil / Bevölkerung" = "#7F8C8D"
      ),
      name = NULL
    ) +
    labs(
      title = "Vorzeichenwechsel: Querschnitt negativ, Veränderung innerhalb der Länder positiv",
      subtitle = sprintf("Gini-Punkte je +1 Prozentpunkt Migrant:innenanteil, 95%%-KI (länder-geclustert); %d Länder-Jahre, %d Länder", n_obs, n_ctry),
      x = NULL,
      y = "Effekt auf den Gini (Punkte)"
    ) +
    theme_projekt(12) +
    theme(legend.position = "bottom", legend.box = "vertical")
}

plot_querschnitt_vs_panel_scatter <- function(main_sample, fwl_residuals) {
  max_g <- main_sample |>
    group_by(year) |>
    mutate(max_gini = gini == max(gini, na.rm = TRUE)) |>
    ungroup()

  d1 <- tibble(
    x = max_g$tertiary_pp,
    y = max_g$gini,
    label = if_else(
      max_g$max_gini | max_g$tertiary_pp > 10 | (max_g$isod == "DEU" & max_g$year == 2020L),
      paste0(max_g$CtryName_destination, " · ", max_g$year), ""
    ),
    panel = "1. Ländervergleich (Querschnitt)\nMehr tertiäre Migration ↔ niedrigerer Gini"
  )

  slope_est <- coef(lm(y ~ 0 + x, data = fwl_residuals))[["x"]]
  d2 <- tibble(
    x = fwl_residuals$x,
    y = fwl_residuals$y,
    label = fwl_residuals$label,
    panel = sprintf(
      "2. Entwicklung innerhalb der Länder (Panel)\nSteigende tertiäre Migration ↔ höherer Gini (%s)",
      signed_de(slope_est, 2)
    )
  )

  df <- bind_rows(d1, d2) |>
    mutate(panel = factor(panel, levels = unique(panel)))

  ggplot(df, aes(x, y)) +
    geom_point(aes(colour = label != ""), alpha = 0.5, size = 1.8, show.legend = FALSE) +
    scale_colour_manual(values = c("FALSE" = "#34495E", "TRUE" = "#1B4F72")) +
    geom_smooth(method = "lm", formula = y ~ x, se = TRUE,
                colour = "#C0392B", fill = "#C0392B", alpha = 0.15, linewidth = 1) +
    geom_text_repel(aes(label = label), size = 2.8, max.overlaps = 15,
                    box.padding = 0.35, segment.alpha = 0.5, seed = 42) +
    facet_wrap(~ panel, scales = "free") +
    labs(
      title = "Warum der Querschnitt täuscht: Ländervergleich vs. Veränderung im Land",
      subtitle = sprintf("%d Länder-Jahre (%d Länder, 2000–2020). Rechts: Länder-, Jahres- und Kontrolleinflüsse herausgerechnet.",
                         nrow(main_sample), length(unique(main_sample$isod))),
      x = "Tertiär gebildete Migrant:innen / Bevölkerung (Prozentpunkte bzw. Abweichung)",
      y = "Gini-Koeffizient (Punkte bzw. Abweichung)"
    ) +
    theme_projekt(12) +
    theme(panel.spacing = unit(1.5, "lines"))
}

plot_robustheit_tertiaer <- function(coefficients, loo) {
  lab_s <- c(
    main_age5 = "Hauptanalyse: Gini ≤ 5 Jahre alt",
    age_unlimited = "Ohne Altersgrenze",
    age10 = "Gini ≤ 10 Jahre alt",
    age3 = "Gini ≤ 3 Jahre alt",
    exact_year = "Gini genau im Zieljahr",
    balanced_age5 = "Nur Länder mit allen 3 Zeitpunkten",
    distinct_gini = "≥ 2 Gini-Messjahre je Land"
  )
  b <- coefficients |>
    filter(term == "tertiary_pp", model == "tertiary_pp_twfe_controls", sample %in% names(lab_s)) |>
    mutate(
      label = sprintf("%s\n(N = %d / %d Länder)", lab_s[sample], n_obs, n_countries),
      main = sample == "main_age5"
    )
  ord <- match(names(lab_s), b$sample)
  b <- b[ord[!is.na(ord)], ]
  b$label <- factor(b$label, levels = rev(b$label))

  loo_t <- loo |> filter(term == "tertiary_pp")
  loo_min <- min(loo_t$estimate)
  loo_max <- max(loo_t$estimate)

  ggplot(b, aes(estimate, label)) +
    geom_vline(xintercept = 0, linetype = "dashed", colour = "grey40") +
    annotate("rect", xmin = loo_min, xmax = loo_max, ymin = -Inf, ymax = Inf,
             fill = "#C0392B", alpha = 0.08) +
    geom_errorbar(aes(xmin = conf_low, xmax = conf_high, colour = main),
                  width = 0.2, orientation = "y", linewidth = 0.8) +
    geom_point(aes(colour = main), size = 3.4) +
    geom_text(aes(label = sprintf("%s (p = %s)", fmt_de(estimate, 2), fmt_de(p_value, 3))),
              vjust = -1, size = 3.2) +
    scale_colour_manual(values = c(`TRUE` = "#C0392B", `FALSE` = "#34495E"), guide = "none") +
    labs(
      title = "Robustheit: Tertiär-Effekt bleibt in allen Stichproben positiv",
      subtitle = sprintf(
        "Hauptmodell (Länder- + Jahreseffekte + Kontrollen), 95%%-KI.\nRote Fläche: Spannweite beim Weglassen einzelner Länder (%s bis %s).",
        fmt_de(loo_min, 2), fmt_de(loo_max, 2)
      ),
      x = "Effekt auf den Gini je +1 Prozentpunkt tertiär gebildeter Migrant:innen",
      y = NULL
    ) +
    theme_projekt(12) +
    theme(plot.title.position = "plot")
}

plot_laender_pfade <- function(main_sample) {
  cnt <- table(main_sample$isod)
  keep <- names(cnt[cnt == 3L])
  m3 <- main_sample |>
    filter(isod %in% keep, tertiary_pp > 0) |>
    arrange(isod, year)

  w <- reshape(
    as.data.frame(m3[, c("isod", "CtryName_destination", "year", "tertiary_pp", "gini")]),
    idvar = c("isod", "CtryName_destination"), timevar = "year", direction = "wide"
  )
  dx <- log10(w$tertiary_pp.2020) - log10(w$tertiary_pp.2000)
  dy <- w$gini.2020 - w$gini.2000
  w$dist <- sqrt((dx / sd(dx))^2 + (dy / sd(dy))^2)
  w <- w[order(-w$dist), ]
  top_iso <- unique(c(w$isod[seq_len(min(12L, nrow(w)))], "DEU"))

  m3 <- m3 |>
    mutate(is_top = isod %in% top_iso, year_f = factor(year))

  seg1 <- merge(subset(m3, year == 2000L), subset(m3, year == 2010L),
                by = c("isod", "is_top"), suffixes = c("_a", "_b"))
  seg2 <- merge(subset(m3, year == 2010L), subset(m3, year == 2020L),
                by = c("isod", "is_top"), suffixes = c("_a", "_b"))

  ggplot() +
    geom_segment(
      data = seg1,
      aes(x = tertiary_pp_a, y = gini_a, xend = tertiary_pp_b, yend = gini_b,
          colour = is_top, alpha = is_top),
      linewidth = 0.6
    ) +
    geom_segment(
      data = seg2,
      aes(x = tertiary_pp_a, y = gini_a, xend = tertiary_pp_b, yend = gini_b,
          colour = is_top, alpha = is_top),
      arrow = arrow(length = unit(0.16, "cm"), type = "closed"), linewidth = 0.65
    ) +
    geom_point(data = subset(m3, is_top),
               aes(x = tertiary_pp, y = gini, shape = year_f),
               colour = "#922B21", size = 2.1) +
    geom_text_repel(
      data = subset(m3, is_top & year == 2020L),
      aes(x = tertiary_pp, y = gini, label = CtryName_destination),
      size = 3.1, fontface = "bold", colour = "#922B21",
      box.padding = 0.35, max.overlaps = 20, seed = 42
    ) +
    scale_x_log10(
      breaks = c(0.01, 0.05, 0.1, 0.5, 1, 5, 10, 15),
      labels = c("0,01%", "0,05%", "0,1%", "0,5%", "1%", "5%", "10%", "15%")
    ) +
    scale_colour_manual(values = c("FALSE" = "#95A5A6", "TRUE" = "#C0392B"), guide = "none") +
    scale_alpha_manual(values = c("FALSE" = 0.30, "TRUE" = 0.90), guide = "none") +
    scale_shape_manual(values = c("2000" = 16, "2010" = 17, "2020" = 15), name = "Jahr (rote Länder)") +
    labs(
      title = "Länder-Pfade 2000 → 2010 → 2020 (log. Skala)",
      subtitle = sprintf("Alle %d Länder mit 3 Zeitpunkten. Rot: 12 stärkste Mover (log-Skala) + Deutschland.", length(keep)),
      x = "Tertiär gebildete Migrant:innen / Bevölkerung (logarithmische Skala)",
      y = "Gini-Koeffizient (0–100)"
    ) +
    theme_projekt(12) +
    theme(legend.position = "bottom")
}
