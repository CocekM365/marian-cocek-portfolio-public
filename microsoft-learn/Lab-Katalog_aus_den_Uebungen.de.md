# Lab-Katalog: modernisiert aus meinen Studienübungen

Dieser Katalog erfasst die praktischen Themen aus den vier privaten Lernarchiven. Die ursprünglichen Übungsblätter werden nicht reproduziert. Verwende für aktuelle Anleitungen die Microsoft-Learn-Dokumentation, da das Ausgangsmaterial ältere Kursversionen und trainingsspezifische Tenant-Details enthält.

## MD-102: Endgeräteverwaltung

| Thema aus dem Archiv | Aktualisiertes Lernziel | Aktuelle Referenz |
|---|---|---|
| Identitätsverwaltung in Entra ID | Synthetische Testidentitäten erstellen und Rollen, Authentifizierung sowie Tenant-Grenzen verstehen | [Microsoft Entra](https://learn.microsoft.com/de-de/entra/) |
| Identitätssynchronisierung mit Entra Connect | Quellautorität, Synchronisierungsumfang, doppelte Attribute und Validierung erklären | [Hybride Identität](https://learn.microsoft.com/de-de/entra/identity/hybrid/) |
| Entra Join und Geräteregistrierung | Registrierte, Entra-joined und hybrid-joined Geräte vergleichen | [Geräteidentität](https://learn.microsoft.com/de-de/entra/identity/devices/) |
| Intune-Enrollment und Enrollment-Einschränkungen | Einen unterstützten Test-Enrollment-Pfad konfigurieren und den ersten Fehler untersuchen | [Intune-Enrollment](https://learn.microsoft.com/de-de/mem/intune/enrollment/) |
| Konfigurationsprofile und Kiosk | Ein reversibles Profil bereitstellen und effektive Einstellungen sowie Konflikte validieren | [Gerätekonfiguration](https://learn.microsoft.com/de-de/mem/intune/configuration/) |
| WLAN-Profil für iOS/iPadOS | Plattformabhängige Payloads, Zertifikate und Zuweisungsumfang verstehen | [Apple-Enrollment](https://learn.microsoft.com/de-de/mem/intune/enrollment/device-enrollment-program-enroll-ios) |
| Group Policy Analytics | Veraltete GPO-Einstellungen inventarisieren und unterstützte Einstellungen Intune zuordnen | [Group Policy Analytics](https://learn.microsoft.com/de-de/mem/intune/configuration/group-policy-analytics) |
| Geräte- und Benutzeraktivität überwachen | Gerätestatus, Auditprotokolle und Anmeldeinformationen lesen, ohne personenbezogene Daten zu exportieren | [Intune-Berichte](https://learn.microsoft.com/de-de/mem/intune/fundamentals/reports) |
| Cloud-App-Bereitstellung | Eine harmlose Test-App bereitstellen und Zuweisung, Anforderungen und Erkennung prüfen | [Win32-App-Verwaltung](https://learn.microsoft.com/de-de/mem/intune/apps/apps-win32-app-management) |
| App-Schutz für Mobilgeräte | Datenschutzverhalten bei verwalteten und nicht verwalteten Apps/Geräten testen | [App-Schutzrichtlinien](https://learn.microsoft.com/de-de/mem/intune/apps/app-protection-policy) |
| MFA, SSPR und Gerätekonformität | Zusammenspiel von Identitätskontrollen, Compliance und Conditional Access erklären | [Conditional Access](https://learn.microsoft.com/de-de/entra/identity/conditional-access/) |
| Endgerätesicherheit und BitLocker | Sicherheitsrichtlinie pilotieren und tatsächlichen Gerätezustand sowie Wiederherstellungsprozess prüfen | [Endgerätesicherheit](https://learn.microsoft.com/de-de/mem/intune/protect/endpoint-security) |
| Windows Autopilot und Reset | Profilzuweisung, ESP, App-Bereitstellung und Wiederherstellung auf einem Testgerät validieren | [Windows Autopilot](https://learn.microsoft.com/de-de/autopilot/) |
| Windows-Bereitstellung mit MDT | Historischen Ablauf erkennen und vor der Nutzung mit aktuellen Autopilot-/Intune-Optionen vergleichen | [Windows-Bereitstellung](https://learn.microsoft.com/de-de/windows/deployment/) |

## MS-102: Microsoft-365-Administration

| Thema aus dem Archiv | Aktualisiertes Lernziel | Aktuelle Referenz |
|---|---|---|
| Tenant-Grundlagen und Gruppen | Synthetische Benutzer, Gruppen, freigegebene Postfächer und Rollenumfang verwalten | [Microsoft-365-Administration](https://learn.microsoft.com/de-de/microsoft-365/admin/) |
| Gruppen und Benutzer im Batch erstellen | Unterstützte Verwaltungsoberflächen oder Graph PowerShell mit minimalen Berechtigungen nutzen | [Microsoft Graph PowerShell](https://learn.microsoft.com/de-de/powershell/microsoftgraph/) |
| Mailflow-Fehlerbehebung | Dienststatus, Message Trace, Empfängerkonfiguration und Transportregeln unterscheiden | [Exchange-Online-Mailflow](https://learn.microsoft.com/de-de/exchange/mail-flow/mail-flow) |
| Dienststatus | Dienstvorfälle, Hinweise und Tenant-Benachrichtigungen vor lokaler Fehlerbehebung prüfen | [Dienststatus](https://learn.microsoft.com/de-de/microsoft-365/enterprise/view-service-health) |
| Bereitstellung von Microsoft-365-Apps | Bereitstellungsoptionen verstehen und Installations-/Updatezustand prüfen | [Microsoft-365-Apps-Admin-Center](https://learn.microsoft.com/de-de/microsoft-365-apps/admin-center/overview) |
| Synchronisierung von AD DS zu Entra | Identitätslebenszyklus, Synchronisierungsumfang, Attributkonflikte und Anmeldeprotokolle nachvollziehen | [Hybride Identität](https://learn.microsoft.com/de-de/entra/identity/hybrid/) |
| TLS-1.2-Referenznotiz | Registry-Einstellungen als anwendungsspezifisch behandeln und unterstützte Standardwerte vor Änderungen prüfen | [Windows-TLS-Hinweise](https://learn.microsoft.com/de-de/windows-server/security/tls/tls-registry-settings) |

Das Archiv enthält Beispielbenutzer und tenantbezogene CSV-/TXT-Dateien. Lade diese Dateien nicht hoch und verwende deren Identitäten oder Domains nicht erneut. Erstelle ausschließlich die notwendigen synthetischen Testdaten in einem entbehrlichen Tenant.

## AZ-800: Windows-Server-Kerndienste

| Thema aus dem Archiv | Aktualisiertes Lernziel | Aktuelle Referenz |
|---|---|---|
| AD DS installieren und Domänencontroller heraufstufen | Eine entbehrliche Lab-Domäne aufbauen und DNS sowie Verzeichniszustand validieren | [AD DS](https://learn.microsoft.com/de-de/windows-server/identity/ad-ds/active-directory-domain-services) |
| Standorte, Replikation und Vertrauensstellungen | Topologie, Subnetzzuordnung, Replikationszustand und Vertrauensgrenzen erklären | [AD-DS-Replikation](https://learn.microsoft.com/de-de/windows-server/identity/ad-ds/get-started/replication/active-directory-replication-concepts) |
| RODC und gMSA | Delegierten Zugriff, Dienstidentität und Voraussetzungen verstehen | [Group Managed Service Accounts](https://learn.microsoft.com/de-de/windows-server/identity/ad-ds/manage/group-managed-service-accounts/group-managed-service-accounts-overview) |
| Kennwortrichtlinien und PSO | Umfang und Priorität von Kennwortrichtlinien in einem Lab modellieren | [Kennwortrichtlinien](https://learn.microsoft.com/de-de/windows-server/identity/ad-ds/manage/understand-default-user-accounts) |
| DNS-Zonen und DNSSEC | Eine Lab-Zone konfigurieren und DNS-Auflösung sowie DNSSEC-Verhalten validieren | [DNS unter Windows Server](https://learn.microsoft.com/de-de/windows-server/networking/dns/dns-top) |
| DHCP-Failover und IPAM | Leases, Failoverzustand und Sichtbarkeit der Adressverwaltung prüfen | [DHCP](https://learn.microsoft.com/de-de/windows-server/networking/technologies/dhcp/dhcp-top) |
| Routing, VPN und NPS | Abhängigkeiten zwischen Routing, Firewall, Authentifizierung und Richtlinien abbilden | [Remotezugriff](https://learn.microsoft.com/de-de/windows-server/remote/remote-access/) |
| Speicherpools und iSCSI | Ein entbehrliches Speicher-Lab erstellen und Netzwerk-/Zugriffsgrenzen prüfen | [Storage Spaces](https://learn.microsoft.com/de-de/windows-server/storage/storage-spaces/overview) |
| Deduplizierung und FSRM | Speicherwirkung messen und Kontingente/Dateiprüfungen mit synthetischen Dateien testen | [Datendeduplizierung](https://learn.microsoft.com/de-de/windows-server/storage/data-deduplication/overview) |

## AZ-801: Sicherheit, Hochverfügbarkeit und Wiederherstellung

| Thema aus dem Archiv | Aktualisiertes Lernziel | Aktuelle Referenz |
|---|---|---|
| BitLocker und EFS | Verschlüsselungsfälle vergleichen und Wiederherstellung in einer entbehrlichen VM prüfen | [BitLocker](https://learn.microsoft.com/de-de/windows/security/operating-system-security/data-protection/bitlocker/) |
| Firewall-Verbindungssicherheit | Eng begrenzte Regeln testen und erlaubten sowie blockierten Verkehr nachweisen | [Windows Firewall](https://learn.microsoft.com/de-de/windows/security/operating-system-security/network-security/windows-firewall/) |
| WSUS | Als ältere Übung behandeln und aktuellen Produktlebenszyklus sowie Updateoptionen prüfen | [Windows-Server-Updatehinweise](https://learn.microsoft.com/de-de/windows-server/administration/windows-server-update-services/) |
| Failoverclustering und Dateidienste | Quorum, Clusterprüfung, Speicher-/Netzwerkvoraussetzungen und Fehlerverhalten verstehen | [Failoverclustering](https://learn.microsoft.com/de-de/windows-server/failover-clustering/failover-clustering-overview) |
| Storage Spaces Direct | Hardware- und Supportvoraussetzungen vor der Planung eines Labs oder Designs prüfen | [Storage Spaces Direct](https://learn.microsoft.com/de-de/windows-server/storage/storage-spaces/storage-spaces-direct-overview) |
| Hyper-V Replica | Replikationsintervalle, Wiederherstellungspunkte und geplantes/ungeplantes Failover erklären | [Hyper-V Replica](https://learn.microsoft.com/de-de/windows-server/virtualization/hyper-v/replication) |
| Network Load Balancing | Historische Übung mit aktuellen Plattformanforderungen und Alternativen vergleichen | [Windows-Server-Netzwerk](https://learn.microsoft.com/de-de/windows-server/networking/) |
| Leistungsüberwachung und Audit | Baseline erstellen, kontrollierte Ereignisse erzeugen und Nachweise dokumentieren | [Leistungsüberwachung](https://learn.microsoft.com/de-de/windows-server/administration/performance-tuning/) |
| Migration und Wiederherstellung | Abhängigkeiten erfassen, RPO/RTO definieren, Restore testen und Rollback dokumentieren | [Azure Migrate](https://learn.microsoft.com/de-de/azure/migrate/) |

## Standardvorlage für Lab-Protokolle

Dokumentiere für jedes Lab:

1. Ziel: Welches Verhalten oder Konzept wird getestet?
2. Umfang: Welche entbehrlichen VMs, welcher Testtenant und welche synthetischen Identitäten werden genutzt?
3. Voraussetzungen: Rollen, Lizenzen, Netzwerk und unterstützte Versionen.
4. Plan: Wichtige Konfigurationsentscheidungen und erwartetes Ergebnis.
5. Validierung: Welcher Status, welches Protokoll, welche Abfrage oder welcher Test belegt das Ergebnis?
6. Fehlerbehebung: Symptom, Hypothese, Nachweis, Ursache und Lösung.
7. Sicherheit: Berechtigungen, Datenoffenlegung, Wiederherstellung und Rollback.
8. Bereinigung: Temporäre Zuweisungen, Benutzer, Ressourcen und Testdaten entfernen.
9. Referenzen: Aktuelle Microsoft-Learn-Seiten und Datum der Prüfung.

## Grenzen der Veröffentlichung

Dieser Katalog ist eine neue Zusammenfassung von Themen und keine Kopie der ursprünglichen Übungsblätter. Das originale Logos, gebrandete PDFs, PowerPoint-Präsentationen, Beispieldateien aus Tenants, CSV-Exporte und Benutzerlisten werden bewusst nicht in das Portfolio aufgenommen.
