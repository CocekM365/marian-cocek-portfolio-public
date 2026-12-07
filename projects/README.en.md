# Projects

> Language: English · [Deutsche Version](README.de.md)

Projects with synthetic data from endpoint management, Microsoft 365, security, automation and DevSecOps. Every page exists in German and English with the same content. The three detailed pages are 05 (audit), 03 (Autopilot) and 02 (CI), plus 15 (WDAC), 16 (Windows Hello for Business) and 21 (unique, ascending Autopilot names, part 1). All other pages are shorter.

| No. | Project | Focus |
|---|---|---|
| 01 | [PowerShell core for a support tool](01-it-support-desktop-app/README.en.md) | exact matching, verified changes, runspaces |
| 02 | [DevSecOps CI for PowerShell scripts](02-powershell-modules-devsecops-ci/README.en.md) | secret scan, AST gate for Graph write calls, release gate, green and red example |
| 03 | [Windows Autopilot and Intune app deployment](03-autopilot-intune-app-deployment/README.en.md) | rename app, CSV with BOM, marker after success, clean-up plan as dry run |
| 04 | [Migrating Apple devices to Intune](04-apple-devices-to-intune/README.en.md) | acceptance per stage, ADE sync with read-back |
| 05 | [Read-only M365 security audit](05-m365-security-governance-audits/README.en.md) | SPF, DMARC, DKIM separately, Conditional Access baseline, sample report |
| 06 | [Hardening roadmap for Microsoft 365 E3](06-m365-e3-hardening-roadmap/README.en.md) | licence matrix as a working basis, roadmap check |
| 07 | [Exchange: spam, quarantine and sender lists](07-exchange-spam-quarantine-tabl/README.en.md) | export with windows and paging, TABL plan with dry run |
| 10 | [SharePoint sites and teams by request](10-sharepoint-teams-provisioning-platform/README.en.md) | validation, plan, Azure Function entry |
| 11 | [SharePoint list reconciliation and transfer library](11-sharepoint-intranet-transfer-list-sync/README.en.md) | reconciliation with protection against mass deletion |
| 12 | [Document libraries and approval process](12-document-libraries-approval-process/README.en.md) | state machine with four-eyes rule |
| 13 | [Hybrid identity and Exchange](13-hybrid-identity-exchange-migration/README.en.md) | SCP check, batch planning, automapping |
| 14 | [PowerShell building blocks for operational scripts](14-operational-powershell-automation/README.en.md) | retry, safe file replace, CSV for Excel |
| 15 | [WDAC in audit mode](15-wdac-audit-mode-codeintegrity/README.en.md) | evaluate CodeIntegrity events, upload through Graph with Sites.Selected |
| 16 | [Windows Hello for Business with cloud Kerberos trust](16-whfb-cloud-kerberos-trust/README.en.md) | readiness check for devices and tenant |
| 17 | [Application inventory and update detection](17-app-inventory-update-detection/README.en.md) | normalising, minimum versions, read-only batch requests |
| 19 | [Study paper: script share to Git and CI/CD](19-thesis-script-share-to-git-devops/README.en.md) | method description, script inventory |
| 21 | [Windows Autopilot: unique, ascending device names (part 1)](21-autopilot-sequential-device-naming/README.en.md) | in production use, reconciling CSV, Entra ID and Intune through Graph, number after the highest in use without filling gaps, Win32 app after hybrid join |
| 22 | [Updating TeamViewer Host to 15.84.7 with Intune (CVE-2026-125690)](22-teamviewer-cve-intune-update/README.en.md) | draft, Win32 app with update script, detection and requirement script, pilot before rollout |

The numbers follow the original project list. Gaps in the numbering are intentional.

## Running the code

The modules need PowerShell 7 (some are written for Windows PowerShell 5.1, tests run with PowerShell 7 on Linux) and Pester 5.

```powershell
pwsh -NoProfile -File ../tools/Invoke-PortfolioTests.ps1
```
