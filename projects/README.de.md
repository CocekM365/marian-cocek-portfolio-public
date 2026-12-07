# Projekte

> Sprache: Deutsch · [English version](README.en.md)

Projekte mit synthetischen Daten aus den Bereichen Endpoint Management, Microsoft 365, Sicherheit, Automatisierung und DevSecOps. Jede Seite gibt es auf Deutsch und Englisch mit demselben Inhalt. Die drei ausführlichen Seiten sind 05 (Audit), 03 (Autopilot) und 02 (CI), dazu 15 (WDAC), 16 (Windows Hello for Business) und 21 (eindeutige, aufsteigende Autopilot-Namen, Teil 1). Alle anderen Seiten sind kürzer.

| Nr. | Projekt | Schwerpunkt |
|---|---|---|
| 01 | [PowerShell-Kern für ein Support-Werkzeug](01-it-support-desktop-app/README.de.md) | exakte Zuordnung, verifizierte Änderungen, Runspaces |
| 02 | [DevSecOps-CI für PowerShell-Skripte](02-powershell-modules-devsecops-ci/README.de.md) | Secret-Scan, AST-Gate für Graph-Schreibaufrufe, Release-Gate, grünes und rotes Beispiel |
| 03 | [Windows Autopilot und Intune-App-Bereitstellung](03-autopilot-intune-app-deployment/README.de.md) | Rename-App, CSV mit BOM, Marker nach Erfolg, Bereinigungsplan im Dry-Run |
| 04 | [Apple-Geräte nach Intune migrieren](04-apple-devices-to-intune/README.de.md) | Abnahme je Stufe, ADE-Sync mit Nachlesen |
| 05 | [M365-Security-Audit, rein lesend](05-m365-security-governance-audits/README.de.md) | SPF, DMARC, DKIM getrennt, Conditional-Access-Baseline, Beispielbericht |
| 06 | [Härtungsroadmap für Microsoft 365 E3](06-m365-e3-hardening-roadmap/README.de.md) | Lizenzmatrix als Arbeitsgrundlage, Roadmap-Prüfung |
| 07 | [Exchange: Spam, Quarantäne und Absenderlisten](07-exchange-spam-quarantine-tabl/README.de.md) | Export mit Fenstern und Paging, TABL-Plan mit Dry-Run |
| 10 | [SharePoint-Sites und Teams per Antrag](10-sharepoint-teams-provisioning-platform/README.de.md) | Validierung, Plan, Azure-Function-Einstieg |
| 11 | [SharePoint-Listenabgleich und Transferbibliothek](11-sharepoint-intranet-transfer-list-sync/README.de.md) | Abgleich mit Schutz vor Massenlöschung |
| 12 | [Dokumentbibliotheken und Freigabeprozess](12-document-libraries-approval-process/README.de.md) | Zustandsmaschine mit Vier-Augen-Prinzip |
| 13 | [Hybrid Identity und Exchange](13-hybrid-identity-exchange-migration/README.de.md) | SCP-Prüfung, Batch-Planung, Automapping |
| 14 | [PowerShell-Bausteine für Betriebsskripte](14-operational-powershell-automation/README.de.md) | Retry, sicheres Ersetzen von Dateien, CSV für Excel |
| 15 | [WDAC im Audit-Modus](15-wdac-audit-mode-codeintegrity/README.de.md) | CodeIntegrity-Ereignisse auswerten, Upload per Graph mit Sites.Selected |
| 16 | [Windows Hello for Business mit Cloud Kerberos Trust](16-whfb-cloud-kerberos-trust/README.de.md) | Bereitschaftsprüfung für Geräte und Mandant |
| 17 | [Anwendungsinventar und Update-Erkennung](17-app-inventory-update-detection/README.de.md) | Normalisieren, Mindestversionen, Batch-Anfragen nur lesend |
| 19 | [Studienarbeit: Skriptablage nach Git und CI/CD](19-thesis-script-share-to-git-devops/README.de.md) | Methodenbeschreibung, Skriptinventar |
| 21 | [Windows Autopilot: eindeutige, aufsteigende Gerätenamen (Teil 1)](21-autopilot-sequential-device-naming/README.de.md) | im Einsatz, Abgleich CSV, Entra ID und Intune per Graph, Nummer nach der höchsten belegten ohne Lücken zu füllen, Win32-App nach Hybrid-Join |
| 22 | [TeamViewer Host per Intune auf 15.84.7 aktualisieren (CVE-2026-125690)](22-teamviewer-cve-intune-update/README.de.md) | Entwurf, Win32-App mit Update-Skript, Detection- und Requirement-Skript, Pilot vor Rollout |

Die Nummern folgen der ursprünglichen Projektliste. Lücken in der Nummerierung sind gewollt.

## Code ausführen

Die Module brauchen PowerShell 7 (einige sind für Windows PowerShell 5.1 geschrieben, getestet wird mit PowerShell 7 unter Linux) und Pester 5.

```powershell
pwsh -NoProfile -File ../tools/Invoke-PortfolioTests.ps1
```
