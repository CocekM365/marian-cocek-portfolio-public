# Windows Autopilot: unique, ascending device names from CSV and Graph (part 1)

> Language: English · [Deutsche Fassung](README.de.md)

The solution runs in production. This repository shows the naming logic with neutral test data, because company data does not belong in public. The target platform is Windows PowerShell 5.1. The tests run with PowerShell 7 on Linux. Windows PowerShell 5.1 is not tested in this repository.

![Overview: CSV, Microsoft Graph, Entra ID, Intune and Win32 app up to the named device](images/autopilot-architecture-overview.png)

## Starting point and requirement

New laptops were meant to be set up hybrid through Windows Autopilot and to get a name with a unique, ascending inventory number, for example PC-0042. The prefix here is a placeholder.

With Microsoft Entra join, Autopilot can set the name from a template, with %SERIAL% or %RAND:x%. x sets the number of random digits. With hybrid join, that template is greyed out in the Autopilot profile. The Domain Join profile only takes a prefix, and the remaining characters are generated at random. %SERIAL% is not available there. See [Autopilot profiles](https://learn.microsoft.com/en-us/autopilot/profiles) and the [Domain Join profile](https://learn.microsoft.com/en-us/mem/intune/configuration/domain-join-configure).

Before that, the name depended on who set the device up. I designed the assignment outside of Autopilot and automated it. The solution is in production use.

Hybrid join is a requirement of the existing environment here. For new devices, Microsoft recommends cloud-native Microsoft Entra join.

The rename app, the detection marker and the cleanup plan are described in [project 03](../03-autopilot-intune-app-deployment/README.en.md).

## Architecture decisions

I placed the number outside of Intune, because the hybrid profile cannot issue a unique, ascending inventory number.

Reconciliation uses three sources: the existing CSV, Entra ID and Intune. I discarded the first approach of simply counting up the list. Entra ID already held numbers that were missing from the list. A new device could otherwise have received a name that another device already carries. A number is therefore in use when it appears in the union of all three sources.

Existing CSV rows stay. If a device does not yet have a row in the CSV, the plan adopts a valid name from Entra ID or Intune. Entra ID takes precedence over Intune. Only when both are missing does it assign the highest number in use plus one. I deliberately do not fill gaps. A free number may belong to a device that is just out of service. Two devices with the same number are a conflict, and then nothing is written.

Graph is used read-only. The reconciliation only needs read access to Autopilot identities, Entra devices and Intune devices. Applying the plan to the CSV and uploading the app stay manual.

Without `-Apply` the result is only a plan. With `-Apply` rows are only appended, and the old file is backed up first. An empty device list or a missing Graph answer stops the run. An empty answer must not be treated as "nothing to do".

According to the Microsoft documentation, hybrid-join pre-provisioning does not need connectivity to a domain controller. The domain join is supposed to happen only in the user flow. That is stated in the [technician flow for hybrid pre-provisioning](https://learn.microsoft.com/en-us/autopilot/tutorial/pre-provisioning/hybrid-azure-ad-join-technician-flow). In operation it looks different: if the domain controller is reachable during the technician phase, the domain join is already completed there with the random name from the Domain Join profile. The rename builds on exactly that. A Win32 app then renames the device and restarts it. Nobody types the name in by hand. Cleanup is performed only after the dry run has been reviewed. The plan for that is in project 03.

The CSV is UTF-8 with BOM so Windows PowerShell 5.1 reads it correctly. The source text stays plain ASCII. I reject serial numbers with special characters, so a serial number cannot change the CSV structure.

## Components and data flow

```mermaid
flowchart LR
  CSV["CSV<br/>serial number and name"]
  GRAPH["Graph queries<br/>Autopilot identities, Entra ID and Intune"]
  NUM["Number after the highest in use<br/>gaps stay empty"]
  NAMEDCSV["Extended naming CSV"]
  JOIN["Hybrid join with a random name<br/>during pre-provisioning<br/>(White Glove)"]
  APP["Win32 app<br/>sets the name"]
  CSV --> NUM
  GRAPH --> NUM
  NUM --> NAMEDCSV
  NAMEDCSV --> APP
  JOIN --> APP

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class CSV gray;
  class GRAPH,NAMEDCSV violet;
  class NUM blue;
  class JOIN amber;
  class APP green;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

In the repository are the numbering logic, the plan, reading the three device lists through an injected Graph transport, CSV backup and append, and an offline demo. Packaging of the Win32 app, upload, assignments, Autopilot profiles, the Intune Connector for Active Directory and the hybrid join itself are described and are not present as code in this folder.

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

![Provisioning with Autopilot, pre-provisioning (White Glove), hybrid join and the rename app](images/autopilot-provisioning.png)

```mermaid
flowchart LR
  REG["Registration<br/>hardware hash in Autopilot<br/>set group tag"]
  GRP["Dynamic device group<br/>Autopilot and join profile<br/>are assigned to the group"]
  CON{"Intune Connector for Active Directory<br/>available?"}
  DC{"Device reaches the<br/>domain controller?"}
  JOIN["Hybrid join<br/>with a random name"]
  JFAIL["Join fails<br/>before the rename"]
  CSVN["Naming CSV<br/>from the reconciliation"]
  APP["Rename Win32 app<br/>sets the name from the CSV"]
  RST["Restart"]
  DET["Detection"]
  REG --> GRP
  GRP --> CON
  CON -->|no| JFAIL
  CON -->|yes| DC
  DC -->|yes| JOIN
  DC -->|no| JFAIL
  JOIN --> APP
  CSVN --> APP
  APP --> RST
  RST --> DET

  subgraph WG["Pre-provisioning (White Glove)"]
    CON
    DC
    JOIN
    APP
    RST
    DET
  end

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class REG,GRP gray;
  class CON,DC amber;
  class JOIN blue;
  class JFAIL red;
  class CSVN violet;
  class APP,RST,DET green;
  class WG gray;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## Prerequisites

The target platform is Windows PowerShell 5.1. The tests run with PowerShell 7 on Linux. Windows PowerShell 5.1 is not tested in this repository.

Graph queries must run under the PowerShell version that can load the required module. The published code queries Graph only through GET. The transport is injected from the outside.

The three queries need at least these read permissions, each as an application or delegated permission:

- `DeviceManagementServiceConfig.Read.All` for `/v1.0/deviceManagement/windowsAutopilotDeviceIdentities`
- `Device.Read.All` for `/v1.0/devices`
- `DeviceManagementManagedDevices.Read.All` for `/v1.0/deviceManagement/managedDevices`

## CSV format

The file has the columns `SerialNumber` and `ComputerName` and is written as UTF-8 with BOM. Serial numbers may use A-Z, a-z, 0-9, dot, underscore and hyphen, at most 64 characters.

## Operations and production failures

I observed these points in production use.

PowerShell 5.1 without the Graph module returned 0 devices. Graph queries must run under the PowerShell version that can load the required module. Without a sign-in the script must not carry on with an empty list. In the published code, `Get-DeviceInventory` then stops with an error message.

The rename failed with error 1603 because an existing AD computer account with dependent objects was in the way. That depends on the environment and is not reproduced in the test data.

Hybrid join requires an available Intune Connector for Active Directory. The hybrid join has to be in place before the rename app runs.

Cleanup is performed only after the dry run has been reviewed. Orphaned objects are handled with a narrow filter and a restore check, and the Autopilot hash and the linked Entra device stay. The plan for this is in project 03.

With hybrid join, there can temporarily be two Entra device objects: the object prepared by Autopilot and the hybrid object synced later. In the ESP only the required apps block, and everything else may follow later. After the package was built, upload, detection and assignment were still manual work in operation.

## Limits

Graph is queried read-only. The published code writes nothing to the tenant. Devices without a domain join, that exist only in Entra ID, are not covered by the scheme. The prefix PC- and all serial numbers in this repository are placeholders.

Windows PowerShell 5.1 is not tested in this repository. A run against a real tenant, Intune or Autopilot is also not tested here.

## What the tests cover

Under PowerShell 7 on Linux, 29 Pester tests run, all green.

They check reading valid names, the union of numbers in use from CSV, Entra ID and Intune, the plan (keep, adopt, new number, conflict, group tag, empty list, duplicate and invalid serial numbers, a repeat run on the same data), writing the CSV (BOM, backup, append only, no write without `-Apply`) and the Graph transport (paging, missing answer, empty Autopilot list). The offline demo is compared with a stored output file.

Still open are Windows PowerShell 5.1 and a run against Graph, Intune, Autopilot or a test VM. That belongs to part 2.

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

## Roadmap, part 2

In part 2 I plan a CI/CD pipeline that tests every change on a test VM with a snapshot reset. That is planned. What exists so far is the scaffold, not the full run.
