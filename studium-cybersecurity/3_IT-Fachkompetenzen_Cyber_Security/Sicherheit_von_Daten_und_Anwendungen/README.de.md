# Sicherheit von Daten und Anwendungen

> Sprache: Deutsch · [English version](README.md)

In diesem Ordner sammle ich eigene Lernnotizen zum Modul Sicherheit von Daten und Anwendungen. Die Texte sind in meinen Worten formuliert. Hochschulskripte, Aufgabenstellungen, Musterlösungen und personenbezogene Daten gehören nicht hierher.

## Lernpfad

1. [Sicherheitsgrundlagen und Datenbanksicherheit](01_sicherheitsgrundlagen_und_datenbanken.md)
2. [Verschlüsselung, Hashing und Schlüsselverwaltung](02_verschluesselung_hashing_und_schluessel.md)
3. [Angriffe auf Anwendungen und Schutz](03_angriffe_webanwendungen_und_schutz.md)
4. [Sichere E-Mail- und Netzwerkkommunikation](04_sichere_email_und_kommunikation.md)
5. [DevSecOps, Shift Left und CI/CD](05_devsecops_shift_left_und_cicd.md)
6. [Eigene Übungsaufgaben und Selbstkontrolle](06_uebungen_und_pruefungscheck.md)
7. [Bedrohungsmodellierung und Risikoanalyse](07_bedrohungsmodellierung.md)
8. [Datensicherung und Wiederherstellung](08_datensicherung_und_recovery.md)
9. [Sicheres Design und Testen](09_sicheres_design_und_testen.md)
10. [Standardsoftware und EU-KI-Verordnung](10_standardsoftware_und_ki_verordnung.md)

## Was das Modul abdeckt

Das Modul hat zwei Teile. Im ersten Teil stehen Schutzziele, Datenbanksicherheit, typische Angriffe, Sicherung und Wiederherstellung, Verschlüsselung, Auditierung und sichere E-Mail-Kommunikation. Im zweiten Teil geht es um Bedrohungsmodelle, Sicherheit im Entwicklungsprozess, sicheres Design, Testautomatisierung, Standardsoftware und Anforderungen der EU-KI-Verordnung.

Die folgende Übersicht zeigt, wie ich die Themen ordne. Zuerst kommen die Schutzziele, danach technische und organisatorische Maßnahmen, schließlich der Blick auf Entwicklung, Test und Regulierung.

```mermaid
flowchart TD
  A["Schutzziele und Risiko"]
  B["Zugriff, Datenbank und Datenschutz"]
  C["Kryptografie und Schlüssel"]
  D["Anwendungsschutz und E-Mail"]
  E["Bedrohungsmodellierung"]
  F["Sicherung und Wiederherstellung"]
  G["Sichere Entwicklung und Tests"]
  H["Standardsoftware und KI-Regeln"]
  A --> B
  B --> C
  C --> D
  A --> E
  B --> F
  D --> G
  E --> G
  G --> H

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class A gray;
  class B blue;
  class C violet;
  class D amber;
  class E amber;
  class F blue;
  class G green;
  class H green;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## Fortschritt

- [x] Lernnotizen zu Grundlagen, Kryptografie, Anwendungsschutz, E-Mail und DevSecOps formuliert
- [x] Lernnotizen zu Bedrohungsmodellen, Sicherung, sicherem Design und der EU-KI-Verordnung ergänzt
- [x] Eigene Übungsaufgaben zur Selbstkontrolle formuliert
- [ ] Aussagen bei Bedarf an öffentlich zugänglichen Fachquellen gegenprüfen
- [ ] Hochschulskripte, Prüfungsfragen und Musterlösungen bleiben unveröffentlicht

## Regeln für Inhalte

Alle Erklärungen sind in eigenen Worten formuliert. Ich lade keine Hochschulmaterialien, Aufgabenstellungen, Musterlösungen oder personenbezogenen Daten hoch. Unveröffentlichte Prüfungsinhalte und vertrauliche Informationen werden nicht veröffentlicht. Praktische Übungen gehören nur in autorisierte Lernumgebungen.
