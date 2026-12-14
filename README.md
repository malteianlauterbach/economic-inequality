# Forschungsprojekt: Migration, Demokratie und ökonomische Ungleichheit

Der aktuelle Ergebnisbericht steht in [ERGEBNISSE.md](ERGEBNISSE.md), die begleitenden Design- und Methodenentscheidungen im [Research Notebook](researchnotebook.md).

## Analyse ausführen

Im Projektordner:

```sh
Rscript analysis.R
```

Optional schreibt `Rscript analysis.R /pfad/zur/ausgabe` die Ergebnisse in einen separaten Ordner. Benötigt werden R sowie die Pakete `dplyr`, `tidyr`, `readxl`, `readr`, `ggplot2` und `ggrepel` (geprüft mit R 4.6.2). Alle Eingabedaten liegen lokal unter `data/`.

## Modulstruktur

| Datei | Aufgabe |
|---|---|
| `analysis.R` | Haupteinstieg: lädt Module, exportiert 9 CSV-Tabellen und 5 PNG-Grafiken |
| `src/daten.R` | Rohdaten einlesen, auf Zielland-Jahr (2000, 2010, 2020) aggregieren, zusammenführen |
| `src/deskriptiv.R` | Deskriptive Verteilungen und bivariate Querschnittskorrelationen (Pearson & Spearman) |
| `src/panel.R` | Hauptstichprobe, Two-Way-Fixed-Effects-Modelle (CR1-SEs), Within-Check, Robustheit, LOO & FWL-Residuen |
| `src/grafiken.R` | 5 Ergebnisgrafiken unter `results/grafiken/` (alle Kennzahlen dynamisch aus den Daten) |

## Eingabedaten (`data/`)

| Datei | Quelle und Verwendung |
|---|---|
| `Migration mit Bildung.xlsx` | World Bank Global Bilateral Migration Matrix 2000–2010–2020 (Bestände über Herkunftsländer und Geschlecht je Zielland-Jahr summiert) |
| `gini/API_SI.POV.GINI_DS2_en_csv_v2_1424.csv` | World Development Indicators (WDI): Gini-Koeffizient (0–100) mit mitgeführtem `gini_source_year` |
| `population.csv`, `gdp_per_capita.csv`, `urban_population_share.csv` | WDI `SP.POP.TOTL`, `NY.GDP.PCAP.CD`, `SP.URB.TOTL.IN.ZS` für Migrationsanteile und Panel-Kontrollen |
| `vdem.RData` | V-Dem: liberaler Demokratieindex `v2x_libdem` (0–1) |

## Ausgaben (`results/`)

| Datei | Inhalt |
|---|---|
| `laenderpanel_2000_2010_2020.csv` | Konstruierter Ausgangsdatensatz (555 Länder-Jahre vor modellspezifischen Filtern) |
| `deskriptive_statistik.csv` | Verteilungen und fehlende Werte nach Jahr und gepoolt |
| `querschnitt_korrelationen.csv` | Pearson- und Spearman-Korrelationen mit dem Gini (2000, 2010, 2020, gepoolt) |
| `panel_stichprobe_hauptmodell.csv` | 342 Länder-Jahre aus 127 Ländern des Hauptmodells (`gini_age <= 5`) |
| `panel_koeffizienten.csv` | Modellleiter, gemeinsame Modelle und 6 Robustheitsstichproben (CR1-SEs, 95-%-KI, p-Werte) |
| `panel_fallzahlfluss.csv` | Stichprobenreduktion von 555 auf 342 Länder-Jahre |
| `panel_within_variation.csv` | Gesamt- und Within-Standardabweichung aller Modellvariablen |
| `panel_leave_one_country_out.csv` | Koeffizienten-Spannweite beim Weglassen einzelner Länder |
| `panel_fwl_residuen.csv` | Frisch-Waugh-Lovell-Residuen für das bereinigte Streudiagramm |
| `grafiken/01_*.png` bis `05_*.png` | Die 5 zentralen Ergebnisgrafiken |

## Hinweise zur Bereinigung

Bei der Zusammenführung wurden verworfene explorative Stränge entfernt, die nicht zur Hauptargumentation beitragen: k-Means-Clusteranalysen, die WCDE-Alters-/Bildungsgrafik 2020, der nicht reproduzierte ILOSTAT-Lohnmechanismus sowie doppelte Einzeljahres-PNGs.
