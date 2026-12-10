# Exchange: Spam, Quarantäne und Absenderlisten

> Sprache: Deutsch · [English version](README.en.md)

Die Export- und Diagnoseskripte für Spam und Quarantäne sind im Betrieb im Einsatz. Dieser Ordner zeigt die Export- und Sperrlisten-Werkzeuge für Exchange Online in generischer Form mit neutralen Testdaten, umgesetzt in PowerShell 7 mit Pester: Paging, Dry-Run und Schutz eigener Domänen.

## Export mit Fenstern und Seiten

```mermaid
flowchart LR
  WIN["Zeitraum in Fenster<br/>Split-TimeWindow"]
  PAGE["Seiten lesen<br/>Read-AllPage"]
  TR{"Seitenlimit erreicht?"}
  TRU["Truncated = true<br/>Export gilt als unvollständig"]
  CSV["CSV je Empfänger<br/>plus Gesamtdatei"]
  PLAN["Sperrplan für TABL<br/>Dry-Run"]
  WIN --> PAGE
  PAGE --> TR
  TR -->|ja| TRU
  TR -->|nein| CSV
  CSV --> PLAN

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class PAGE blue;
  class CSV green;
  class TR amber;
  class TRU red;
  class PLAN violet;
  class WIN gray;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

Die Nachrichtenablaufverfolgung V2 beantwortet pro Abfrage nur einen begrenzten Zeitraum mit einer begrenzten Zahl an Ergebnissen. Laut Microsoft-Dokumentation liegt der Zeitraum bei höchstens zehn Tagen und die Ergebnisgrenze bei 5000, die Werte vor dem Einsatz gegen die aktuelle Dokumentation prüfen. `Split-TimeWindow` teilt einen Zeitraum in Fenster von höchstens `-MaxDays` Tagen. `Read-AllPage` ruft einen Block mit Seitennummern auf, bis eine Seite weniger als `-PageSize` Einträge liefert. Ein Seitenlimit (`-MaxPages`) stoppt eine Quelle, die nie endet, und das Ergebnis trägt dann `Truncated = true`. Ein abgeschnittener Export gilt nie als vollständig. Für die Quarantäne gilt dasselbe Schema mit der Seitengröße der Quelle.

## Dateien und Pfade

Zielpfade werden vor dem Schreiben absolut aufgelöst, damit ein Lauf aus beliebigem Arbeitsverzeichnis nicht im Systemordner landet. CSV wird in UTF-8 mit BOM geschrieben. Je Empfänger entsteht eine Datei, dazu eine Gesamtdatei und immer eine eigene Datei für Freigaben, Anfragen und Ablehnungen. Dateinamen mit ersetzten Zeichen erhalten einen kurzen Hash, damit zwei Adressen nie in derselben Datei landen.

## Sperrplan

`Get-BlockCandidate` bündelt Einzeladressen derselben Domäne zu einem Domäneneintrag und bewertet Volumen und Phishing-Anteil. Eigene und Partnerdomänen erscheinen nur zur Prüfung. `Invoke-TablPlan` läuft standardmäßig als Dry-Run, `-Apply` ist ein bewusster Schritt. Der Grenzwert für den Phishing-Anteil ist ein Parameter, weil er eine Entscheidung ist. Ein dauerhafter Allow-Eintrag umgeht die Filter und kommt nicht vor.

## Grenzen

20 Pester-Tests mit ersetzten Abrufen unter PowerShell 7 auf Linux. Kein Lauf gegen Exchange Online. `-Apply` wurde nicht gegen einen Tenant geprüft. Die Diagnose ausgehender Blocks ist in diesem Ordner nicht enthalten.

```powershell
Import-Module ./code/ExchangeHygiene.psm1
Split-TimeWindow -Start (Get-Date).AddDays(-30) -End (Get-Date) -MaxDays 10
```
