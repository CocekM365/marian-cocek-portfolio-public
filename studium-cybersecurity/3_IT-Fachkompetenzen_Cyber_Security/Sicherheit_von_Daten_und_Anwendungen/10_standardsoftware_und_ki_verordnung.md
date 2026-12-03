# Standardsoftware und EU-KI-Verordnung

Nicht jede Anwendung wird selbst geschrieben. Viele Organisationen nutzen Standardsoftware, etwa Systeme für Personal, Finanzen oder andere Geschäftsprozesse. Zusätzlich gelten für den Einsatz von Künstlicher Intelligenz in der EU inzwischen eigene Regeln.

## 1. Sicherheit bei Standardsoftware

Bei eingekaufter Software bleibt die Verantwortung für einen sicheren Betrieb geteilt. Der Hersteller liefert den Code und typischerweise Updates. Die betreibende Organisation entscheidet über Konfiguration, Rechte, Anbindung und den Umgang mit Daten.

Wichtige Punkte:

- Inventar halten: Welche Produkte, Versionen und Schnittstellen sind im Einsatz?
- Updates zeitnah planen und vorher in einer Testumgebung prüfen.
- Standardkonten, Standardpasswörter und unnötig offene Module abschalten.
- Anpassungen und Erweiterungen dokumentieren, weil sie eigene Schwachstellen einführen können.
- Schnittstellen und Programmierschnittstellen (APIs) ebenso schützen wie die Benutzeroberfläche.
- Protokolle auswerten und Zuständigkeiten für Vorfälle festlegen.
- Verträge und Auftragsverarbeitung klären, wenn personenbezogene Daten verarbeitet werden.

## 2. Berechtigungen in Standardsoftware

In solchen Systemen sind Rollen- und Berechtigungskonzepte oft schon vorbereitet, müssen aber an die eigene Organisation angepasst werden. Bewährt haben sich:

- Rollen am tatsächlichen Bedarf ausrichten, nicht an historischen Einzelrechten.
- Funktionstrennung bei kritischen Abläufen, etwa Anlage und Freigabe.
- Regelmäßige Rezertifizierung von Rechten.
- Technische Konten und Schnittstellenkonten ebenso eng berechtigen wie Personenkonten.
- Federated Login nutzen, wo es passt, damit Identitäten zentral gepflegt werden können.

Für die Anmeldung über Organisationsgrenzen hinweg wird häufig SAML verwendet. Dabei stellt ein Identitätsanbieter eine Aussage über die angemeldete Person aus, die die Anwendung prüft. Die Qualität der Anmeldung hängt dann stark von diesem Identitätsanbieter und von der sorgfältigen Zuordnung der Attribute ab.

ABAC kann ergänzend zu Rollen eingesetzt werden, wenn Entscheidungen von Merkmalen abhängen, etwa von Abteilung, Datenklasse oder Uhrzeit. Ohne gepflegte Attribute und nachvollziehbare Regeln wird das Modell schnell undurchsichtig.

## 3. EU-KI-Verordnung

Die EU-KI-Verordnung (AI Act) folgt einem risikobasierten Ansatz. Je höher das Risiko für Sicherheit und Grundrechte, desto strenger sind die Pflichten. Die grobe Einteilung:

1. Inakzeptables Risiko: Bestimmte Praktiken sind verboten, etwa soziales Scoring durch Behörden oder Systeme, die Menschen gezielt in schädlicher Weise manipulieren sollen.
2. Hohes Risiko: Systeme in besonders sensiblen Bereichen, etwa in Teilen von Bildung, Strafverfolgung oder kritischer Infrastruktur, unterliegen strengen Anforderungen. Dazu gehören unter anderem Transparenz, Datenqualität und menschliche Aufsicht.
3. Begrenztes Risiko mit Transparenzpflichten: Nutzende Personen müssen erkennen können, dass sie mit einer KI interagieren. Typische Beispiele sind Chatbots.
4. Geringes oder minimales Risiko: Für viele gewöhnliche Anwendungen gelten wenige oder keine zusätzlichen Pflichten, etwa für einfache Filter oder Spiele ohne besonderes Risiko.

Für Modelle mit allgemeinem Verwendungszweck (General-Purpose AI) können zusätzliche Pflichten gelten, unter anderem zu Bewertung und Cybersicherheit, insbesondere wenn von einem systemischen Risiko auszugehen ist.

```mermaid
flowchart TB
  U["Inakzeptables Risiko: verboten"]
  H["Hohes Risiko: strenge Pflichten"]
  T["Begrenztes Risiko: Transparenz"]
  M["Geringes Risiko: wenige oder keine Zusatzpflichten"]
  U --> H
  H --> T
  T --> M

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class U violet;
  class H amber;
  class T blue;
  class M green;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

Für Daten und Anwendungen heißt das konkret: Trainings- und Betriebsdaten schützen, Herkunft und Qualität nachvollziehbar machen, Zugriffe begrenzen, Entscheidungen nachvollziehbar halten und menschliche Kontrolle dort vorsehen, wo das Risiko hoch ist. Bestehende Pflichten, etwa aus der DSGVO oder aus bereichsspezifischen Regeln, bleiben daneben bestehen.

Die Verordnung ist ein rechtlicher Rahmen und kein Ersatz für technische Sorgfalt. Die genaue Einordnung eines Systems gehört in eine begründete Prüfung, nicht in eine schnelle Zuordnung nach dem ersten Eindruck.

## Merksätze

- Bei Standardsoftware bleiben Konfiguration, Rechte und Updates Aufgabe der betreibenden Organisation.
- SAML verlagert die Anmeldung, nicht die Verantwortung für richtige Rechte in der Anwendung.
- Die EU-KI-Verordnung stuft nach Risiko und verlangt besonders bei hohem Risiko Transparenz, Datenqualität und Aufsicht.
