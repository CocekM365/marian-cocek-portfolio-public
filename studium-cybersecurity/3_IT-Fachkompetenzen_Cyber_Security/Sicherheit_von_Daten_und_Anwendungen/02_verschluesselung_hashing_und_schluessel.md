# Verschlüsselung, Hashing und Schlüsselverwaltung

## 1. Daten im Ruhezustand und bei der Übertragung

- Data at rest: Daten liegen beispielsweise auf einem Datenträger, in einer Datenbank oder in einem Backup.
- Data in transit: Daten werden über ein Netzwerk übertragen.

Die Schutzmaßnahme muss zum Szenario passen. Datenbank- oder Datenträgerverschlüsselung schützt nicht automatisch eine Verbindung während der Übertragung. Umgekehrt ersetzt TLS keine Verschlüsselung gespeicherter Backups.

TDE (Transparent Data Encryption) ist ein Beispiel für die Verschlüsselung von Datenbankdateien auf Speichermedien. Sie schützt nicht allein vor jedem Zugriff durch berechtigte Datenbankkonten und ersetzt die Zugriffskontrolle nicht.

## 2. Symmetrische und asymmetrische Verschlüsselung

| Verfahren | Grundprinzip | Typische Verwendung | Zu beachten |
|---|---|---|---|
| Symmetrisch | Derselbe geheime Schlüssel verschlüsselt und entschlüsselt | Effiziente Verschlüsselung großer Datenmengen | Schlüssel sicher austauschen und aufbewahren |
| Asymmetrisch | Schlüsselpaar aus öffentlichem und privatem Schlüssel | Schlüsselaustausch, digitale Signaturen | Privaten Schlüssel schützen, Identität des öffentlichen Schlüssels prüfen |
| Hybrid | Asymmetrische Verfahren schützen typischerweise einen Sitzungsschlüssel, symmetrische Verfahren schützen die Nutzdaten | Viele sichere Kommunikationsprotokolle | Beide Teile müssen korrekt implementiert sein |

TLS schützt Netzwerkverbindungen und kann Vertraulichkeit, Integrität sowie die Authentizität des Servers gewährleisten, sofern es korrekt konfiguriert und validiert wird. SSL ist veraltet und sollte nicht als aktuelles Sicherheitsprotokoll eingesetzt werden.

## 3. Hashing und Verschlüsselung unterscheiden

Ein kryptografischer Hash bildet Eingabedaten auf einen Hashwert ab. Das Verfahren ist nicht dafür gedacht, den ursprünglichen Inhalt mit einem Schlüssel wiederherzustellen.

- Hashing: zum Beispiel Integritätsprüfungen.
- Verschlüsselung: schützt Vertraulichkeit und ist mit dem passenden Schlüssel umkehrbar.
- Digitale Signatur: kann Integrität und Herkunft einer Nachricht überprüfbar machen.

Ein Hashwert allein beweist nicht, wer die Daten erstellt hat. Dafür braucht es zusätzliche Vertrauensmechanismen, etwa eine digitale Signatur.

## 4. Passwörter sicher speichern

Passwörter sollten nicht im Klartext und nicht mit schnellen allgemeinen Hashverfahren wie MD5 gespeichert werden. Geeignete Passwort-Hashing-Verfahren sind beispielsweise Argon2id, bcrypt oder PBKDF2, korrekt parametrisiert und mit individuellem Salt.

- Salt: Ein individueller, nicht geheimer Wert pro Passwortdatensatz. Er erschwert vorberechnete Massenangriffe und sorgt dafür, dass gleiche Passwörter nicht denselben gespeicherten Hash ergeben.
- Kostenparameter: Erhöhen den Aufwand für das Ausprobieren von Passwortkandidaten.
- Pepper: Ein zusätzlicher geheimer Wert, der getrennt von der Passwortdatenbank geschützt werden muss. Er ersetzt weder Salt noch ein geeignetes Hashverfahren.

Passwort-Hashing ist absichtlich aufwendiger als ein gewöhnlicher Hash für Dateien. Die konkreten Parameter müssen zur Anwendung und aktuellen Sicherheitsanforderungen passen.

## 5. Schlüsselverwaltung

Gute Kryptografie hilft wenig, wenn Schlüssel ungeschützt sind. Wichtige Grundsätze:

- Schlüssel nur für definierte Zwecke einsetzen.
- Zugriffe streng begrenzen und protokollieren.
- Schlüssel und Geheimnisse nicht in Quellcode oder Git-Commits hinterlegen.
- Rotation, Sperrung, Sicherung und Wiederherstellung planen.
- Private Schlüssel und Produktionsgeheimnisse besonders schützen.

## Merksätze

- Verschlüsselung schützt Inhalte. Hashing erzeugt einen Prüfwert.
- TLS schützt die Verbindung, TDE die gespeicherten Datenbankdateien.
- Passwörter brauchen ein spezielles, absichtlich aufwendiges Hashverfahren.
- Schlüssel und Geheimnisse sind selbst schützenswerte Sicherheitsobjekte.
