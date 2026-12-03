# DevSecOps, Shift Left und CI/CD

## 1. Vom SDLC zu DevSecOps

Der Secure Development Lifecycle berücksichtigt Sicherheitsanforderungen über den gesamten Entwicklungsprozess: Planung, Entwurf, Implementierung, Tests, Veröffentlichung und Betrieb.

DevSecOps integriert Sicherheitsaufgaben in die Zusammenarbeit zwischen Entwicklung (Dev), Betrieb (Ops) und Sicherheit (Sec). Sicherheit wird nicht an ein Team delegiert, das erst ganz am Ende prüft, sondern als laufende gemeinsame Aufgabe verstanden.

Grundprinzipien:

- Shift Left: Risiken möglichst früh erkennen, schon bei Anforderungen und Entwurf.
- Automatisierung: Wiederholbare Prüfungen in Entwicklungsabläufe integrieren.
- Zusammenarbeit: Sicherheitsbefunde verständlich kommunizieren und gemeinsam beheben.
- Messbarkeit: Fehler, Trends und Ausnahmen nachvollziehbar machen.
- Kontinuierliche Verbesserung: Erkenntnisse aus Tests und Vorfällen zurück in den Prozess führen.

Schulungen und regelmäßige Fortbildung gehören dazu. Werkzeuge allein ändern wenig, wenn Teams unsichere Muster nicht erkennen oder unsicher bleiben, wie sie einen Befund beheben.

