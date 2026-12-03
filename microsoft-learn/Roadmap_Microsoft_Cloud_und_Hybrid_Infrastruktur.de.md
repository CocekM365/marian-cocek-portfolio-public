# Roadmap: Microsoft Cloud, Endgeräte und hybride Infrastruktur

Ziel: Überlappende Lernziele aus MD-102, MS-102, AZ-800 und AZ-801 zu einem zusammenhängenden technischen Lernpfad verbinden. Im Mittelpunkt stehen nachweisbare Kompetenzen, nicht das Auswendiglernen von Fragenkatalogen.

Geprüft am: 12. Oktober 2026  
Status: AZ-800 und AZ-801 wurden am 30. September 2026 eingestellt. Microsoft nennt für MS-102 den 30. November 2026 als Einstellungsdatum. MD-102 ist der primäre aktive Prüfungspfad dieses Plans. Den aktuellen Status immer in Microsoft Learn bestätigen.

## Roadmap auf einen Blick

| Phase | Schwerpunkt | Beitrag aus dem Archiv | Ergebnis |
|---|---|---|---|
| 1. Identität und Grundlagen | AD DS, DNS, Entra ID, Join-Modelle, Synchronisierung, RBAC | AZ-800-Labs zu AD/DNS/Trusts, MD-102-Labs zu Entra und Identität, MS-102-Notizen zu Connect/Sync | Identitätsfluss erklären und typische Join-/Sync-Fehler diagnostizieren |
| 2. Geräteaufnahme | Intune-Enrollment, Autopilot, Apple-/Android-Enrollment, dynamische Gruppen | MD-102-Übungen zu Enrollment, Entra Join und Autopilot | Wiederholbaren Geräte-Onboarding-Ablauf in einer Testumgebung erstellen und Fehler beheben |
| 3. Konfiguration und Apps | Konfigurationsprofile, GPO Analytics, App-Bereitstellung/-Erkennung, App-Schutz | MD-102-Labs zu Profilen, Kiosk, WLAN, GPO Analytics und Apps, MS-102-App-Lab | Konfiguration und Anwendung mit überprüfbarem Status bereitstellen |
| 4. Sicherheit und Zugriff | MFA, Conditional Access, Compliance, Defender, BitLocker, Firewall, Audit | MD-102-Sicherheitslabs, AZ-801-Labs zu BitLocker/EFS/Firewall/Audit, MS-102-Sicherheitsthemen | Mehrschichtige Kontrollen anwenden und erklären, wie jede Kontrolle validiert wird |
| 5. Microsoft-365-Betrieb | Tenant, Domains, Dienststatus, Gruppen, Lizenzierung, Mailflow, Purview | MS-102-Labs zu Tenant, Gruppen, Mailflow und Dienststatus | Kontrollierte Administration mit minimalen Berechtigungen und Auditnachweisen durchführen |
| 6. Windows-Server-Dienste | DHCP, IPAM, Routing/VPN/NPS, Speicher, FSRM, iSCSI | AZ-800-Übungen zu Netzwerk und Speicher | Kerndienste in einem isolierten Lab betreiben und Abhängigkeiten dokumentieren |
| 7. Ausfallsicherheit und Wiederherstellung | Clustering, Hyper-V Replica, Backup/Restore, RPO/RTO, Monitoring | AZ-801-Labs zu Cluster, S2D, Replikation, NLB und Monitoring | Wiederherstellungsplan mit messbaren Ergebnissen entwerfen und testen |
| 8. Automatisierung und Betrieb | Graph, PowerShell, Berichte, proaktive Remediation, Fehlerbehebung | PowerShell-Notizen und betriebliche Übungen über mehrere Prüfungen hinweg | Sicheren, wiederholbaren und dokumentierten Administrationsablauf erstellen |

## Empfohlene Reihenfolge und Prioritäten

### Priorität A: Aktueller Prüfungspfad MD-102

