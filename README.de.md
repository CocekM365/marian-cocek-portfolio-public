# Marian Cocek

[![CI](https://github.com/CocekM365/marian-cocek-portfolio-public/actions/workflows/ci.yml/badge.svg)](https://github.com/CocekM365/marian-cocek-portfolio-public/actions/workflows/ci.yml)

Infrastructure & Security Engineer, Microsoft Endpoint Management, Microsoft Security, PowerShell-Automatisierung

> Sprache: Deutsch · [English version](README.md) · [Sprachführer](LANGUAGES.md)

## Über mich

Ich arbeite an sicheren und wiederholbaren IT-Prozessen rund um Endgeräte, Microsoft 365 und PowerShell mit Microsoft Graph. Dieses Repository sammelt Lab-Projekte mit synthetischen Daten, Lernnotizen zum Studium und Notizen zu Microsoft-Zertifizierungen.

Die Tests laufen offline mit ersetzten Transporten unter PowerShell 7 auf Linux. Ein Lauf gegen einen echten Tenant gehört nicht zu den Tests in diesem Repository. Der automatisierte End-to-End-Test für Windows Autopilot in einer virtuellen Maschine mit Intune ist geplant und noch nicht umgesetzt.

## Überblick

```mermaid
flowchart LR
  CORE["Gemeinsame Regeln<br/>synthetische Daten, injizierte Transporte<br/>nicht prüfbar zählt nie als OK<br/>Schreiben nur als Plan oder Dry-Run"]
  SEC["Sicherheit prüfen"]
  P05["05 M365-Audit"]
  P06["06 Härtungsroadmap"]
  P16["16 Hello for Business"]
  END["Endgeräte"]
  P03["03 Autopilot"]
  P15["15 WDAC Audit-Modus"]
  P21["21 Autopilot-Namen (Teil 1)"]
  P22["22 TeamViewer-Update (CVE)"]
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

## Die drei wichtigsten Projekte

### 1. M365-Security-Audit, rein lesend

[projects/05-m365-security-governance-audits](projects/05-m365-security-governance-audits/README.de.md)

Bewertungsmodul für einen lesenden Microsoft-365-Audit. Jeder Prüfpunkt endet als OK, Befund oder nicht prüfbar, und der Laufstatus steht getrennt davon. Ein Beispielbericht mit synthetischen Daten zeigt alle drei Ergebnisse nebeneinander. Umgesetzt sind SPF mit Lookup-Zählung nach RFC 7208, DMARC, DKIM und eine Conditional-Access-Baseline. Defender, SharePoint und Purview stehen nur im Entwurf.

Umfang und Grenzen: Bei DMARC prüft der Code Policy und rua, aber nicht sp, pct, adkim und aspf. Bei Conditional Access sind Administratorrollen, Gäste und Service Principals nicht getrennt bewertet. Das Void-Lookup-Limit von SPF fehlt. Der Lesezugriff ist durch einen AST-Test auf bekannte Schreibmuster abgesichert, eine Garantie bietet das nicht.

Ausprobieren: `pwsh -NoProfile -File projects/05-m365-security-governance-audits/code/examples/Invoke-SampleAudit.ps1`

### 2. Windows Autopilot mit Intune-App-Bereitstellung

[projects/03-autopilot-intune-app-deployment](projects/03-autopilot-intune-app-deployment/README.de.md)

Hybrid-Bereitstellung mit einer Rename-App als Win32-App. Der Erkennungsmarker entsteht erst nach erfolgreicher Umbenennung, ein alter Marker wird vorher entfernt. Eine Offline-Demo zeigt die Nummerierung mit einem ausgesparten Testgerät, die Umbenennung mit Ersatzaktion und einen Bereinigungsplan, der ein mit der Autopilot-Identität verknüpftes Gerät behält. Die Seite trennt den Erkennungsfehler 0x87D1041C vom MSI-Fehler 1603.

Umfang und Grenzen: Paketbau, Zuweisungen, Profile und Hybrid-Join sind beschrieben und nicht als Code vorhanden. Der Code ist für Windows PowerShell 5.1 geschrieben und mit PowerShell 7 getestet. Der automatisierte End-to-End-Test in einer virtuellen Maschine mit Intune ist geplant und noch nicht umgesetzt.

Ausprobieren: `pwsh -NoProfile -File projects/03-autopilot-intune-app-deployment/code/examples/Invoke-OfflineDemo.ps1`

### 3. DevSecOps-CI für PowerShell

[projects/02-powershell-modules-devsecops-ci](projects/02-powershell-modules-devsecops-ci/README.de.md)

Die Pipeline prüft PowerShell-Skripte vor der Freigabe. Ein statisches Gate beanstandet erkannte schreibende Graph-Aufrufe, solange ein Skript nicht einzeln freigegeben ist. Das Freigabeartefakt entsteht nur bei grünem Gate. Zwei Beispiele liegen bei, ein grünes mit lesendem und ein rotes mit schreibendem Aufruf. Der Workflow lädt Testergebnis und Diagnose als Artefakt hoch.

Umfang und Grenzen: Das Gate ist eine Schranke gegen bekannte Muster und keine Laufzeitkontrolle. Direkte REST-Aufrufe ohne Graph-Modul und Reflection erkennt es nicht. Die Allowlist bindet an den Pfad, nicht an den Inhalt.

Ausprobieren: `pwsh -NoProfile -File projects/02-powershell-modules-devsecops-ci/code/Invoke-CiGate.ps1 -SourcePath projects/02-powershell-modules-devsecops-ci/code/examples/scripts-red -OutputPath out/red`

### Neu: Eindeutige, aufsteigende Gerätenamen mit Autopilot (Teil 1)

[projects/21-autopilot-sequential-device-naming](projects/21-autopilot-sequential-device-naming/README.de.md)

Die Lösung läuft produktiv. Neue Geräte sollen über Autopilot hybrid eingerichtet werden und eine eindeutige, aufsteigende Inventarnummer bekommen. Beim Microsoft Entra Join kann Autopilot den Namen über %SERIAL% oder %RAND:x% bilden. Im Hybrid-Join ist die Vorlage ausgegraut, das Domain-Join-Profil vergibt nur Präfix plus Zufallszeichen. Ich habe die Vergabe deshalb außerhalb von Autopilot entworfen: CSV, lesender Abgleich mit Entra ID und Intune über Graph, Nummer nach der höchsten belegten, Lücken bleiben bewusst leer. In der Vorabbereitstellung (White Glove) wird der Domänenbeitritt mit dem Zufallsnamen aus dem Domain-Join-Profil abgeschlossen. Danach benennt eine Win32-App das Gerät um und startet es neu.

![Gesamtüberblick: CSV, Graph, Entra ID, Intune und Win32-App bis zum benannten Gerät](projects/21-autopilot-sequential-device-naming/images/autopilot-architecture-overview.png)

Das Repository zeigt die Namenslogik mit neutralen Testdaten, weil Firmendaten nicht öffentlich gehören. Paketbau, Upload und Hybrid-Join sind beschrieben und stehen nicht als Code in diesem Ordner. Teil 2 ist eine CI/CD-Pipeline mit Test-VM und Snapshot-Reset, geplant und noch nicht gebaut. Die Rename-App selbst steht in [Projekt 03](projects/03-autopilot-intune-app-deployment/README.de.md).

### WDAC im Audit-Modus und Windows Hello for Business

[Projekt 15](projects/15-wdac-audit-mode-codeintegrity/README.de.md) wertet CodeIntegrity-Ereignisse aus und lädt die CSV per Graph mit einer auf eine Site begrenzten Berechtigung hoch. [Projekt 16](projects/16-whfb-cloud-kerberos-trust/README.de.md) prüft die Bereitschaft für Cloud Kerberos Trust und trennt dabei Befund und nicht prüfbar.

## Alle Projekte

| Nr. | Projekt | Schwerpunkt |
|---|---|---|
| 01 | [PowerShell-Kern für ein Support-Werkzeug](projects/01-it-support-desktop-app/README.de.md) | exakte Zuordnung, verifizierte Änderungen, Runspaces |
| 02 | [DevSecOps-CI für PowerShell-Skripte](projects/02-powershell-modules-devsecops-ci/README.de.md) | Secret-Scan, AST-Gate für Graph-Schreibaufrufe, Release-Gate, grünes und rotes Beispiel |
| 03 | [Windows Autopilot und Intune-App-Bereitstellung](projects/03-autopilot-intune-app-deployment/README.de.md) | Rename-App, CSV mit BOM, Marker nach Erfolg, Bereinigungsplan im Dry-Run |
| 04 | [Apple-Geräte nach Intune migrieren](projects/04-apple-devices-to-intune/README.de.md) | Abnahme je Stufe, ADE-Sync mit Nachlesen |
| 05 | [M365-Security-Audit, rein lesend](projects/05-m365-security-governance-audits/README.de.md) | SPF, DMARC, DKIM getrennt, Conditional-Access-Baseline, Beispielbericht |
| 06 | [Härtungsroadmap für Microsoft 365 E3](projects/06-m365-e3-hardening-roadmap/README.de.md) | Lizenzmatrix als Arbeitsgrundlage, Roadmap-Prüfung |
| 07 | [Exchange: Spam, Quarantäne und Absenderlisten](projects/07-exchange-spam-quarantine-tabl/README.de.md) | Export mit Fenstern und Paging, TABL-Plan mit Dry-Run |
| 10 | [SharePoint-Sites und Teams per Antrag](projects/10-sharepoint-teams-provisioning-platform/README.de.md) | Validierung, Plan, Azure-Function-Einstieg |
| 11 | [SharePoint-Listenabgleich und Transferbibliothek](projects/11-sharepoint-intranet-transfer-list-sync/README.de.md) | Abgleich mit Schutz vor Massenlöschung |
| 12 | [Dokumentbibliotheken und Freigabeprozess](projects/12-document-libraries-approval-process/README.de.md) | Zustandsmaschine mit Vier-Augen-Prinzip |
| 13 | [Hybrid Identity und Exchange](projects/13-hybrid-identity-exchange-migration/README.de.md) | SCP-Prüfung, Batch-Planung, Automapping |
| 14 | [PowerShell-Bausteine für Betriebsskripte](projects/14-operational-powershell-automation/README.de.md) | Retry, sicheres Ersetzen von Dateien, CSV für Excel |
| 15 | [WDAC im Audit-Modus](projects/15-wdac-audit-mode-codeintegrity/README.de.md) | CodeIntegrity-Ereignisse auswerten, Upload per Graph mit Sites.Selected |
| 16 | [Windows Hello for Business mit Cloud Kerberos Trust](projects/16-whfb-cloud-kerberos-trust/README.de.md) | Bereitschaftsprüfung für Geräte und Mandant |
| 17 | [Anwendungsinventar und Update-Erkennung](projects/17-app-inventory-update-detection/README.de.md) | Normalisieren, Mindestversionen, Batch-Anfragen nur lesend |
| 19 | [Studienarbeit: Skriptablage nach Git und CI/CD](projects/19-thesis-script-share-to-git-devops/README.de.md) | Methodenbeschreibung, Skriptinventar |
| 21 | [Windows Autopilot: eindeutige, aufsteigende Gerätenamen (Teil 1)](projects/21-autopilot-sequential-device-naming/README.de.md) | im Einsatz, Abgleich CSV, Entra ID und Intune per Graph, Nummer nach der höchsten belegten ohne Lücken zu füllen, Win32-App nach Hybrid-Join |
| 22 | [TeamViewer Host per Intune auf 15.84.7 aktualisieren (CVE-2026-125690)](projects/22-teamviewer-cve-intune-update/README.de.md) | Entwurf, Win32-App mit Update-Skript, Detection- und Requirement-Skript, Pilot vor Rollout |

## Weitere Bereiche

- [Projekte](projects/README.de.md), Übersicht mit Hinweisen zum Ausführen
- [Studium Cybersecurity](studium-cybersecurity/README.de.md), Lernnotizen zu Studienmodulen
- [Microsoft Learn](microsoft-learn/README.de.md), Roadmaps und Labs zu Zertifizierungen

## Tests ausführen

Voraussetzung sind PowerShell 7, Pester 5 und PSScriptAnalyzer.

```powershell
pwsh -NoProfile -File tools/Invoke-PortfolioTests.ps1
pwsh -NoProfile -File tools/Test-PortfolioHygiene.ps1
```

Der erste Aufruf führt alle Pester-Tests und PSScriptAnalyzer aus, aktuell 287 Tests in den Projekten. Der zweite durchsucht das Repository nach Daten, die nicht veröffentlicht werden sollen, etwa GUIDs, Mail-Adressen, UNC-Pfaden und fremden Domains. Der GitHub-Actions-Workflow führt beides aus.

## Regeln für öffentliche Inhalte

Dieses Repository enthält eigene Lernnotizen und Lab-Code mit erfundenen Daten. Nicht veröffentlicht werden Zugangsdaten, personenbezogene Daten, Tenant-Exporte, lizenzierte Schulungsunterlagen, Originalprüfungsfragen und Lösungsschlüssel. Namen, Domains und Kennungen in den Beispielen sind erfunden.

## Kontakt

[LinkedIn](https://www.linkedin.com/in/marian-cocek-830973452/)

## Lizenz

MIT, siehe [LICENSE](LICENSE).
