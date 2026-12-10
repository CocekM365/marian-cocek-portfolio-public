# Windows Autopilot and Intune app deployment

> Language: English · [Deutsche Fassung](README.de.md)

In operation, new laptops are provisioned hybrid through Windows Autopilot, and a Win32 app then sets the device name. This folder contains the anonymised logic for it with neutral test data: the mapping through a CSV, the rename with a detection marker and a clean-up plan that only computes. The code is written for Windows PowerShell 5.1. The tests in this repository run under PowerShell 7 on Linux.

How the running numbers are created is described in [project 21](../21-autopilot-sequential-device-naming/README.en.md).

## Flow on the device

```mermaid
flowchart LR
  CSV["Mapping<br/>serial number to name<br/>CSV with BOM"]
  APP["Rename app<br/>Win32, Windows PowerShell 5.1"]
  Q{"Serial number<br/>unique in the mapping?"}
  REN["Rename"]
  R{"Rename<br/>successful?"}
  MARK["Write marker<br/>detection reports installed"]
  FAIL["FAILURE<br/>no marker"]
  CLEAN["Clean-up plan<br/>dry run"]
  KEEP["Keep<br/>Autopilot identity,<br/>linked device, test devices"]
  DEL["Remove in dry run<br/>stale objects only"]
  CSV --> APP
  APP --> Q
  Q -->|yes| REN
  Q -->|no| FAIL
  REN --> R
  R -->|yes| MARK
  R -->|no| FAIL
  CLEAN --> KEEP
  CLEAN --> DEL

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class APP,REN blue;
  class MARK,KEEP green;
  class Q,R amber;
  class FAIL,DEL red;
  class CLEAN violet;
  class CSV gray;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## Why the marker appears only after success

The detection rule in Intune checks a marker and not the install path. The app writes it only after the rename has worked and removes an old marker before every new run. As long as the name is wrong, Intune therefore does not report the app as installed.

The mapping is a CSV with BOM, because Windows PowerShell 5.1 reads a UTF-8 file without BOM as ANSI. The script source stays plain ASCII. If a serial number appears more than once in the mapping, the app does not rename the device, because it cannot decide which name applies.

The Microsoft documentation applies to the domain join through the Autopilot profile, and this folder only covers naming. In the Enrollment Status Page only the apps needed for the first start block, because every blocking app lengthens the setup.

## Two failure patterns that look alike

0x87D1041C is what Intune reports when the detection rule is not met after the installation. Marker, path or version comparison are then the first things to check. MSI 1603, on the other hand, is a generic installer error whose cause is in the MSI log and not in the detection rule.

## Trade-offs

| Decision | Reason | Consequence |
|---|---|---|
| The rename app runs in device context | Renaming needs local rights | The mapping with the serial numbers sits on the device and belongs in a protected package |
| Mapping as CSV | The app reads it with built-in tools | No schema and no signature, the code checks uniqueness |
| Clean-up only as a plan | Deletion cannot be undone | A person runs the plan. Reading and deleting Entra devices would need separate permissions |
| Autopilot identity never in the plan | Removing it would force a new registration | Stale objects with a link stay until someone reviews them |

## What this folder contains

The repository holds numbering and CSV export, the target name lookup, the rename entry point with marker, the clean-up plan and a sample run. Packaging of the Win32 app, Intune assignments, Autopilot profiles and hybrid join are described in the diagram and are not included as code. The clean-up plan only computes, and a path that actually deletes objects is not part of it.

## Sample run

`pwsh -NoProfile -File ./code/examples/Invoke-SampleRun.ps1` shows the mapping, a rename with a stand-in action and the clean-up plan. Nothing is renamed and no tenant is contacted.

```text
1. Mapping, device with group tag SampleTag is left out

SerialNumber ComputerName
------------ ------------
SN-TEST-0001 NB0001
SN-TEST-0003 NB0002
SN-TEST-0004 NB0003

2. Rename for serial SN-TEST-0004, rename action is a stand-in
Status SUCCESS, DESKTOP-TEST01 to NB0003, marker present: True

3. Rename for serial SN-TEST-0002 (excluded device)
Status FAILURE, marker present: False, message: Serial number not in mapping: SN-TEST-0002

4. Cleanup plan (dry run)

DisplayName Action           Reason
----------- ------           ------
NB0001      Keep             Recently active
OLD-NB-07   Remove (dry run) No sign-in for 90 days or more
NB0009      Keep             Linked to Autopilot identity
```

## Tests

| Level | How it is checked | Status |
|---|---|---|
| Numbering, BOM, uniqueness, marker only after success, WhatIf, protection of the Autopilot identity | Pester with stand-in actions | 15 tests in the project |
| Sample run | a test compares the output with the stored file | green |
| PowerShell 7 on Linux | all tests | green |
| Windows PowerShell 5.1 | target platform in operation, not tested automatically here | in operation |
| Intune, Autopilot, virtual machine | in operation, not tested automatically here | end-to-end test planned as the next step |

## Running it

```powershell
Import-Module ./code/AutopilotRename.psm1
$devices = Get-Content ./code/examples/sample-devices.json -Raw | ConvertFrom-Json
$map = New-RenameMapping -Devices $devices -NamePrefix 'NB' -StartNumber 1 -ExcludeGroupTag 'SampleTag'
$map | Format-Table
Invoke-Pester ./code/tests -Output Detailed
```
