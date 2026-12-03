# Study paper: from a script share to Git and Azure DevOps

> Language: English · [Deutsche Fassung](README.de.md)

Lab project with synthetic data. PowerShell 7 and Pester.

Method description of a study paper on introducing Git and CI from the point of view of those involved, plus a lab tool for the first step of a migration, the inventory.

## Method

```mermaid
flowchart LR
  LIT["Literature and method"]
  CAT["Deductive categories<br/>fixed before the interviews"]
  INT["Guided interviews<br/>roles instead of names"]
  QCA["Qualitative content analysis"]
  REC["Recommendations"]
  LIT --> CAT
  CAT --> INT
  INT --> QCA
  QCA --> REC

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class CAT,INT blue;
  class REC green;
  class QCA violet;
  class LIT gray;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

Qualitative content analysis after Mayring (2022), interviewing and quality criteria after Renner and Jacob (2020), complemented by Döring (2023). The categories are fixed before the interviews, so the analysis stays traceable and does not find only what it looks for. People appear as roles only, anonymisation starts at transcription.

## Not published

Interview contents, transcripts, names, coding of individual statements, working files and submission and grading state. This page describes the procedure only.

## Lab tool: the inventory

Before any discussion of tools a migration needs a list: what exists, what is duplicated, what is broken, what uses deprecated modules. `Get-ScriptInventory` returns per script path, size, SHA256, parse errors, deprecated modules such as MSOnline and AzureAD, a hint for hard-coded secrets and whether a test sits next to it. `Get-InventorySummary` summarises status and duplicates by hash. 8 Pester tests with a synthetic script share under PowerShell 7 on Linux.

```powershell
Import-Module ./code/ScriptInventory.psm1
$inv = Get-ScriptInventory -Path ./lab-share
$inv | Group-Object Status | Select-Object Name, Count
Get-InventorySummary -Inventory $inv
```

## Sources

- Mayring, P. (2022). Qualitative Inhaltsanalyse. Grundlagen und Techniken (13th ed.). Beltz.
- Renner, K.-H. and Jacob, N.-C. (2020). Das Interview. Springer.
- Döring, N. (2023). Forschungsmethoden und Evaluation in den Sozial- und Humanwissenschaften (6th ed.). Springer.
