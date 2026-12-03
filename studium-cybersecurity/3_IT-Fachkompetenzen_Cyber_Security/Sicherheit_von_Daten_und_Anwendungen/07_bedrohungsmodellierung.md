# Bedrohungsmodellierung und Risikoanalyse

Bedrohungsmodellierung hilft, Angriffsflächen bewusst zu betrachten, statt nur auf bekannte Einzelprobleme zu reagieren. Zuerst wird das System skizziert, dann werden Bedrohungen sortiert, danach wird das Risiko bewertet und erst dann werden Maßnahmen festgelegt.

## 1. Vorgehen in kurzen Schritten

1. System, Daten und Vertrauensgrenzen skizzieren.
2. Datenflüsse und Identitäten identifizieren.
3. Bedrohungen je Komponente benennen, zum Beispiel mit STRIDE.
4. Risiken bewerten und priorisieren, zum Beispiel mit DREAD.
5. Gegenmaßnahmen und Tests festlegen.
6. Entscheidungen und offene Risiken dokumentieren.

## 2. STRIDE

STRIDE stammt aus dem Umfeld von Microsoft und sortiert Bedrohungen in sechs Kategorien. Jede Kategorie verletzt typischerweise ein bestimmtes Schutzziel.

| Buchstabe | Kategorie | Kurzbedeutung | Typisch verletztes Ziel |
|---|---|---|---|
| S | Spoofing | Identität vortäuschen | Authentifizierung |
| T | Tampering | Daten oder Konfiguration manipulieren | Integrität |
| R | Repudiation | Eine Handlung später abstreiten können | Nichtabstreitbarkeit |
| I | Information Disclosure | Informationen unberechtigt offenlegen | Vertraulichkeit |
| D | Denial of Service | Verfügbarkeit beeinträchtigen | Verfügbarkeit |
| E | Elevation of Privilege | Höhere Rechte erlangen als vorgesehen | Autorisierung |

```mermaid
flowchart TB
  S["Spoofing: Identität vortäuschen"]
  T["Tampering: Manipulation"]
  R["Repudiation: Abstreitbarkeit"]
  I["Information Disclosure: Datenleck"]
  D["Denial of Service"]
  E["Elevation of Privilege"]
  SA["Authentifizierung"]
  TI["Integrität"]
  RN["Nichtabstreitbarkeit"]
  IV["Vertraulichkeit"]
  DA["Verfügbarkeit"]
  EZ["Autorisierung"]
  S --> SA
  T --> TI
  R --> RN
  I --> IV
  D --> DA
  E --> EZ

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class S amber;
  class T amber;
  class R amber;
  class I amber;
  class D amber;
  class E amber;
  class SA blue;
  class TI green;
  class RN green;
  class IV blue;
  class DA violet;
  class EZ violet;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

STRIDE beantwortet die Frage, welche Art von Bedrohung vorliegt. Es sagt noch nichts darüber aus, wie schwer ein konkretes Risiko wiegt.

## 3. DREAD

DREAD dient der Bewertung, nicht der Sortierung. Für eine identifizierte Bedrohung stellt man typischerweise fünf Fragen und vergibt Punkte. Summe oder Mittelwert helfen bei der Priorisierung.

- Damage Potential: Wie schwer wären die Auswirkungen?
- Reproducibility: Wie leicht lässt sich der Angriff wiederholen?
- Exploitability: Wie hoch ist der Aufwand für eine angreifende Person?
- Affected Users: Wie viele Nutzer wären betroffen?
- Discoverability: Wie leicht ist die Schwachstelle auffindbar?

Die Zahlen sind eine Entscheidungshilfe. Sie ersetzen keine Begründung und keine Dokumentation der Annahmen.

## 4. Cyber Kill Chain

Die Cyber Kill Chain beschreibt typische Phasen eines Angriffs, von der ersten Erkundung bis zur Zielhandlung. Das Modell stammt ursprünglich aus einem militärischen Denkrahmen und wurde auf Cyberangriffe übertragen. Es eignet sich, um Abwehrmaßnahmen entlang des Ablaufs zu planen. Ein Angriff muss nicht alle Phasen vollständig durchlaufen, und nicht jeder Vorfall passt in dieses Schema.

```mermaid
flowchart LR
  R["Erkundung"]
  W["Nutzlast vorbereiten"]
  D["Zustellung"]
  E["Ausnutzung"]
  I["Installation"]
  C["Steuerung"]
  A["Zielhandlungen"]
  R --> W --> D --> E --> I --> C --> A

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class R gray;
  class W amber;
  class D amber;
  class E violet;
  class I violet;
  class C blue;
  class A green;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

Kurz zu den Phasen:

1. Erkundung: Informationen über das Ziel sammeln.
2. Nutzlast vorbereiten: Ein Angriffsmittel mit einer Schadfunktion kombinieren.
3. Zustellung: Die Nutzlast an das Ziel bringen, etwa über eine Nachricht oder eine Webseite.
4. Ausnutzung: Eine Schwachstelle verwenden, um Code auszuführen.
5. Installation: Dauerhaften Zugang auf dem System einrichten.
6. Steuerung: Einen Kanal zur Fernsteuerung aufbauen.
7. Zielhandlungen: Etwa Daten entwenden, Systeme stören oder Kontrolle ausweiten.

Je früher eine Phase erkannt und unterbrochen wird, desto geringer ist oft der Schaden.

## 5. Risikobewertung nach NIST

Ein bekanntes Vorgehen für die Risikobewertung beschreibt NIST in Special Publication 800-30. Der Prozess hat vier Phasen:

1. Prepare: Umfang, Methode und benötigte Mittel festlegen.
2. Conduct: Bedrohungen, Schwachstellen und Auswirkungen identifizieren und bewerten.
3. Communicate: Ergebnisse an die entscheidenden Stellen verständlich weitergeben.
4. Maintain: Die Bewertung aktuell halten, wenn sich Systeme oder die Lage ändern.

Diese vier Phasen gehören zur Risikobewertung. Das darüber liegende Risk Management Framework von NIST beschreibt zusätzlich den Umgang mit Systemen und Maßnahmen über den gesamten Lebenszyklus, unter anderem Einordnung, Auswahl, Umsetzung, Prüfung, Freigabe und laufende Überwachung.

Qualitative, quantitative oder gemischte Methoden sind möglich. Wichtig ist, den gewählten Maßstab durchzuhalten und unsichere Annahmen kenntlich zu machen.

## Merksätze

- STRIDE sortiert Bedrohungen, DREAD hilft bei der Gewichtung.
- Die Kill Chain zeigt typische Angriffsphasen, in denen Abwehr ansetzen kann.
- Eine Risikobewertung bleibt unvollständig, wenn Ergebnisse nicht kommuniziert und später nicht gepflegt werden.
