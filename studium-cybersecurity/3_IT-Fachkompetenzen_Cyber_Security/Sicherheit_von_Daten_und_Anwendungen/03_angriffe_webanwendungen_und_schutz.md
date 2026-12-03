# Angriffe auf Anwendungen und Schutz

## 1. SQL-Injection

SQL-Injection entsteht, wenn nicht vertrauenswürdige Eingaben unsicher in eine SQL-Anweisung eingebaut werden. Dadurch kann die Bedeutung der Abfrage verändert werden.

Unsicheres Muster, nur zur Erklärung: SQL-Text wird durch Verkettung von Eingaben zusammengesetzt.

Sichereres Muster: Parametrisierte Abfragen verwenden. Die Eingabe wird als Wert behandelt und nicht als SQL-Code interpretiert.

```python
# Schematisches Beispiel mit einer DB-API, die Platzhalter unterstützt.
cursor.execute(
    "SELECT id, name FROM users WHERE email = ?",
    (email,)
)
```

Der Platzhalter hängt von der verwendeten Datenbankbibliothek ab. Nicht jede Bibliothek verwendet `?`. Manche nutzen benannte Parameter oder andere Platzhalter. Entscheidend ist die echte Parametrisierung, nicht das manuelle Escaping von Zeichen.

Zusätzliche Maßnahmen:

- Datenbankkonto mit minimalen Rechten verwenden.
- Eingaben auf fachliche Plausibilität prüfen.
- Fehlerdetails nicht an Endnutzer ausgeben.
- Abhängigkeiten aktuell halten und Tests für sicherheitskritische Funktionen ergänzen.

## 2. Weitere typische Schwachstellen

- Broken Access Control: Nutzer können auf fremde Daten oder Funktionen zugreifen.
- Fehlerhafte Authentifizierung: Schwache Anmeldung, fehlende Schutzmechanismen oder unsichere Sitzungsverwaltung.
- Security Misconfiguration: Unsichere Standardwerte, unnötig offene Dienste oder zu ausführliche Fehlermeldungen.
- Unsichere Abhängigkeiten: Bibliotheken mit bekannten Schwachstellen oder ungeprüfter Herkunft.
- Sensitive Data Exposure: Daten werden unnötig offengelegt, unzureichend geschützt oder in Protokolle geschrieben.
- Cross-Site Scripting (XSS): Unvertrauenswürdige Inhalte werden im Browser als aktiver Inhalt interpretiert. Kontextgerechte Ausgabe-Kodierung und geeignete Framework-Funktionen helfen, das zu vermeiden.
- Schwache Passwortpraxis: Wiederverwendete oder kurze Passwörter, Speicherung im Klartext oder mit ungeeigneten Hashverfahren. Gegenmaßnahmen stehen in der [Notiz zu Hashing](02_verschluesselung_hashing_und_schluessel.md).

Das Open Web Application Security Project (OWASP) veröffentlicht regelmäßig Übersichten häufiger Risiken, etwa die OWASP Top 10. Sie eignen sich als Prüfliste, ersetzen aber keine eigene Analyse der konkreten Anwendung.

## 3. Schwachstellenmanagement

Bekannte Lücken bleiben gefährlich, wenn sie nicht gefunden und geschlossen werden. Ein einfacher Kreislauf reicht oft schon als Ausgangspunkt:

1. Systeme und Softwarestände inventarisieren.
2. Regelmäßig auf bekannte Schwachstellen prüfen, etwa über Herstellerhinweise oder die National Vulnerability Database.
3. Risiken bewerten und Updates planen.
4. Patches in einer Testumgebung prüfen und dann kontrolliert ausrollen.
5. Offene Punkte nachverfolgen, bis sie geschlossen oder bewusst akzeptiert sind.

## 4. WAF, IDS und IPS

| Technik | Aufgabe | Grenze |
|---|---|---|
| WAF (Web Application Firewall) | Prüft und filtert HTTP(S)-Anfragen nach Regeln und Mustern | Ersetzt keine sichere Anwendung und erkennt nicht jede Schwachstelle |
| IDS (Intrusion Detection System) | Erkennt und meldet verdächtige Aktivitäten | Reagiert häufig vor allem mit Alarmierung |
| IPS (Intrusion Prevention System) | Kann erkannte Aktivitäten aktiv blockieren | Fehlalarme und falsche Regeln können legitimen Verkehr stören |
| Honeypot | Kontrollierte Köderressource zum Beobachten verdächtiger Zugriffe | Muss isoliert und sorgfältig überwacht werden |

Diese Systeme ergänzen sich. Sie ersetzen sichere Programmierung, Updates, Rechtebegrenzung und Überwachung nicht.

## 5. Bedrohungen früh denken

Viele Anwendungsschäden entstehen, weil Vertrauensgrenzen und Datenflüsse erst spät betrachtet werden. STRIDE und verwandte Modelle helfen, Bedrohungen vor der Umsetzung zu sortieren. Die ausführliche Darstellung steht in der [Notiz zur Bedrohungsmodellierung](07_bedrohungsmodellierung.md).

Sicherheit gehört in Planung, Entwurf, Implementierung, Test, Veröffentlichung und Betrieb. Geeignete Kontrollen sind beispielsweise Code-Review, statische Analyse (SAST), dynamische Tests (DAST), Prüfung von Abhängigkeiten, Secret Scanning und gezielte Sicherheitstests. Kein einzelnes Werkzeug deckt alle Risiken ab. Der Entwicklungsprozess steht in der [Notiz zu DevSecOps](05_devsecops_shift_left_und_cicd.md).

## Merksätze

- Parametrisierte SQL-Abfragen verwenden, statt Eingaben in SQL-Text einzubauen.
- WAF, IDS und IPS sind zusätzliche Schutzschichten.
- Schwachstellenmanagement braucht Inventar, Bewertung, Test und nachverfolgte Behebung.
