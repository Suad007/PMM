# Zusatzprojekt Femizide — Lösungen 4a–4h

**Suad Bajraktarovic, 4AHWIT** · Lektion KM7-02 · Zusatzprojekt
[`beispiele/femizide`](README.md)

Ausgeführt am 2026-12-05 mit R 4.5.1:

```bash
cd Schuluebungen/2026-12-01_km7_02/femizide
Rscript runbook.R
```

Ergebnis: **Exit 0**, 845 Zeilen Ausgabe. Benötigte Pakete:
`tidyverse`, `broom`, `here`. Die Rohdaten und das Runbook sind unverändert
aus dem Lehrer-Repo übernommen; die erzeugten `ergebnisse/` sind per
`.gitignore` ausgeschlossen.

---

## 4a) Starten und lesen

**Rohdaten.**

| Quelle | Zeilen | Spalten | Zeitraum |
|---|---:|---:|---|
| PKS-Beilage (`pks_morde-frauen_2019-2023_roh.csv`) | **793** | 7 | 2019–2023 |
| AÖF-Liste (`aoef_faelle_2019-2026_roh.csv`) | **200** | 13 | 2019–2026 |

**Fälle am Ende der drei Tafeln.**

| Tafel | Fälle am Ende | Was fällt unterwegs weg? Warum? |
|---|---:|---|
| 1 Herkunft × Delikt | **406** Tatverdächtige | Von 418 Tatverdächtigen der Tafel B fallen **12** mit `gruppe == "ungeklärt"` weg. Außerdem werden alle PKS-Zeilen außerhalb der beiden Abschnitte `mord_vollendet_taeter_geschlecht_alter_nation` und `mordversuch_taeter_geschlecht_alter_nation` nicht verwendet; innerhalb der Abschnitte fallen Bundesland-, Alters-, Geschlechts- und Summenzeilen weg. |
| 2 Bundesland × Jahr | **187** vollendete Morde | Nur der Abschnitt `mord_vollendet_opfer` wird verwendet (9 Bundesländer × 5 Jahre); die gedruckte Summenzeile fällt weg. Alle anderen PKS-Abschnitte (Mordversuche, Beziehung, Alter, Nationalität usw.) gehören nicht zu dieser Tafel. |
| 3 Beziehung × Herkunft | **87** AÖF-Fälle | Von 200 AÖF-Zeilen bleiben 87 mit bekannter Herkunft und bekannter Beziehung. Die übrigen 113 verteilen sich auf **106** mit ungeklärter Herkunft und **7** mit bekannter Herkunft, aber unbekannter Beziehung. Die **8 Sonderblöcke** (Frauen als Täterinnen, ohne Naheverhältnis, „weitere Mordfälle“) sind in den 200 enthalten — 7 unter den 106, 1 unter den 87 — und keine Femizid-Zählung. |

**Tafel 1 — Herkunft × Delikt (PKS 2019–2023):**

| Herkunft | vollendet | versuch | Summe |
|---|---:|---:|---:|
| Drittstaat | 23 | 71 | 94 |
| EU | 17 | 35 | 52 |
| Österreich | 118 | 142 | 260 |
| **Summe** | **158** | **248** | **406** |

**Tafel 3 — Beziehung × Herkunft (AÖF 2019–2026):**

| Beziehung | Drittstaat | EU | Österreich | Summe |
|---|---:|---:|---:|---:|
| Bekannt | 3 | 3 | 4 | 10 |
| Familie | 3 | 2 | 14 | 19 |
| Partner/Ex-Partner | 13 | 5 | 40 | 58 |
| **Summe** | **19** | **10** | **58** | **87** |

**Genauer zur AÖF-Tafel.** Die 200 AÖF-Zeilen zerlegen sich sauber in
87 Fälle mit bekannter Herkunft und bekannter Beziehung, 106 Fälle mit
ungeklärter Herkunft und 7 Fälle mit bekannter Herkunft, aber unbekannter
Beziehung. Die 8 Sonderblöcke sind darin enthalten: 7 haben ungeklärte
Herkunft, 1 hat bekannte Herkunft (Österreich) und bekannte Beziehung
(„Weitere Mordfälle innerhalb der Familie 2023“). Der Filter in
`R/04_kontingenz.R` prüft nur `beziehung_kat` und `herkunft_gruppe`, nicht
`ist_hauptliste`; dadurch bleibt dieser eine Sonderblock in der Tafel:
**86 Hauptlisten + 1 Sonderblock = 87**. Filtert man zusätzlich
`ist_hauptliste`, bleiben 86. Die vom Runbook ausgewiesene Zahl ist 87.

