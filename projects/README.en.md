# Projects

> Language: English · [Deutsche Version](README.de.md)

The projects document selected solutions, architecture decisions and technical verification methods across endpoint management, Microsoft 365, IT security and DevSecOps. Whatever is used in operation is marked as such in the column Classification. Published implementations contain anonymised logic and neutral sample data. Production tenant data and internal configuration are not included. Scope and test coverage are described on each project page.

The central reference is [project 21](21-autopilot-sequential-device-naming/README.en.md): unique, ascending device names for Windows Autopilot with hybrid join, reconciled across CSV, Entra ID and Intune. The page shows the starting point, the discarded first approach and the architecture decisions behind it.

| No. | Project | Classification | Focus |
|---|---|---|---|
| 21 | [Windows Autopilot: unique, ascending device names (part 1)](21-autopilot-sequential-device-naming/README.en.md) | in operation, anonymised logic | reconciling CSV, Entra ID and Intune through Graph, number after the highest in use without filling gaps, Win32 app after hybrid join |
| 01 | [PowerShell core for a support tool](01-it-support-desktop-app/README.en.md) | in operation, generic version | exact matching, verified changes, runspaces |
| 02 | [DevSecOps CI for PowerShell scripts](02-powershell-modules-devsecops-ci/README.en.md) | in operation, reference implementation | secret scan, AST gate for Graph write calls, release gate, green and red example |
| 03 | [Windows Autopilot and Intune app deployment](03-autopilot-intune-app-deployment/README.en.md) | in operation, anonymised logic | rename app, CSV with BOM, marker after success, clean-up plan as dry run |
| 04 | [Migrating Apple devices to Intune](04-apple-devices-to-intune/README.en.md) | in operation for new devices, reference implementation | acceptance per stage, ADE sync with read-back |
| 05 | [Read-only M365 security audit](05-m365-security-governance-audits/README.en.md) | reference implementation | SPF, DMARC, DKIM separately, Conditional Access baseline, sample report |
| 06 | [Hardening roadmap for Microsoft 365 E3](06-m365-e3-hardening-roadmap/README.en.md) | reference implementation | licence matrix as a working basis, roadmap check |
| 07 | [Exchange: spam, quarantine and sender lists](07-exchange-spam-quarantine-tabl/README.en.md) | in operation, generic version | export with windows and paging, TABL plan with dry run |
| 10 | [SharePoint sites and teams by request](10-sharepoint-teams-provisioning-platform/README.en.md) | architecture concept with reference code | validation, plan, Azure Function entry |
| 11 | [SharePoint list reconciliation and transfer library](11-sharepoint-intranet-transfer-list-sync/README.en.md) | reference implementation | reconciliation with protection against mass deletion |
| 12 | [Document libraries and approval process](12-document-libraries-approval-process/README.en.md) | reference implementation | state machine with four-eyes rule |
| 13 | [Hybrid identity and Exchange](13-hybrid-identity-exchange-migration/README.en.md) | reference implementation | SCP check, batch planning, automapping |
| 14 | [PowerShell building blocks for operational scripts](14-operational-powershell-automation/README.en.md) | generic building blocks | retry, safe file replace, CSV for Excel |
| 15 | [WDAC in audit mode](15-wdac-audit-mode-codeintegrity/README.en.md) | reference implementation | evaluate CodeIntegrity events, upload through Graph with Sites.Selected |
| 16 | [Windows Hello for Business with cloud Kerberos trust](16-whfb-cloud-kerberos-trust/README.en.md) | technical readiness check | readiness check for devices and tenant |
| 17 | [Application inventory and update detection](17-app-inventory-update-detection/README.en.md) | reference implementation | normalising, minimum versions, read-only batch requests |
| 19 | [Study paper: script share to Git and CI/CD](19-thesis-script-share-to-git-devops/README.en.md) | study project | method description, script inventory |
| 23 | [Security check for Microsoft 365: tools and guide](23-security-scan-tools-and-guide/README.en.md) | guide and tool collection | read-only check of Microsoft 365 with Secure Score, Maester, ScubaGear and Graph, plus mail domain, servers, Active Directory and backups |

The numbers follow the original project list. Gaps in the numbering are intentional.

## Running the code

The modules need PowerShell 7 and Pester 5. Some are written for Windows PowerShell 5.1, and the tests in this repository run under PowerShell 7 on Linux.

```powershell
pwsh -NoProfile -File ../tools/Invoke-PortfolioTests.ps1
```
