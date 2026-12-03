# Datensicherung und Wiederherstellung

Eine Sicherung schützt vor Datenverlust durch Fehler, Angriffe oder Störungen. Sie erfüllt ihren Zweck erst, wenn eine Wiederherstellung in der vereinbarten Zeit und mit dem vereinbarten Datenstand gelingt.

## 1. RTO und RPO

- Recovery Time Objective (RTO): Wie schnell müssen Daten und Dienste wieder verfügbar sein?
- Recovery Point Objective (RPO): Wie viel Datenverlust ist höchstens akzeptabel, also welcher zeitliche Abstand zum letzten brauchbaren Stand?

Beide Werte steuern, wie oft gesichert wird und welche Technik geeignet ist. Ein knappes RPO verlangt häufigere Sicherungen. Ein knappes RTO verlangt, dass die Wiederherstellung selbst geübt und realistisch geplant ist.

## 2. Arten von Sicherungen

- Vollsicherung: Es wird eine vollständige Kopie der vorgesehenen Daten erzeugt. Die Wiederherstellung ist vergleichsweise einfach, Speicherbedarf und Laufzeit sind hoch.
- Inkrementelle Sicherung: Es werden nur Änderungen seit der letzten Sicherung übernommen, unabhängig davon, ob diese vollständig oder inkrementell war. Das spart Speicher und Zeit beim Sichern. Für die Wiederherstellung braucht man die letzte Vollsicherung und alle folgenden Inkremente.
- Differenzielle Sicherung: Es werden alle Änderungen seit der letzten Vollsicherung übernommen. Die Wiederherstellung braucht die letzte Vollsicherung und das letzte Differenzielle. Speicherbedarf und Laufzeit wachsen, je weiter die letzte Vollsicherung zurückliegt.

Virtuelle Maschinen werden oft als Einheit gesichert. Dafür muss ein konsistenter Zustand hergestellt werden, etwa durch einen Snapshot im laufenden Betrieb oder durch ein kontrolliertes Anhalten. Bei Datenbanken in der virtuellen Maschine ist zusätzlich ein konsistenter Datenbankstand nötig, sonst drohen unvollständige Dateien.

```mermaid
flowchart TD
  F["Vollsicherung als Ausgangspunkt"]
  I1["Inkrement 1: Änderung seit der Vollsicherung"]
  I2["Inkrement 2: Änderung seit Inkrement 1"]
  D1["Differenziell: alle Änderungen seit der Vollsicherung"]
  D2["Späteres Differenzielles: ebenfalls seit der Vollsicherung"]
  RF["Wiederherstellung voll: nur die Vollsicherung"]
  RI["Wiederherstellung inkrementell: Vollsicherung plus alle Inkremente"]
  RD["Wiederherstellung differenziell: Vollsicherung plus letztes Differenzielles"]
  F --> I1 --> I2
  F --> D1 --> D2
  F --> RF
  I2 --> RI
  D2 --> RD

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class F gray;
  class I1 blue;
  class I2 blue;
  class D1 amber;
  class D2 amber;
  class RF green;
  class RI green;
  class RD green;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## 3. Planung von Zyklen und Aufbewahrung

Die Planung berücksichtigt Datenwachstum, Speicherplatz, Netz und Wartungsfenster. Häufig wird eine regelmäßigere Vollsicherung mit häufigeren Inkrementen oder Differenziellen kombiniert. Aufbewahrungsfristen müssen zu rechtlichen Pflichten und zu fachlichen Bedürfnissen passen. Alte Stände, die niemand mehr braucht, sollten kontrolliert entfernt werden.

Sicherungen selbst enthalten oft dieselben schützenswerten Daten wie das Produktivsystem. Deshalb brauchen sie Zugriffsschutz, Verschlüsselung und eine getrennte Aufbewahrung, damit ein Vorfall auf dem Produktivsystem nicht gleichzeitig die einzige Kopie zerstört.

## 4. Disaster Recovery und Tests

Ein Disaster Recovery Plan beschreibt, wer im Ernstfall was tut, welche Systeme Vorrang haben und wie der Erfolg der Wiederherstellung geprüft wird. Dazu gehören Kontaktdaten, technische Voraussetzungen, die Reihenfolge der Systeme und Kriterien für die Rückkehr in den Normalbetrieb.

Die Integrität wiederhergestellter Daten sollte geprüft werden, etwa über Hashwerte, Datenbankprüfungen oder fachliche Stichproben. Ein Plan, der nie geübt wurde, bleibt unsicher. Wiederherstellungstests gehören fest in den Betrieb. Eine Dokumentation allein genügt nicht.

Werkzeuge unterscheiden sich je nach Datenbanksystem und Umgebung, etwa systemeigene Exportfunktionen oder spezialisierte Sicherungslösungen. Entscheidend ist weniger der Produktname als die nachweislich funktionierende Wiederherstellung.

## Merksätze

- RTO beschreibt die erlaubte Ausfallzeit, RPO den erlaubten Datenverlust.
- Inkremente sparen Speicher beim Sichern und machen die Wiederherstellung abhängiger von der gesamten Kette.
- Eine Sicherung ist erst belastbar, wenn die Wiederherstellung getestet wurde.
