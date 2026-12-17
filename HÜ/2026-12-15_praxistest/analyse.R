# Praxistest PMM - Aufgabe 1: Teiglinge in der Bäckerei
# Suad Bajraktarovic, 4AHWIT

library(tidyverse)

# 1) Einlesen
# Die Datei verwendet ";" als Trennzeichen und "," als Dezimalzeichen.
teiglinge <- read_csv2("daten/teiglinge.csv")

# Kontrolle: erste Gewichte gegen die Datei prüfen
teiglinge |>
  slice_head(n = 10) |>
  print()

# 2) Spalte is_ok
# Sollgewicht 80 g, Toleranz +/- 1,5 g => in Ordnung zwischen 78,5 und 81,5 g.
# Teiglinge ohne Gewicht bekommen NA.
teiglinge <- teiglinge |>
  mutate(
    is_ok = case_when(
      is.na(gewicht_g) ~ NA_character_,
      gewicht_g >= 78.5 & gewicht_g <= 81.5 ~ "in_Toleranz",
      TRUE ~ "ausserhalb"
    )
  )

# Kontrolle
teiglinge |> count(linie, is_ok) |> print()

# 3) Kreuztabelle Backlinie x is_ok (nur gueltige Messungen)
tab <- teiglinge |>
  filter(!is.na(is_ok)) |>
  count(linie, is_ok) |>
  pivot_wider(names_from = is_ok, values_from = n, values_fill = 0) |>
  select(linie, ausserhalb, in_Toleranz)

cat("\n=== Kreuztabelle (Backlinie x is_ok) ===\n")
print(tab)

# Als Matrix fuer chisq.test
tab_matrix <- tab |>
  column_to_rownames("linie") |>
  as.matrix()

print(tab_matrix)

# 4) Chi-Quadrat-Test
test <- chisq.test(tab_matrix)

cat("\n=== Chi-Quadrat-Test ===\n")
print(test)

cat("\n=== Erwartete Werte ===\n")
print(round(test$expected, 4))
