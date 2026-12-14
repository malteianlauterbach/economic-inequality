# Research Notebook: Migration, Demokratie und ökonomische Ungleichheit

*Stand: 14. Dezember 2026 · Kompakter Leitfaden für die Ausarbeitung*

## 1. Aktueller Fokus & Fragestellung

- **Hauptfrage:** Wie hängen Bildungsstruktur und Umfang internationaler Migration in den Zielländern mit ökonomischer Ungleichheit (Gini) zusammen?
- **Zentrale Hypothese (H1):** Ein steigender Anteil **tertiär gebildeter Migrant:innen an der Gesamtbevölkerung** innerhalb eines Landes geht mit höherer ökonomischer Ungleichheit einher (`+0,629` Gini-Punkte je +1 Pp., `p = 0,026`).
- **Ergänzende Hypothese (H2):** Ein steigender liberaler Demokratieindex (`v2x_libdem`) geht innerhalb eines Landes mit geringerer Ungleichheit einher (`−0,572` je +0,1 Punkte, `p = 0,161` — Richtung konsistent, aber nicht belastbar bestätigt).

## 2. Zentrale Designentscheidungen

- **Warum Panel-FE statt reinem Querschnitt:** Im Querschnitt sind Migration und Gini negativ korreliert (`r ≈ −0,25` bis `−0,31`). Sobald konstante Ländermerkmale und gemeinsame Jahreseffekte kontrolliert werden, kehrt sich das Vorzeichen für tertiäre Migration um. Der Querschnitt verwechselt dauerhafte Länderunterschiede (z. B. Wohlfahrtsstaat, Einkommensniveau) mit Veränderungen innerhalb eines Landes.
- **Warum H1 auf tertiäre Migration fokussiert:** Die World Bank Global Bilateral Migration Matrix unterscheidet nur `Tertiary_educated_migrants15` und `Non_tertiary_educated_migrants15`. Primär- und Sekundärbildung sind nicht getrennt ausgewiesen, sodass frühere Überlegungen zu niedrig gebildeter Migration empirisch nicht sauber prüfbar sind.
- **Stichprobenabgrenzung (`main_age5`):**
  - Ausgangsdatensatz: `555` Länder-Jahre (`197` Länder)
  - Alle Modellvariablen vollständig (inkl. V-Dem & Kontrollen): `417` (`153` Länder)
  - Gini höchstens 5 Jahre älter als Zieljahr (`0 <= gini_age <= 5`): `365` (`150` Länder)
  - Mindestens 2 Beobachtungen je Land (Within-Identifikation): **`342` Länder-Jahre (`127` Länder)**
- **Einheitliche Stichprobe:** Alle Modelle der Modellleiter (`pooled_year` → `country_fe` → `twfe` → `twfe_controls`) laufen auf exakt denselben 342 Beobachtungen, damit Koeffizientenunterschiede nicht durch wechselnde Länder entstehen.

## 3. Ökonometrische Spezifikation & Verifikation

- **Schätzer:** OLS mit expliziten Länder- und Jahres-Dummies, in `src/panel.R` automatisch gegen eine Within-Transformation gegengeprüft (`max |Δβ| < 10^-7`).
- **Standardfehler:** Ländergeclustert (`CR1`) mit Freiheitsgradkorrektur über alle geschätzten Parameter (`K`) und `t`-Verteilung mit `df = G - 1 = 126`.
- **Kontrollen:** `log(BIP pro Kopf)` (nominal, laufende US-Dollar), Urbanisierungsanteil (`%`), `log(Bevölkerung)`.
- **Frisch-Waugh-Lovell-Check:** Die Steigung der bereinigten Residuen (`tertiary_pp` vs. `gini` nach Herausrechnen aller FE und Kontrollen) stimmt numerisch mit `+0,629` überein (`< 10^-8`).
- **Robustheit:** Vorzeichen bleibt über alle 6 Alternativstichproben positiv (`+0,588` bis `+0,817`; bei `gini_age <= 3` knapp `p = 0,058`) und im Leave-One-Country-Out-Test stabil (`+0,578` ohne `ARM` bis `+0,848` ohne `ISR`).

## 4. Bekannte Datenauffälligkeiten & Grenzen

- **VAE 2010:** Rechnerischer Gesamtmigrationsanteil von `104,04 %` (`migrant_share_over_100 = TRUE`) durch Quellenabweichung zwischen Migrationsmatrix und WDI-Bevölkerung; ohne Gini-Wert nicht im Panel enthalten.
- **Keine Kausalität:** Nur drei Zeitpunkte (`2000`, `2010`, `2020`), teils zeitversetzte Gini-Messungen, gemischte Einkommens-/Konsum-Ginis und mögliche unbeobachtete zeitveränderliche Störgrößen.

## 5. Offene Punkte für die schriftliche Ausarbeitung

- Theoretischen Mechanismus für den positiven Tertiär-Effekt ausarbeiten (z. B. Lohnspreizung am oberen Rand, Qualifikationsstruktur, Umverteilungspräferenzen nach Alesina / Wohlfahrtsstaatstypen).
- Grenzen des 3-Zeitpunkte-Panels und der Gini-Messqualität transparent als Ausblick („Zukünftige Forschung…“) formulieren.
