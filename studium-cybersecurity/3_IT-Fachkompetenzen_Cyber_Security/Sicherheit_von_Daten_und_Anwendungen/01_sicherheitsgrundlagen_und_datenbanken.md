# Sicherheitsgrundlagen und Datenbanksicherheit

## 1. Schutzziele der Informationssicherheit

Die drei klassischen Schutzziele werden häufig als CIA-Triade bezeichnet:

- Vertraulichkeit (Confidentiality): Nur berechtigte Personen oder Systeme dürfen Informationen lesen.
- Integrität (Integrity): Daten und Systeme dürfen nicht unbemerkt oder unberechtigt verändert werden.
- Verfügbarkeit (Availability): Berechtigte Nutzer können Daten und Dienste bei Bedarf verwenden.

Beispiel aus dem Unternehmensalltag: Eine Personaldatei muss vor unberechtigtem Lesen geschützt sein (Vertraulichkeit), darf nicht unbemerkt verändert werden (Integrität) und muss für die zuständige Personalabteilung verfügbar sein (Verfügbarkeit).

Weitere wichtige Begriffe:

- Authentifizierung: Nachweis, wer ein Benutzer oder System ist.
- Autorisierung: Festlegung, welche Aktionen diese Identität ausführen darf.
- Nachvollziehbarkeit: Sicherheitsrelevante Aktionen werden angemessen protokolliert.
- Datenschutz: Schutz personenbezogener Daten und Einhaltung der geltenden rechtlichen Vorgaben.

## 2. Risiko verstehen

Ein Risiko entsteht, wenn eine Bedrohung eine Schwachstelle ausnutzen kann und dadurch ein Schaden möglich wird. In der Praxis bewertet man unter anderem Eintrittswahrscheinlichkeit und Auswirkung.

Beispiele:
- Ein gemeinsam genutztes Administratorkonto erschwert die Zuordnung von Änderungen.
- Fehlende Updates können bekannte Schwachstellen offenlassen.
- Ein ungeschütztes Backup kann sensible Daten offenlegen.

Eine Risikobehandlung kann Risiken vermeiden, reduzieren, übertragen oder bewusst akzeptieren. Die Entscheidung sollte dokumentiert und regelmäßig überprüft werden.

## 3. Datenbanken absichern

Wichtige Maßnahmen:

1. Least Privilege: Konten erhalten nur die Rechte, die sie für ihre Aufgabe benötigen.
2. Rollenbasierte Rechtevergabe: Berechtigungen werden möglichst über Rollen verwaltet, nicht einzeln und unkontrolliert pro Person.
3. Trennung von Aufgaben: Anwendungs-, Administrations- und Prüfkonten sollten nicht unnötig zusammengelegt werden.
4. Datenminimierung: Nur notwendige personenbezogene Daten speichern und nur so lange wie erforderlich aufbewahren.
5. Backups und Wiederherstellungstests: Sicherungen regelmäßig prüfen. Eine vorhandene Sicherung ist erst dann belastbar, wenn eine Wiederherstellung getestet wurde.
6. Protokollierung und Monitoring: Zugriffe und privilegierte Änderungen angemessen nachvollziehbar machen.
7. Patch- und Schwachstellenmanagement: Datenbanksoftware, Betriebssysteme und Abhängigkeiten aktuell halten.

### GRANT und REVOKE

SQL-Rechte können je nach Datenbanksystem beispielsweise mit `GRANT` vergeben und mit `REVOKE` entzogen werden.

```sql
-- Schematisches Beispiel; vor Nutzung an das Datenbanksystem anpassen.
GRANT SELECT ON kunden TO reporting_user;
REVOKE SELECT ON kunden FROM reporting_user;
```

Das Beispiel zeigt nur das Prinzip. Die genaue Syntax und Rechtevererbung hängen vom eingesetzten Datenbanksystem ab. Produktive Rechteänderungen müssen geprüft und kontrolliert durchgeführt werden.

## 4. Anonymisierung und Pseudonymisierung

- Anonymisierung: Personenbezug lässt sich mit den verfügbaren Mitteln nicht mehr herstellen.
- Pseudonymisierung: Direkte Identifikatoren werden durch Ersatzwerte ersetzt. Eine Zuordnung kann mit zusätzlichen Informationen weiterhin möglich sein.

Pseudonymisierte Daten sind daher nicht automatisch anonym. Zugriffsrechte, getrennte Aufbewahrung der Zuordnungsdaten und ein klarer Zweck bleiben wichtig.

## Merksätze

- Sicherheit ist mehr als Verschlüsselung: Rechte, Updates, Protokolle und Wiederherstellung gehören dazu.
- Ein Benutzerkonto sollte nicht mehr dürfen, als es für seine Aufgabe benötigt.
- Backup-Erstellung und erfolgreiche Wiederherstellung sind zwei unterschiedliche Dinge.