```mermaid
flowchart LR
  P["Planung"]
  D["Entwurf"]
  I["Implementierung"]
  T["Test"]
  R["Freigabe"]
  O["Betrieb"]
  P --> D --> I --> T --> R --> O
  O --> P

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class P amber;
  class D amber;
  class I blue;
  class T green;
  class R violet;
  class O gray;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

Je früher in dieser Kette ein Risiko auffällt, desto geringer sind in der Regel Aufwand und Folgeschaden. Deshalb stehen in den frühen Phasen bereits Anforderungen, Bedrohungsüberlegungen und Entwurfsentscheidungen, nicht erst ein Test vor der Freigabe.

## 2. CLASP und OWASP SAMM

Zwei bekannte Hilfen aus dem Umfeld von OWASP sind CLASP und SAMM.

- CLASP (Comprehensive, Lightweight Application Security Process) beschreibt Tätigkeiten, mit denen Sicherheit früh in ein Entwicklungsvorhaben aufgenommen werden kann. Das Modell ist bewusst flexibel und gibt eher Leitlinien als eine starre Reihenfolge vor.
- SAMM (Software Assurance Maturity Model) dient dazu, den Reifegrad der Softwaresicherheit zu bewerten und gezielt zu verbessern. Es eignet sich für den Vergleich mit einem Sollzustand und für die Planung der nächsten Schritte.

CLASP hilft vor allem bei der Frage, welche Sicherheitsarbeit im Projekt stattfinden soll. SAMM hilft bei der Frage, wie weit eine Organisation darin schon ist.

## 3. CI/CD und Sicherheitsprüfungen

- Continuous Integration (CI): Änderungen werden regelmäßig integriert und automatisiert geprüft.
- Continuous Delivery: Änderungen werden in einen auslieferbaren Zustand gebracht. Die Freigabe kann weiterhin manuell erfolgen.
- Continuous Deployment: Erfolgreich geprüfte Änderungen werden automatisch in die Zielumgebung ausgerollt.

Beispiel einer sicherheitsorientierten CI-Pipeline:

1. Änderung in einem Feature-Branch erstellen.
2. Pull Request öffnen und Review durchführen.
3. Format-, Syntax- und Qualitätsprüfungen ausführen.
4. Unit- und Sicherheitstests durchführen.
5. Secrets, personenbezogene Daten und unerwünschte Inhalte prüfen.
6. Abhängigkeiten und Konfigurationen auf bekannte Risiken prüfen.
7. Ergebnisse dokumentieren und ein versioniertes Artefakt erstellen.
8. Erst nach erfüllten Freigabekriterien über die Bereitstellung entscheiden.

Nicht jede Prüfung muss jede Pipeline blockieren. Für kritische Befunde sollten klare Regeln gelten. Fehlalarme und genehmigte Ausnahmen müssen nachvollziehbar behandelt werden.

## 4. Git und Schutz des Quellcodes

- Commits dokumentieren Änderungen und erleichtern die Rückverfolgung.
- Branches ermöglichen isolierte Arbeit an Änderungen.
- Pull Requests unterstützen Reviews und automatisierte Checks vor dem Merge.
- Geschützte Branches können Reviews und erfolgreiche Prüfungen verlangen.
- Tags und Releases helfen, Versionen zuzuordnen.
- Zugriffsrechte sollten nach dem Least-Privilege-Prinzip vergeben werden.
- Sichtbarkeit des Repositories bewusst wählen. Interner oder vertraulicher Code gehört nicht in ein öffentliches Archiv.

Git eignet sich nicht zur Geheimnisverwaltung. Ein Secret, das in einen Commit gelangt, kann in der Historie verbleiben. Es sollte widerrufen oder rotiert werden. Nur die sichtbare Datei zu löschen genügt nicht.

## 5. Typische Prüfungen und ihre Grenzen

| Prüfung | Zweck | Grenze |
|---|---|---|
| SAST / statische Analyse | Erkennt bestimmte problematische Code-Muster ohne laufende Anwendung | Erkennt nicht jede logische oder zur Laufzeit entstehende Schwachstelle |
| DAST | Testet eine laufende Anwendung aus externer Sicht | Braucht eine geeignete Testumgebung und deckt nicht alles ab |
| Dependency Scanning | Findet bekannte Risiken in Bibliotheken | Nicht jede Schwachstelle ist bekannt oder direkt ausnutzbar |
| Secret Scanning | Sucht nach möglichen Zugangsdaten in Code und Historie | Kann Fehlalarme erzeugen, Erkennung ersetzt keine Rotation |
| Unit- und Integrationstests | Prüfen erwartetes Verhalten | Nur geprüfte Fälle werden abgedeckt |
| Code Review | Prüft Design, Logik und Änderungsrisiken | Qualität hängt von Reviewern und Prüftiefe ab |

## 6. Pipeline und Agent absichern

CI-Systeme können Zugang zu Quellcode, Artefakten und Geheimnissen haben. Deshalb sind sie selbst ein sicherheitskritischer Bestandteil.

- Self-hosted Agents isolieren und administrativ begrenzen.
- Keine nicht vertrauenswürdigen Pull Requests mit Produktionsgeheimnissen ausführen.
- Tokens kurzlebig, minimal berechtigt und nur dort verfügbar machen, wo sie nötig sind.
- Pipeline-Dateien reviewen und Änderungen an Workflows schützen.
- Artefakte versionieren und Herkunft nachvollziehbar machen.
- Betriebssystem und Werkzeuge der Agents aktualisieren.
- Protokolle auf Secrets und personenbezogene Daten prüfen.
- Deployment-Berechtigungen getrennt und bewusst vergeben.

## 7. Bezug zur eigenen Praxis

Ein Repository für PowerShell-Module kann zunächst eine reine CI-Pipeline nutzen: Pester-Tests, PSScriptAnalyzer, Prüfungen auf Zugangsdaten oder personenbezogene Daten und die Erstellung eines Artefakts. Ein automatisches produktives Deployment ist eine separate Entscheidung und sollte erst nach stabilen Prüfungen, klaren Freigaberegeln und einer abgesicherten Zielumgebung erwogen werden.

## Merksätze

- Shift Left bedeutet früh prüfen. Ein Werkzeug früher zu starten reicht dafür nicht.
- CLASP ordnet Sicherheitsarbeit im Vorhaben, SAMM beschreibt den Reifegrad der Organisation.
- Die Pipeline, ihre Identitäten, Secrets und Agents müssen selbst geschützt werden.
