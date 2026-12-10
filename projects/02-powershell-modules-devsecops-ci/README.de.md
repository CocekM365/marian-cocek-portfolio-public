# DevSecOps-CI für PowerShell-Skripte

> Sprache: Deutsch · [English version](README.en.md)

Technische Umsetzung eines Release-Gates für eine PowerShell-Skriptsammlung. Im Betrieb ist eine CI dieser Art für Skripte mit Microsoft Graph im Einsatz, eine Deployment-Stufe gehört nicht dazu. Dieser Ordner zeigt das Gate als Referenzimplementierung mit neutralen Beispielskripten. Werkzeuge: PowerShell 7, Pester, PSScriptAnalyzer und GitHub Actions.

## Wie ein Skript freigegeben wird

Jede Änderung an den Skripten läuft durch Pester, PSScriptAnalyzer und einen Secret-Scan. Parallel sucht ein statisches Gate im Syntaxbaum nach schreibenden Graph-Aufrufen. Findet es einen, bleibt der Lauf rot, solange das Skript nicht einzeln auf der Allowlist steht. Das Freigabeartefakt entsteht nur bei grünem Gate.

```mermaid
flowchart LR
  PR["Pull Request<br/>Änderung an Skripten"]
  QG["Quality-Gates<br/>Pester, PSScriptAnalyzer,<br/>Secret-Scan"]
  AST["AST-Gate<br/>schreibende Graph-Aufrufe"]
  AL{"Skript einzeln<br/>auf der Allowlist?"}
  G{"Alle Gates grün?"}
  DIAG["CI-Diagnostics<br/>entsteht, sobald der Lauf<br/>den Schreibschritt erreicht"]
  APP["CI-Approved<br/>nur bei grünem Gate"]
  RED["Rot<br/>kein Freigabeartefakt,<br/>alter Stand wird gelöscht"]
  PR --> QG
  PR --> AST
  AST --> AL
  AL -->|ja| G
  AL -->|nein| RED
  QG --> G
  G -->|ja| APP
  G -->|nein| RED
  G -.-> DIAG
  RED -.-> DIAG

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class QG,AST blue;
  class APP green;
  class AL,G amber;
  class RED red;
  class DIAG violet;
  class PR gray;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## Regeln im Gate

Schreibende Skripte sind gesperrt, bis ein Review sie einzeln freigibt. Im Beispiel ist die Allowlist deshalb leer. Lässt sich ein Graph-Aufruf nicht sicher als lesend einordnen, stuft das Gate ihn als schreibend ein.

Ein Lauf ohne Tests gilt als rot. Fehlt PSScriptAnalyzer, bleibt das Gate ebenfalls rot. Die Suche arbeitet auf dem AST statt auf dem Text, damit ein Schreibbefehl in einem Kommentar oder einer Zeichenkette nichts auslöst.

CI-Diagnostics beschreibt den Lauf, CI-Approved enthält nur die freigegebenen Skripte. Ein alter Stand von CI-Approved wird vor jedem Lauf gelöscht, damit nach einem roten Lauf kein veraltetes Artefakt liegen bleibt.

Bevor ein schreibendes Skript auf die Allowlist kommt, braucht es einen benannten Verantwortlichen, fachliche Tests für Normalfall, Fehlerfall und leere Liste, minimale Graph-Berechtigungen, eine nichtinteraktive Anmeldung, `SupportsShouldProcess` mit `-WhatIf`, einen Rücknahmeweg und ein zweites Review.

## Abwägungen

| Entscheidung | Grund | Folge |
|---|---|---|
| Pipeline ohne Schreibrechte auf Ziele | Die CI soll prüfen und nicht verändern | Die Ausführung der Skripte liegt außerhalb der Pipeline |
| Allowlist je Pfad | Einzelreview ist nachvollziehbar | Änderungen an einem freigegebenen Skript brauchen einen Prozess, der sie erneut prüft |
| Hosted Runner im Workflow, Self-hosted im Azure-Beispiel | Der Workflow läuft ohne eigene Infrastruktur | Ein Self-hosted Agent braucht eine eigene Dienstidentität und darf keine produktiven Geheimnisse für ungeprüfte Änderungen bekommen |
| Konservative Erkennung | Ein Fehlalarm ist leichter zu klären als ein übersehener Schreibaufruf | Mehr manuelle Freigaben |

## Was das Gate nicht leistet

Das Gate ist eine Qualitätsschranke gegen bekannte Muster und keine Laufzeitkontrolle. Es verhindert nicht, dass jemand ein Skript außerhalb der Pipeline ausführt.

Erkannt werden Graph-Befehle außer `Get-Mg*` und reinen Sitzungsbefehlen sowie `Invoke-MgGraphRequest` mit einer anderen Methode als GET oder mit einer Methode, die sich nicht auflösen lässt. Direkte REST-Aufrufe ohne Graph-Modul, Aufrufe per Reflection und Skripte, die weiteren Code nachladen, erkennt es nach dem Stand der Tests nicht.

Die Allowlist bindet an den Pfad und nicht an den Inhalt. Ein freigegebenes Skript bleibt deshalb auch nach einer Änderung freigegeben. Ein Hash in der Allowlist wäre die nächste Stufe und ist nicht umgesetzt.

## Grünes und rotes Beispiel

`code/examples/scripts-green` enthält `Get-SampleUserReport.ps1` mit einem lesenden Aufruf. `code/examples/scripts-red` enthält `New-SampleUser.ps1` mit einem schreibenden Aufruf.

```text
Gate green: CI-Approved published.

Gate red: CI-Approved NOT published.
  - Graph write script not individually approved: New-SampleUser.ps1
```

Der rote Lauf schreibt trotzdem `CI-Diagnostics/gate-result.json` mit den Gründen, `CI-Approved` entsteht nicht.

## Tests

| Ebene | Wie geprüft | Stand |
|---|---|---|
| Funktionen des Gates (Secret-Scan, AST, Release-Gate) | Pester mit Beispielskripten | 25 Tests im Projekt |
| CI-Einstieg | Test startet `Invoke-CiGate.ps1` echt und prüft beide Artefakte | grün |
| Beispiele | Tests für den grünen und den roten Ordner | grün |
| PowerShell 7 unter Linux | alle Tests | grün |
| GitHub-Actions-Workflow | `.github/workflows/ci.yml` im Repository | läuft bei jedem Push, Status im Badge auf der Startseite |
| Azure DevOps | nur Beispieldatei in diesem Repository | nicht ausgeführt |

## Ausführen

```powershell
pwsh -NoProfile -File ./code/Invoke-CiGate.ps1 -SourcePath ./code/examples/scripts-green -OutputPath ./out/green
pwsh -NoProfile -File ./code/Invoke-CiGate.ps1 -SourcePath ./code/examples/scripts-red -OutputPath ./out/red
```
