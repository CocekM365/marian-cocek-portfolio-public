# Verschlüsselung, Hashing und Schlüsselverwaltung

## 1. Daten im Ruhezustand und bei der Übertragung

- Data at rest: Daten liegen beispielsweise auf einem Datenträger, in einer Datenbank oder in einem Backup.
- Data in transit: Daten werden über ein Netzwerk übertragen.

Die Schutzmaßnahme muss zum Szenario passen. Eine Verschlüsselung der Datenbankdateien schützt nicht automatisch die Verbindung während der Übertragung. Umgekehrt ersetzt TLS keine Verschlüsselung gespeicherter Backups.

Transparent Data Encryption (TDE) verschlüsselt typischerweise Datenbankdateien auf dem Speichermedium. Der Schutz greift vor allem, wenn Dateien oder Datenträger abhandenkommen. Er ersetzt die Zugriffskontrolle in der Datenbank nicht, weil berechtigte Konten die Daten nach dem Entschlüsseln durch das System weiter lesen können.

## 2. Symmetrische und asymmetrische Verfahren

| Verfahren | Grundprinzip | Typische Verwendung | Zu beachten |
|---|---|---|---|
| Symmetrisch | Derselbe geheime Schlüssel verschlüsselt und entschlüsselt | Effiziente Verschlüsselung großer Datenmengen, etwa mit AES | Schlüssel sicher austauschen und aufbewahren |
| Asymmetrisch | Schlüsselpaar aus öffentlichem und privatem Schlüssel, etwa RSA | Schlüsselaustausch, digitale Signaturen | Privaten Schlüssel schützen, Identität des öffentlichen Schlüssels prüfen |
| Hybrid | Ein asymmetrisches Verfahren schützt typischerweise einen Sitzungsschlüssel, ein symmetrisches Verfahren schützt die Nutzdaten | Viele sichere Kommunikationsprotokolle | Beide Teile müssen korrekt umgesetzt sein |

Eine Public-Key-Infrastruktur (PKI) bindet öffentliche Schlüssel über Zertifikate an Identitäten. Ohne diese Prüfung kann ein gefälschter öffentlicher Schlüssel eine sichere Verbindung vortäuschen.

TLS schützt Netzwerkverbindungen und kann Vertraulichkeit, Integrität sowie die Authentizität des Servers gewährleisten, sofern es korrekt konfiguriert und geprüft wird. SSL ist veraltet und sollte nicht als aktuelles Protokoll eingesetzt werden.

```mermaid
flowchart TD
  K["Klartext"]
  S["Symmetrisch: ein geheimer Schlüssel"]
  A["Asymmetrisch: öffentlicher Schlüssel verschlüsselt"]
  C1["Chiffrat"]
  C2["Chiffrat"]
  S2["Symmetrisch: derselbe Schlüssel entschlüsselt"]
  A2["Asymmetrisch: privater Schlüssel entschlüsselt"]
  P1["Klartext"]
  P2["Klartext"]
  K --> S --> C1 --> S2 --> P1
  K --> A --> C2 --> A2 --> P2

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class K gray;
  class S blue;
  class A violet;
  class C1 amber;
  class C2 amber;
  class S2 blue;
  class A2 violet;
  class P1 green;
  class P2 green;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## 3. Hashing, Verschlüsselung und digitale Signatur

Ein kryptografischer Hash bildet Eingabedaten auf einen Prüfwert ab. Das Verfahren ist nicht dafür gedacht, den ursprünglichen Inhalt mit einem Schlüssel wiederherzustellen.

- Hashing: zum Beispiel Integritätsprüfungen von Dateien.
- Verschlüsselung: schützt Vertraulichkeit und ist mit dem passenden Schlüssel umkehrbar.
- Digitale Signatur: macht Integrität und Herkunft einer Nachricht überprüfbar.

Typischer Ablauf einer Signatur: Von der Nachricht wird ein Hash gebildet. Der Hash wird mit dem privaten Schlüssel des Absenders signiert. Die Empfängerseite prüft die Signatur mit dem öffentlichen Schlüssel und vergleicht den Hash. Ein Hashwert allein sagt noch nichts darüber aus, wer die Daten erstellt hat.

```mermaid
flowchart TD
  M["Nachricht"]
  H["Hash bilden"]
  SIG["Mit privatem Schlüssel signieren"]
  SEND["Nachricht und Signatur senden"]
  V["Empfangsseite prüft mit öffentlichem Schlüssel"]
  OK["Integrität und Herkunft bestätigt"]
  M --> H --> SIG --> SEND --> V --> OK

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class M gray;
  class H blue;
  class SIG violet;
  class SEND amber;
  class V blue;
  class OK green;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## 4. Passwörter sicher speichern

Passwörter sollten nicht im Klartext und nicht mit schnellen allgemeinen Hashverfahren wie MD5 gespeichert werden. Geeignete Verfahren sind beispielsweise Argon2id, bcrypt oder PBKDF2, korrekt parametrisiert und mit individuellem Salt.

- Salt: Ein individueller, nicht geheimer Wert pro Passwortdatensatz. Er erschwert vorberechnete Massenangriffe und sorgt dafür, dass gleiche Passwörter nicht denselben gespeicherten Hash ergeben.
- Kostenparameter: Erhöhen den Aufwand für das Ausprobieren von Passwortkandidaten.
- Pepper: Ein zusätzlicher geheimer Wert, der getrennt von der Passwortdatenbank geschützt werden muss. Er ersetzt weder Salt noch ein geeignetes Hashverfahren.

Passwort-Hashing ist absichtlich aufwendiger als ein gewöhnlicher Hash für Dateien. Die konkreten Parameter müssen zur Anwendung und zu aktuellen Anforderungen passen.

```mermaid
flowchart TD
  PW["Passwort bei der Anmeldung"]
  SALT["Individuellen Salt lesen oder erzeugen"]
  KDF["Aufwendiges Verfahren, etwa Argon2id"]
  STORE["Salt und Hash speichern"]
  CMP["Gespeicherten Hash vergleichen"]
  PW --> SALT --> KDF --> STORE
  KDF --> CMP

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class PW gray;
  class SALT amber;
  class KDF violet;
  class STORE blue;
  class CMP green;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## 5. Schlüsselverwaltung

Gute Kryptografie hilft wenig, wenn Schlüssel ungeschützt sind. Wichtige Grundsätze:

- Schlüssel nur für definierte Zwecke einsetzen.
- Zugriffe streng begrenzen und protokollieren.
- Schlüssel und Geheimnisse nicht in Quellcode oder Git-Commits hinterlegen.
- Rotation, Sperrung, Sicherung und Wiederherstellung planen.
- Private Schlüssel und Produktionsgeheimnisse besonders schützen, bei Bedarf in einem Hardware Security Module oder einem vergleichbaren Schlüsseldepot.

## Merksätze

- Verschlüsselung schützt Inhalte. Hashing erzeugt einen Prüfwert.
- TLS schützt die Verbindung, TDE die gespeicherten Datenbankdateien.
- Passwörter brauchen ein spezielles, absichtlich aufwendiges Hashverfahren.
- Schlüssel und Geheimnisse sind selbst schützenswerte Sicherheitsobjekte.
