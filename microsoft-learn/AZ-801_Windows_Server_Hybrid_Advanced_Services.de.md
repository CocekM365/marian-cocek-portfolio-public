# AZ-801: Windows Server Hybrid Advanced Services

Status: Die Prüfung wurde am 30. September 2026 eingestellt. Die Themen bleiben als Referenz zu Windows-Server-Sicherheit und Ausfallsicherheit erhalten, sind aber kein aktiver Prüfungsplan.

- [Offizieller AZ-801-Lernleitfaden und Status](https://learn.microsoft.com/de-de/credentials/certifications/resources/study-guides/az-801)
- [Windows-Server-Sicherheit](https://learn.microsoft.com/de-de/windows-server/security/)
- [Failoverclustering](https://learn.microsoft.com/de-de/windows-server/failover-clustering/failover-clustering-overview)

## Themen aus den archivierten Übungen

Die Übungen behandeln BitLocker und EFS, Windows Server Update Services (WSUS), Verbindungssicherheitsregeln der Windows Defender Firewall, Failovercluster, Storage Spaces Direct, Hyper-V Replica, Network Load Balancing (NLB), Leistungsüberwachung, Überwachungsrichtlinien und Zugriffsüberwachung. Ergänzende Notizen beziehen sich auf Migration und Azure-Dienste.

Das Material ist ein historisches Schulungsarchiv. Prüfe vor der Verwendung von Verfahren den aktuellen Produktlebenszyklus, unterstützte Betriebssystemversionen und Microsoft-Empfehlungen.

## 1. Server- und Datenschutz

- BitLocker, Wiederherstellungsschlüssel und TPM-Aspekte
- EFS und Wiederherstellungsplanung
- Regeln der Windows Defender Firewall und Verbindungssicherheit
- Überwachungsrichtlinien sowie Datei- und Verzeichnisdienstüberwachung
- Sichere Updateverwaltung und Prüfung des Update-Compliance-Status
- Privilegierter Zugriff, Least Privilege und gehärtete Serverkonfiguration

Verschlüsselung ist nur eine Schutzschicht. Dokumentiere die Verwahrung von Wiederherstellungsschlüsseln, Zugriffskontrollen, Überwachung und getestete Wiederherstellungsverfahren.

### Hinweis zu WSUS und Updateverwaltung

Das Archiv enthält eine WSUS-Übung. Behandle sie als Legacy-/Kompatibilitätsthema und prüfe vor einer neuen Designentscheidung den aktuellen Microsoft-Produktlebenszyklus und die Empfehlungen zur Updateverwaltung. Vergleiche die Anforderungen bei Bedarf mit unterstützter Windows-Server-Updateverwaltung und Azure Update Manager. Gehe nicht davon aus, dass jeder ältere Lab-Ablauf weiterhin der bevorzugte Ansatz ist.

## 2. Hochverfügbarkeit und Ausfallsicherheit

- Failoverclustering, Clusterprüfung, Quorum sowie Netzwerk- und Speicheranforderungen
- Dateiserverrolle auf einem Cluster
- Konzepte und Supportanforderungen von Storage Spaces Direct (S2D)
- Hyper-V Replica und Planung von Wiederherstellungspunkten
- Network Load Balancing und Lastverteilung
- Unterschied zwischen Hochverfügbarkeit, Backup und Disaster Recovery

Planungsgrößen:
- RPO: maximal akzeptabler Datenverlust, gemessen als Zeitraum.
- RTO: angestrebte Zeit zur Wiederherstellung eines Dienstes.
- Verfügbarkeit: ob ein Dienst innerhalb definierter Geschäftsanforderungen weiterläuft oder wiederhergestellt wird.

Ein Cluster ersetzt keine Backups. Replikation kann auch beschädigte oder bösartig veränderte Daten replizieren. Eine unabhängige Wiederherstellung bleibt daher erforderlich.

## 3. Monitoring und Audit

- Leistungsüberwachung, Data Collector Sets und Baseline-Vergleiche
- Leistungsschwellen und Alarmierung
- Windows Event Forwarding und Ereignisabonnements, sofern unterstützt
- Überwachung von Objektzugriffen und Verzeichnisdiensten
- Beweissicherung und Ereigniskorrelation
- Dokumentation von Hypothese, Belegen, Ursache und Verifikation

## 4. Migration und hybride Wiederherstellung

- Bestandsaufnahme und Abhängigkeitsanalyse vor einer Migration
- Prüfung unterstützter Zielsysteme und Migrationspfade
- Azure Migrate und unterstützte Azure-IaaS-Szenarien
- Backup- und Wiederherstellungsstrategie, Restore-Tests und Runbooks
- Rollback-Kriterien und Prüfung nach der Migration

## Lab-Reihenfolge auf Basis des Archivs

1. Verschlüsselung: BitLocker in einer entbehrlichen VM konfigurieren und die Wiederherstellung des Schlüssels prüfen.
2. Firewall: Eine eng begrenzte Lab-Regel erstellen und erlaubten sowie blockierten Verkehr prüfen.
3. Audit: Gezielte Überwachung aktivieren, kontrollierte Ereignisse erzeugen und die Nachweise prüfen.
4. Updates: Die vorhandene WSUS-Übung mit aktuellen Lebenszyklusinformationen vergleichen und eine unterstützte Alternative für ein neues Design dokumentieren.
5. Cluster: Ein Zwei-Knoten-Lab nur planen und validieren, wenn der Virtualisierungshost die erforderliche Konfiguration unterstützt.
6. Replikation: Eine Testbeziehung für Hyper-V Replica konfigurieren und das Verhalten der Wiederherstellungspunkte dokumentieren.
7. Lastverteilung: Die historische NLB-Übung mit aktuellen Plattformanforderungen und alternativen Lastverteilungsoptionen vergleichen.
8. Monitoring: Eine Baseline und einen Schwellenwertalarm erstellen und einen wiederholbaren Fehlerbehebungsablauf dokumentieren.
9. Wiederherstellung: RPO/RTO definieren, eine Wiederherstellung testen und Ergebnis sowie Lücken festhalten.

## Abschluss-Checkliste

- [ ] BitLocker und EFS sowie ihre Wiederherstellungsanforderungen erklären
- [ ] Eine eng begrenzte Firewallrichtlinie erstellen und den erwarteten Verkehr validieren
- [ ] Failoverclustering, Quorum und Abhängigkeiten des Clusterspeichers erklären
- [ ] Clustering, Replikation, Backup und Disaster Recovery unterscheiden
- [ ] RPO/RTO für einen Lab-Dienst definieren und testen
- [ ] Leistungs- und Auditnachweise interpretieren
- [ ] Lebenszyklus und Supportstatus prüfen, bevor ältere Lab-Schritte erneut verwendet werden

## Offizielle Referenzen

- [AZ-801-Lernleitfaden (eingestellte Prüfung)](https://learn.microsoft.com/de-de/credentials/certifications/resources/study-guides/az-801)
- [Windows-Server-Sicherheit](https://learn.microsoft.com/de-de/windows-server/security/)
- [Failoverclustering](https://learn.microsoft.com/de-de/windows-server/failover-clustering/failover-clustering-overview)
- [Storage Spaces Direct](https://learn.microsoft.com/de-de/windows-server/storage/storage-spaces/storage-spaces-direct-overview)
- [Azure Backup](https://learn.microsoft.com/de-de/azure/backup/)
- [Azure Site Recovery](https://learn.microsoft.com/de-de/azure/site-recovery/)
