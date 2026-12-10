# Windows Hello for Business with cloud Kerberos trust

> Language: English · [Deutsche Fassung](README.de.md)

Technical readiness check for Windows Hello for Business with cloud Kerberos trust on hybrid joined devices, built in PowerShell 7 with Pester. The device state is a generated text in the format of dsregcmd. Nothing is read on a device or in a tenant.

## What the check answers

Before cloud Kerberos trust is rolled out, it should be clear which devices are ready and why the others are not. The module reads the state from the text output of `dsregcmd /status`, evaluates device and tenant separately and summarises the rollout. Every item ends as OK, finding or not checkable.

```mermaid
flowchart LR
  TEN["Tenant and domain facts<br/>Kerberos server object,<br/>domain controllers, policies"]
  DEV["Device state<br/>text of dsregcmd /status"]
  PAR["Parser<br/>a missing line stays unknown"]
  J{"Hybrid<br/>joined?"}
  T{"Cloud TGT and<br/>on-premises TGT present?"}
  N{"On the corporate<br/>network known?"}
  OK["OK"]
  FD["Finding"]
  NC["Not checkable<br/>never counts as OK"]
  SUM["Rollout summary<br/>ready, findings, not checkable"]
  DEV --> PAR
  PAR --> J
  J -->|no| FD
  J -->|yes| T
  T -->|both| OK
  T -->|no cloud TGT| FD
  T -->|cloud TGT only| N
  N -->|yes| FD
  N -->|no or unknown| NC
  TEN --> SUM
  OK --> SUM
  FD --> SUM
  NC --> SUM

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class TEN,DEV blue;
  class OK green;
  class J,T,N amber;
  class FD red;
  class NC violet;
  class PAR,SUM gray;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## How tickets are rated

A missing cloud ticket is always a finding. The cause then lies with the Kerberos server object, the policy or the token of the user.

The on-premises ticket depends on the network position. If it is missing while a cloud ticket exists, the module rates that as a finding only when the device is known to be on the corporate network. Outside or with an unknown position the item stays not checkable, because a test on the device cannot reliably guess the position.

A field that is not in the output becomes neither yes nor no, it stays unknown. A device only counts as ready when it has neither a finding nor a not checkable item. The rollout summary counts devices only, and tenant facts are evaluated separately.

## Trade-offs

| Decision | Reason | Consequence |
|---|---|---|
| State from dsregcmd instead of the directory | The device knows its tickets, the directory does not | The output applies to the signed-in user and the moment of the call |
| No write access | The check should be safe to repeat | Remediation stays manual or with another tool |
| Tenant facts come from the caller | The queries need different rights depending on the source | The rights are the collector's business. Read access is enough, check the exact roles in the current documentation |
| Network position as a parameter | A test on the device cannot guess it reliably | The caller has to know it or say that it does not |

## Limits

The repository holds the dsregcmd parser, the join type classification, the per device evaluation (join, Hello container, primary refresh token, Kerberos tickets), the evaluation of tenant facts and the rollout summary.

Collecting the facts is not included. Whether the Kerberos server object exists, which domain controllers run and which policy is assigned comes from the caller as a value. A missing value gives not checkable. The module does not compare minimum builds for Windows and domain controllers, they are listed in the Microsoft documentation on cloud Kerberos trust and can change. The module only reads and evaluates and changes nothing on a device or in a tenant.

## Tests

| Layer | How it is checked | Status |
|---|---|---|
| Parser, join type, device check, tenant check, summary | Pester with generated dsregcmd text | 14 tests in the project |
| Unknown and missing fields | tests of their own | green |
| Network position (known, unknown, outside) | tests of their own | green |
| PowerShell 7 on Linux | all tests | green |
| Real devices, real tenant, Windows PowerShell 5.1 | not part of this repository | not tested |

## Run it

```powershell
Import-Module ./code/HelloCloudTrust.psm1
$state = ConvertFrom-DsregStatus -Text (Get-Content ./dsregcmd-sample.txt -Raw)
Test-DeviceCloudTrust -Device 'PC-EXAMPLE01' -State $state -OnNetwork $true | Format-Table
Invoke-Pester ./code/tests -Output Detailed
```

`dsregcmd-sample.txt` stands for the saved output of `dsregcmd /status`.
