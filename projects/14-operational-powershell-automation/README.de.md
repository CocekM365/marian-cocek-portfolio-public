# PowerShell-Bausteine für Betriebsskripte

> Sprache: Deutsch · [English version](README.en.md)

Drei getestete Bausteine für kleine Betriebsskripte: Wiederholen, Dateien sicher ersetzen und CSV für deutsches Excel. Die Bausteine sind generisch gehalten, nutzen neutrale Testdaten und laufen unter PowerShell 7 mit Pester.

## Wiederholen mit Augenmaß

```mermaid
flowchart LR
  CALL["Aufruf"]
  T{"Fehler vorübergehend?<br/>429 oder 5xx"}
  RET["Warten, Heartbeat,<br/>erneut versuchen"]
  FAIL["Sofort melden<br/>zum Beispiel 403"]
  OK["Ergebnis"]
  CALL --> T
  T -->|ja| RET
  T -->|nein| FAIL
  RET --> CALL
  CALL -.-> OK

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class RET blue;
  class OK green;
  class T amber;
  class FAIL red;
  class CALL gray;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

`Invoke-WithRetry` wiederholt vorübergehende Fehler (HTTP 429 und 5xx) mit wachsender Wartezeit und ruft vor jedem Versuch einen Heartbeat auf. Ein 403 wird nicht wiederholt, denn Warten behebt fehlende Rechte nicht. Wiederholt werden sollten nur lesende oder idempotente Aufrufe. Bei einem schreibenden Aufruf kann eine Wiederholung die Wirkung doppeln. `Test-TransientError` trifft die Einstufung.

## Dateien sicher ersetzen

`Write-FileSafely` schreibt in eine Zwischendatei, prüft sie und ersetzt erst dann. Scheitert die Prüfung, bleibt die alte Datei unverändert, und die Zwischendatei wird entfernt. Die Prüfung steht zwischen Schreiben und Ersetzen.

## CSV für deutsches Excel

`Export-ReportCsv` schreibt UTF-8 mit BOM und Semikolon als Trennzeichen, löst den Pfad absolut auf und nutzt den sicheren Ersatz. Textzellen, die mit =, +, - oder @ beginnen, bekommen ein führendes Apostroph, damit eine Tabellenkalkulation sie nicht als Formel liest. `-Encoding UTF8` bedeutet in Windows PowerShell 5.1 etwas anderes als in PowerShell 7, deshalb wird die Kodierung explizit gesetzt.

## Grenzen und Ausführen

Geschrieben für Windows PowerShell 5.1 und PowerShell 7 (`#requires -Version 5.1`), getestet mit PowerShell 7 unter Linux. 11 Pester-Tests.

```powershell
Import-Module ./code/OpsToolkit.psm1
$rows = Invoke-WithRetry -Heartbeat { param($a, $t) Write-Host "Attempt $a" } -ScriptBlock {
    @([pscustomobject]@{ Name = 'Sample User'; Department = 'IT' })
}
Export-ReportCsv -InputObject $rows -Path 'users.csv' -BaseDirectory (Join-Path $HOME 'reports')
```
