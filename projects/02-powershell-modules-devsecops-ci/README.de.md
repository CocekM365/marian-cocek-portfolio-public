# DevSecOps-CI für PowerShell-Skripte

> Sprache: Deutsch · [English version](README.en.md)

Lab-Projekt mit synthetischen Daten. PowerShell 7, Pester, PSScriptAnalyzer, GitHub Actions.

## Kurzbeschreibung

Eine Pipeline prüft PowerShell-Skripte vor der Freigabe. Ein statisches Gate beanstandet erkannte schreibende Graph-Aufrufe, solange das Skript nicht einzeln auf der Allowlist steht. Das Freigabeartefakt entsteht nur bei grünem Gate. Zwei Beispiele liegen bei, ein grünes Skript mit lesendem Aufruf und ein rotes mit schreibendem.

## Umfang und Grenzen

- Im Repository: Secret-Scan, AST-Erkennung schreibender Graph-Aufrufe, Release-Gate mit Allowlist, CI-Einstieg `Invoke-CiGate.ps1`, Workflow-Datei, Beispielpipeline für Azure DevOps.
- Das Gate ist eine Qualitätsschranke gegen bekannte Muster und keine Laufzeitkontrolle. Es verhindert nicht, dass jemand außerhalb der Pipeline ein Skript ausführt.
- Erkannt werden Graph-Befehle außer `Get-Mg*` und reinen Sitzungsbefehlen sowie `Invoke-MgGraphRequest` mit anderer Methode als GET oder mit nicht auflösbarer Methode.
- Nicht abgedeckt, soweit die Tests es zeigen: direkte REST-Aufrufe ohne Graph-Modul, Aufrufe per Reflection, Skripte, die weiteren Code nachladen.
- Die Allowlist bindet an den Pfad und nicht an den Inhalt. Ein freigegebenes Skript bleibt nach einer Änderung freigegeben. Ein Hash in der Allowlist wäre die nächste Stufe und ist nicht umgesetzt.

## Ansatz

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

## Entscheidungen

- Schreiben ist gesperrt, bis das Gegenteil belegt ist. Die Allowlist ist im Beispiel leer.
- Konservativ einstufen. Lässt sich ein Graph-Aufruf nicht sicher als lesend einordnen, gilt er als schreibend.
- Ein leerer Testlauf ist rot. Findet die Pipeline keine Tests, hat sie nichts bewiesen.
- Getrennte Artefakte. CI-Diagnostics beschreibt den Lauf, CI-Approved enthält die freigegebenen Skripte. Ein alter Stand von CI-Approved wird vor jedem Lauf gelöscht.
- AST statt Textsuche. Ein Schreibbefehl im Kommentar oder in einer Zeichenkette löst nichts aus.
- Ein fehlender PSScriptAnalyzer hält das Gate rot.

Definition of Done für ein schreibendes Skript: benannter Verantwortlicher, fachliche Tests (Normalfall, Fehlerfall, leere Liste), minimale Graph-Berechtigungen, nichtinteraktive Anmeldung, `SupportsShouldProcess` mit `-WhatIf`, Rücknahmeweg, ein zweites Review.

## Berechtigungen und Trade-offs

| Entscheidung | Grund | Preis |
|---|---|---|
| Pipeline ohne Schreibrechte auf Ziele | Die CI soll prüfen und nicht verändern | Die Ausführung der Skripte liegt außerhalb der Pipeline |
| Allowlist je Pfad | Einzelreview ist nachvollziehbar | Änderungen an einem freigegebenen Skript brauchen einen Prozess, der sie erneut prüft |
| Hosted Runner im Workflow, Self-hosted im Azure-Beispiel | Der Workflow läuft ohne eigene Infrastruktur | Ein Self-hosted Agent braucht eine eigene Dienstidentität und darf keine produktiven Geheimnisse für ungeprüfte Änderungen bekommen |
| Konservative Erkennung | Lieber ein Fehlalarm als ein übersehener Schreibaufruf | Mehr manuelle Freigaben |

## Beispiele: grün und rot

`code/examples/scripts-green` enthält `Get-LabUserReport.ps1` mit einem lesenden Aufruf. `code/examples/scripts-red` enthält `New-LabUser.ps1` mit einem schreibenden Aufruf.

```text
Gate green: CI-Approved published.

Gate red: CI-Approved NOT published.
  - Graph write script not individually approved: New-LabUser.ps1
```

Der rote Lauf schreibt trotzdem `CI-Diagnostics/gate-result.json` mit den Gründen, `CI-Approved` entsteht nicht.

## Testmatrix

| Ebene | Wie geprüft | Stand |
|---|---|---|
| Funktionen des Gates (Secret-Scan, AST, Release-Gate) | Pester mit synthetischen Skripten | 25 Tests im Projekt |
| CI-Einstieg | Test startet `Invoke-CiGate.ps1` echt und prüft beide Artefakte | grün |
| Beispiele | Tests für den grünen und den roten Ordner | grün |
| PowerShell 7 unter Linux | alle Tests | ja |
| GitHub-Actions-Workflow | liegt als `.github/workflows/ci.yml` im Repository, Lauf siehe Actions-Reiter | wird mit dem ersten Push geprüft |
| Azure DevOps | nur Beispieldatei, nicht ausgeführt | offen |

## Ausführen

```powershell
pwsh -NoProfile -File ./code/Invoke-CiGate.ps1 -SourcePath ./code/examples/scripts-green -OutputPath ./out/green
pwsh -NoProfile -File ./code/Invoke-CiGate.ps1 -SourcePath ./code/examples/scripts-red -OutputPath ./out/red
```