---

## 4b) Die Einrückung

Test: In `R/01_einlesen.R` wurde `trim_ws = FALSE` testweise entfernt und
Schritt 01/02 erneut ausgeführt.

- `str_count(zeile, "^\\s+")` liefert für **alle 793 Zeilen 0**; die
  Tiefen-Verteilung ist komplett `NA`.
- Die **Summenprobe in `R/02_tidy.R` hält trotzdem**: alle **50**
  Abschnitt-Jahr-Kombinationen stimmen mit der gedruckten Summenzeile
  überein.

**Warum?** Die Summenprobe hält weiterhin, weil `R/02_tidy.R` die Ebene aus
den Labels (`str_squish(zeile)`) und nicht aus der Einrückung bestimmt; die
Einrückung ist nur eine optische Hilfe. `str_count(zeile, "^\\s+")` liefert
0, weil `read_csv` mit der Standardeinstellung `trim_ws = TRUE` alle
führenden Leerzeichen schon beim Einlesen entfernt — dann gibt es keinen
Treffer für `^\\s+` mehr.

Der Kommentar in `R/01_einlesen.R` („ohne `trim_ws = FALSE` verschwindet die
Einrückung — und mit ihr die gesamte Hierarchie“) bezieht sich auf die
**Anzeige** der Hierarchie; die Tidy-Logik ist labelbasiert und robust
gegen das Fehlen der Einrückung.

---

## 4c) Von Hand nachrechnen

Erwartete Häufigkeit für die Zelle **Drittstaat / vollendet**:

$$
E = \frac{\text{Zeile Drittstaat} \cdot \text{Spalte vollendet}}{\text{Gesamt}}
= \frac{94 \cdot 158}{406}
= \frac{14\,852}{406}
= 36{,}581\ldots \approx 36{,}58.
$$

`chisq.test(tafel_nation_delikt)$expected` liefert für diese Zelle
**36,58** — die Handrechnung stimmt. Der Test:

- **X² = 13,678**, **df = 2**, **p = 0,001071** (die Aufgabe nennt
  gerundet 0,0011).
- p < 0,05, also wird die Unabhängigkeit verworfen.
- Standardisierte Residuen: Drittstaat/vollendet **−2,25** (weniger
  vollendete Taten als erwartet), Österreich/vollendet **+1,67** (mehr
  vollendete Taten als erwartet).
- **Cramér's V = 0,184** — der Zusammenhang ist statistisch nachweisbar,
  aber schwach.

---

## 4d) Die 80-%-Regel auf drei Tafeln

| Tafel | Zellen | Zellen mit E < 5 | Anteil | 80-%-Regel | Verfahren |
|---|---:|---:|---:|---|---|
| 1 Herkunft × Delikt | 6 | 0 | 0 % | hält | Pearson-χ² |
| 2 Bundesland × Jahr | 45 | 31 | 68,9 % | verletzt | χ² mit simuliertem p (B = 10 000) |
| 3 Beziehung × Herkunft | 9 | 4 | 44,4 % | verletzt | Fisher (simuliert) |

- **Tafel 1:** Alle Erwartungswerte sind ≥ 5; der Pearson-χ² ist zulässig.
  X² = 13,678, df = 2, p = 0,0011.
- **Tafel 2:** 31 von 45 Zellen haben E < 5. Der asymptotische χ²
  (X² = 31,74, df = 32, p = 0,4797) ist nur eine Näherung; mit
  `simulate.p.value = TRUE, B = 10000` ergibt sich **p = 0,4954**.
  Die Aussage bleibt: kein Nachweis eines Zusammenhangs.
- **Tafel 3:** 4 von 9 Zellen haben E < 5 (44,4 %). Der χ²
  (X² = 5,2967, df = 4, p = 0,2582) ist unzuverlässig; `fisher.test()` mit
  simuliertem p (B = 10 000) liefert **p = 0,2447**. Fisher ist die
  ehrlichere Wahl, weil er die exakte (hier simulierte) bedingte
  Wahrscheinlichkeit berechnet und nicht die χ²-Näherung braucht; bei
  kleinen Zellen ist die Näherung nicht garantiert. Die inhaltliche
  Aussage (kein signifikanter Zusammenhang) bleibt, aber der p-Wert ist
  vertrauenswürdiger.

---

## 4e) Der Anpassungstest