Verwende den aktuellen [MD-102-Lernleitfaden](https://learn.microsoft.com/de-de/credentials/certifications/resources/study-guides/md-102) als maßgebliche Quelle für den Prüfungsumfang. Der hier geprüfte Leitfaden strukturiert die Kompetenzen in Infrastrukturvorbereitung, Geräteverwaltung, Geräteschutz, App-Verwaltung/-Schutz und Optimierung des Endgerätebetriebs.

Bearbeite die Themen in dieser Reihenfolge:
1. Geräteidentität in Entra ID und Intune-Enrollment.
2. Autopilot und ESP.
3. Konfigurationsprofile, Filter, Compliance und Conditional Access.
4. App-Bereitstellung, Erkennung, App-Konfiguration und App-Schutz.
5. Defender, BitLocker, Updateverwaltung und Sicherheitsbaselines.
6. Graph/PowerShell, Berichte, Endpoint Analytics und proaktive Remediation.

### Priorität B: Übergangspfad MS-102

Der offizielle [MS-102-Lernleitfaden](https://learn.microsoft.com/de-de/credentials/certifications/resources/study-guides/ms-102) behandelt Tenant-Administration, Entra-Identität/Zugriff, Defender XDR und Purview. Wenn die Prüfung nicht vor dem angekündigten Einstellungsdatum geplant ist, behalte den Lernpfad bei, beschreibe MS-102 nach dem 30. November 2026 jedoch nicht als zukünftiges Prüfungsziel. Prüfe aktuelle Microsoft-Hinweise zu einer Nachfolge-Zertifizierung, statt automatisch von einem direkten Ersatz auszugehen.

### Priorität C: Wissensarchiv Windows Server Hybrid

Da AZ-800 und AZ-801 eingestellt sind, werden ihre überlappenden Inhalte als gemeinsamer Infrastruktur-Lernpfad behandelt:

- Kerndienste: AD DS, DNS, DHCP, Replikation, Vertrauensstellungen, gMSA, Routing und Speicher.
- Sicherheit und Ausfallsicherheit: BitLocker/EFS, Firewall, Audit, Clustering, Replikation, Backup/Restore und Monitoring.
- Hybrider Betrieb: Windows Admin Center, PowerShell, Azure Arc und unterstützte Azure-Verwaltungsdienste.

Die alten Prüfungsnamen bleiben als historische Kennzeichnungen des Materials erhalten. Ziel der Roadmap ist technische Kompetenz, nicht die Teilnahme an einer aktiven AZ-800-/AZ-801-Prüfung.

## Empfohlene Portfolio-Nachweise

Veröffentliche für jede abgeschlossene Phase eine kurze, eigene Fallstudie mit:

- Ziel und nicht produktivem Umfang
- Architektur- oder Abhängigkeitsdiagramm
- Voraussetzungen und Rollen nach Least Privilege
- Zusammenfassung der Umsetzung
- Validierungsnachweisen mit synthetischen Daten
- Fehlerbehebungsnotizen und Ursache
- Sicherheitsaspekten sowie Rollback/Bereinigung
- Offiziellen Microsoft-Learn-Referenzen

Veröffentliche keine Tenant-IDs, Benutzerexporte, Gerätekennungen, Zertifikate, Tokens, Produktionsscreenshots oder lizenzierten Schulungsunterlagen.

## Abschlusskriterien

- [ ] Ich kann das Konzept ohne Notizen erklären.
- [ ] Ich kann es in einer entbehrlichen Testumgebung konfigurieren.
- [ ] Ich kann das Ergebnis mit Protokollen, Status oder einem Test nachweisen.
- [ ] Ich kann typische Fehler erklären und die Fehlerursache eingrenzen.
- [ ] Ich kann erforderliche Rollen, Lizenzen und Sicherheitsrisiken benennen.
- [ ] Ich habe aktuelle offizielle Dokumentation verlinkt und Legacy-Hinweise dokumentiert.

## Offizielle Einstiegspunkte

- [MD-102 Skills Measured](https://learn.microsoft.com/de-de/credentials/certifications/resources/study-guides/md-102)
- [MS-102 Skills Measured und Einstellungshinweis](https://learn.microsoft.com/de-de/credentials/certifications/resources/study-guides/ms-102)
- [Archivierter AZ-800-Prüfungsleitfaden](https://learn.microsoft.com/de-de/credentials/certifications/resources/study-guides/az-800)
- [Archivierter AZ-801-Prüfungsleitfaden](https://learn.microsoft.com/de-de/credentials/certifications/resources/study-guides/az-801)
- [Microsoft-Intune-Dokumentation](https://learn.microsoft.com/de-de/mem/intune/)
- [Windows-Server-Dokumentation](https://learn.microsoft.com/de-de/windows-server/)
- [Microsoft-365-Dokumentation](https://learn.microsoft.com/de-de/microsoft-365/)
