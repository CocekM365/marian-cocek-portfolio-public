# DevSecOps, Shift Left und CI/CD

## 1. Vom SDLC zu DevSecOps

Der Secure Development Lifecycle (SDLC) berücksichtigt Sicherheitsanforderungen über den gesamten Entwicklungsprozess hinweg: Planung, Entwurf, Implementierung, Tests, Veröffentlichung und Betrieb.

DevSecOps integriert Sicherheitsaufgaben in die Zusammenarbeit zwischen Entwicklung (Dev), Betrieb (Ops) und Sicherheit (Sec). Sicherheit wird nicht an ein Team delegiert, das erst ganz am Ende prüft, sondern als kontinuierliche gemeinsame Aufgabe verstanden.

Grundprinzipien:
- Shift Left: Risiken möglichst früh erkennen.
- Automatisierung: Wiederholbare Prüfungen in Entwicklungsabläufe integrieren.
- Zusammenarbeit: Sicherheitsbefunde verständlich kommunizieren und gemeinsam beheben.
- Messbarkeit: Fehler, Trends und Ausnahmen nachvollziehbar machen.
- Kontinuierliche Verbesserung: Erkenntnisse aus Tests und Vorfällen zurück in den Prozess führen.

## 2. CI/CD und Sicherheitsprüfungen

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
8. Erst nach erfüllten Freigabekriterien über Bereitstellung entscheiden.

Nicht jede Prüfung muss jede Pipeline blockieren. Für kritische Befunde sollten klare Regeln gelten. Fehlalarme und genehmigte Ausnahmen müssen nachvollziehbar behandelt werden.

## 3. Git und GitHub als Sicherheitskontrollen

- Commits dokumentieren Änderungen und erleichtern die Rückverfolgung.
- Branches ermöglichen isolierte Arbeit an Änderungen.
- Pull Requests unterstützen Reviews und automatisierte Checks vor dem Merge.
- Geschützte Branches können Reviews und erfolgreiche Prüfungen verlangen.
- Tags und Releases helfen, Versionen zuzuordnen.
- Zugriffsrechte sollten nach dem Least-Privilege-Prinzip vergeben werden.

Git eignet sich nicht zur Geheimnisverwaltung. Ein Secret, das in einen Commit gelangt, kann in der Historie verbleiben. Es sollte widerrufen bzw. rotiert werden. Nur die sichtbare Datei zu löschen genügt nicht.

## 4. Typische Prüfungen und ihre Grenzen

| Prüfung | Zweck | Grenze |
|---|---|---|
| SAST / statische Analyse | Erkennt bestimmte problematische Code-Muster ohne laufende Anwendung | Erkennt nicht jede logische oder zur Laufzeit entstehende Schwachstelle |
| DAST | Testet eine laufende Anwendung aus externer Sicht | Benötigt geeignete Testumgebung und deckt nicht alles ab |
| Dependency Scanning | Findet bekannte Risiken in Bibliotheken | Nicht jede Schwachstelle ist bekannt oder direkt ausnutzbar |
| Secret Scanning | Sucht nach möglichen Zugangsdaten in Code und Historie | Kann Fehlalarme erzeugen, Erkennung ersetzt keine Rotation |
| Unit-/Integrationstests | Prüfen erwartetes Verhalten | Nur geprüfte Fälle werden abgedeckt |
| Code Review | Prüft Design, Logik und Änderungsrisiken | Qualität hängt von Reviewern und Prüftiefe ab |

## 5. Pipeline und Agent absichern

CI-Systeme können Zugang zu Quellcode, Artefakten und Geheimnissen haben. Deshalb sind sie selbst ein sicherheitskritischer Bestandteil.

- Self-hosted Agents isolieren und administrativ begrenzen.
- Keine nicht vertrauenswürdigen Pull Requests mit Produktionsgeheimnissen ausführen.
- Tokens kurzlebig, minimal berechtigt und nur dort verfügbar machen, wo nötig.
- Pipeline-Dateien reviewen und Änderungen an Workflows schützen.
- Artefakte versionieren und Herkunft nachvollziehbar machen.
- Agent-Betriebssystem und Tools aktualisieren.
- Logs auf Secrets und personenbezogene Daten prüfen.
- Deployment-Berechtigungen getrennt und bewusst vergeben.

## 6. Bezug zur eigenen Praxis

Ein Repository für PowerShell-Module kann zunächst eine reine CI-Pipeline nutzen: Pester-Tests, PSScriptAnalyzer, Prüfungen auf Zugangsdaten bzw. personenbezogene Daten und die Erstellung eines Artefakts. Ein automatisches produktives Deployment ist eine separate Entscheidung und sollte erst nach stabilen Prüfungen, klaren Freigaberegeln und einer abgesicherten Zielumgebung erwogen werden.

## Merksätze

- Shift Left bedeutet früh prüfen. Ein Tool früher zu starten reicht dafür nicht.
- CI/CD automatisiert Kontrollen, aber Verantwortung und Risikobewertung bleiben bestehen.
- Die Pipeline, ihre Identitäten, Secrets und Agents müssen selbst geschützt werden.