Beobachtet (Tafel 1, n = 406): Österreich **260**, EU **52**, Drittstaat
**94**. Bevölkerungsanteile (IKF-Studie): **85,9 % / 7,3 % / 6,8 %**.
Erwartet: 348,8 / 29,6 / 27,6. `chisq.test(beobachtet$n, p = soll_anteil)`
liefert **X² = 199,12, df = 2, p < 2,2e-16**.

**Satz 1:** Die Verteilung der Tatverdächtigen weicht hochsignifikant von
der Bevölkerungsverteilung ab: EU- und Drittstaatsangehörige sind unter den
Tatverdächtigen überrepräsentiert, österreichische Staatsangehörige
unterrepräsentiert.

**Satz 2:** Der Test sagt aber nichts über die Ursachen — er vergleicht nur
die **registrierten Tatverdächtigen** mit einem Bevölkerungsmaßstab und
lässt Anzeigeverhalten, Aufklärungsquote, Alters- und Geschlechtsstruktur,
Staatsbürgerschaftsrecht und die Frage, wer überhaupt in der PKS landet,
unberücksichtigt.

Zur Einordnung: `07_raten.R` rechnet dieselbe Idee für die
§ 201-Tatverdächtigen 2020–2025 (3473 / 812 / 1902, n = 6187) mit den
Personenjahren als Nenner (81,73 % / 9,59 % / 8,68 %). Dort ergibt die
Dreiteilung **X² = 4045,9, df = 2, p < 2,2e-16**, die Zweiteilung
Österreich / nicht Österreich **X² = 2713,6, df = 1, p < 2,2e-16**. Das ist
ein anderes Delikt und ein anderer Nenner, zeigt aber dasselbe Muster: Die
Verteilung der registrierten Tatverdächtigen entspricht nicht der
Bevölkerungsverteilung.

---

## 4f) Cramér's V

| Tafel | Cramér's V | p-Wert (passendes Verfahren) | Einordnung |
|---|---:|---:|---|
| 1 Herkunft × Delikt | **0,184** | 0,0011 (χ²) | signifikant, aber schwach |
| 2 Bundesland × Jahr | **0,206** | 0,4954 (simuliert) | nicht signifikant, schwach |
| 3 Beziehung × Herkunft | **0,174** | 0,2447 (Fisher) | nicht signifikant, schwach |

Alle Werte liegen unter 0,21; nach der üblichen Einteilung (0,1–0,3
schwach, 0,3–0,5 mittel, > 0,5 stark) sind alle drei Zusammenhänge
**schwach**.

**„Signifikant, aber schwach“** heißt: Der p-Wert sagt, dass der
Zusammenhang mit hoher Wahrscheinlichkeit nicht genau null ist; Cramér's V
sagt, dass er praktisch klein ist. Tafel 1 ist mit p = 0,0011 signifikant,
aber V = 0,184 — die Herkunft erklärt nur einen kleinen Teil der
Unterschiede zwischen vollendet und versucht.

**Warum kann ein Test bei n = 187 signifikant sein, ohne praktisch
bedeutsam zu sein?** Die Signifikanz hängt von der Effektgröße **und** der
Stichprobe ab. Bei n = 187 ist die Stichprobe groß genug, dass ein kleiner
Effekt (V ≈ 0,2) einen kleinen p-Wert erzeugen kann; der p-Wert sagt nur,
dass der Effekt wahrscheinlich nicht null ist. Cramér's V sagt, wie stark
er ist — und V ≈ 0,2 ist praktisch schwach. In unseren Daten hat Tafel 2
genau n = 187 und ist mit p = 0,4954 **nicht** signifikant; Tafel 1
(n = 406) ist signifikant, aber mit V = 0,184 schwach.

---

## 4g) Operationalisierung

1. Die PKS zählt 2023 **42** vollendete Tötungen weiblicher Opfer nach
   § 75 StGB — unabhängig von Motiv, Beziehung oder dem Etikett „Femizid“.
2. Die AÖF zählt 2023 **26** Femizide (25 Hauptlistenzeilen; eine Zeile
   enthält zwei Nummern) nach ihrer eigenen, an geschlechtsspezifischer
   Gewalt orientierten Medienauswertung — eine andere Grundgesamtheit und
   eine andere Zähleinheit als die PKS.
3. Das BMI hat recht, wenn es sagt, „Femizid“ sei dem Strafgesetzbuch
   fremd: Es gibt keinen eigenen Straftatbestand, und eine objektivierbare,
   für die Kriminalpolizei anwendbare Definition ist im StGB-Kontext nicht
   möglich; die Behörde zählt daher § 75-Tötungen, nicht „Femizide“.
