# ============================================================
# Aufgabe KM7-02 — Der Chi-Quadrat-Test
# Suad Bajraktarovic, 4AHWIT
# Beispiele 1-3 (Zusatzprojekt Femizide: optional, nicht Teil dieser Abgabe)
# Ausfuehren: RStudio -> Source, oder im Projektordner: Rscript analyse.R
# ============================================================

suppressPackageStartupMessages(library(tidyverse))

# Hilfsfunktion: Warnung anzeigen, aber Ausfuehrung nicht abbrechen
zeige_warnung <- function(expr) {
  withCallingHandlers(
    expr,
    warning = function(w) {
      cat("Warnung:", conditionMessage(w), "\n")
      invokeRestart("muffleWarning")
    }
  )
}

# ============================================================
# Beispiel 1 — Die Chi-Tests an den Betriebsdaten
# ============================================================

## 1a. Datensatz und Kreuztabelle ---------------------------------
daten <- read_csv("daten/betriebsdaten.csv", show_col_types = FALSE) |>
  mutate(iok = if_else(
    is.na(masse_mm), NA,
    if_else(round(abs(masse_mm - 10), 10) > 0.15,
            "ausserhalb", "in_Toleranz")))

tab <- table(daten$maschine, daten$iok)
cat("\n1a) Kreuztabelle\n")
print(tab)
cat("\n1a) Mit Randsummen\n")
print(addmargins(tab))

stopifnot(
  sum(!is.na(daten$masse_mm)) == 116,
  sum(tab) == 116,
  identical(dim(tab), c(3L, 2L))
)

## 1b. Vorhersagen -------------------------------------------------
# 1. 116 gueltige Messungen. Die 4 NA fallen aus table() heraus; die 112
#    ist nur die Spaltensumme "in_Toleranz", nicht die Gesamtzahl.
# 2. M1/ausserhalb = (37 * 4) / 116 = 148/116 = 1,2759.
# 3. Drei Zellen liegen unter 5 (M1/M2/M3 ausserhalb); das sind 3 von 6
#    = 50 %. Die 80-%-Regel ist verletzt -> fisher.test().
erwartet <- outer(rowSums(tab), colSums(tab)) / sum(tab)
cat("\n1b) Erwartete Haeufigkeiten\n")
print(round(erwartet, 4))
cat("Zellen mit Erwartung < 5:", sum(erwartet < 5), "von", length(erwartet),
    sprintf("(%.0f %%)", 100 * mean(erwartet < 5)), "\n")

## 1c. Teststatistik von Hand --------------------------------------
beitraege <- (tab - erwartet)^2 / erwartet
cat("\n1c) Beitraege der Zellen\n")
print(round(beitraege, 4))
groesster <- which(beitraege == max(beitraege), arr.ind = TRUE)[1, ]
cat("Groesster Beitrag:", rownames(beitraege)[groesster[1]], "/",
    colnames(beitraege)[groesster[2]], "=", round(max(beitraege), 4), "\n")
cat("Relative Abweichungen (|O-E|/E):\n")
print(round(abs(tab - erwartet) / erwartet, 4))

## 1d. Unabhaengigkeitstest ----------------------------------------
cat("\n1d) Unabhaengigkeitstest\n")
res <- zeige_warnung(chisq.test(tab))
print(res)
fisher <- fisher.test(tab)
print(fisher)
cat("df-Formel: (3-1) * (2-1) =", (nrow(tab) - 1) * (ncol(tab) - 1), "\n")
cat("Chi-p:", res$p.value, " Fisher-p:", fisher$p.value, "\n")

## 1e. Anpassungstest gegen 10 % Ausschuss -------------------------
cat("\n1e) Anpassungstest gegen 10 % Ausschuss\n")
quoten <- daten |> filter(!is.na(masse_mm)) |>
  group_by(maschine) |>
  summarise(n = n(), aus = sum(iok == "ausserhalb"), .groups = "drop") |>
  mutate(in_toleranz = n - aus)
print(quoten)

anpassung <- lapply(split(quoten, quoten$maschine), function(q) {
  zeige_warnung(chisq.test(c(q$in_toleranz, q$aus), p = c(0.9, 0.1)))
})
anpassung

## 1f. Voraussetzungen pruefen -------------------------------------
# 1. Drei Zellen < 5: M1 1,2759; M2 1,3448; M3 1,3793 -> 50 %.
# 2. 80-%-Regel verletzt; p = 0,0195 ist nur eine Naeherung, die hier
#    nicht traegt. fisher.test() ist die passende Alternative.
# 3. Der Anpassungstest warnt ebenfalls (Erwartung 3,7/3,9/4,0 < 5).
#    Damit sind alle p-Werte aus 1e Naeherungen; exakt waere binom.test().
cat("\n1f) Warnung beim Anpassungstest (M1)\n")
invisible(zeige_warnung(chisq.test(c(37, 0), p = c(0.9, 0.1))))

