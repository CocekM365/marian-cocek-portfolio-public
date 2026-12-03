# WDAC in audit mode: evaluating CodeIntegrity events

> Language: English · [Deutsche Fassung](README.de.md)

Lab project with synthetic data. PowerShell 7, Pester. The events are generated XML strings, no event log is read and nothing is uploaded.

## Summary

App Control for Business (WDAC) runs in audit mode and reports what an enforced policy would block. This project evaluates those events. It reads the events from their XML, joins signer data through the activity ID, builds a software list and proposes a rule type per group. On top comes the upload of the collected CSV through Graph with a permission that is limited to one site.

## Scope and limits

- In the repository: XML parser for 3076 (audit, would block), 3077 (enforced, blocked) and 3089 (signature information), signer join, grouping, rule suggestion, coverage check, CSV output with protection against spreadsheet formulas, construction of the upload request and of the site grant, offline demo.
- The schema of the 3089 row is simplified here to PublisherName and IssuerName. Field names can differ between Windows versions, compare with real events before use. Unknown fields are ignored.
- Not in the repository: reading the event log on the device, distribution of the collector, generation of the policy XML, the switch to enforced mode.
- The rule suggestion is a starting point for a decision. The module writes no policy.
- Upload sessions for files above 4 MB are not implemented, the request for them is only built.

## Approach

```mermaid
flowchart LR
  DEV["Device in audit mode<br/>CodeIntegrity log"]
  COL["Collector<br/>events 3076, 3077, 3089<br/>as CSV"]
  UP["Upload through Graph<br/>Sites.Selected, write grant<br/>on exactly one site"]
  LIB["Document library"]
  PAR["Evaluation<br/>read XML, join signer"]
  GRP["Software list<br/>by publisher and product"]
  Q{"Signed, known, not in a<br/>user-writable folder?"}
  PUB["Suggestion<br/>publisher rule"]
  MAN["Manual review<br/>no automatic rule"]
  COV["Coverage<br/>device without a report<br/>is NoData"]
  DEV --> COL
  COL --> UP
  UP --> LIB
  LIB --> PAR
  PAR --> GRP
  GRP --> Q
  Q -->|yes| PUB
  Q -->|no| MAN
  PAR -.-> COV

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class COL,PAR,GRP blue;
  class PUB green;
  class UP,Q amber;
  class MAN red;
  class COV violet;
  class DEV,LIB gray;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## Decisions

- Count audit and enforcement separately. 3076 says what would happen, 3077 says what happened.
- A missing field stays empty. An empty string would look like a value during grouping.
- Join signers by activity ID and device. Without a match the file stays visible in the group "Unknown" and does not disappear.
- No event does not mean nothing would be blocked. A device without a report gets NoData before anyone talks about coverage.
- Never path rules for user-writable folders. The suggestion goes to a person there.
- CSV cells that start with =, +, - or @ get an apostrophe. A file name would otherwise become a formula in a spreadsheet.
- The upload request carries `conflictBehavior=fail`. An existing file is not overwritten.

## Permissions and trade-offs

| Decision | Reason | Price |
|---|---|---|
| Sites.Selected with a write grant on one site | The upload needs write access to one library and not to all sites | The grant per site is an extra step (`New-SiteGrantRequest` builds it) |
| Broad roles such as Sites.ReadWrite.All or Files.ReadWrite.All count as a finding | An upload account with these roles could change far more than needed | The check also flags accounts that were set up this way for convenience |
| A read-only role is not enough and also counts as a finding | Nothing can be uploaded with read access | Misconfiguration shows early |
| Credentials on devices | A direct upload from the device needs an identity there | A certificate per device or a shared key widens the attack surface. A relay with a managed identity would be the alternative, which the lab does not build |
| Simple PUT up to 4 MB | One call, little state | Larger files need an upload session |

## Example

`pwsh -NoProfile -File ./code/examples/Invoke-AuditDemo.ps1` evaluates seven generated events and shows the software list, rule suggestions and coverage.

```text
1. Software list from audit events

Software                    Events Devices Files UserWriteable
--------                    ------ ------- ----- -------------
Contoso Software|Lab Viewer      2       2     2             0
Fabrikam Tools|Lab Helper        1       1     1             1
Unknown                          1       1     1             0

2. Rule suggestions

Software                    Rule
--------                    ----
Contoso Software|Lab Viewer PublisherRule
Fabrikam Tools|Lab Helper   ManualReview
Unknown                     ManualReview

3. Coverage, three devices expected

Device       Status
------       ------
PC-EXAMPLE01 Reported
PC-EXAMPLE02 Reported
PC-EXAMPLE03 NoData
```

## Test matrix

| Layer | How it is checked | State |
|---|---|---|
| Parser, signer join, grouping, rule suggestion, coverage | Pester with generated event XML | 24 tests in the project |
| CSV output and upload request | Pester, transport as a stand-in | green |
| Permission check and site grant | Pester | green |
| Offline demo | a test compares the output with the stored file | green |
| PowerShell 7 on Linux | all tests | yes |
| Real events, Windows PowerShell 5.1, Graph calls | not tested | open |

## Run it

```powershell
Import-Module ./code/WdacAudit.psm1
$events = Get-Content ./events.xml.txt | ConvertFrom-CodeIntegrityEvent
$groups = Group-AuditSoftware -Events (Join-SignerInfo -Events $events)
$groups | Get-AllowRuleSuggestion
Invoke-Pester ./code/tests -Output Detailed
```

`events.xml.txt` stands for a file with one event XML per line.
