# Sicheres Design und Testen

Viele Schwachstellen entstehen schon im Entwurf, nicht erst in einer einzelnen Codezeile. Deshalb gehören Sicherheitsprinzipien in die Planung, und Tests müssen diese Entscheidungen später nachweisen.

## 1. Prinzipien des sicheren Entwurfs

- Defense in Depth: Mehrere Schutzschichten greifen ineinander. Fällt eine Schicht aus, bleiben weitere bestehen, etwa Netztrennung, Zugriffskontrolle, Verschlüsselung und Überwachung.
- Least Privilege: Personen, Dienste und Prozesse erhalten nur die Rechte, die sie für ihre Aufgabe brauchen.
- Need to Know: Auch lesender Zugriff bleibt auf die Informationen begrenzt, die für die Aufgabe nötig sind.
- Security by Design: Sicherheitsanforderungen werden von Anfang an mitgedacht, nicht erst kurz vor der Freigabe ergänzt.
- Security by Default: Die Ausgangskonfiguration ist restriktiv. Wer mehr öffnen will, muss das bewusst tun.
- Privacy by Design: Schutz personenbezogener Daten wird in den Entwurf aufgenommen, einschließlich Zweckbindung und Datenminimierung.
- Fail securely: Bei einem Fehler bleibt das System in einem sicheren Zustand, etwa durch verweigerte Zugriffe statt offener Standardrechte.
- Untrusted input: Eingaben von außerhalb einer Vertrauensgrenze werden geprüft und nicht ungeprüft weiterverarbeitet.

```mermaid
flowchart TB
  A["Angreifende Person oder unsichere Eingabe"]
  N["Netz und Perimeter"]
  I["Identität und Rechte"]
  C["Anwendungslogik und Validierung"]
  D["Daten und Schlüssel"]
  M["Protokollierung und Reaktion"]
  A --> N --> I --> C --> D
  N --> M
  I --> M
  C --> M
  D --> M

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class A gray;
  class N blue;
  class I violet;
  class C amber;
  class D green;
  class M green;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## 2. Entwurfs- und Implementierungsfehler

Typische Entwurfsfehler sind fehlende Vertrauensgrenzen, zu weit gefasste Schnittstellen, unklare Zustände beim Löschen von Daten oder eine Architektur, die alle Rechte in einem Konto bündelt. Sie lassen sich später nur mit hohem Aufwand korrigieren.

Typische Implementierungsfehler sind unsichere Verarbeitung von Eingaben, unsichere Speicherung von Geheimnissen, missachtete Fehlersituationen oder die Nutzung veralteter Bibliotheken. Sichere Programmierpraxis, Reviews und automatisierte Prüfungen reduzieren diese Fehler, ersetzen den Entwurf aber nicht.

Ein Löschkonzept legt fest, was "gelöscht" konkret bedeutet. Dazu gehört, ob ein Datensatz nur fachlich unsichtbar oder auch physisch entfernt wird, wie Kopien in Sicherungen, Protokollen und Replikaten behandelt werden und wie lange rechtliche Aufbewahrung den Vorgang verzögert. Ohne dieses Konzept bleiben Reste oft länger erhalten, als angenommen.

## 3. Testen und Testumgebungen

Sicherheitstests brauchen eine Umgebung, die dem Produktivsystem hinreichend ähnelt, ohne echte personenbezogene oder sonst schützenswerte Daten unnötig zu gefährden. Unvollständige Testdaten oder offene Testkonten erzeugen blinde Flecken oder selbst neue Risiken.

Neben funktionalen Tests gehören hierher unter anderem Berechtigungsprüfungen, Tests typischer Fehleingaben, Prüfung von Abhängigkeiten und gezielte Sicherheitstests. Automatisierung macht wiederkehrende Fälle zuverlässiger. Explorative oder manuelle Prüfungen bleiben sinnvoll, wo Logik oder Missbrauchsszenarien schwer zu automatisieren sind.

## 4. Automation Test Life Cycle

Der Automation Test Life Cycle beschreibt, wie Testautomatisierung geplant, aufgebaut und betrieben wird. Der Ablauf führt am Ende wieder an den Anfang, damit der Prozess verbessert werden kann.

```mermaid
flowchart TD
  S["Umfang der Automatisierung festlegen"]
  T["Werkzeug auswählen"]
  P["Plan, Design und Strategie"]
  E["Testumgebung einrichten"]
  X["Skripte erstellen und ausführen"]
  R["Ergebnisse und Berichte"]
  S --> T --> P --> E --> X --> R
  R --> S

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class S gray;
  class T amber;
  class P blue;
  class E violet;
  class X green;
  class R green;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

Die sechs Schritte in Kurzform:

1. Umfang festlegen: Welche Fälle eignen sich für Automatisierung, und welches Ziel wird verfolgt?
2. Werkzeug auswählen: Plattform, Anbindung an CI/CD, Einarbeitungsaufwand und Kosten prüfen.
3. Plan, Design und Strategie: Reihenfolge, Testdaten und Verantwortlichkeiten beschreiben.
4. Testumgebung einrichten: Stände, Rechte und Testdaten so wählen, dass Ergebnisse aussagekräftig und geschützt bleiben.
5. Skripte erstellen und ausführen: Wiederholbare Tests umsetzen und in den Entwicklungsablauf einbinden.
6. Ergebnisse berichten: Befunde nachvollziehbar machen und in die nächste Runde des Zyklus übernehmen.

Automatisierung lohnt sich vor allem bei wiederkehrenden Fällen. Fälle, die sich ständig ändern oder kaum Wiederholwert haben, bleiben oft besser manuell.

## Merksätze

- Mehrere Schutzschichten und minimale Rechte gehören schon in den Entwurf.
- Ein Löschkonzept muss Kopien und Aufbewahrungspflichten einschließen.
- Testautomatisierung folgt einem eigenen Kreislauf aus Umfang, Werkzeug, Plan, Umgebung, Ausführung und Bericht.
