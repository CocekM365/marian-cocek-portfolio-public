# Marian Cocek

[![CI](https://github.com/CocekM365/marian-cocek-portfolio-public/actions/workflows/ci.yml/badge.svg)](https://github.com/CocekM365/marian-cocek-portfolio-public/actions/workflows/ci.yml)

Infrastructure & Security Engineer, Microsoft Endpoint Management, Microsoft Security, PowerShell automation

> Language: English · [Deutsche Version](README.de.md) · [Language guide](LANGUAGES.md)

## About

I work on secure and repeatable IT processes around endpoints, Microsoft 365 and PowerShell with Microsoft Graph. This repository holds lab projects built on synthetic data, study notes and notes on Microsoft certifications.

Tests run offline with replaced transports under PowerShell 7 on Linux. A run against a real tenant is not part of the tests in this repository. The automated end-to-end test for Windows Autopilot in a virtual machine with Intune is planned and not yet done.

## Overview

```mermaid
flowchart LR
  CORE["Shared rules<br/>synthetic data, injected transports<br/>not checkable never counts as OK<br/>writing only as plan or dry run"]
  SEC["Checking security"]
  P05["05 M365 audit"]
  P06["06 Hardening roadmap"]
  P16["16 Hello for Business"]
  END["Endpoints"]
  P03["03 Autopilot"]
  P15["15 WDAC audit mode"]
  P21["21 Autopilot naming (part 1)"]
  P22["22 TeamViewer update (CVE)"]
  P17["17 App inventory"]
  P04["04 Apple to Intune"]
  P01["01 Support core"]
  AUT["Automation and CI"]
  P02["02 DevSecOps CI"]
  P14["14 Operational building blocks"]
  COL["Collaboration and Exchange"]
  P07["07 Quarantine"]
  P10["10 Provisioning"]
  P11["11 List reconciliation"]
  P12["12 Approval process"]
  P13["13 Hybrid and Exchange"]
  CORE --> SEC
  CORE --> END
  CORE --> AUT
  CORE --> COL
  SEC --> P05
  SEC --> P06
  SEC --> P16
  END --> P03
  END --> P15
  END --> P17
  END --> P21
  END --> P22
  END --> P04
  END --> P01
  AUT --> P02
  AUT --> P14
  COL --> P07
  COL --> P10
  COL --> P11
  COL --> P12
  COL --> P13

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class SEC,P06 blue;
  class P05,P16,P03,P15,P02,P21 green;
  class AUT,P14 amber;
  class COL,P07,P10,P11,P12,P13 red;
  class END,P17,P04,P01,P22 violet;
  class CORE gray;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## The three main projects

### 1. Read-only M365 security audit

[projects/05-m365-security-governance-audits](projects/05-m365-security-governance-audits/README.en.md)

Evaluation module for a read-only Microsoft 365 audit. Every check ends as OK, finding or not checkable, and the run status is kept apart. A sample report with synthetic data shows all three results side by side. Implemented are SPF with lookup counting per RFC 7208, DMARC, DKIM and a Conditional Access baseline. Defender, SharePoint and Purview are design only.

Scope and limits: for DMARC the code checks policy and rua but not sp, pct, adkim and aspf. For Conditional Access, administrator roles, guests and service principals are not evaluated separately. The SPF void lookup limit is missing. Read-only behaviour is backed by an AST test for known write patterns, which offers no guarantee.

Try it: `pwsh -NoProfile -File projects/05-m365-security-governance-audits/code/examples/Invoke-SampleAudit.ps1`

### 2. Windows Autopilot with Intune app deployment

[projects/03-autopilot-intune-app-deployment](projects/03-autopilot-intune-app-deployment/README.en.md)

Hybrid deployment with a rename app shipped as a Win32 app. The detection marker appears only after a successful rename, an old marker is removed first. An offline demo shows numbering with a test device left out, a rename with a stand-in action and a clean-up plan that keeps a device linked to an Autopilot identity. The page separates the detection error 0x87D1041C from the MSI error 1603.

Scope and limits: package build, assignments, profiles and hybrid join are described and exist as no code. The code is written for Windows PowerShell 5.1 and tested with PowerShell 7. The automated end-to-end test in a virtual machine with Intune is planned and not yet done.

Try it: `pwsh -NoProfile -File projects/03-autopilot-intune-app-deployment/code/examples/Invoke-OfflineDemo.ps1`

### 3. DevSecOps CI for PowerShell

[projects/02-powershell-modules-devsecops-ci](projects/02-powershell-modules-devsecops-ci/README.en.md)

The pipeline checks PowerShell scripts before release. A static gate objects to detected Graph write calls as long as a script is not individually approved. The release artifact is created only when the gate is green. Two examples ship with it, a green one with a read call and a red one with a write call. The workflow uploads test results and diagnostics as an artifact.

Scope and limits: the gate is a barrier against known patterns and no runtime control. It does not detect direct REST calls without the Graph module or reflection. The allowlist binds to the path, not to the content.

Try it: `pwsh -NoProfile -File projects/02-powershell-modules-devsecops-ci/code/Invoke-CiGate.ps1 -SourcePath projects/02-powershell-modules-devsecops-ci/code/examples/scripts-red -OutputPath out/red`

### New: Unique, ascending device names with Autopilot (part 1)

[projects/21-autopilot-sequential-device-naming](projects/21-autopilot-sequential-device-naming/README.en.md)

The solution runs in production. New devices should be set up hybrid through Autopilot and get a unique, ascending inventory number. With Microsoft Entra join, Autopilot can build the name from %SERIAL% or %RAND:x%. With hybrid join, the template is greyed out, and the Domain Join profile only assigns a prefix plus random characters. I therefore designed the assignment outside of Autopilot: a CSV, a read-only reconciliation with Entra ID and Intune through Graph, the number after the highest one in use, and gaps left empty on purpose. During pre-provisioning (White Glove), the domain join is completed with the random name from the Domain Join profile. A Win32 app then renames the device and restarts it.

![Overview: CSV, Graph, Entra ID, Intune and Win32 app up to the named device](projects/21-autopilot-sequential-device-naming/images/autopilot-architecture-overview.png)

The repository shows the naming logic with neutral test data, because company data does not belong in public. Packaging, upload and hybrid join are described and are not present as code in this folder. Part 2 is a CI/CD pipeline with a test VM and snapshot reset, planned and not built yet. The rename app itself is in [project 03](projects/03-autopilot-intune-app-deployment/README.en.md).

### WDAC in audit mode and Windows Hello for Business

[Project 15](projects/15-wdac-audit-mode-codeintegrity/README.en.md) evaluates CodeIntegrity events and uploads the CSV through Graph with a permission limited to one site. [Project 16](projects/16-whfb-cloud-kerberos-trust/README.en.md) checks readiness for cloud Kerberos trust and keeps finding and not checkable apart.

## All projects

| No. | Project | Focus |
|---|---|---|
| 01 | [PowerShell core for a support tool](projects/01-it-support-desktop-app/README.en.md) | exact matching, verified changes, runspaces |
| 02 | [DevSecOps CI for PowerShell scripts](projects/02-powershell-modules-devsecops-ci/README.en.md) | secret scan, AST gate for Graph write calls, release gate, green and red example |
| 03 | [Windows Autopilot and Intune app deployment](projects/03-autopilot-intune-app-deployment/README.en.md) | rename app, CSV with BOM, marker after success, clean-up plan as dry run |
| 04 | [Migrating Apple devices to Intune](projects/04-apple-devices-to-intune/README.en.md) | acceptance per stage, ADE sync with read-back |
| 05 | [Read-only M365 security audit](projects/05-m365-security-governance-audits/README.en.md) | SPF, DMARC, DKIM separately, Conditional Access baseline, sample report |
| 06 | [Hardening roadmap for Microsoft 365 E3](projects/06-m365-e3-hardening-roadmap/README.en.md) | licence matrix as a working basis, roadmap check |
| 07 | [Exchange: spam, quarantine and sender lists](projects/07-exchange-spam-quarantine-tabl/README.en.md) | export with windows and paging, TABL plan with dry run |
| 10 | [SharePoint sites and teams by request](projects/10-sharepoint-teams-provisioning-platform/README.en.md) | validation, plan, Azure Function entry |
| 11 | [SharePoint list reconciliation and transfer library](projects/11-sharepoint-intranet-transfer-list-sync/README.en.md) | reconciliation with protection against mass deletion |
| 12 | [Document libraries and approval process](projects/12-document-libraries-approval-process/README.en.md) | state machine with four-eyes rule |
| 13 | [Hybrid identity and Exchange](projects/13-hybrid-identity-exchange-migration/README.en.md) | SCP check, batch planning, automapping |
| 14 | [PowerShell building blocks for operational scripts](projects/14-operational-powershell-automation/README.en.md) | retry, safe file replace, CSV for Excel |
| 15 | [WDAC in audit mode](projects/15-wdac-audit-mode-codeintegrity/README.en.md) | evaluate CodeIntegrity events, upload through Graph with Sites.Selected |
| 16 | [Windows Hello for Business with cloud Kerberos trust](projects/16-whfb-cloud-kerberos-trust/README.en.md) | readiness check for devices and tenant |
| 17 | [Application inventory and update detection](projects/17-app-inventory-update-detection/README.en.md) | normalising, minimum versions, read-only batch requests |
| 19 | [Study paper: script share to Git and CI/CD](projects/19-thesis-script-share-to-git-devops/README.en.md) | method description, script inventory |
| 21 | [Windows Autopilot: unique, ascending device names (part 1)](projects/21-autopilot-sequential-device-naming/README.en.md) | in production use, reconciling CSV, Entra ID and Intune through Graph, number after the highest in use without filling gaps, Win32 app after hybrid join |
| 22 | [Updating TeamViewer Host to 15.84.7 with Intune (CVE-2026-125690)](projects/22-teamviewer-cve-intune-update/README.en.md) | draft, Win32 app with update script, detection and requirement script, pilot before rollout |

## More areas

- [Projects](projects/README.en.md), overview with notes on running the code
- [Cybersecurity studies](studium-cybersecurity/README.md), study notes on degree modules
- [Microsoft Learn](microsoft-learn/README.md), roadmaps and labs for certifications

## Running the tests

You need PowerShell 7, Pester 5 and PSScriptAnalyzer.

```powershell
pwsh -NoProfile -File tools/Invoke-PortfolioTests.ps1
pwsh -NoProfile -File tools/Test-PortfolioHygiene.ps1
```

The first call runs all Pester tests and PSScriptAnalyzer, currently 287 tests in the projects. The second scans the repository for data that must not be published, such as GUIDs, mail addresses, UNC paths and foreign domains. The GitHub Actions workflow runs both.

## Public content policy

This repository contains original study notes and lab code with invented data. It does not publish credentials, personal data, tenant exports, licensed courseware, original exam questions or answer keys. Names, domains and identifiers in the examples are invented.

## Contact

[LinkedIn](https://www.linkedin.com/in/marian-cocek-830973452/)

## Licence

MIT, see [LICENSE](LICENSE).
