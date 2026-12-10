# Exchange: spam, quarantine and sender lists

> Language: English · [Deutsche Fassung](README.de.md)

The export and diagnostic scripts for spam and quarantine are in operational use. This folder shows the export and block list tools for Exchange Online in a generic form with neutral test data, built in PowerShell 7 with Pester: paging, dry run and protection of own domains.

## Export with windows and pages

```mermaid
flowchart LR
  WIN["Period in windows<br/>Split-TimeWindow"]
  PAGE["Read pages<br/>Read-AllPage"]
  TR{"Page limit reached?"}
  TRU["Truncated = true<br/>export counts as incomplete"]
  CSV["CSV per recipient<br/>plus master file"]
  PLAN["Block plan for TABL<br/>dry run"]
  WIN --> PAGE
  PAGE --> TR
  TR -->|yes| TRU
  TR -->|no| CSV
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

Message trace V2 answers only a limited period per query with a limited number of results. According to the Microsoft documentation the period is at most ten days and the result limit is 5000, check the values against the current documentation before use. `Split-TimeWindow` splits a period into windows of at most `-MaxDays` days. `Read-AllPage` calls a block with page numbers until a page returns fewer than `-PageSize` entries. A page limit (`-MaxPages`) stops a source that never ends, and the result then carries `Truncated = true`. A truncated export never counts as complete. The quarantine follows the same scheme with the page size of the source.

## Files and paths

Target paths are resolved to absolute paths before writing, so a run from any working directory does not end up in the system folder. CSV is written as UTF-8 with BOM. Each recipient gets a file, plus a master file and always a separate file for releases, requests and denials. File names with replaced characters get a short hash, so two addresses never end up in the same file.

## Block plan

`Get-BlockCandidate` bundles single addresses of the same domain into a domain entry and rates volume and phishing share. Own and partner domains appear for review only. `Invoke-TablPlan` runs as a dry run by default, `-Apply` is a deliberate step. The threshold for the phishing share is a parameter because it is a decision. A permanent allow entry bypasses the filters and does not occur.

## Limits

20 Pester tests with replaced queries under PowerShell 7 on Linux. No run against Exchange Online. `-Apply` was not verified against a tenant. The diagnosis of outbound blocks is not part of this folder.

```powershell
Import-Module ./code/ExchangeHygiene.psm1
Split-TimeWindow -Start (Get-Date).AddDays(-30) -End (Get-Date) -MaxDays 10
```
