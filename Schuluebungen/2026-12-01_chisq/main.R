# =============================================================================
# HÜ 2026-12-01 — Chi-Quadrat: Maschine × IOK
# Autor:  Suad Bajraktarovic, 4AHWIT
# Abgabe: 2026-12-15
#
# Teil 1: R-Projekt, self-contained (data/betriebsdaten.csv liegt im Ordner).
# Das Skript macht genau das aus der Lektion — und endet bei `tab`.
# Kein chisq.test(), keine Grafik.
# =============================================================================

library(tidyverse)

daten <- read_csv("data/betriebsdaten.csv")

daten <- daten |>
  mutate(
    iok = if_else(
      is.na(masse_mm),
      NA_character_,
      if_else(
        round(abs(masse_mm - 10), 10) > 0.15,
        "ausserhalb",
        "in_Toleranz"
      )
    )
  )

tab <- table(maschine = daten$maschine, iok = daten$iok)
tab
