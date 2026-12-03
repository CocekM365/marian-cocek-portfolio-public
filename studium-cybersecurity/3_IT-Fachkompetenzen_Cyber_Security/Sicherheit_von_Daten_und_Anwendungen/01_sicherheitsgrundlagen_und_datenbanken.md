# Sicherheitsgrundlagen und Datenbanksicherheit

## 1. Schutzziele der Informationssicherheit

Die drei klassischen Schutzziele werden häufig als CIA-Triade bezeichnet.

- Vertraulichkeit (Confidentiality): Nur berechtigte Personen oder Systeme dürfen Informationen lesen.
- Integrität (Integrity): Daten und Systeme dürfen nicht unbemerkt oder unberechtigt verändert werden.
- Verfügbarkeit (Availability): Berechtigte Nutzer können Daten und Dienste bei Bedarf verwenden.

Dazu kommen weitere Ziele, die in der Praxis oft genauso wichtig sind.

- Authentifizierung: Nachweis, wer ein Benutzer oder System ist.
- Autorisierung: Festlegung, welche Aktionen diese Identität ausführen darf.
- Nichtabstreitbarkeit: Eine Handlung lässt sich der handelnden Person später nachweisen.
- Nachvollziehbarkeit: Sicherheitsrelevante Aktionen werden angemessen protokolliert.
- Datenschutz: Schutz personenbezogener Daten und Einhaltung der geltenden rechtlichen Vorgaben.

Beispiel: Eine Personaldatei muss vor unberechtigtem Lesen geschützt sein (Vertraulichkeit), darf nicht unbemerkt verändert werden (Integrität) und muss für die zuständige Stelle verfügbar sein (Verfügbarkeit). Wer sie öffnet, muss nachweisbar angemeldet und dazu berechtigt sein.

```mermaid
flowchart TB
  P["Informationssicherheit"]
  C["Vertraulichkeit"]
  I["Integrität"]
  A["Verfügbarkeit"]
  AU["Authentifizierung"]
  AZ["Autorisierung"]
  N["Nichtabstreitbarkeit"]
  L["Nachvollziehbarkeit"]
  P --> C
  P --> I
  P --> A
  P --> AU
  P --> AZ
  P --> N
  P --> L

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class P gray;
  class C blue;
  class I green;
  class A amber;
  class AU violet;
  class AZ violet;
  class N green;
  class L amber;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## 2. Risiko verstehen

Ein Risiko entsteht, wenn eine Bedrohung eine Schwachstelle ausnutzen kann und dadurch ein Schaden möglich wird. In der Praxis bewertet man unter anderem Eintrittswahrscheinlichkeit und Auswirkung.

Beispiele:

- Ein gemeinsam genutztes Administratorkonto erschwert die Zuordnung von Änderungen.
- Fehlende Updates können bekannte Schwachstellen offenlassen.
- Ein ungeschütztes Backup kann sensible Daten offenlegen.

Eine Risikobehandlung kann Risiken vermeiden, reduzieren, übertragen oder bewusst akzeptieren. Die Entscheidung sollte dokumentiert und regelmäßig überprüft werden. Typische Rahmenwerke dafür sind unter anderem ISO/IEC 27001 und das Cybersecurity Framework des NIST. Die konkreten Schritte einer Risikobewertung stehen in der [Notiz zur Bedrohungsmodellierung](07_bedrohungsmodellierung.md).

## 3. Zugriffskontrolle

Zugriffskontrolle verbindet Authentifizierung und Autorisierung. Erst wird die Identität geprüft, dann entscheidet eine Regel, ob der gewünschte Zugriff erlaubt ist.

```mermaid
flowchart LR
  U["Benutzer oder Dienst"]
  N1["Authentifizierung"]
  Z["Autorisierung"]
  R["Ressource"]
  P["Protokollierung"]
  U --> N1
  N1 --> Z
  Z --> R
  Z --> P

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class U gray;
  class N1 blue;
  class Z violet;
  class R green;
  class P amber;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

Gängige Modelle:

- Discretionary Access Control (DAC): Wer Rechte an einem Objekt hat, darf sie oft selbst an andere weitergeben. Das ist flexibel, kann aber unübersichtlich werden.
- Mandatory Access Control (MAC): Eine festgelegte Richtlinie steuert den Zugriff. Benutzer können sie in der Regel nicht selbst ändern. Das Modell findet sich häufig in stark geregelten Umgebungen.
- Role-Based Access Control (RBAC): Rechte werden in Rollen gebündelt und Personen über ihre Aufgabe zugewiesen. Das erleichtert die Verwaltung, wenn Rollen zum tatsächlichen Bedarf passen.
- Attribute-Based Access Control (ABAC): Die Entscheidung stützt sich auf Merkmale von Person, Objekt und Kontext, etwa Abteilung, Datenklasse oder Uhrzeit.

