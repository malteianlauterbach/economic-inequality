# Haupteinstieg: Rscript analysis.R [Ausgabeordner]
args <- commandArgs(trailingOnly = TRUE)
if (length(args) > 1L) {
  stop("Verwendung: Rscript analysis.R [Ausgabeordner]")
}

script <- sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))
root <- if (length(script)) dirname(normalizePath(script)) else getwd()
data_dir <- file.path(root, "data")
output_dir <- if (length(args)) args[[1]] else file.path(root, "results")
grafik_dir <- file.path(output_dir, "grafiken")

packages <- c("dplyr", "tidyr", "readxl", "readr", "ggplot2", "ggrepel")
installed <- vapply(packages, requireNamespace, logical(1), quietly = TRUE)
if (!all(installed)) {
  stop("Fehlende R-Pakete: ", paste(packages[!installed], collapse = ", "))
}
suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(readxl)
  library(readr)
  library(ggplot2)
  library(ggrepel)
})

for (module in c("daten.R", "deskriptiv.R", "panel.R", "grafiken.R")) {
  source(file.path(root, "src", module), local = TRUE)
}

years <- c(2000L, 2010L, 2020L)
analysis_data <- load_analysis_data(data_dir, years)
correlations <- cross_section_correlations(analysis_data, years)
desc_stats <- descriptive_statistics(analysis_data, years)
panel <- run_panel_analysis(analysis_data)

dir.create(grafik_dir, showWarnings = FALSE, recursive = TRUE)

tables <- list(
  laenderpanel_2000_2010_2020 = analysis_data,
  deskriptive_statistik = desc_stats,
  querschnitt_korrelationen = correlations,
  panel_stichprobe_hauptmodell = panel$main_sample,
  panel_koeffizienten = panel$coefficients,
  panel_fallzahlfluss = panel$sample_audit,
  panel_within_variation = panel$within_variation,
  panel_leave_one_country_out = panel$leave_one_country_out,
  panel_fwl_residuen = panel$fwl_residuals
)
for (name in names(tables)) {
  write_csv(tables[[name]], file.path(output_dir, paste0(name, ".csv")))
}

plots <- list(
  "01_querschnitt_tertiaer_gini.png" = list(
    plot = plot_querschnitt_tertiaer(analysis_data, correlations), w = 16, h = 9
  ),
  "02_querschnitt_vs_panel_modellleiter.png" = list(
    plot = plot_modellleiter(panel$coefficients), w = 10, h = 6
  ),
  "03_querschnitt_vs_panel_streudiagramm.png" = list(
    plot = plot_querschnitt_vs_panel_scatter(panel$main_sample, panel$fwl_residuals), w = 11.5, h = 5.6
  ),
  "04_robustheit_tertiaer.png" = list(
    plot = plot_robustheit_tertiaer(panel$coefficients, panel$leave_one_country_out), w = 10, h = 6
  ),
  "05_laender_pfade_2000_2020.png" = list(
    plot = plot_laender_pfade(panel$main_sample), w = 10.5, h = 6.5
  )
)
for (fname in names(plots)) {
  ggsave(
    file.path(grafik_dir, fname),
    plots[[fname]]$plot,
    width = plots[[fname]]$w,
    height = plots[[fname]]$h,
    dpi = 200,
    bg = "white"
  )
}

main_twfe <- panel$coefficients |>
  filter(sample == "main_age5", type == "twfe_controls", !grepl("^joint_", model)) |>
  select(term, estimate, conf_low, conf_high, p_value, n_obs, n_countries)

message(
  nrow(analysis_data), " Länder-Jahre geladen; Hauptmodell: ",
  nrow(panel$main_sample), " Länder-Jahre aus ",
  length(unique(panel$main_sample$isod)), " Ländern."
)
print(as.data.frame(main_twfe), row.names = FALSE)
