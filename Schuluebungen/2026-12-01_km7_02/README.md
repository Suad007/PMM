# Aufgabe KM7-02 — Der Chi-Quadrat-Test

**Suad Bajraktarovic, 4AHWIT** · Lektion
[KM7-02](https://github.com/GRG-PMM/4ahwit-x/tree/main/unterricht/KM7-02-chi-quadrat-test)

Die drei abzugebenden Beispiele aus `aufgabe.md` sind hier vollständig gelöst.
Das optionale Zusatzprojekt „Femizide“ ist zusätzlich im Unterordner
[`femizide/`](femizide/) gelöst; die Antworten zu 4a–4h stehen in
[`femizide/LOESUNG.md`](femizide/LOESUNG.md).

## Projekt

```
2026-12-01_km7_02/
├── 2026-12-01_km7_02.Rproj
├── analyse.R              # Beispiel 1–3, läuft von vorne bis hinten
├── daten/
│   └── betriebsdaten.csv  # 120 Zeilen, 4 NA, 116 gültige Messungen
└── ergebnisse/
    ├── kreuztabelle.csv   # Beispiel 1h
    ├── erwartet.csv       # Erwartungswerte unter H0
    └── test.csv           # broom::tidy(chisq.test(tab))
```

Ausführen: RStudio → **Source**, oder im Projektordner `Rscript analyse.R`.

---

## Beispiel 1 — Die Chi-Tests an den Betriebsdaten

### 1a. Datensatz und Kreuztabelle

| Maschine | ausserhalb | in_Toleranz | Summe |
|---|---:|---:|---:|
| M1 | 0 | 37 | 37 |
| M2 | 0 | 39 | 39 |
| M3 | 4 | 36 | 40 |
| **Summe** | **4** | **112** | **116** |

### 1b. Vorhersagen

1. Der Test wertet **116** Messungen aus. Die vier fehlenden Messungen sind
   `NA` und werden von `table()` weggelassen. Die **112** ist nur die
   Spaltensumme „in_Toleranz“ (37 + 39 + 36), nicht die Gesamtzahl.
2. Erwartet für **M1 / ausserhalb**:
   $(37 \cdot 4) / 116 = 148/116 = 1{,}2759 \approx 1{,}28$.
3. Unter 5 liegen **drei** Zellen: M1 (1,2759), M2 (1,3448) und M3
   (1,3793). Das sind **3 von 6 = 50 %**. Die 80-%-Regel verlangt
   mindestens 80 % ≥ 5 und ist damit **verletzt**. Passend ist der exakte
   **`fisher.test()`**.

### 1c. Teststatistik von Hand

| Zelle | beobachtet | erwartet | Beitrag $(O-E)^2/E$ |
|---|---:|---:|---:|
| M1 ausserhalb | 0 | 1,2759 | **1,2759** |
| M2 ausserhalb | 0 | 1,3448 | **1,3448** |
| M3 ausserhalb | 4 | 1,3793 | **4,9793** |

Den größten Beitrag liefert **M3**. M3 hat mit +190 % die größte relative
Abweichung (M1 und M2 liegen bei −100 %, weil beobachtet = 0). Der kleinste
Nenner gehört dagegen **M1** (1,2759); er allein erklärt den großen Beitrag
nicht. Entscheidend ist die Kombination aus großer absoluter Abweichung
(4 − 1,3793 = 2,6207) und dem Nenner 1,3793 — rechnerisch also die größte
relative Abweichung, nicht der kleinste Nenner.

### 1d. Unabhängigkeitstest

| Test | X² | df | p-Wert |
|---|---:|---:|---:|
| `chisq.test(tab)` | 7,8714 | 2 | **0,0195** |
| `fisher.test(tab)` | — | — | **0,0335** |

- **df-Formel:** $(r-1)(c-1) = (3-1)(2-1) = 2 \cdot 1 = 2$.
- Die p-Werte weichen ab, weil der Chi-Test die χ²-Verteilung nur
  **annähert** (asymptotisch), während Fisher die **exakte**
  hypergeometrische Wahrscheinlichkeit berechnet. Bei drei Zellen mit
  Erwartung < 5 ist die Näherung unzuverlässig; Fisher ist hier die
  ehrlichere Wahl.
- **Warnung von R (wörtlich, deutsche Locale):**
  `Chi-Quadrat-Approximation kann inkorrekt sein`
  (englisch: `Chi-squared approximation may be incorrect`).
- **Übersetzung des Chi-p-Werts:** Wenn H0 (Unabhängigkeit von Maschine und
  Ausschuss) gilt, wäre eine mindestens so große Abweichung wie die
  beobachtete in rund **1,95 %** der Stichproben zu erwarten. Wegen
  $0{,}0195 < 0{,}05$ wird H0 verworfen — allerdings nur vorläufig, weil
  die Voraussetzung verletzt ist; Fisher bestätigt die Entscheidung mit
  p = 0,0335.

### 1e. Anpassungstest gegen 10 % Ausschuss

| Maschine | beobachtet (in / aus) | erwartet (in / aus) | X² | p-Wert |
|---|---|---:|---:|---:|
| M1 | 37 / 0 | 33,3 / 3,7 | **4,1111** | **0,0426** |
| M2 | 39 / 0 | 35,1 / 3,9 | **4,3333** | **0,0374** |
| M3 | 36 / 4 | 36,0 / 4,0 | **0** | **1** |

Statistisch auf fallen **M1** und **M2** (p < 0,05), beide in die **gute
Richtung**: beobachtet 0 Ausschussteile statt der erwarteten 3,7 bzw. 3,9.
**M3** entspricht mit 4 von 40 = 10 % exakt der Vorgabe (p = 1). Der Test
liefert nur einen p-Wert; die Richtung erkennt man am Vergleich
beobachtet gegen erwartet (bzw. am Vorzeichen von $O - E$).

Warum ein Anpassungstest **kein** Güteurteil über den Prozess ist:

1. Er prüft nur, ob die beobachteten Häufigkeiten mit einer vorgegebenen
   Sollverteilung vereinbar sind — nicht, ob das Produkt oder der Prozess
   gut oder schlecht ist.
2. Eine signifikante Abweichung kann in die **gute** Richtung zeigen (hier:
   weniger Ausschuss als die 10-%-Vorgabe); der Test unterscheidet nicht
   zwischen „besser“ und „schlechter“.
3. Er sagt nichts über Ursachen, Kosten, Trends oder andere
   Qualitätsmerkmale; für ein Qualitätsurteil braucht man Richtung,
   Effektstärke und fachliche Kriterien.

### 1f. Voraussetzungen prüfen

1. Unter 5 liegen **drei** der sechs erwarteten Häufigkeiten (M1 1,2759;
   M2 1,3448; M3 1,3793) — also **50 %**.
2. Die 80-%-Regel ist **nicht erfüllt** (nur 50 % ≥ 5). Damit ist
   `p = 0,0195` nur eine **Näherung, die hier nicht trägt**; der exakte
   Fisher-Test liefert p = 0,0335.
3. Auch der Anpassungstest warnt: `Chi-Quadrat-Approximation kann inkorrekt
   sein` (Erwartungswerte 3,7 / 3,9 / 4,0 < 5). Alle p-Werte aus 1e sind
   daher Näherungen; exakt wäre für jede Maschine ein `binom.test()`
   (z. B. M1: 0 Ausschuss bei n = 37 gegen p = 0,1).

### 1g. Kapitel-Check (Navarro Kap. 12)

1. **Drei Prüfpunkte:**
   - **Unabhängigkeit der Beobachtungen:** jede Messung gehört zu genau
     einer Zelle; keine Mehrfachmessung am selben Teil.
   - **Erwartete Häufigkeiten groß genug:** mindestens 80 % der Zellen
     ≥ 5, keine Zelle < 1.
   - **Kategoriale Häufigkeitsdaten:** nominale Merkmale und Anzahlen —
     keine Messwerte, Mittelwerte oder Prozentzahlen ohne Fallzahl.
     (Navarro nennt formal die ersten beiden; der dritte Punkt ist die
     Datenart, die der Test voraussetzt.)

   **Im Datensatz:** (1) für die Übung angenommen — die 10 Chargen mit je
   4 Teilen pro Maschine sind aber ein möglicher Cluster-Effekt, den man
   in einer echten Auswertung prüfen müsste; (2) **verletzt** (50 % < 80 %);
   (3) **erfüllt** (`maschine` und `iok` sind kategorial, gerechnet wird mit
   Anzahlen).

2. **Unabhängigkeitstest:** „Hängen zwei Merkmale zusammen?“ —
   `chisq.test(tab)` **ohne** `p`. **Anpassungstest:** „Passt eine
   Verteilung zu einer Sollverteilung?“ — `chisq.test(x, p = ...)` **mit**
   `p`.

3. **Nein.** Der Unabhängigkeitstest sagt nur, dass ein Zusammenhang
   besteht, nicht welche Maschine „schlecht“ ist. Die Signifikanz kommt
   hier von M1 und M2 (0 Ausschuss statt erwartet 1,3), nicht von einem
   schlechten M3; der Anpassungstest zeigt für M3 mit 4/40 = 10 % exakt die
   Vorgabe (p = 1). „Schlecht“ ist ein Qualitätsurteil, das der Test nicht
   liefert.

### 1h. Ergebnis sichern

- `ergebnisse/kreuztabelle.csv` enthält `maschine` als erste Spalte und die
  sechs Zahlen; Zurücklesen mit `column_to_rownames("maschine")` und
  erneutes Testen ergibt wieder **X² = 7,871**.
- `write_csv(tab, "tab.csv")` scheitert, weil `tab` ein `table`-Objekt und
  kein Data Frame ist; `write_csv()` erwartet einen Data Frame.
- `write.csv(tab, "tab.csv", row.names = FALSE)` verliert die
  Maschinen-Bezeichnungen **ohne Fehlermeldung**: Die Namen stecken in den
  Row Names, und `row.names = FALSE` unterdrückt sie. Die CSV hat dann nur
  noch die beiden Zahlenspalten.
- **Zusatz:** `broom::tidy(res)` schreibt das Testergebnis als einzeilige
  CSV (`ergebnisse/test.csv`), die Erwartungswerte stehen in
  `ergebnisse/erwartet.csv`. Vergisst man bei `write.csv()` die Option
  `row.names = FALSE`, erscheint eine zusätzliche, **unbenannte** Spalte
  mit den Zeilennamen (M1, M2, M3) — die Spaltenüberschrift fehlt. Setzt
  man `row.names = FALSE`, ohne die Labels vorher zu einer Spalte zu
  machen, fehlen die Maschinen-Bezeichnungen ganz. Sauber ist der Weg über
  `rownames_to_column("maschine")` + `write_csv()`.

---

## Beispiel 2 — Selbsttest (Antworten)

| Frage | Richtig | Begründung |
|---|---|---|
| 2.1 | **1** | Der Test vergleicht Anzahlen in Kategorien; Messwerte gehören in den t-Test. |
| 2.2 | **1** | Die Randsummen erzwingen die Erwartung: Zeile · Spalte / Gesamt. |
| 2.3 | **1** | df = (3 − 1) · (2 − 1) = 2 — nur frei wählbare Zellen zählen. |
| 2.4 | **1, 2** | Rund 2 % ist die Wahrscheinlichkeit unter H0; daraus folgt Verwerfen. Optionen 3 und 4 vertauschen p-Wert mit Irrtumswahrscheinlichkeit bzw. Prognose. |
| 2.5 | **1, 2** | Erwartet waren 3,7 Fehler, beobachtet 0 — eine Abweichung, aber ohne Richtungsurteil. |
| 2.6 | **1, 2** | Bei zu kleinen Erwartungswerten ist Fisher exakt; `correct = FALSE` versteckt das Problem nur. |
| 2.7 | **1, 2** | Zwei verschiedene Fragen, zwei verschiedene Tests. |
| 2.8 | **—** | Keine der vier Aussagen stimmt (0 Richtige als Extremfall). |

---

## Beispiel 3 — Transfer: Wareneingang und Schichtbetrieb

### 3a. Anpassungstest der Liefermengen

Beobachtet: A = 96, B = 68, C = 36 (n = 200). Erwartet bei 50 / 30 / 20 %:
**100 / 60 / 40**.

$$X^2 = \frac{(96-100)^2}{100} + \frac{(68-60)^2}{60} + \frac{(36-40)^2}{40}
= 0{,}16 + 1{,}0667 + 0{,}40 = 1{,}6267$$

**X² = 1,6267, df = 2, p = 0,4434.** Alle Erwartungswerte sind ≥ 5
(100 / 60 / 40), die 80-%-Regel ist erfüllt. **Ergebnis:** Die Lieferung
passt zur Sollverteilung 50 / 30 / 20 % (p = 0,443 > 0,05); es gibt keinen
Hinweis auf eine Abweichung.

### 3b. Unabhängigkeitstest Nacharbeit

| Lieferant | nachbearbeitet | ohne | Summe |
|---|---:|---:|---:|
| A | 14 | 82 | 96 |
| B | 18 | 50 | 68 |
| C | 9 | 27 | 36 |
| **Summe** | **41** | **159** | **200** |

Erwartet: A 19,68 / 76,32; B 13,94 / 54,06; C 7,38 / 28,62 — alle ≥ 5
(min. 7,38), die Voraussetzung ist **erfüllt**.

**X² = 3,9968, df = 2, p = 0,1356.** Es gibt **keinen** signifikanten
Zusammenhang zwischen Lieferant und Nacharbeit (p > 0,05). Cramér's V =
0,141 — selbst wenn der Test signifikant wäre, wäre der Zusammenhang
schwach.

Wäre die Voraussetzung verletzt, wäre **`fisher.test()`** die richtige
Wahl: Er berechnet die exakte Wahrscheinlichkeit ohne die
Chi-Quadrat-Näherung (funktioniert auch für r×c-Tabellen). `correct =
FALSE` behebt das Problem nicht, es ändert nur die
Kontinuitätskorrektur bei 2×2-Tabellen.

### 3c. Stellungnahme

Die Prämisse stimmt schon nicht: p = 0,136, das Ergebnis ist **nicht
signifikant**. Selbst bei Signifikanz sagt der Test nur, **dass** ein
Zusammenhang besteht — nicht, **welcher** Lieferant der schlechteste ist.
Die Nachbearbeitungsquoten sind A 14,6 %, B 26,5 %, C 25,0 %; B liegt also
vorn, nicht C. Für ein Lieferantenurteil bräuchte man Richtung und
Effektstärke (standardisierte Residuen, Cramér's V), Vertrauensintervalle,
eine saubere Stichprobe und Kosten-/Qualitätskriterien — der Chi-Test allein
reicht nicht.

---

## Zusatzprojekt — Femizide in Österreich (4a–4h)

Das optionale Projekt liegt vollständig in [`femizide/`](femizide/) und
stammt aus dem Lehrer-Repo. Das Runbook läuft mit `Rscript runbook.R`
(Exit 0) und schreibt nach `femizide/ergebnisse/` (per `.gitignore`
ausgeschlossen). Die schriftlichen Antworten zu 4a–4h, inklusive des
wörtlichen BMI-Zitats aus 17838/AB und der Quellen-Einordnung, stehen in
[`femizide/LOESUNG.md`](femizide/LOESUNG.md).

Kurzfassung der Ergebnisse:

| Frage | Ergebnis |
|---|---|
| 4a | PKS 793 Zeilen, AÖF 200 Zeilen; Tafel 1: 406 Tatverdächtige, Tafel 2: 187 Morde, Tafel 3: 87 Fälle |
| 4b | Ohne `trim_ws = FALSE`: 0 Zeilen mit Einrückung, Summenprobe hält trotzdem (50/50) |
| 4c | E(Drittstaat/vollendet) = 94·158/406 = 36,58; X² = 13,678, df = 2, p = 0,0011 |
| 4d | E < 5: Tafel 1 0 %, Tafel 2 68,9 %, Tafel 3 44,4 %; Tafel 2/3 mit simuliertem p bzw. Fisher |
| 4e | X² = 199,12, df = 2, p < 2,2e-16; sagt nichts über Ursachen/Anzeigeverhalten |
| 4f | Cramér's V: 0,184 / 0,206 / 0,174 — alle schwach |
| 4g | PKS 42, AÖF 26, BMI: „Femizid“ ist dem StGB fremd — drei verschiedene Messungen |
| 4h | Originalzitat aus 17838/AB; 4981/AB antwortet mit Jahresreihe; AÖF zählt Medienberichte |

---

## Hinweis zur Abgabe

- `analyse.R` endet mit „Fertig: analyse.R ohne Fehler durchgelaufen.“ und
  schreibt die drei CSVs nach `ergebnisse/`.
- Geprüft: `stopifnot()` für n = 116, Tabellenform und identisches X² nach
  dem Zurücklesen der CSV.
