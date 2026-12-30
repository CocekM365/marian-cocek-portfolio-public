# Marian Cocek

[![CI](https://github.com/CocekM365/marian-cocek-portfolio-public/actions/workflows/ci.yml/badge.svg)](https://github.com/CocekM365/marian-cocek-portfolio-public/actions/workflows/ci.yml)

Infrastructure & Security Engineer, Microsoft Endpoint Management, Microsoft Security, PowerShell automation

> Language: English · [Deutsche Version](README.de.md) · [Language guide](LANGUAGES.md)

## About

I work on the architecture and automation of IT operations and security processes for Windows endpoints and Microsoft 365. My main areas are Intune, Autopilot, Microsoft Entra ID, Microsoft Graph and PowerShell.

This portfolio documents selected technical solutions and architecture decisions from IT operations as anonymised reference implementations. Published examples contain neutral test data. Production tenant data and internal configuration are not published. The status of each project is stated at the top of its page.

Studies and Microsoft certifications have their own sections and are kept separate from the projects.

## Overview

```mermaid
flowchart LR
  CORE["Shared rules<br/>neutral test data, injected transports<br/>not checkable never counts as OK<br/>writing only as plan or dry run"]
  SEC["Checking security"]
  P05["05 M365 audit"]
  P06["06 Hardening roadmap"]
  P16["16 Hello for Business"]
  END["Endpoints"]
  P03["03 Autopilot"]
  P15["15 WDAC audit mode"]
  P21["21 Autopilot naming, central reference"]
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
  class END,P17,P04,P01 violet;
  class CORE gray;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## Focus areas

### Central reference: unique, ascending device names with Autopilot

[Project 21](projects/21-autopilot-sequential-device-naming/README.en.md)

New devices are set up hybrid through Windows Autopilot and are meant to carry a unique, ascending inventory number in their name. With hybrid join, the Domain Join profile only assigns a prefix with random characters, and %SERIAL% is not available there. I therefore designed the assignment outside of Autopilot: a CSV, a read-only reconciliation with Entra ID and Intune through Microsoft Graph and the next number after the highest in use, without filling gaps. After the hybrid join, a Win32 app sets the name and restarts the device. The device naming is in production use, and the repository shows the anonymised logic with neutral test data.

![Overview: CSV, Graph, Entra ID, Intune and Win32 app up to the named device](projects/21-autopilot-sequential-device-naming/images/autopilot-architecture-overview.png)

### Autopilot and Intune app deployment

[Project 03](projects/03-autopilot-intune-app-deployment/README.en.md) describes the matching rename app. Its detection marker appears only after a successful rename, and a clean-up plan computes old device objects as a dry run without touching Autopilot identities.

Sample run: `pwsh -NoProfile -File projects/03-autopilot-intune-app-deployment/code/examples/Invoke-SampleRun.ps1`

### Read-only M365 security audit

[Project 05](projects/05-m365-security-governance-audits/README.en.md) evaluates mail authentication and a Conditional Access baseline. Every check ends as OK, finding or not checkable, and a failed query never turns into OK. SPF is checked per RFC 7208 with recursive lookup counting.

Sample run: `pwsh -NoProfile -File projects/05-m365-security-governance-audits/code/examples/Invoke-SampleAudit.ps1`

### DevSecOps CI for PowerShell

[Project 02](projects/02-powershell-modules-devsecops-ci/README.en.md) shows a release gate that detects Graph write calls in the syntax tree and lets a script through only after individual approval. The release artifact is created only when the gate is green.

Sample run: `pwsh -NoProfile -File projects/02-powershell-modules-devsecops-ci/code/Invoke-CiGate.ps1 -SourcePath projects/02-powershell-modules-devsecops-ci/code/examples/scripts-red -OutputPath out/red`

### WDAC in audit mode and Windows Hello for Business

[Project 15](projects/15-wdac-audit-mode-codeintegrity/README.en.md) evaluates CodeIntegrity events and uploads the CSV through Graph with a permission limited to one site. [Project 16](projects/16-whfb-cloud-kerberos-trust/README.en.md) checks readiness for cloud Kerberos trust and keeps findings apart from items that cannot be checked.

## All projects

| No. | Project | Classification | Focus |
|---|---|---|---|
| 21 | [Windows Autopilot: unique, ascending device names (part 1)](projects/21-autopilot-sequential-device-naming/README.en.md) | in operation, anonymised logic | reconciling CSV, Entra ID and Intune through Graph, number after the highest in use without filling gaps, Win32 app after hybrid join |
| 01 | [PowerShell core for a support tool](projects/01-it-support-desktop-app/README.en.md) | in operation, generic version | exact matching, verified changes, runspaces |
| 02 | [DevSecOps CI for PowerShell scripts](projects/02-powershell-modules-devsecops-ci/README.en.md) | in operation, reference implementation | secret scan, AST gate for Graph write calls, release gate, green and red example |
| 03 | [Windows Autopilot and Intune app deployment](projects/03-autopilot-intune-app-deployment/README.en.md) | in operation, anonymised logic | rename app, CSV with BOM, marker after success, clean-up plan as dry run |
| 04 | [Migrating Apple devices to Intune](projects/04-apple-devices-to-intune/README.en.md) | in operation for new devices, reference implementation | acceptance per stage, ADE sync with read-back |
| 05 | [Read-only M365 security audit](projects/05-m365-security-governance-audits/README.en.md) | reference implementation | SPF, DMARC, DKIM separately, Conditional Access baseline, sample report |
| 06 | [Hardening roadmap for Microsoft 365 E3](projects/06-m365-e3-hardening-roadmap/README.en.md) | reference implementation | licence matrix as a working basis, roadmap check |
| 07 | [Exchange: spam, quarantine and sender lists](projects/07-exchange-spam-quarantine-tabl/README.en.md) | in operation, generic version | export with windows and paging, TABL plan with dry run |
| 10 | [SharePoint sites and teams by request](projects/10-sharepoint-teams-provisioning-platform/README.en.md) | architecture concept with reference code | validation, plan, Azure Function entry |
| 11 | [SharePoint list reconciliation and transfer library](projects/11-sharepoint-intranet-transfer-list-sync/README.en.md) | reference implementation | reconciliation with protection against mass deletion |
| 12 | [Document libraries and approval process](projects/12-document-libraries-approval-process/README.en.md) | reference implementation | state machine with four-eyes rule |
| 13 | [Hybrid identity and Exchange](projects/13-hybrid-identity-exchange-migration/README.en.md) | reference implementation | SCP check, batch planning, automapping |
| 14 | [PowerShell building blocks for operational scripts](projects/14-operational-powershell-automation/README.en.md) | generic building blocks | retry, safe file replace, CSV for Excel |
| 15 | [WDAC in audit mode](projects/15-wdac-audit-mode-codeintegrity/README.en.md) | reference implementation | evaluate CodeIntegrity events, upload through Graph with Sites.Selected |
| 16 | [Windows Hello for Business with cloud Kerberos trust](projects/16-whfb-cloud-kerberos-trust/README.en.md) | technical readiness check | readiness check for devices and tenant |
| 17 | [Application inventory and update detection](projects/17-app-inventory-update-detection/README.en.md) | reference implementation | normalising, minimum versions, read-only batch requests |
| 19 | [Study paper: script share to Git and CI/CD](projects/19-thesis-script-share-to-git-devops/README.en.md) | study project | method description, script inventory |
| 23 | [Security check for Microsoft 365: tools and guide](projects/23-security-scan-tools-and-guide/README.en.md) | guide and tool collection | read-only check of Microsoft 365 with Secure Score, Maester, ScubaGear and Graph, plus mail domain, servers, Active Directory and backups |

## Studies and certifications

- [Cybersecurity studies](studium-cybersecurity/README.md), study notes on degree modules
- [Microsoft Learn](microsoft-learn/README.md), roadmaps and exercises for Microsoft certifications

## Running the tests

You need PowerShell 7, Pester 5 and PSScriptAnalyzer.

```powershell
pwsh -NoProfile -File tools/Invoke-PortfolioTests.ps1
pwsh -NoProfile -File tools/Test-PortfolioHygiene.ps1
```

The first call runs all Pester tests and PSScriptAnalyzer. The tests check the published logic under PowerShell 7 with neutral test data and replaced interfaces. They are no proof of a run against a production Microsoft 365 tenant. The second call scans the repository for data that must not be published, such as GUIDs, mail addresses, UNC paths and foreign domains. The GitHub Actions workflow runs both.

## Public content policy

This repository contains original implementations and study notes with invented sample data. It does not publish credentials, personal data, tenant exports, internal configuration, licensed courseware, original exam questions or answer keys. Names, domains and identifiers in the examples are invented.

## Contact

[LinkedIn](https://www.linkedin.com/in/marian-cocek/)

## Licence

MIT, see [LICENSE](LICENSE).
