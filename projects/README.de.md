# Projekte

> Sprache: Deutsch · [English version](README.en.md)

Die Projekte dokumentieren ausgewählte Lösungen, Architekturentscheidungen und technische Prüfverfahren aus Endpoint Management, Microsoft 365, IT-Sicherheit und DevSecOps. Was im Betrieb eingesetzt wird, ist in der Spalte Einordnung so gekennzeichnet. Die veröffentlichten Implementierungen enthalten anonymisierte Logik und neutrale Beispieldaten. Produktive Tenant-Daten und interne Konfigurationen gehören nicht dazu. Umfang und Testabdeckung beschreibt jede Projektseite selbst.

Zentrale Referenz ist [Projekt 21](21-autopilot-sequential-device-naming/README.de.md): eindeutige, aufsteigende Gerätenamen für Windows Autopilot im Hybrid-Join, abgeglichen über CSV, Entra ID und Intune. Die Seite zeigt Ausgangslage, verworfenen ersten Ansatz und die Architekturentscheidungen dahinter.

| Nr. | Projekt | Einordnung | Schwerpunkt |
|---|---|---|---|
| 21 | [Windows Autopilot: eindeutige, aufsteigende Gerätenamen (Teil 1)](21-autopilot-sequential-device-naming/README.de.md) | im Betrieb, anonymisierte Logik | Abgleich CSV, Entra ID und Intune per Graph, Nummer nach der höchsten belegten ohne Lücken zu füllen, Win32-App nach Hybrid-Join |
| 01 | [PowerShell-Kern für ein Support-Werkzeug](01-it-support-desktop-app/README.de.md) | im Betrieb, generische Fassung | exakte Zuordnung, verifizierte Änderungen, Runspaces |
| 02 | [DevSecOps-CI für PowerShell-Skripte](02-powershell-modules-devsecops-ci/README.de.md) | im Betrieb, Referenzimplementierung | Secret-Scan, AST-Gate für Graph-Schreibaufrufe, Release-Gate, grünes und rotes Beispiel |
| 03 | [Windows Autopilot und Intune-App-Bereitstellung](03-autopilot-intune-app-deployment/README.de.md) | im Betrieb, anonymisierte Logik | Rename-App, CSV mit BOM, Marker nach Erfolg, Bereinigungsplan im Dry-Run |
| 04 | [Apple-Geräte nach Intune migrieren](04-apple-devices-to-intune/README.de.md) | im Betrieb für neue Geräte, Referenzimplementierung | Abnahme je Stufe, ADE-Sync mit Nachlesen |
| 05 | [M365-Security-Audit, rein lesend](05-m365-security-governance-audits/README.de.md) | Referenzimplementierung | SPF, DMARC, DKIM getrennt, Conditional-Access-Baseline, Beispielbericht |
| 06 | [Härtungsroadmap für Microsoft 365 E3](06-m365-e3-hardening-roadmap/README.de.md) | Referenzimplementierung | Lizenzmatrix als Arbeitsgrundlage, Roadmap-Prüfung |
| 07 | [Exchange: Spam, Quarantäne und Absenderlisten](07-exchange-spam-quarantine-tabl/README.de.md) | im Betrieb, generische Fassung | Export mit Fenstern und Paging, TABL-Plan mit Dry-Run |
| 10 | [SharePoint-Sites und Teams per Antrag](10-sharepoint-teams-provisioning-platform/README.de.md) | Architekturkonzept mit Referenzcode | Validierung, Plan, Azure-Function-Einstieg |
| 11 | [SharePoint-Listenabgleich und Transferbibliothek](11-sharepoint-intranet-transfer-list-sync/README.de.md) | Referenzimplementierung | Abgleich mit Schutz vor Massenlöschung |
| 12 | [Dokumentbibliotheken und Freigabeprozess](12-document-libraries-approval-process/README.de.md) | Referenzimplementierung | Zustandsmaschine mit Vier-Augen-Prinzip |
| 13 | [Hybrid Identity und Exchange](13-hybrid-identity-exchange-migration/README.de.md) | Referenzimplementierung | SCP-Prüfung, Batch-Planung, Automapping |
| 14 | [PowerShell-Bausteine für Betriebsskripte](14-operational-powershell-automation/README.de.md) | generische Bausteine | Retry, sicheres Ersetzen von Dateien, CSV für Excel |
| 15 | [WDAC im Audit-Modus](15-wdac-audit-mode-codeintegrity/README.de.md) | Referenzimplementierung | CodeIntegrity-Ereignisse auswerten, Upload per Graph mit Sites.Selected |
| 16 | [Windows Hello for Business mit Cloud Kerberos Trust](16-whfb-cloud-kerberos-trust/README.de.md) | technische Bereitschaftsprüfung | Bereitschaftsprüfung für Geräte und Mandant |
| 17 | [Anwendungsinventar und Update-Erkennung](17-app-inventory-update-detection/README.de.md) | Referenzimplementierung | Normalisieren, Mindestversionen, Batch-Anfragen nur lesend |
| 19 | [Studienarbeit: Skriptablage nach Git und CI/CD](19-thesis-script-share-to-git-devops/README.de.md) | Studienprojekt | Methodenbeschreibung, Skriptinventar |
| 23 | [Sicherheitsprüfung für Microsoft 365: Werkzeuge und Anleitung](23-security-scan-tools-and-guide/README.de.md) | Anleitung und Werkzeugsammlung | lesende Prüfung von Microsoft 365 mit Secure Score, Maester, ScubaGear und Graph, dazu Mail-Domäne, Server, Active Directory und Backups |

Die Nummern folgen der ursprünglichen Projektliste. Lücken in der Nummerierung sind gewollt.

## Code ausführen

Die Module brauchen PowerShell 7 und Pester 5. Einige sind für Windows PowerShell 5.1 geschrieben, die Tests in diesem Repository laufen unter PowerShell 7 auf Linux.

```powershell
pwsh -NoProfile -File ../tools/Invoke-PortfolioTests.ps1
```