4. Die drei Zahlen sind also nicht falsch, sondern messen Verschiedenes:
   PKS = polizeilich registrierte vollendete Tötungen weiblicher Opfer;
   AÖF = medienberichtete Femizide nach NGO-Definition; BMI = rechtliche
   Einordnung und die daraus folgende amtliche Zählweise.
5. Für jede Tabelle heißt das: Quelle, Definition, Zähleinheit (Fälle,
   Opfer, Tatverdächtige, Nummern), Zeitraum und Erfassungsgrenze müssen
   mitgeliefert werden; Zahlen aus verschiedenen Instrumenten dürfen nicht
   als Zeitreihe oder als „wahre“ Femizidzahl verglichen werden.

---

## 4h) Die Originaldokumente

### PKS-Beilage: 18374/J → 17838/AB

**Wer fragt — und was will die Frage erreichen?** Die FPÖ-Abgeordnete Rosa
Ecker fragt in **18374/J** (17.04.2024) nach der „Herkunft der Täter von
Frauenmorden“; die Anfrage behauptet eingangs einen Zusammenhang zwischen
Migration und Gewalt gegen Frauen und verlangt fünf Jahre PKS-Daten nach
Bundesland, Nationalität, Alter und Geschlecht.

**Was antwortet das Dokument — Zahlen oder eine Absage in Zahlen?** Die
Beantwortung **17838/AB** liefert für die Fragen 4–16 die **30-seitige
PKS-Beilage** (Zahlen), verweigert aber für die Fragen 1–3 eine
„Femizid“-Zahl mit dem rechtlichen Argument, der Begriff sei dem
Strafgesetzbuch fremd und eine objektivierbare, für die Kriminalpolizei
anwendbare Definition nicht möglich. Also: **Zahlen in der Beilage, eine
rechtliche Absage für das Etikett „Femizid“.**

**Wörtliches Zitat** (17838/AB, 17.06.2024, S. 1):

> Die Polizeiliche Kriminalstatistik unterscheidet nur nach den
> Täter-Opfer-Beziehungen. Der Begriff „Femizid“ ist dem Strafgesetzbuch
> fremd, weswegen eine objektivierbare und für die Kriminalpolizei
> anwendbare Definition in diesem Kontext gar nicht möglich ist. Die
> Beurteilung, ob ein Straferschwerungsgrund nach dem Strafgesetzbuch zum
> Tragen kommt, obliegt der Justiz.

### § 201-Beilage: 5526/J → 4981/AB

**Wer fragt — und was will die Frage erreichen?** Der FPÖ-Abgeordnete
Christian Lausch fragt in **5526/J** (30.03.2026) unter dem Titel „Syrer
(19) soll 16-Jährige vergewaltigt haben“; Ausgangspunkt ist eine
Medienmeldung über einen Einzelfall, und die 17 Fragen verlangen
Jahreszahlen 2020–2025 zu § 201 StGB, Anklagen/Verurteilungen,
Nationalität, Aufenthaltsstatus, Beziehung und minderjährigen Opfern. Die
Frage zielt darauf, aus einem Einzelfall eine allgemeine Aussage über
Migration und Sexualdelikte zu machen.

**Was antwortet das Dokument — Zahlen oder eine Absage in Zahlen?** Die
Beantwortung **4981/AB** antwortet auf die Kernfrage (Fragen 1, 3, 4, 8–10,
12) mit der **§ 201-Beilage** als **Jahresreihe 2020–2025** nach
Nationalität (Zahlen), auf die Fragen nach Anklagen/Verurteilungen,
Dunkelziffer, Asylstatus und privatem Wohnraum/Bildmaterial aber mit
Zuständigkeits- und Erhebungsabsagen. Der Minister reagiert also **mit
einer Jahresreihe**, nicht mit dem Einzelfall.

**Vergleich:** Die Einzelfall-Schlagzeile wird nicht bestätigt oder
diskutiert; die Antwort verschiebt die Frage auf die Jahresreihe und
verweigert die nicht erhobenen Merkmale ausdrücklich (Asylstatus: „werden
in der Polizeilichen Kriminalstatistik nicht eigens erfasst“; Bildmaterial
und Nötigung: „Entsprechende Statistiken werden nicht geführt“).

### AÖF-Zählung

