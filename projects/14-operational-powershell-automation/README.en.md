# PowerShell building blocks for operational scripts

> Language: English · [Deutsche Fassung](README.de.md)

Three tested building blocks for small operational scripts: retrying, replacing files safely and CSV for German Excel. The building blocks are kept generic, use neutral test data and run under PowerShell 7 with Pester.

## Retrying with care

```mermaid
flowchart LR
  CALL["Call"]
  T{"Error transient?<br/>429 or 5xx"}
  RET["Wait, heartbeat,<br/>try again"]
  FAIL["Report at once<br/>for example 403"]
  OK["Result"]
  CALL --> T
  T -->|yes| RET
  T -->|no| FAIL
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

`Invoke-WithRetry` repeats transient errors (HTTP 429 and 5xx) with growing wait times and calls a heartbeat before every attempt. A 403 is not retried, because waiting does not fix missing permissions. Only read or idempotent calls should be retried. With a writing call a retry can duplicate the effect. `Test-TransientError` makes the classification.

## Replacing files safely

`Write-FileSafely` writes to a temporary file, checks it and replaces the target only then. If the check fails, the old file stays unchanged and the temporary file is removed. The check sits between writing and replacing.

## CSV for German Excel

`Export-ReportCsv` writes UTF-8 with BOM and a semicolon as delimiter, resolves the path to an absolute one and uses the safe replace. Text cells that start with =, +, - or @ get a leading apostrophe, so a spreadsheet does not read them as a formula. `-Encoding UTF8` means something different in Windows PowerShell 5.1 than in PowerShell 7, so the encoding is set explicitly.

## Limits and run it

Written for Windows PowerShell 5.1 and PowerShell 7 (`#requires -Version 5.1`), tested with PowerShell 7 on Linux. 11 Pester tests.

```powershell
Import-Module ./code/OpsToolkit.psm1
$rows = Invoke-WithRetry -Heartbeat { param($a, $t) Write-Host "Attempt $a" } -ScriptBlock {
    @([pscustomobject]@{ Name = 'Sample User'; Department = 'IT' })
}
Export-ReportCsv -InputObject $rows -Path 'users.csv' -BaseDirectory (Join-Path $HOME 'reports')
```