In relationalen Datenbanken kommen oft Sichten (Views) hinzu. Eine Sicht zeigt nur die Spalten und Zeilen, die eine Rolle sehen soll. Das ersetzt die Rechtevergabe nicht, begrenzt aber die sichtbare Datenmenge.

### GRANT und REVOKE

SQL-Rechte können je nach Datenbanksystem beispielsweise mit `GRANT` vergeben und mit `REVOKE` entzogen werden.

```sql
-- Schematisches Beispiel. Die Syntax vor der Nutzung an das Datenbanksystem anpassen.
GRANT SELECT ON kunden TO reporting_user
REVOKE SELECT ON kunden FROM reporting_user
```

Das Beispiel zeigt nur das Prinzip. Die genaue Syntax und die Vererbung von Rechten hängen vom eingesetzten Datenbanksystem ab. Produktive Rechteänderungen müssen geprüft und kontrolliert durchgeführt werden.

## 4. Datenbanken absichern

Wichtige Maßnahmen:

1. Least Privilege: Konten erhalten nur die Rechte, die sie für ihre Aufgabe brauchen.
2. Rollenbasierte Rechtevergabe: Berechtigungen werden möglichst über Rollen verwaltet, nicht einzeln und unkontrolliert pro Person.
3. Trennung von Aufgaben: Anwendungs-, Administrations- und Prüfkonten sollten nicht unnötig zusammengelegt werden.
4. Datenminimierung: Nur notwendige personenbezogene Daten speichern und nur so lange wie erforderlich aufbewahren.
5. Backups und Wiederherstellungstests: Eine vorhandene Sicherung ist erst dann belastbar, wenn eine Wiederherstellung getestet wurde. Einzelheiten stehen in der [Notiz zu Sicherung und Wiederherstellung](08_datensicherung_und_recovery.md).
6. Protokollierung und Auditierung: Zugriffe und privilegierte Änderungen nachvollziehbar machen. Die Auswertung braucht klare Zuständigkeiten, sonst bleiben Protokolle ungenutzt.
7. Basishärtung: Unnötige Dienste und Standardkonten abschalten, sichere Ausgangskonfiguration wählen und die Angriffsfläche klein halten.
8. Patch- und Schwachstellenmanagement: Datenbanksoftware, Betriebssysteme und Abhängigkeiten aktuell halten.

## 5. Datenschutz und gesetzliche Vorgaben

Die Datenschutz-Grundverordnung (DSGVO) verlangt unter anderem Rechtmäßigkeit, Zweckbindung, Datenminimierung, Richtigkeit, Speicherbegrenzung sowie Integrität und Vertraulichkeit. Für Datenbanken heißt das konkret: nur nötige personenbezogene Daten speichern, Zugriffe begrenzen, Schutzmaßnahmen dokumentieren und Lösch- oder Aufbewahrungspflichten einhalten.

Datenbanksicherheit und Datenschutz greifen ineinander. Technische Kontrollen allein reichen nicht, wenn der Zweck der Verarbeitung unklar bleibt. Organisatorische Regeln allein reichen nicht, wenn Konten zu weit berechtigt sind oder Sicherungen ungeschützt liegen.

## 6. Anonymisierung und Pseudonymisierung

- Anonymisierung: Personenbezug lässt sich mit den verfügbaren Mitteln nicht mehr herstellen.
- Pseudonymisierung: Direkte Identifikatoren werden durch Ersatzwerte ersetzt. Eine Zuordnung kann mit zusätzlichen Informationen weiterhin möglich sein.

Pseudonymisierte Daten gelten daher nicht automatisch als anonym. Zugriffsrechte, getrennte Aufbewahrung der Zuordnungsdaten und ein klarer Zweck bleiben wichtig.

## Merksätze

- Rechte, Updates, Protokolle und Wiederherstellung gehören zur Sicherheit ebenso wie Verschlüsselung.
- Ein Benutzerkonto sollte nicht mehr dürfen, als es für seine Aufgabe braucht.
- Backup-Erstellung und erfolgreiche Wiederherstellung sind zwei unterschiedliche Dinge.