**Wer zählt — und worauf zielt die Zählung?** Die **AÖF** (Verein
Autonome Österreichische Frauenhäuser) ist keine parlamentarische Anfrage,
sondern eine NGO; sie veröffentlicht **Jahreslisten als PDF** und zählt
medienberichtete Femizide, um das Ausmaß geschlechtsspezifischer Gewalt
sichtbar zu machen, und führt daneben eine zweite Zählung „Fälle schwerer
Gewalt“.

**Was antwortet das Dokument — Zahlen oder eine Absage in Zahlen?** Die
AÖF antwortet mit **Zahlen**: Jahreslisten (Fälle je Jahr, mit Nummern und
Kurzbeschreibungen) und einer zweiten Zählung der „Fälle schwerer Gewalt“;
sie ist eine Medienauswertung, keine PKS, und zählt nach eigenen Regeln
(Hauptliste vs. Sonderblöcke, Zeilen vs. Nummern).

### Welche Quelle für welche Frage — und welche Zahl fehlt?

| Quelle | Geeignet für | Nicht geeignet für |
|---|---|---|
| **PKS-Beilage 17838/AB** | vollendete Tötungen weiblicher Opfer je Jahr/Bundesland, Nationalität, Alter, Geschlecht; Tatverdächtige; Aufklärungsquoten | „Femizide“ als Rechtskategorie; nicht angezeigte Fälle; Verurteilungen |
| **§ 201-Beilage 4981/AB** | registrierte § 201-Tatverdächtige 2020–2025 nach Nationalität, Beziehung, minderjährigen Opfern; Jahresreihen | Anklagen/Verurteilungen (nicht BMI-Zuständigkeit); Asylstatus (nicht erfasst); Dunkelziffer; Einzelfall |
| **AÖF-Jahreslisten** | medienberichtete Femizide und „Fälle schwerer Gewalt“; öffentliche Sichtbarkeit; NGO-Definition | amtliche PKS-Fälle; Verurteilungen; nicht medial berichtete Fälle; Repräsentativität |

**Welche Zahl kann keine von ihnen liefern?** Die Zahl der **tatsächlichen
Femizide** einschließlich der **Dunkelziffer** — also der Fälle, die weder
angezeigt noch medial berichtet werden. Die PKS zählt registrierte Fälle,
die AÖF medienberichtete Fälle, die § 201-Beilage registrierte
Tatverdächtige; keine Quelle kennt die Grundgesamtheit aller Femizide.
Auch eine **rechtskräftige Verurteilungszahl** liefert keine der drei
Beilagen: Die PKS endet bei der Anzeige, die § 201-Beilage verweist für
Anklagen/Verurteilungen auf die Justiz, und die AÖF ist eine
Medienauswertung.

---

## Optional: Vertiefung zur Methodik-Seite

Gelesen: Abschnitt „Antwort 2 — Mit Nenner rechnen“ und das Quiz
`zaehlen-rechnen-unsicherheit` in [`methodik.html`](methodik.html).

- **q1:** Die Komoren stehen in der Rate-Tabelle oben, weil ihre Bevölkerung
  in Österreich sehr klein ist: ein Tatverdächtiger und acht Personenjahre
  ergeben 12 500 je 100 000; nach Anzahl stehen sie erst an 85. Stelle.
- **q2:** Eine Zahl braucht eine zweite Zahl, mit der man sie vergleicht —
  einen Nenner.
- **q3:** Ein weites Intervall zeigt eine unsichere Schätzung;
  überschneiden sich zwei Intervalle, ist die Richtung nicht sicher.
- **q4:** Nur zählen: Österreich Platz 1; mit Nenner: Österreich Platz 99.
  Die Rangfolge ändert sich, die Daten nicht.

**In zwei Sätzen:** Durch den Nenner ändert sich die Rangfolge — Österreich
ist nach Anzahl Platz 1, nach Rate Platz 99, die Komoren nach Rate Platz 1,
nach Anzahl Platz 85. Die Zahlen selbst und die Zählung ändern sich nicht;
nur der Maßstab, mit dem man sie vergleicht, ändert sich.

---

## Reproduktion

```bash
# im Ordner femizide/
Rscript runbook.R
```

Falls die Pakete fehlen:

```r
install.packages(c("tidyverse", "broom", "here"))
```

Das Runbook schreibt die Zwischenergebnisse nach `ergebnisse/`
(`tafel1_herkunft_delikt.csv`, `tafel2_bundesland_jahr.csv`,
`tafel3_beziehung_herkunft.csv`, `tests.csv`, `raten201_*.csv`,
`opfer_stratifiziert.csv`, `ikf_a40_stratifiziert.csv`). Der Ordner ist per
`.gitignore` ausgeschlossen.
