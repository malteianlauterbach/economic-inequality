# Migration, Demokratie und ökonomische Ungleichheit

*Seminar „Politik ökonomischer Ungleichheit“ · Empirische Auswertung · Stand: 14. Dezember 2026*

**Kernergebnis:** In den Länderquerschnitten (2000, 2010, 2020) weisen Zielländer mit einem höheren Anteil tertiär gebildeter Migrant:innen tendenziell einen niedrigeren Gini auf. Betrachtet man jedoch Veränderungen **innerhalb derselben Länder** im kontrollierten Two-Way-Fixed-Effects-Panel (342 Länder-Jahre aus 127 Ländern), kehrt sich das Vorzeichen um: Ein zusätzlicher Prozentpunkt tertiär gebildeter Migrant:innen an der Gesamtbevölkerung geht im Hauptmodell mit **+0,629 Gini-Punkten** einher (95-%-KI `[0,078; 1,181]`, `p = 0,026`). Für den gesamten Migrant:innenanteil (`+0,196`, `p = 0,117`) und den liberalen Demokratieindex (`−0,572`, `p = 0,161`) bleiben die Panel-Befunde statistisch offen.

---

## Forschungsfrage, Hypothesen & Operationalisierung

> **Forschungsfrage:** Wie hängen Bildungsstruktur und Umfang der Migration in den Zielländern mit ökonomischer Ungleichheit zusammen? Ergänzend wird geprüft, ob Veränderungen liberaler Demokratie mit Veränderungen des Gini einhergehen.  
> [Forschungsentwurf der Gruppe (Google Doc)](https://docs.google.com/document/d/1IdL-Ph5g98JXU9nRDrZZgT4Ror8jBmG6UorS_qejyKs/edit)

- **H1 (Tertiäre Migration):** Wenn der Anteil tertiär gebildeter Migrant:innen an der Gesamtbevölkerung innerhalb eines Landes zunimmt, nimmt die ökonomische Ungleichheit zu. *(Im Hauptmodell statistisch gestützt, kein Kausalitätsnachweis.)*
- **H2 (Liberale Demokratie, ergänzend):** Eine Zunahme des liberalen Demokratieindex geht innerhalb eines Landes mit geringerer ökonomischer Ungleichheit einher. *(Richtung stimmt, aber 95-%-KI umfasst null: nicht belastbar bestätigt.)*

| Größe | Operationalisierung (Untersuchungseinheit: Zielland-Jahr 2000, 2010, 2020) |
|---|---|
| **Ökonomische Ungleichheit** | WDI-Gini der Einkommens- oder Konsumverteilung (`0–100`), jüngste Messung bis zum Zieljahr |
| **Tertiäre Migration** | Im Ausland geborene Personen ab 15 Jahren mit tertiärer Bildung / Gesamtbevölkerung |
| **Gesamtmigration** | Bestand aller im Ausland geborenen Personen (inkl. Kinder) / Gesamtbevölkerung |
| **Liberale Demokratie** | V-Dem `v2x_libdem` (`0–1`, im Panel skaliert auf Schritte von `+0,1`) |
| **Panel-Kontrollen** | `log(BIP pro Kopf)`, Urbanisierungsanteil (`%`), `log(Bevölkerung)` |

*(Hinweis: Die Weltbank-Migrationsmatrix unterscheidet nur tertiäre und nicht-tertiäre Bildung; primäre und sekundäre Bildung sind zusammengefasst und lassen sich nicht getrennt testen.)*

---

## 1. Unterschiede zwischen Ländern (Querschnitt)

Die Tabelle zeigt bivariate Pearson-Korrelationen (`r`) und Spearman-Rangkorrelationen (`rho`) mit dem Gini über alle jeweils verfügbaren Länder:

| Merkmal | 2000 (`r` / `N`) | 2010 (`r` / `N`) | 2020 (`r` / `N`) | Gepoolt (`r` / `N`) |
|---|---:|---:|---:|---:|
| **Tertiäre Migration / Bevölkerung** | −0,309 (122) | −0,301 (151) | −0,254 (164) | −0,266 (437) |
| **Gesamtmigration / Bevölkerung** | −0,313 (122) | −0,314 (151) | −0,247 (164) | −0,275 (437) |
| **Liberale Demokratie (V-Dem)** | −0,217 (119) | −0,206 (146) | −0,184 (154) | −0,194 (419) |

Alle Querschnittskorrelationen sind negativ (`p <= 0,022`) und 2020 etwas schwächer als 2000/2010. Sie beschreiben Unterschiede **zwischen** Ländern, nicht Veränderungen innerhalb eines Landes.

![Tertiäre Migration und Gini im Querschnitt 2000, 2010, 2020](results/grafiken/01_querschnitt_tertiaer_gini.png)

---

## 2. Veränderungen innerhalb derselben Länder (Panelanalyse)

Alle Hauptmodelle schätzen denselben vollständigen Datensatz (**342 Länder-Jahre aus 127 Ländern**, Gini höchstens 5 Jahre älter als das Zieljahr, mindestens 2 Beobachtungen je Land). Die Standardfehler sind nach Land geclustert (`CR1`, Freiheitsgrade `G - 1 = 126`).

### Modellleiter auf identischer Stichprobe (`N = 342`, `127` Länder)

| Prädiktor | Gepoolt + Jahre | + Ländereffekte | + Länder- & Jahreseffekte | + Kontrollen (Hauptmodell) | 95-%-KI (Hauptmodell) | `p`-Wert |
|---|---:|---:|---:|---:|---|---:|
| **Tertiäre Migration (+1 Pp.)** | −0,991 | +0,229 | +0,556 | **+0,629** | `[0,078; 1,181]` | **0,026** |
| **Gesamtmigration (+1 Pp.)** | −0,373 | +0,100 | +0,163 | +0,196 | `[−0,050; 0,442]` | 0,117 |
| **Liberale Demokratie (+0,1)** | −0,743 | −0,609 | −0,590 | −0,572 | `[−1,374; 0,231]` | 0,161 |

In den **gemeinsamen Modellen** (Migration und Demokratie gleichzeitig im Hauptmodell) bleiben die Schätzungen nahezu unverändert: tertiäre Migration `+0,619` (`p = 0,022`), Demokratie `−0,555` (`p = 0,164`); Gesamtmigration `+0,186` (`p = 0,115`), Demokratie `−0,544` (`p = 0,175`).

![Vorzeichenwechsel über die Modellleiter](results/grafiken/02_querschnitt_vs_panel_modellleiter.png)

![Gegenüberstellung Querschnitt vs. FWL-bereinigtes Panel](results/grafiken/03_querschnitt_vs_panel_streudiagramm.png)

---

## 3. Robustheit & Sensitivität

Für tertiäre Migration bleibt das positive Vorzeichen in allen geprüften Stichprobenvarianten erhalten:

| Stichprobenvariante | Länder-Jahre | Länder | Effekt (`tertiary_pp`) | 95-%-KI | `p`-Wert |
|---|---:|---:|---:|---|---:|
| **Hauptanalyse: Gini ≤ 5 Jahre alt** | 342 | 127 | **+0,629** | `[0,078; 1,181]` | 0,026 |
| Gini genau im Zieljahr | 172 | 68 | +0,817 | `[0,254; 1,379]` | 0,005 |
| Gini ≤ 3 Jahre alt | 284 | 107 | +0,651 | `[−0,022; 1,325]` | 0,058 |
| Gini ≤ 10 Jahre alt | 391 | 142 | +0,646 | `[0,115; 1,176]` | 0,017 |
| Ohne Altersgrenze | 410 | 146 | +0,589 | `[0,099; 1,078]` | 0,019 |
| Alle 3 Zeitpunkte (`balanced_age5`) | 264 | 88 | +0,614 | `[0,054; 1,175]` | 0,032 |
| ≥ 2 Gini-Messjahre je Land | 398 | 142 | +0,588 | `[0,090; 1,087]` | 0,021 |

Beim **Leave-One-Country-Out-Test** (jedes der 127 Länder einmal weggelassen) liegt der Koeffizient für tertiäre Migration durchgehend zwischen **+0,578** (ohne Armenien) und **+0,848** (ohne Israel).

![Robustheit des Tertiär-Effekts](results/grafiken/04_robustheit_tertiaer.png)

![Länder-Pfade 2000 bis 2020 auf logarithmischer Skala](results/grafiken/05_laender_pfade_2000_2020.png)

---

## 4. Datenqualität, Grenzen & Einordnung

1. **Kein Kausalitätsnachweis:** Nur drei Beobachtungszeitpunkte (`2000`, `2010`, `2020`) erlauben keine Schätzung länderspezifischer Zeittrends oder dynamischer Lags. Zeitveränderliche Störgrößen (Arbeitsmarktreformen, Konflikte, Steuerpolitik) sowie Umkehrkausalität bleiben möglich.
2. **Zeitversetzte und gemischte Gini-Daten:** Im Hauptmodell stammen 143 von 342 Gini-Werten aus bis zu 5 Jahren vor dem Zieljahr. Zudem mischt der WDI-Gini Einkommens- und Konsumerhebungen.
3. **Datenauffälligkeit VAE (2010):** Der Abgleich von World-Bank-Migrationsbestand und WDI-Bevölkerung ergibt für die Vereinigten Arabischen Emirate 2010 rechnerisch `104,04 %` Gesamtmigration (`migrant_share_over_100 = TRUE`). Mangels Gini-Wert geht diese Beobachtung nicht in die Regressionen ein.
