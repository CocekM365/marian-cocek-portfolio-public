# Angriffe auf Anwendungen und sichere Entwicklung

## 1. SQL-Injection

SQL-Injection entsteht, wenn nicht vertrauenswürdige Eingaben unsicher in eine SQL-Anweisung eingebaut werden. Dadurch kann die Bedeutung der Abfrage verändert werden.

Unsicheres Muster (nur zur Erklärung): SQL-Text wird durch Verkettung von Eingaben zusammengesetzt.

Sichereres Muster: Parametrisierte Abfragen verwenden. Die Eingabe wird als Wert behandelt und nicht als SQL-Code interpretiert.

```python
# Schematisches Beispiel mit einer DB-API, die Platzhalter unterstützt.
cursor.execute(
    "SELECT id, name FROM users WHERE email = ?",
    (email,)
)
```

Der Platzhalter ist abhängig von der verwendeten Datenbankbibliothek. Nicht jede Bibliothek verwendet `?`. Manche nutzen beispielsweise benannte Parameter oder andere Platzhalter. Entscheidend ist die echte Parametrisierung, nicht das manuelle Escaping von Zeichen.

Zusätzliche Maßnahmen:
- Datenbankkonto mit minimalen Rechten verwenden.
- Eingaben auf fachliche Plausibilität prüfen.
- Fehlerdetails nicht an Endnutzer ausgeben.
- Abhängigkeiten aktuell halten und Tests für sicherheitskritische Funktionen ergänzen.

## 2. Weitere typische Schwachstellen

- Broken Access Control: Nutzer können auf fremde Daten oder Funktionen zugreifen.
- Fehlerhafte Authentifizierung: Schwache Anmeldung, fehlende Schutzmechanismen oder unsichere Sitzungsverwaltung.
- Security Misconfiguration: Unsichere Standardwerte, unnötig offene Dienste oder zu ausführliche Fehlermeldungen.
- Unsichere Abhängigkeiten: Bibliotheken mit bekannten Schwachstellen oder ungeprüften Herkunftsnachweisen.
- Sensitive Data Exposure: Daten werden unnötig offengelegt, unzureichend geschützt oder in Logs geschrieben.
- Cross-Site Scripting (XSS): Unvertrauenswürdige Inhalte werden im Browser als aktiver Inhalt interpretiert. Kontextgerechte Ausgabe-Kodierung und geeignete Framework-Funktionen helfen, dies zu vermeiden.

## 3. WAF, IDS und IPS

| Technik | Aufgabe | Grenze |
|---|---|---|
| WAF (Web Application Firewall) | Prüft und filtert HTTP(S)-Anfragen nach Regeln und Mustern | Ersetzt keine sichere Anwendung und kann nicht jede Schwachstelle erkennen |
| IDS (Intrusion Detection System) | Erkennt und meldet verdächtige Aktivitäten | Reagiert häufig primär mit Alarmierung |
| IPS (Intrusion Prevention System) | Kann erkannte Aktivitäten aktiv blockieren | Fehlalarme und falsche Regeln können legitimen Verkehr stören |
| Honeypot | Kontrollierte Köderressource zum Beobachten verdächtiger Zugriffe | Muss isoliert und sorgfältig überwacht werden |

Diese Systeme ergänzen sich. Sie sollten nicht als Ersatz für sichere Programmierung, Updates, Rechtebegrenzung und Monitoring verstanden werden.

## 4. Threat Modeling mit STRIDE

STRIDE ist ein Modell, mit dem sich Bedrohungen systematisch identifizieren lassen:

- S, Spoofing: Identität vortäuschen.
- T, Tampering: Daten oder Konfiguration manipulieren.
- R, Repudiation: Aktionen später abstreiten können, weil geeignete Nachweise fehlen.
- I, Information Disclosure: Informationen unberechtigt offenlegen.
- D, Denial of Service: Verfügbarkeit beeinträchtigen.
- E, Elevation of Privilege: Höhere Rechte erlangen als vorgesehen.

Praktisches Vorgehen:
1. System, Daten und Vertrauensgrenzen skizzieren.
2. Datenflüsse und Identitäten identifizieren.
3. Pro Komponente STRIDE-Bedrohungen überlegen.
4. Risiken priorisieren.
5. Gegenmaßnahmen und Tests festlegen.
6. Entscheidungen und offene Risiken dokumentieren.

## 5. Sicherer Entwicklungslebenszyklus

Sicherheit gehört in Planung, Entwurf, Implementierung, Test, Veröffentlichung und Betrieb. Ein nachträglicher Sicherheitscheck kann hilfreich sein, ist aber häufig teurer als eine früh erkannte und behobene Schwachstelle.

Geeignete Kontrollen sind beispielsweise Code-Review, statische Analyse (SAST), dynamische Tests (DAST), Prüfung von Abhängigkeiten, Secret Scanning und gezielte Sicherheitstests. Kein einzelnes Werkzeug deckt alle Risiken ab.

## Merksätze

- Parametrisierte SQL-Abfragen statt Eingaben in SQL-Strings einzubauen.
- WAF/IDS/IPS sind zusätzliche Schutzschichten, kein Freifahrtschein.
- STRIDE hilft, Bedrohungen strukturiert statt nur intuitiv zu betrachten.
