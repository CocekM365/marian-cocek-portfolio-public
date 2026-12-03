# AZ-800: Windows Server Hybrid Core Infrastructure

Status: Die Prüfung wurde am 30. September 2026 eingestellt. Dieses Dokument ist nun ein technisches Wissensarchiv und kein aktiver Prüfungsplan.

- [Offizieller AZ-800-Lernleitfaden und Status](https://learn.microsoft.com/de-de/credentials/certifications/resources/study-guides/az-800)
- [Windows-Server-Dokumentation](https://learn.microsoft.com/de-de/windows-server/)
- [Windows Admin Center](https://learn.microsoft.com/de-de/windows-server/manage/windows-admin-center/overview)

## Themen aus den archivierten Übungen

Die bereitgestellten Übungen behandeln die Bereitstellung von AD DS, DNS und DNSSEC, Standorte und Replikation, Gesamtstruktur-/Domänenvertrauensstellungen, RODC, verwaltete Dienstkonten, Kennwortrichtlinien, DHCP-Failover, IPAM, Routing/VPN/NPS, Speicherpools, iSCSI, Deduplizierung, FSRM und Datenträgerverwaltung.

Diese Themen vermitteln weiterhin nützliche Windows-Server-Kenntnisse. Einige Schritte und Screenshots stammen jedoch aus älteren Schulungsumgebungen. Prüfe unterstützte Versionen, Befehle und Architekturen anhand aktueller Microsoft-Learn-Dokumentation.

## 1. Active Directory Domain Services

- Domänencontroller, Domänen und Gesamtstrukturen
- Funktionsebenen von AD DS und unterstützte Upgradepfade
- Standorte, Subnetze, Replikationstopologie und Fehlerbehebung
- Domänen-/Gesamtstrukturvertrauensstellungen und DNS-Namensauflösung
- Read-only Domain Controller (RODC) und delegierte Administration
- Group Managed Service Accounts (gMSA) und Voraussetzungen für den KDS-Stammschlüssel
- Kennwortrichtlinien, Fine-Grained Password Policies (PSO) und Kontosperrung

Validierung: Prüfe die Funktionsebene von Domäne und Gesamtstruktur, DNS-Einträge, Replikationszustand, Zuordnung von Standorten/Subnetzen und den vorgesehenen Umfang administrativer Änderungen.

## 2. DNS und Netzwerkdienste

- DNS-Zonen, Delegierung, bedingte Weiterleitung und Zonentransfers
- DNSSEC-Signierung und -Validierung
- DHCP-Bereiche, Reservierungen, Failover und Split-Scope-Konzepte
- IP Address Management (IPAM)
- Routing, VPN, Network Policy Server (NPS) und RADIUS
- Netzwerkports, Namensauflösung, Zeit- und Routingabhängigkeiten

Reihenfolge der Fehlerbehebung: Clientkonfiguration, DNS-Auflösung, Route und Firewall, Dienstbindung, Authentifizierung/Richtlinie, Ereignisprotokolle.

## 3. Speicher- und Dateidienste

- Storage Spaces und Speicherpools
- iSCSI-Targets/-Initiatoren und Netzwerktrennung
- Datendeduplizierung und Volume-Planung
- File Server Resource Manager (FSRM): Kontingente, Dateiprüfungen und Speicherberichte
- Datenträgerverwaltung und Ausfallsicherheit
- Freigabe- und NTFS-Berechtigungen nach dem Least-Privilege-Prinzip

Verwende synthetische Daten und entbehrliche virtuelle Maschinen. Reproduziere nicht die ursprüngliche Trainingsdomäne und übernimm keine darin enthaltenen Kontonamen, Domänensuffixe, CSV-Dateien oder Tenant-Details.

## 4. Hybride Verwaltung

- Windows Admin Center und unterstützte Remoteverwaltung
- PowerShell-Administration und Remoting
- Azure Arc für unterstützte hybride Verwaltungsszenarien
- Azure Update Manager, Azure Monitor und Richtlinienkonzepte, wo relevant
- Sicherer administrativer Zugriff und Nachvollziehbarkeit

Nutze aktuelle Dokumentation für unterstützte Windows-Server-Versionen und Azure-Integration. Ältere Kurslinks und Skripte sind nur Referenzen.

## Lab-Reihenfolge auf Basis des Archivs

1. AD-DS-Grundlage: Eine Lab-Domäne bereitstellen und DNS, Funktionsebenen sowie Zustand der Domänencontroller dokumentieren.
2. Standorte und Replikation: Lab-Subnetze und -Standorte erstellen und Replikation sowie Namensauflösung prüfen.
3. Vertrauensstellungen und RODC: Anwendungsfall und Sicherheitsgrenze vor der Umsetzung in einem isolierten Lab modellieren.
4. gMSA und Kennwortrichtlinien: Voraussetzungen, Berechtigungen, Dienstidentität und Validierung dokumentieren.
5. DNS/DNSSEC: Eine Lab-Zone konfigurieren und DNS-Auflösung sowie DNSSEC-Verhalten validieren.
6. DHCP/IPAM/Netzwerk: Bereichszuweisung, Failover, Routen und VPN-/NPS-Abhängigkeiten testen.
7. Speicher: Ein entbehrliches Storage-Pool-/iSCSI-Lab erstellen und Zugriffsgrenzen prüfen.
8. Dateidienste: Testkontingent, Dateiprüfung und Deduplizierungsrichtlinie konfigurieren und Ergebnisse messen.
9. Hybride Verwaltung: Lokale Administration, Windows Admin Center und Azure Arc für ein definiertes Szenario vergleichen.

## Sichere PowerShell-Praxis

Verwende eine auf das Lab begrenzte Suchbasis und exportiere ausschließlich synthetische Daten. Beispiel für ein isoliertes Lab:

    Get-ADComputer -Filter * -SearchBase "OU=Lab,DC=example,DC=invalid" |
        Select-Object Name, Enabled, DistinguishedName

Ersetze die Beispiel-Suchbasis durch die OU deines eigenen isolierten Labs. Übernimm niemals Domänenbezeichnungen aus dem Kurs, etwa wbstraining.internal, in produktive Automatisierung.

## Abschluss-Checkliste

- [ ] AD DS, DNS, Standorte, Replikation und Vertrauensstellungen erklären
- [ ] Fehler beim Domänenbeitritt und bei der Namensauflösung diagnostizieren
- [ ] DHCP-Failover, IPAM, Routing und VPN-/NPS-Abhängigkeiten erklären
- [ ] Ein Lab-gMSA konfigurieren und Sicherheitsanforderungen erläutern
- [ ] Storage Spaces, iSCSI, Deduplizierung und FSRM einordnen
- [ ] Einen Lab-Server mit unterstützten Tools und PowerShell verwalten
- [ ] Kompatibilität mit aktuellen Versionen und Bereinigung dokumentieren

## Offizielle Referenzen

- [AZ-800-Lernleitfaden (eingestellte Prüfung)](https://learn.microsoft.com/de-de/credentials/certifications/resources/study-guides/az-800)
- [Übersicht AD DS](https://learn.microsoft.com/de-de/windows-server/identity/ad-ds/active-directory-domain-services)
- [Funktionsebenen von AD DS](https://learn.microsoft.com/de-de/windows-server/identity/ad-ds/active-directory-functional-levels)
- [Windows Admin Center](https://learn.microsoft.com/de-de/windows-server/manage/windows-admin-center/overview)
- [Azure Arc](https://learn.microsoft.com/de-de/azure/azure-arc/)
