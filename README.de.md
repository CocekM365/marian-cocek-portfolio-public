# Marian Cocek

[![CI](https://github.com/CocekM365/marian-cocek-portfolio-public/actions/workflows/ci.yml/badge.svg)](https://github.com/CocekM365/marian-cocek-portfolio-public/actions/workflows/ci.yml)

Infrastructure & Security Engineer, Microsoft Endpoint Management, Microsoft Security, PowerShell-Automatisierung

> Sprache: Deutsch · [English version](README.md) · [Sprachführer](LANGUAGES.md)

## Über mich

Ich arbeite an der Architektur und Automatisierung von IT-Betriebs- und Sicherheitsprozessen für Windows-Endgeräte und Microsoft 365. Schwerpunkte sind Intune, Autopilot, Microsoft Entra ID, Microsoft Graph und PowerShell.

Dieses Portfolio dokumentiert ausgewählte technische Lösungen und Architekturentscheidungen aus dem IT-Betrieb als anonymisierte Referenzimplementierungen. Die veröffentlichten Beispiele enthalten neutrale Testdaten. Produktive Tenant-Daten und interne Konfigurationen werden nicht veröffentlicht. Welchen Stand ein Projekt hat, steht jeweils am Anfang seiner Seite.

Studium und Microsoft-Zertifizierungen haben eigene Bereiche und sind von den Projekten getrennt.

## Überblick

```mermaid
flowchart LR
  CORE["Gemeinsame Regeln<br/>neutrale Testdaten, injizierte Transporte<br/>nicht prüfbar zählt nie als OK<br/>Schreiben nur als Plan oder Dry-Run"]
  SEC["Sicherheit prüfen"]
  P05["05 M365-Audit"]
  P06["06 Härtungsroadmap"]
  P16["16 Hello for Business"]
  END["Endgeräte"]
  P03["03 Autopilot"]
  P15["15 WDAC Audit-Modus"]
  P21["21 Autopilot-Namen, zentrale Referenz"]
  P17["17 App-Inventar"]
  P04["04 Apple nach Intune"]
  P01["01 Support-Kern"]
  AUT["Automatisierung und CI"]
  P02["02 DevSecOps-CI"]
  P14["14 Betriebsbausteine"]
  COL["Zusammenarbeit und Exchange"]
  P07["07 Quarantäne"]
  P10["10 Provisioning"]
  P11["11 Listenabgleich"]
  P12["12 Freigabeprozess"]
  P13["13 Hybrid und Exchange"]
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

## Schwerpunkte

### Zentrale Referenz: eindeutige, aufsteigende Gerätenamen mit Autopilot

[Projekt 21](projects/21-autopilot-sequential-device-naming/README.de.md)

Neue Geräte werden hybrid über Windows Autopilot eingerichtet und sollen eine eindeutige, aufsteigende Inventarnummer im Namen tragen. Im Hybrid-Join vergibt das Domain-Join-Profil nur ein Präfix mit Zufallszeichen, %SERIAL% steht dort nicht zur Verfügung. Ich habe die Vergabe deshalb außerhalb von Autopilot entworfen: eine CSV, ein lesender Abgleich mit Entra ID und Intune über Microsoft Graph und die nächste Nummer nach der höchsten belegten, ohne Lücken zu füllen. Nach dem Hybrid-Join setzt eine Win32-App den Namen und startet das Gerät neu. Die Namensvergabe ist im Betrieb im Einsatz, das Repository zeigt die anonymisierte Logik mit neutralen Testdaten.

![Gesamtüberblick: CSV, Graph, Entra ID, Intune und Win32-App bis zum benannten Gerät](projects/21-autopilot-sequential-device-naming/images/autopilot-architecture-overview.png)

### Autopilot und Intune-App-Bereitstellung

[Projekt 03](projects/03-autopilot-intune-app-deployment/README.de.md) beschreibt die Rename-App dazu. Ihr Erkennungsmarker entsteht erst nach erfolgreicher Umbenennung, und ein Bereinigungsplan rechnet alte Geräteobjekte im Dry-Run, ohne Autopilot-Identitäten anzufassen.

Beispiellauf: `pwsh -NoProfile -File projects/03-autopilot-intune-app-deployment/code/examples/Invoke-SampleRun.ps1`

### M365-Security-Audit, rein lesend

[Projekt 05](projects/05-m365-security-governance-audits/README.de.md) bewertet Mail-Authentifizierung und eine Conditional-Access-Baseline. Jeder Prüfpunkt endet als OK, Befund oder nicht prüfbar, und eine fehlgeschlagene Abfrage wird nie zu OK. SPF wird nach RFC 7208 mit rekursiver Lookup-Zählung geprüft.

Beispiellauf: `pwsh -NoProfile -File projects/05-m365-security-governance-audits/code/examples/Invoke-SampleAudit.ps1`

### DevSecOps-CI für PowerShell

[Projekt 02](projects/02-powershell-modules-devsecops-ci/README.de.md) zeigt ein Release-Gate, das schreibende Graph-Aufrufe im Syntaxbaum erkennt und ein Skript erst nach einzelner Freigabe durchlässt. Das Freigabeartefakt entsteht nur bei grünem Gate.

Beispiellauf: `pwsh -NoProfile -File projects/02-powershell-modules-devsecops-ci/code/Invoke-CiGate.ps1 -SourcePath projects/02-powershell-modules-devsecops-ci/code/examples/scripts-red -OutputPath out/red`

### WDAC im Audit-Modus und Windows Hello for Business

[Projekt 15](projects/15-wdac-audit-mode-codeintegrity/README.de.md) wertet CodeIntegrity-Ereignisse aus und lädt die CSV per Graph mit einer auf eine Site begrenzten Berechtigung hoch. [Projekt 16](projects/16-whfb-cloud-kerberos-trust/README.de.md) prüft die Bereitschaft für Cloud Kerberos Trust und trennt dabei Befund und nicht prüfbar.

## Alle Projekte

| Nr. | Projekt | Einordnung | Schwerpunkt |
|---|---|---|---|
| 21 | [Windows Autopilot: eindeutige, aufsteigende Gerätenamen (Teil 1)](projects/21-autopilot-sequential-device-naming/README.de.md) | im Betrieb, anonymisierte Logik | Abgleich CSV, Entra ID und Intune per Graph, Nummer nach der höchsten belegten ohne Lücken zu füllen, Win32-App nach Hybrid-Join |
| 01 | [PowerShell-Kern für ein Support-Werkzeug](projects/01-it-support-desktop-app/README.de.md) | im Betrieb, generische Fassung | exakte Zuordnung, verifizierte Änderungen, Runspaces |
| 02 | [DevSecOps-CI für PowerShell-Skripte](projects/02-powershell-modules-devsecops-ci/README.de.md) | im Betrieb, Referenzimplementierung | Secret-Scan, AST-Gate für Graph-Schreibaufrufe, Release-Gate, grünes und rotes Beispiel |
| 03 | [Windows Autopilot und Intune-App-Bereitstellung](projects/03-autopilot-intune-app-deployment/README.de.md) | im Betrieb, anonymisierte Logik | Rename-App, CSV mit BOM, Marker nach Erfolg, Bereinigungsplan im Dry-Run |
| 04 | [Apple-Geräte nach Intune migrieren](projects/04-apple-devices-to-intune/README.de.md) | im Betrieb für neue Geräte, Referenzimplementierung | Abnahme je Stufe, ADE-Sync mit Nachlesen |
| 05 | [M365-Security-Audit, rein lesend](projects/05-m365-security-governance-audits/README.de.md) | Referenzimplementierung | SPF, DMARC, DKIM getrennt, Conditional-Access-Baseline, Beispielbericht |
| 06 | [Härtungsroadmap für Microsoft 365 E3](projects/06-m365-e3-hardening-roadmap/README.de.md) | Referenzimplementierung | Lizenzmatrix als Arbeitsgrundlage, Roadmap-Prüfung |
| 07 | [Exchange: Spam, Quarantäne und Absenderlisten](projects/07-exchange-spam-quarantine-tabl/README.de.md) | im Betrieb, generische Fassung | Export mit Fenstern und Paging, TABL-Plan mit Dry-Run |
| 10 | [SharePoint-Sites und Teams per Antrag](projects/10-sharepoint-teams-provisioning-platform/README.de.md) | Architekturkonzept mit Referenzcode | Validierung, Plan, Azure-Function-Einstieg |
| 11 | [SharePoint-Listenabgleich und Transferbibliothek](projects/11-sharepoint-intranet-transfer-list-sync/README.de.md) | Referenzimplementierung | Abgleich mit Schutz vor Massenlöschung |
| 12 | [Dokumentbibliotheken und Freigabeprozess](projects/12-document-libraries-approval-process/README.de.md) | Referenzimplementierung | Zustandsmaschine mit Vier-Augen-Prinzip |
| 13 | [Hybrid Identity und Exchange](projects/13-hybrid-identity-exchange-migration/README.de.md) | Referenzimplementierung | SCP-Prüfung, Batch-Planung, Automapping |
| 14 | [PowerShell-Bausteine für Betriebsskripte](projects/14-operational-powershell-automation/README.de.md) | generische Bausteine | Retry, sicheres Ersetzen von Dateien, CSV für Excel |
| 15 | [WDAC im Audit-Modus](projects/15-wdac-audit-mode-codeintegrity/README.de.md) | Referenzimplementierung | CodeIntegrity-Ereignisse auswerten, Upload per Graph mit Sites.Selected |
| 16 | [Windows Hello for Business mit Cloud Kerberos Trust](projects/16-whfb-cloud-kerberos-trust/README.de.md) | technische Bereitschaftsprüfung | Bereitschaftsprüfung für Geräte und Mandant |
| 17 | [Anwendungsinventar und Update-Erkennung](projects/17-app-inventory-update-detection/README.de.md) | Referenzimplementierung | Normalisieren, Mindestversionen, Batch-Anfragen nur lesend |
| 19 | [Studienarbeit: Skriptablage nach Git und CI/CD](projects/19-thesis-script-share-to-git-devops/README.de.md) | Studienprojekt | Methodenbeschreibung, Skriptinventar |
| 23 | [Sicherheitsprüfung für Microsoft 365: Werkzeuge und Anleitung](projects/23-security-scan-tools-and-guide/README.de.md) | Anleitung und Werkzeugsammlung | lesende Prüfung von Microsoft 365 mit Secure Score, Maester, ScubaGear und Graph, dazu Mail-Domäne, Server, Active Directory und Backups |

## Studium und Zertifizierungen

- [Studium Cybersecurity](studium-cybersecurity/README.de.md), Lernnotizen zu Studienmodulen
- [Microsoft Learn](microsoft-learn/README.de.md), Roadmaps und Übungen zu Microsoft-Zertifizierungen

## Tests ausführen

Voraussetzung sind PowerShell 7, Pester 5 und PSScriptAnalyzer.

```powershell
pwsh -NoProfile -File tools/Invoke-PortfolioTests.ps1
pwsh -NoProfile -File tools/Test-PortfolioHygiene.ps1
```

Der erste Aufruf führt alle Pester-Tests und PSScriptAnalyzer aus. Die Tests prüfen die veröffentlichte Logik unter PowerShell 7 mit neutralen Testdaten und ersetzten Schnittstellen. Sie sind kein Nachweis für einen Lauf gegen einen produktiven Microsoft-365-Tenant. Der zweite Aufruf durchsucht das Repository nach Daten, die nicht veröffentlicht werden sollen, etwa GUIDs, Mail-Adressen, UNC-Pfaden und fremden Domains. Der GitHub-Actions-Workflow führt beides aus.

## Regeln für öffentliche Inhalte

Dieses Repository enthält eigene Umsetzungen und Lernnotizen mit erfundenen Beispieldaten. Nicht veröffentlicht werden Zugangsdaten, personenbezogene Daten, Tenant-Exporte, interne Konfigurationen, lizenzierte Schulungsunterlagen, Originalprüfungsfragen und Lösungsschlüssel. Namen, Domains und Kennungen in den Beispielen sind erfunden.

## Kontakt

[LinkedIn](https://www.linkedin.com/in/marian-cocek/)

## Lizenz

MIT, siehe [LICENSE](LICENSE).