## 1g. Kapitel-Check (Navarro Kap. 12) -----------------------------
# 1. Drei Pruefpunkte: (a) Unabhaengigkeit der Beobachtungen, (b) erwartete
#    Haeufigkeiten >= 5 in mindestens 80 % der Zellen (keine < 1),
#    (c) kategoriale Haeufigkeitsdaten (Anzahlen, keine Messwerte/Prozente).
#    (a) fuer die Uebung angenommen (Chargenstruktur ist ein moeglicher
#    Cluster-Effekt), (b) verletzt (50 %), (c) erfuellt.
# 2. Unabhaengigkeitstest: Haengen zwei Merkmale zusammen? -> chisq.test(tab)
#    ohne p. Anpassungstest: Passt eine Verteilung zu einer Sollverteilung?
#    -> chisq.test(x, p = ...).
# 3. Nein. Der Unabhaengigkeitstest zeigt nur, dass ein Zusammenhang besteht;
#    die Signifikanz kommt hier von M1/M2 (0 Ausschuss statt erwartet 1,3),
#    nicht von einem "schlechten" M3. Der Anpassungstest zeigt fuer M3 mit
#    4/40 = 10 % exakt die Vorgabe (p = 1). "Schlecht" ist ein Qualitaets-
#    urteil, das der Test nicht liefert.

## 1h. Ergebnis sichern --------------------------------------------
dir.create("ergebnisse", showWarnings = FALSE)

urxn <- as.data.frame.matrix(tab) |>
  rownames_to_column("maschine")
write_csv(urxn, "ergebnisse/kreuztabelle.csv")

zurueck <- read_csv("ergebnisse/kreuztabelle.csv", show_col_types = FALSE) |>
  column_to_rownames("maschine") |>
  as.matrix()
cat("\n1h) Zurueckgelesene Kreuztabelle\n")
print(zurueck)
res_zurueck <- suppressWarnings(chisq.test(zurueck))
print(res_zurueck)
stopifnot(all.equal(unname(res_zurueck$statistic), unname(res$statistic),
                    tolerance = 1e-8))

write_csv(broom::tidy(res), "ergebnisse/test.csv")
erwartet_df <- as.data.frame.matrix(erwartet) |>
  rownames_to_column("maschine")
write_csv(erwartet_df, "ergebnisse/erwartet.csv")

# ============================================================
# Beispiel 2 — Selbsttest (Antworten)
# ============================================================
# 2.1  1    -- Haeufigkeiten in Kategorien.
# 2.2  1    -- (Zeilensumme * Spaltensumme) / Gesamtsumme.
# 2.3  1    -- df = (3-1) * (2-1) = 2.
# 2.4  1, 2 -- p = 0,0195 ist die Wahrscheinlichkeit unter H0; H0 verwerfen.
# 2.5  1, 2 -- 0 statt 3,7 erwartet: Abweichung, aber ohne Richtungsurteil.
# 2.6  1, 2 -- Fisher ist exakt; correct = FALSE versteckt das Problem nur.
# 2.7  1, 2 -- Zwei verschiedene Fragen, zwei verschiedene Tests.
# 2.8  --   -- Keine Aussage stimmt.

# ============================================================
# Beispiel 3 — Transfer: Wareneingang und Schichtbetrieb
# ============================================================

cat("\n3a) Anpassungstest Liefermengen\n")
beobachtet <- c(A = 96, B = 68, C = 36)
r3a <- chisq.test(beobachtet, p = c(0.5, 0.3, 0.2))
print(r3a)
cat("Erwartet:", r3a$expected, "\n")
cat("Alle Erwartungswerte >= 5:", all(r3a$expected >= 5), "\n")

cat("\n3b) Unabhaengigkeitstest Nacharbeit\n")
t3 <- matrix(c(14, 82, 18, 50, 9, 27), nrow = 3, byrow = TRUE,
             dimnames = list(c("A", "B", "C"),
                             c("nachbearbeitet", "ohne")))
print(t3)
r3b <- chisq.test(t3)
print(r3b)
cat("Erwartet:\n")
print(round(r3b$expected, 4))
cat("Alle Erwartungswerte >= 5:", all(r3b$expected >= 5), "\n")
cramer_v <- sqrt(unname(r3b$statistic) / (sum(t3) * (min(dim(t3)) - 1)))
cat("Cramer's V:", cramer_v, "\n")
cat("Nachbearbeitungsquoten je Lieferant:\n")
print(round(prop.table(t3, 1)[, "nachbearbeitet"], 4))

# 3a) Erwartet: 100 / 60 / 40. X^2 = 1,6267, df = 2, p = 0,4434 > 0,05;
#     alle Erwartungswerte >= 5 -> 80-%-Regel erfuellt. Die Lieferung passt
#     zur Sollverteilung 50/30/20.
# 3b) X^2 = 3,9968, df = 2, p = 0,1356 > 0,05; kein signifikanter
#     Zusammenhang. Alle Erwartungswerte >= 5 (min. 7,38), Voraussetzung
#     erfuellt. Waere sie verletzt: fisher.test(), weil er die exakte
#     Wahrscheinlichkeit ohne Chi-Quadrat-Naeherung berechnet (auch fuer
#     r x c-Tabellen).
# 3c) Die Praemisse stimmt schon nicht: p = 0,136, also nicht signifikant.
#     Selbst bei Signifikanz sagt der Test nur, dass ein Zusammenhang
#     besteht, nicht welcher Lieferant der schlechteste ist. Die Quoten
#     sind A 14,6 %, B 26,5 %, C 25,0 % -- B liegt vorn, nicht C. Fuer ein
#     Lieferantenurteil braucht man Richtung und Effektstaerke (z. B.
#     standardisierte Residuen, Cramer's V), Vertrauensintervalle, eine
#     saubere Stichprobe und Kosten-/Qualitaetskriterien.

cat("\nFertig: analyse.R ohne Fehler durchgelaufen.\n")
