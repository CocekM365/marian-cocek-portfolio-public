# SharePoint list reconciliation and transfer library

> Language: English · [Deutsche Fassung](README.de.md)

Reference implementation of a SharePoint list reconciliation and the clean-up of a transfer library, built in PowerShell 7 with Pester and neutral test data. The reconciliation compares a leading list with a target list and applies changes only after review. For the transfer library it produces a clean-up plan based on expiry dates.

## Reconciliation

```mermaid
flowchart LR
  SRC["Leading list"]
  CMP["Compare by key<br/>Compare-ListItem"]
  PLAN["Plan<br/>Add, Update, Remove,<br/>Unchanged, Conflict"]
  G{"Remove approved<br/>and threshold kept?"}
  GO["Apply"]
  STOP["Stop<br/>no deletion"]
  SRC --> CMP
  CMP --> PLAN
  PLAN --> G
  G -->|yes| GO
  G -->|no| STOP

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class CMP blue;
  class GO green;
  class G amber;
  class STOP red;
  class PLAN violet;
  class SRC gray;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

The comparison runs over a key column, ignoring case. Multi-value fields are compared regardless of order. Duplicate keys and rows without a key give Conflict. A missing key in the source blocks every deletion.

## Protection against mass deletion

`Invoke-ListSyncPlan` runs as a dry run by default. Remove is applied only with `-AllowRemove`. Without a known target size (`-TargetCount`) nothing is deleted. If a run would delete more than a set share of the target list, it stops, because then the source is usually incomplete. An empty source triggers no deletion.

## Transfer library

`Get-TransferCleanupPlan` proposes files for deletion after the deadline. Files under a retention hold and checked-out files stay. The plan deletes nothing. The state can change between plan and execution, so the execution would have to check again before every deletion. That is not part of the code.

## Limits and run it

14 Pester tests with sample lists under PowerShell 7 on Linux. No access to SharePoint.

```powershell
Import-Module ./code/ListSync.psm1
$source = @([pscustomobject]@{ Code = 'A01'; Title = 'Sample Unit North'; Manager = 'user01@contoso.com' })
$target = @([pscustomobject]@{ Id = 1; Code = 'a01'; Title = 'Sample Unit Nord'; Manager = 'user01@contoso.com' })
$plan = Compare-ListItem -Source $source -Target $target -Key 'Code' -Fields 'Title', 'Manager'
$plan | Format-Table Key, Action, Changes
```
