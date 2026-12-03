# MS-102: Microsoft 365 Administrator

Lernpfad: Übergangsprüfung. Das technische Wissen bleibt relevant  
Offizieller Lernleitfaden: [MS-102 Skills Measured](https://learn.microsoft.com/de-de/credentials/certifications/resources/study-guides/ms-102)  
Prüfungsinformationen: [Prüfung MS-102](https://learn.microsoft.com/de-de/credentials/certifications/exams/ms-102)

> Hinweis zur Einstellung: Die englische Microsoft-Prüfungsseite nennt den 30. November 2026, während der lokalisierte Lernleitfaden unterschiedliche Angaben zur Einstellung enthielt. Vor einer Buchung die aktuelle Prüfungsbuchungsseite und den lokalisierten Hinweis prüfen. Dieses Repository behält die technischen Themen nach Einstellung der Prüfung als Lernpfad zur Microsoft-365-Administration.

Grundlage der Lernziele: Der hier geprüfte Microsoft-Learn-Leitfaden weist den Kompetenzstand vom 28. April 2026 aus.

## Übersicht der Prüfungsbereiche

| Bereich | Gewichtung | Schwerpunkte |
|---|---:|---|
| Microsoft-365-Tenant bereitstellen und verwalten | 25 bis 30 % | Tenant, Domains, Dienststatus, Benutzer, Gruppen, Lizenzen und Rollen |
| Identität und Zugriff mit Microsoft Entra implementieren und verwalten | 25 bis 30 % | Hybride Identität, Authentifizierung, sicherer Zugriff, Conditional Access und PIM |
| Sicherheit und Bedrohungen mit Microsoft Defender XDR verwalten | 30 bis 35 % | Defender XDR, Warnungen, Incidents, Endgeräteschutz und Reaktion |
| Compliance mit Microsoft Purview verwalten | 10 bis 15 % | Informationsschutz, Aufbewahrung, Audit und DLP |

## 1. Tenant-Administration

- Tenant-Einrichtung, verifizierte Domains und Organisationseinstellungen
- Microsoft-365-Dienststatus, Message Center und Dienstbenachrichtigungen
- Einblicke in Netzwerkkonnektivität, Nutzung/Adoption und Updateverwaltung
- Benutzer, externe Benutzer, Kontakte, Microsoft-365-Gruppen und freigegebene Postfächer
- Direkte und gruppenbasierte Lizenzierung
- Massenverwaltung mit Microsoft Graph PowerShell und Microsoft Entra PowerShell
- Microsoft-365-, Entra-, Defender- und Purview-Rollen. Administrative Einheiten und PIM

Vor einer tenantweiten Änderung den Umfang, die erforderliche Rolle, betroffene Benutzer, den Auditnachweis und die Rückfalloption bestimmen.

## 2. Identität und Zugriff

- Konzepte von Microsoft Entra Connect Sync und Cloud Sync
- Autorität der Quelle, Synchronisierungsumfang, doppelte Attribute und Synchronisierungsfehler
- Authentifizierungsmethoden, MFA, Kennwortrücksetzung und sicherer Zugriff
- Conditional-Access-Richtlinien und Auswertung im Nur-Bericht-Modus
- Privileged Identity Management und zeitlich begrenzte Rollenaktivierung
- Abhängigkeiten hybrider Identität wie AD DS, DNS, Netzwerkkonnektivität und Zeit

Fehlerbehebung in Reihenfolge: feststellen, ob die Identität nur in der Cloud existiert oder synchronisiert wird, Quellobjekt und Synchronisierungsumfang prüfen, Connector-/Synchronisierungsstatus kontrollieren, Attributkonflikte und Anmeldeprotokolle untersuchen, vorgesehene Zugriffsrichtlinie validieren.

Verwende nicht den WBS-Tenant, Beispielbenutzer oder importierte CSV-Datensätze aus dem Archiv erneut. Erstelle für Übungen neue synthetische Testdaten.

## 3. Microsoft Defender XDR

- Zusammenspiel von Defender XDR und den Sicherheitsworkloads
- Warnungen, Incidents, Belege, Untersuchung und Reaktion
- Onboarding von Defender for Endpoint, Gerätrisiko und Endpunktreaktion
- Sicherheitsberichte, Exposure- und Secure-Score-Signale
- Rollenberechtigungen und Funktionstrennung
- Korrelation von Identitäts-, Endgeräte-, E-Mail- und Kollaborationssignalen
- Eindämmung, Wiederherstellung und Lessons Learned dokumentieren

Incident-Ablauf: Warnung validieren, Umfang und betroffene Entitäten feststellen, Belege untersuchen, angemessene Eindämmung wählen, Ursache beheben, Wiederherstellung prüfen, Zeitachse und Erkenntnisse dokumentieren.

## 4. Microsoft Purview und Compliance

- Vertraulichkeitsbezeichnungen und Informationsklassifizierung
- Data Loss Prevention (DLP) und Richtlinienhinweise
- Aufbewahrungsrichtlinien/-bezeichnungen und Grundlagen der Records-Verwaltung
- Audit und Compliance-Untersuchungen
- Rollengruppen und delegierte Compliance-Administration
- Datenschutz, Benutzerfreundlichkeit, rechtliche Anforderungen und Beweissicherung abwägen

## Lab-Roadmap aus dem Archiv

Das Archiv umfasst Tenant-Grundlagen, Gruppen, Benutzerverwaltung, Mailflow-Fehlerbehebung, Dienststatus, Bereitstellung von Microsoft-365-Apps, Identitätssynchronisierung und TLS-Notizen.

Aktualisierte Übungsreihenfolge:

1. Tenant und Zugriff: Domains, Rollen, Lizenzen und Dienststatus in einem Testtenant dokumentieren.
2. Benutzer und Gruppen: Synthetische Benutzer/Gruppen erstellen und Verhalten von Rollen, Lizenzen und gruppenbasiertem Zugriff validieren.
3. Dienstbetrieb: Dienststatus prüfen und einen Fehlerbehebungsdatensatz für ein simuliertes Mailflow-Problem erstellen.
4. Hybride Identität: Synchronisierung von AD DS nach Entra ID nachvollziehen, häufige Attribut-/Umfangsfehler identifizieren und deren Prüfung dokumentieren.
5. Defender XDR: Mit einer autorisierten Demonstration oder Testwarnung Untersuchung und Incident-Dokumentation üben.
6. Purview: Eine nicht störende Label- oder DLP-Übung entwerfen und Ziel, Umfang und Grenzen dokumentieren.

### Hinweise zu älteren Inhalten

- Ältere Kursreferenzen verwenden möglicherweise die Bezeichnung Azure AD. In neuen Dokumentationen Microsoft Entra ID verwenden und historische Bezeichnungen als solche erkennen.
- Die TLS-1.2-Registry-Notiz im Archiv ist umgebungsspezifisch und sollte nicht als pauschales Skript angewendet werden. Unterstützte .NET-/Windows-Standardeinstellungen und Anwendungsanforderungen prüfen, bevor kryptografische Einstellungen geändert werden.
- Die bereitgestellten Dateien Users.txt, CSV-Daten, Beispiel-Tenant-Datensätze, Schulungsfolien und gebrandete PDFs nicht veröffentlichen.

## Abschluss-Checkliste

- [ ] Tenant-Administration, Domains, Dienststatus und Lizenzierung erklären
- [ ] Rollen nach Least Privilege auswählen und administrative Einheiten/PIM erklären
- [ ] Identitätssynchronisierung und Anmeldeprobleme diagnostizieren
- [ ] MFA, Conditional Access und sicheren Zugriff erklären
- [ ] Einen Defender-XDR-Incident untersuchen und Reaktion dokumentieren
- [ ] Purview-Labels, DLP, Aufbewahrung und Audit erklären
- [ ] Microsoft Graph PowerShell sicher für wiederholbare Administration verwenden

## Offizielle Referenzen

- [MS-102-Lernleitfaden](https://learn.microsoft.com/de-de/credentials/certifications/resources/study-guides/ms-102)
- [Microsoft-365-Dokumentation](https://learn.microsoft.com/de-de/microsoft-365/)
- [Microsoft Entra](https://learn.microsoft.com/de-de/entra/)
- [Microsoft Defender XDR](https://learn.microsoft.com/de-de/defender-xdr/)
- [Microsoft Purview](https://learn.microsoft.com/de-de/purview/)
