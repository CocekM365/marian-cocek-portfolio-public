# Eigene Übungsaufgaben und Prüfungscheck

Die Aufgaben sind selbst formulierte Lernübungen. Sie ersetzen keine offizielle Prüfungsvorbereitung.

## Teil A: Begriffe erklären

1. Erkläre Vertraulichkeit, Integrität und Verfügbarkeit an einem Beispiel aus dem Unternehmen.
2. Was ist der Unterschied zwischen Authentifizierung und Autorisierung?
3. Warum sind Pseudonymisierung und Anonymisierung nicht dasselbe?
4. Erkläre den Unterschied zwischen symmetrischer und asymmetrischer Verschlüsselung.
5. Warum ist ein Passwort-Hash nicht dasselbe wie eine verschlüsselte Passwortdatei?
6. Welche Aufgaben haben SPF, DKIM und DMARC jeweils?
7. Was unterscheidet WAF, IDS und IPS?
8. Was bedeutet „Shift Left“ in DevSecOps?

## Teil B: Szenarien beurteilen

### Szenario 1: Datenbankzugriff

Ein Reporting-Konto kann in einer Datenbank neben Berichten auch Kunden löschen.

Aufgabe: Welche Sicherheitsprinzipien sind betroffen und welche Maßnahmen schlägst du vor?

Muster zur Selbstkontrolle:
- Least Privilege und Funktionstrennung sind verletzt.
- Unnötige Schreib- und Löschrechte entfernen.
- Rollen und Berechtigungen prüfen, Änderungen dokumentieren und Zugriffe regelmäßig rezertifizieren.
- Audit-Protokollierung und Wiederherstellungsfähigkeit prüfen.

### Szenario 2: SQL-Injection-Risiko

Eine Anwendung baut eine Abfrage auf, indem sie den eingegebenen Benutzernamen direkt an einen SQL-String anhängt.

Aufgabe: Warum ist das riskant? Nenne mindestens drei Maßnahmen.

Muster zur Selbstkontrolle:
- Eingaben können die Struktur der Abfrage verändern.
- Parametrisierte Abfragen verwenden.
- Datenbankkonto minimal berechtigen.
- Eingabevalidierung, sichere Fehlerbehandlung, Tests und Code-Review ergänzen.

### Szenario 3: Gefälschter Absender

Eine Organisation hat SPF eingerichtet, aber noch keine DKIM-Signaturen und keine DMARC-Richtlinie.

Aufgabe: Welche Schutzlücke bleibt?

Muster zur Selbstkontrolle:
- SPF allein authentifiziert nicht zuverlässig die sichtbare From-Domain in allen Szenarien.
- DKIM-Signaturen und DMARC mit korrektem Alignment und passender Richtlinie ergänzen.
- Versandquellen prüfen, Berichte auswerten und die Richtlinie kontrolliert verschärfen.
- Auch mit DMARC bleiben Phishing und kompromittierte Konten möglich.

### Szenario 4: Sicherheitsprüfung erst vor dem Release

Ein Team testet Sicherheit nur manuell kurz vor dem Produktivstart.

Aufgabe: Wie würdest du den Ablauf verbessern?

Muster zur Selbstkontrolle:
- Sicherheitsanforderungen bereits bei Planung und Entwurf erfassen.
- Code-Review, statische Analyse, Dependency- und Secret-Scans in CI integrieren.
- Tests automatisieren, klare Kriterien für kritische Befunde definieren.
- Dynamische Tests und gezielte manuelle Prüfungen dort ergänzen, wo sie sinnvoll sind.
- Freigabe und Deployment-Berechtigungen bewusst trennen.

## Teil C: STRIDE anwenden

Wähle eine fiktive Webanwendung mit Anmeldung und Profildaten. Nenne für mindestens vier STRIDE-Kategorien jeweils:
- eine mögliche Bedrohung,
- eine mögliche Auswirkung,
- eine geeignete Gegenmaßnahme,
- einen Test oder Nachweis, mit dem die Maßnahme geprüft werden kann.

## Lernstand

- [ ] CIA-Schutzziele und Risikoanalyse erklären
- [ ] Datenbankrollen und Least Privilege begründen
- [ ] Verschlüsselung, Hashing und Signaturen unterscheiden
- [ ] SQL-Injection und parametrisierte Abfragen erklären
- [ ] SPF, DKIM und DMARC auseinanderhalten
- [ ] WAF, IDS und IPS abgrenzen
- [ ] STRIDE auf ein eigenes Szenario anwenden
- [ ] DevSecOps, Shift Left und CI/CD mit einem Beispiel erklären
- [ ] Pipeline, Secrets und Self-hosted Agents als Sicherheitsrisiken erkennen

## Lernmethode

Begriff verstehen, eigenes Beispiel formulieren, Risiko benennen, Maßnahme auswählen, Wirksamkeit prüfen.

Wenn eine Musterantwort leicht fällt, versuche dieselbe Aufgabe anschließend ohne Vorlage und mit einem anderen Szenario zu lösen.
