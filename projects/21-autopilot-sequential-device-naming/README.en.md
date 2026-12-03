# Windows Autopilot: sequential device names from CSV and Graph (part 1)

> Language: English · [Deutsche Fassung](README.de.md)

Lab with test data. The code is written for Windows PowerShell 5.1 and tested with PowerShell 7 on Linux.

![Overview: CSV, Microsoft Graph, Entra ID, Intune and Win32 app up to the named device](images/autopilot-architecture-overview.png)

## What this is

New laptops should be set up hybrid through Windows Autopilot and get a name with a sequential inventory number, for example PC-0042. The prefix here is a placeholder.

With Entra join, Autopilot can set the name from a template, with %SERIAL% or %RAND%. With hybrid join, that template is greyed out in the Autopilot profile. The Domain Join profile only takes a prefix, and the remaining characters are generated at random. %SERIAL% is not available there. A sequential inventory number therefore has to be assigned outside of Autopilot. Before that, the name depended on who set the device up.

This is stated in the Microsoft documentation on [Autopilot profiles](https://learn.microsoft.com/en-us/autopilot/profiles) and the [Domain Join profile](https://learn.microsoft.com/en-us/mem/intune/configuration/domain-join-configure).

I automated the assignment. A CSV maps serial numbers to names. The reconciliation with Entra ID and Intune runs through Microsoft Graph. Assigned numbers stay, new devices get the next free one, and gaps are not filled. A Win32 app sets the name after the hybrid join during pre-provisioning (White Glove). Nobody types the name in by hand.

The real-world model ran in the first rollout with 40 devices. This lab reproduces the naming logic.

This is part 1 of a series. Part 2 will turn it into a CI/CD pipeline that tests every change on a test VM. That is planned. What exists so far is the scaffold, not the full run.

The rename app itself, the detection marker and the cleanup plan are described in [project 03](../03-autopilot-intune-app-deployment/README.en.md).

## Flow

```mermaid
flowchart LR
  CSV["CSV<br/>serial number and name"]
  GRAPH["Reconcile through Graph<br/>Entra ID and Intune"]
  NUM["Next free number<br/>gaps stay empty"]
  JOIN["Hybrid join during<br/>pre-provisioning<br/>(White Glove)"]
  APP["Win32 app<br/>sets the name"]
  CSV --> GRAPH
  GRAPH --> NUM
  NUM --> JOIN
  JOIN --> APP

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class CSV gray;
  class GRAPH violet;
  class NUM blue;
  class JOIN amber;
  class APP green;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## Numbering

The first approach, simply counting up the list, did not work. Entra ID already held numbers that were missing from the list. A device would have received a name that another device already carries.

![Numbering flow with reconciliation of CSV, Entra ID and Intune](images/autopilot-naming-flow.png)

```mermaid
flowchart LR
  AP["Autopilot devices<br/>serial number, group tag"]
  CSV["Existing CSV<br/>serial number to name"]
  ENT["Entra ID<br/>display name"]
  INT["Intune<br/>device name"]
  USED["Numbers in use<br/>union of CSV, Entra ID, Intune"]
  Q1{"Row in the CSV?"}
  KEEP["Keep<br/>row stays unchanged"]
  Q2{"Valid name in<br/>Entra ID or Intune?"}
  ADOPT["Adopt<br/>Entra ID first, then Intune"]
  NEW["New number<br/>highest in use plus 1<br/>gaps stay empty"]
  PLAN["Plan<br/>with source per device"]
  APPLY{"Apply?"}
  OUT["Extend the CSV<br/>backup first<br/>append rows only"]
  STOP["Plan only<br/>nothing written"]
  AP --> Q1
  CSV --> USED
  ENT --> USED
  INT --> USED
  CSV --> Q1
  Q1 -->|yes| KEEP
  Q1 -->|no| Q2
  ENT --> Q2
  INT --> Q2
  Q2 -->|yes| ADOPT
  Q2 -->|no| NEW
  USED --> NEW
  KEEP --> PLAN
  ADOPT --> PLAN
  NEW --> PLAN
  PLAN --> APPLY
  APPLY -->|yes| OUT
  APPLY -->|no| STOP

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class AP,CSV,ENT,INT gray;
  class USED,PLAN violet;
  class Q1,Q2,APPLY amber;
  class KEEP,ADOPT,OUT green;
  class NEW blue;
  class STOP red;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

The rules are:

- A number is in use when it appears in the CSV, in Entra ID or in Intune. Only the union of all three prevents duplicate names.
- Existing rows stay. A device that already has a name keeps it.
- A device with a valid name in Entra ID or Intune adopts that name. Entra ID comes first, Intune second. Only when both are missing is a new number assigned. The output names the source.
- New devices get the highest number in use plus one. Gaps are not filled, because a free number may belong to a device that is just out of service.
- Two devices with the same number produce a conflict. Nothing is written then.
- Without `-Apply` the result is only a plan. With `-Apply` rows are only appended, and the old file is backed up first.
- An empty device list or a missing Graph answer stops the run. An empty list must never be read as "nothing to do".
- The CSV is UTF-8 with BOM so Windows PowerShell 5.1 reads it correctly. The source text stays plain ASCII.
- Serial numbers with special characters are rejected, so a row cannot break out of the CSV.

## Provisioning

![Provisioning with Autopilot, pre-provisioning (White Glove), hybrid join and the rename app](images/autopilot-provisioning.png)

```mermaid
flowchart LR
  REG["Registration<br/>hardware hash in Autopilot<br/>set group tag"]
  GRP["Dynamic device group<br/>Autopilot and join profile<br/>are assigned to the group"]
  PRE["Pre-provisioning<br/>(White Glove)"]
  CON{"Intune Connector for Active Directory<br/>and domain controller<br/>reachable?"}
  JOIN["Hybrid join<br/>device joins the domain<br/>and enrols in Intune"]
  JFAIL["Join fails<br/>before the rename"]
  ESP["Enrollment Status Page<br/>only required Win32 apps<br/>block"]
  CSVN["Naming CSV<br/>from the reconciliation"]
  APP["Rename Win32 app<br/>runs after the join"]
  RST["Restart<br/>the name takes effect"]
  DET["Detection<br/>name scheme and<br/>serial number"]
  REG --> GRP
  GRP --> PRE
  PRE --> CON
  CON -->|yes| JOIN
  CON -->|no| JFAIL
  JOIN --> ESP
  CSVN --> APP
  ESP --> APP
  APP --> RST
  RST --> DET

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class REG,GRP,PRE gray;
  class CON amber;
  class JOIN,ESP blue;
  class JFAIL red;
  class CSVN violet;
  class APP,RST,DET green;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## What is in the lab

- In the repository: numbering logic (numbers in use, plan, next free number), CSV with backup and append, reading the three device lists through an injected Graph transport, offline demo.
- Not in the repository: packaging of the Win32 app, upload to Intune, assignments, Autopilot profiles, the Intune Connector for Active Directory and hybrid join. These parts appear in the diagram, not as code.
- Graph is queried read-only (GET). The module writes nothing to the tenant.
- Devices without a domain join, that exist only in Entra ID, are not covered by the scheme.
- The prefix PC- and all serial numbers in the repository are placeholders.

## What went wrong in practice

These points come from the first rollout.

- PowerShell 5.1 without the Graph module returned 0 devices. Graph queries belong under the PowerShell version that has the required module. Without a sign-in the script must not carry on with an empty list. In the lab, `Get-DeviceInventory` stops with an error message.
- The rename failed with error 1603. The cause found was an old AD computer account with a BitLocker child object. An old account with dependent objects can block the rename. This is a property of the environment and is not reproduced in the lab.
- The join failed when the Intune Connector for Active Directory was missing. The hybrid join has to be in place before the rename app runs. Without a working connector the process never reaches the rename.
- Cleanup was done only with a dry run. Orphaned objects are handled with a narrow filter and a restore check, and the Autopilot hash and the linked Entra device stay. The plan for this is in project 03.
- With hybrid, two Entra device objects are normal: the preparation by Autopilot and later the synced hybrid object.
- In the ESP only the required apps block. Everything else may follow later.
- After the package was built, upload, detection, assignment and restart were still manual work in operation.

## Trade-offs

| Decision | Reason | Price |
|---|---|---|
| Graph read-only | The reconciliation only needs read access to Autopilot identities, Entra devices and Intune devices | Applying the CSV and uploading the app stay manual |
| Names as a plan, writing only with `-Apply` | A plan can be reviewed, a wrong name on a device is no longer cheap to take back | One extra step per run |
| Backup before every write | The CSV is the only source for assigned numbers | Someone has to clean up old backup files |
| Append only | Existing names must never change | A mistake in an old row is not corrected automatically |
| Do not fill gaps | A free number may belong to a retired device | Numbers drift higher than the number of devices |
| Mapping with serial numbers in the CSV | The rename app reads it with built-in tools | The file belongs in a protected package, it contains serial numbers |

## Example

`pwsh -NoProfile -File ./code/examples/Invoke-NamingDemo.ps1` works through eight generated devices. Three have a row in the CSV, one has a name in Entra ID, one has a name in Intune, three are new. A ninth device has a different group tag and is left out.

```text
1. Numbers in use (CSV, Entra ID and Intune together)
1, 2, 3, 5, 7

2. Plan for group tag Standard, nothing is written

SerialNumber ComputerName Action Source
------------ ------------ ------ ------
LAB-SN-001   PC-0001      Keep   CSV
LAB-SN-002   PC-0002      Keep   CSV
LAB-SN-003   PC-0003      Keep   CSV
LAB-SN-004   PC-0008      New    Next free number
LAB-SN-005   PC-0005      Adopt  Entra ID
LAB-SN-006   PC-0009      New    Next free number
LAB-SN-007   PC-0007      Adopt  Intune
LAB-SN-008   PC-0010      New    Next free number
```

Numbers 4 and 6 stay free. A second run on the same data changes nothing. The full output is in `code/examples/expected-output.txt`.

## Tests

| Layer | How it is checked | Status |
|---|---|---|
| Reading names, numbers in use, plan, next free number, conflicts, repeat run | Pester with generated lists | 29 tests in the project |
| CSV with BOM, backup, append, no write without apply | Pester in a temporary folder | green |
| Graph query with paging, empty answer, empty Autopilot list | Pester, transport as a stand-in | green |
| Offline demo | Test compares the output with the stored file | green |
| PowerShell 7 on Linux | all tests | yes |
| Windows PowerShell 5.1 | code written for it, not tested | open |
| Graph, Intune, Autopilot, virtual machine | not tested | open, planned for part 2 |

## Running it

```powershell
Import-Module ./code/DeviceNaming.psm1
$inventory = Get-Content ./code/examples/lab-inventory.json -Raw | ConvertFrom-Json
$plan = New-NumberingPlan -Mapping @() -AutopilotDevice $inventory.autopilot `
    -EntraDevice $inventory.entra -IntuneDevice $inventory.intune -Prefix 'PC-' -GroupTag 'Standard'
$plan | Format-Table
Invoke-Pester ./code/tests -Output Detailed
```

With a real tenant, `Get-DeviceInventory -GraphGet { param($Uri) Invoke-MgGraphRequest -Method GET -Uri $Uri }` would fetch the lists. That is not tested here.
