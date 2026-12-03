# MD-102: Endpoint Administrator

Status: Primärer aktiver Zertifizierungspfad in dieser Roadmap  
Offizieller Lernleitfaden: [MD-102 Skills Measured](https://learn.microsoft.com/de-de/credentials/certifications/resources/study-guides/md-102)  
Prüfungsinformationen: [Prüfung MD-102](https://learn.microsoft.com/de-de/credentials/certifications/exams/md-102)

Grundlage der Lernziele: Der hier geprüfte Microsoft-Learn-Leitfaden weist den Kompetenzstand vom 24. Juli 2026 aus. Vor der Prüfung die jeweils aktuelle Fassung prüfen.

## Übersicht der Prüfungsbereiche

| Bereich | Gewichtung | Schwerpunkte |
|---|---:|---|
| Infrastruktur vorbereiten | 20 bis 25 % | Identität, Enrollment, Gruppen, Rollen und Geräteverwaltung |
| Geräte verwalten und warten | 25 bis 30 % | Autopilot, Konfiguration, Updates, Gerätezustand und Fehlerbehebung |
| Geräte schützen | 15 bis 20 % | Defender, Firewall, BitLocker und Sicherheitsrichtlinien |
| Apps verwalten und schützen | 15 bis 20 % | Bereitstellung, Erkennung, App-Konfiguration und App-Schutz |
| Betrieb durch Automatisierung, Monitoring und Reporting optimieren | 10 bis 15 % | Graph, PowerShell, Analysen, Berichte und Remediation |

## 1. Infrastruktur vorbereiten

### Identität und Geräteaufnahme

- Microsoft Entra ID: registrierte, Entra-joined und hybrid-joined Geräte unterscheiden
- Intune-MDM-Autorität, Enrollment-Einschränkungen und unterstützte Enrollment-Pfade
- Windows-, Apple- und Android-Enrollment
- Dynamische Gruppen, Zuweisungsfilter, Scope Tags und Intune-RBAC
- Apple Business Manager, MDM-Serverzuweisung, APNs, Apps-and-Books-/VPP-Token, Enrollment-Profile und Intune-Zuweisungen
- Android-Szenarien unterscheiden: vollständig verwaltet, dediziert, unternehmenseigenes Arbeitsprofil und persönliches Arbeitsprofil

Lab-Nachweis: Join-Typ, Enrollment-Status, zugewiesenes Profil, Richtlinienzuweisung, letzter Gerätecheck-in und erster relevanter Fehler. Personenbezogene Kennungen und Produktionsscreenshots ausschließen.

### Identität, Compliance und Zugriff

- Intune-RBAC, Scope Tags und delegierte Administration
- Compliance-Richtlinien für unterstützte Plattformen
- Conditional Access mit der Anforderung eines konformen Geräts
- Windows Hello for Business, Windows LAPS und lokale Gruppenmitgliedschaft
- Mehradministratorenfreigabe, sofern unterstützt und sinnvoll

Wichtige Abgrenzung: Ein Konfigurationsprofil setzt eine Geräteeinstellung. Eine Compliance-Richtlinie bewertet eine Anforderung. Conditional Access entscheidet über Zugriff anhand von Identitäts- und Gerätesignalen. Eine erfolgreiche Zuweisung beweist nicht, dass die Einstellung angewendet wurde.

## 2. Geräte verwalten und warten

### Windows Autopilot und Bereitstellung

Lerne Autopilot-Profile und Bereitstellungsmodi kennen (benutzergesteuert, Pre-Provisioning und Self-Deploying), außerdem Gerätenamen, Enrollment Status Page (ESP), Windows-11-Upgrades und Wiederherstellung. Verstehe, wie Geräteregistrierung, Gruppenmitgliedschaft, Profilzuweisung, Netzwerkzugriff, Identität, Enrollment sowie App- und Richtlinienbereitstellung voneinander abhängen.

Fehlerbehebung in Reihenfolge: Hardwareregistrierung und Profilzuweisung bestätigen, Entra-Gruppenmitgliedschaft und Filter validieren, Netzwerk/Proxy und Identitätsvoraussetzungen prüfen, ESP-Phase untersuchen, Enrollment-, Richtlinien- und App-Status prüfen, erste fehlschlagende Abhängigkeit isolieren.

### Konfiguration und Geräteaktionen

- Konfigurationsprofile für Windows, macOS, iOS/iPadOS, Android und Spezialgeräte
- Settings Catalog, importierte ADMX-Vorlagen und Group Policy Analytics
- Zuweisungsfilter und Gruppierung während des Enrollments
- Synchronisieren, Neustarten, Retire, Wipe/Reset und Sammelaktionen einschließlich ihrer unterschiedlichen Auswirkungen
- Gerätediagnose, Protokolle, KQL-basierte Geräteabfragen sowie BitLocker-/LAPS-Schlüsselrotation

Destruktive Remoteaktionen nur auf Testgeräten oder mit ausdrücklicher Genehmigung und dokumentiertem Wiederherstellungsplan ausführen.

### Funktionen der Intune Suite

Kenne Zweck und Lizenzabhängigkeiten von Endpoint Privilege Management, Enterprise App Management, Remote Help, Cloud PKI, Microsoft Tunnel for MAM und Advanced Analytics. Verfügbarkeit und Lizenzierung vor einer Designempfehlung anhand aktueller Dokumentation prüfen.

## 3. Geräte schützen

- Antivirus, Firewall, Attack Surface Reduction und Sicherheitsbaselines
- Onboarding von Defender for Endpoint, EDR-Richtlinien und Incident-Untersuchung
- BitLocker-Konfiguration, Wiederherstellungsschlüssel und Verschlüsselungs-Compliance
- App Control for Business
- Updateverwaltung für Windows, iOS/iPadOS, macOS und Android
- Windows Autopatch, Hotpatch und Delivery Optimization, sofern anwendbar

Designregel: Sicherheitsziel definieren, unterstützte Richtlinie einer Pilotgruppe zuweisen, effektive Einstellungen und Reporting überprüfen und anschließend in kontrollierten Ringen ausweiten.

## 4. Anwendungen verwalten und schützen

- Bereitstellung von Win32-, Microsoft-Store-, Line-of-Business- und Microsoft-365-Apps
- Anforderungen, Abhängigkeiten, Supersedence und Erkennungsregeln
- Zuweisungsabsicht und Installationskontext
- App-Konfigurations- und App-Schutzrichtlinien
- Conditional Access für den App-Zugriff
- Verteilung über Apple Apps and Books und Google Play
- Fehlerbehebung bei Installations- und Erkennungsfehlern

Checkliste zur App-Fehlerbehebung: Zuweisung, Ein-/Ausschlussgruppen und Filter, Lizenz- und Plattformvoraussetzungen, Installationskontext und Rückgabecode, Erkennungsregel, Abhängigkeiten/Supersedence, Geräteprotokolle und Intune-Status.

## 5. Betrieb durch Automatisierung und Reporting optimieren

- Microsoft Graph und PowerShell für wiederholbare Administration
- Endpoint Analytics, Gerätezustand und Anwendungszuverlässigkeit
- Berichte, Workbooks, Dashboards, Exporte und operative Baselines
- Proaktive Remediations: Erkennung, Behebung, Zuweisung, Ausführungskontext und Reporting
- Intune-Dienststatus, Message Center und Warnungen zu Compliance, Enrollment und Konfigurationsänderungen
- Security Copilot und Intune Agents: Empfehlungen validieren und menschliche Kontrolle beibehalten

Verwende Graph-Berechtigungen nach dem Least-Privilege-Prinzip, dokumentiere den Zweck jedes Skripts, halte Geheimnisse aus der Quellcodeverwaltung heraus und teste vor einer flächendeckenden Zuweisung mit einer kleinen Gerätegruppe.

## Lab-Roadmap aus dem Übungsarchiv

Das Archiv deckt Identitätssynchronisierung, Entra Join/Registrierung, Intune-Enrollment, Konfigurationsprofile, Kiosk, iOS/iPadOS-WLAN, Group Policy Analytics, Gerätemonitoring, App-Bereitstellung, App-Schutz, MFA, SSPR, Compliance, Defender-Konfiguration, BitLocker und Autopilot ab.

Empfohlene aktualisierte Reihenfolge:

1. Identitätsgrundlage: Synthetische Testidentitäten verwenden und Entra Join, Registrierung und Hybrid Join unterscheiden.
2. Enrollment: Einen Test-Enrollment-Pfad konfigurieren und Geräteidentität sowie Enrollment-Datensätze prüfen.
3. Konfiguration: Ein reversibles Profil bereitstellen und Zuweisung, effektiven Zustand und Konfliktberichte prüfen.
4. Anwendungen: Eine harmlose Test-App bereitstellen. Erkennung prüfen und eine absichtlich falsche Erkennungsregel untersuchen.
5. Identitätsschutz: MFA, SSPR, Compliance und Conditional Access in einem Testtenant gegenüberstellen.
6. Endgerätesicherheit: Defender- und BitLocker-Richtlinien pilotieren und Gerätezustand sowie Wiederherstellungsprozess prüfen.
7. Autopilot: Profilzuweisung, ESP, App-Bereitstellung und Reset/Neubereitstellung auf einer entbehrlichen VM oder einem Testgerät validieren.
8. Betrieb: Mit Microsoft Graph einen Bericht exportieren, sensible Felder entfernen und Fehler sowie Behebung dokumentieren.

### Hinweis zu Legacy-Material

Das Archiv enthält ein Windows-Bereitstellungslab auf Basis von MDT. Behandle MDT-Anleitungen als älteres Schulungsmaterial, nicht als Standard für moderne Endgerätebereitstellung. Für aktuelle Windows-Clientbereitstellung haben aktuelle Autopilot- und Intune-Dokumentation Vorrang. Vor Investitionen in ältere Komponenten deren Supportstatus prüfen.

## Abschluss-Checkliste

- [ ] Entra-Registrierung, Entra Join und Hybrid Join erklären
- [ ] Ein Intune-Test-Enrollment konfigurieren und Fehler beheben
- [ ] Autopilot-Profile, Bereitstellungsmodi und ESP erklären
- [ ] Konfiguration, Compliance und Conditional Access unterscheiden
- [ ] Apps mit Nachweisen zu Erkennung und Zuweisung bereitstellen und Fehler beheben
- [ ] Endgerätesicherheit konfigurieren und Gerätezustand validieren
- [ ] Update-Ringe und plattformspezifische Updateverwaltung erklären
- [ ] Graph/PowerShell mit minimalen Berechtigungen und sicherer Ausgabeverarbeitung einsetzen
- [ ] Intune-Reporting, Endpoint Analytics und Ergebnisse proaktiver Remediation interpretieren

## Offizielle Referenzen

- [MD-102-Lernleitfaden](https://learn.microsoft.com/de-de/credentials/certifications/resources/study-guides/md-102)
- [Intune-Dokumentation](https://learn.microsoft.com/de-de/mem/intune/)
- [Neuigkeiten in Intune](https://learn.microsoft.com/de-de/intune/whats-new/)
- [Windows Autopilot](https://learn.microsoft.com/de-de/autopilot/)
- [Microsoft Graph](https://learn.microsoft.com/de-de/graph/)
- [Microsoft Defender for Endpoint](https://learn.microsoft.com/de-de/defender-endpoint/)
