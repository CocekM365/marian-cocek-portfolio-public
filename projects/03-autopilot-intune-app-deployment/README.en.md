# Windows Autopilot and Intune app deployment

> Language: English · [Deutsche Fassung](README.de.md)

Lab project with synthetic data. The code is written for Windows PowerShell 5.1 and tested with PowerShell 7 on Linux.

## Summary

How the running numbers are created is described in [project 21 (part 1)](../21-autopilot-sequential-device-naming/README.en.md).

Hybrid deployment of notebooks with a rename app shipped as a Win32 app. A CSV maps serial numbers to target names. The detection marker appears only after a successful rename. The clean-up of old device objects computes a plan as a dry run and leaves Autopilot identities and test devices alone.

## Scope and limits

- In the repository: numbering and CSV export, target name lookup, rename entry point with marker, clean-up plan, offline demo.
- Not in the repository: package build for the Win32 app, Intune assignments, Autopilot profiles and hybrid join. These parts are described in the diagram and exist as no code.
- The automated end-to-end test in a virtual machine with Intune is planned and not yet done.
- The clean-up plan only computes. A path that actually deletes objects is not part of the project.

## Approach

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

## Decisions

- Marker after success. The detection rule checks the marker and not the install path. An old marker is removed before every new run.
- CSV with BOM. The rename app reads the file under Windows PowerShell 5.1, which reads UTF-8 without BOM as ANSI. The script source stays plain ASCII.
- Duplicates are an error. If a serial number appears more than once in the mapping, the app does not rename.
- Hybrid join as the chosen scenario. The Microsoft documentation applies to the domain join through the Autopilot profile, the lab only covers naming.
- In the ESP only what is needed blocks. Every blocking app lengthens the setup.

### Detection after install and installer errors

Two failure patterns look alike and have different causes. 0x87D1041C is what Intune reports when the detection rule is not met after the installation. Marker, path or version comparison are the first things to check. MSI 1603 is a generic installer error. The cause is in the MSI log and not in the detection rule.

## Permissions and trade-offs

| Decision | Reason | Price |
|---|---|---|
| The rename app runs in device context | Renaming needs local rights | The mapping with the serial numbers sits on the device and belongs in a protected package |
| Mapping as CSV | The app reads it with built-in tools | No schema and no signature, the code checks uniqueness |
| Clean-up only as a plan | Deletion cannot be undone | A person runs the plan. Reading and deleting Entra devices would need separate permissions |
| Autopilot identity never in the plan | Removing it would force a new registration | Stale objects with a link stay until someone reviews them |

## Offline demo

`pwsh -NoProfile -File ./code/examples/Invoke-OfflineDemo.ps1` shows the mapping, a rename with a stand-in action and the clean-up plan. Nothing is renamed and no tenant is contacted.

```text
1. Mapping, device with group tag LabTest is left out

SerialNumber ComputerName
------------ ------------
LAB-SN-0001  NB0001
LAB-SN-0003  NB0002
LAB-SN-0004  NB0003

2. Rename for serial LAB-SN-0004, rename action is a stand-in
Status SUCCESS, DESKTOP-LAB01 to NB0003, marker present: True

3. Rename for serial LAB-SN-0002 (excluded device)
Status FAILURE, marker present: False, message: Serial number not in mapping: LAB-SN-0002

4. Cleanup plan (dry run)

DisplayName Action           Reason
----------- ------           ------
NB0001      Keep             Recently active
OLD-NB-07   Remove (dry run) No sign-in for 90 days or more
NB0009      Keep             Linked to Autopilot identity
```

## Test matrix

| Layer | How it is checked | State |
|---|---|---|
| Numbering, BOM, uniqueness, marker only after success, WhatIf, protection of the Autopilot identity | Pester with stand-in actions | 15 tests in the project |
| Offline demo | a test compares the output with the stored file | green |
| PowerShell 7 on Linux | all tests | yes |
| Windows PowerShell 5.1 | code written for it, not tested | open |
| Intune, Autopilot, virtual machine | not tested | open, end-to-end test planned |

## Run it

```powershell
Import-Module ./code/AutopilotRename.psm1
$devices = Get-Content ./code/examples/lab-devices.json -Raw | ConvertFrom-Json
$map = New-RenameMapping -Devices $devices -NamePrefix 'NB' -StartNumber 1 -ExcludeGroupTag 'LabTest'
$map | Format-Table
Invoke-Pester ./code/tests -Output Detailed
```
