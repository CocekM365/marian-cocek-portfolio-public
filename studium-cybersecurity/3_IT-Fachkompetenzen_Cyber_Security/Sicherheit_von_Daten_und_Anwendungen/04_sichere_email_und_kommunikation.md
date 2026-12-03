# Sichere E-Mail- und Netzwerkkommunikation

## 1. Risiken der E-Mail-Kommunikation

Typische Risiken sind Phishing, gefälschte Absender, Schadsoftware in Anhängen, unsichere Links und ungeschützte Übertragung. Angriffe beginnen oft mit einer Nachricht, die vertrauenswürdig wirkt, und setzen sich intern fort, wenn Anhänge oder Links unbedacht geöffnet werden.

Technische Kontrollen sollten mit Meldewegen, Sensibilisierung und klaren Prozessen kombiniert werden. Schulungen ersetzen Filter nicht, und Filter ersetzen keine aufmerksame Prüfung durch die empfangende Person.

## 2. SPF, DKIM und DMARC

Diese DNS-basierten Mechanismen ergänzen einander, erfüllen aber unterschiedliche Aufgaben.

- SPF: Legt fest, welche Server für eine Domain E-Mails versenden dürfen. SPF bewertet primär den sendenden Server anhand der Envelope-Absenderdomain. Es garantiert nicht allein, dass die sichtbare From-Adresse echt ist.
- DKIM: Fügt eine kryptografische Signatur hinzu, mit der Empfänger bestimmte Nachrichteninhalte und die zugehörige signierende Domain prüfen können.
- DMARC: Verknüpft SPF oder DKIM mit der sichtbaren From-Domain über Alignment und legt eine Domainrichtlinie für nicht bestandene Prüfungen fest. Es unterstützt außerdem Berichte.

DMARC-Richtlinien können unter anderem mit `p=none`, `p=quarantine` oder `p=reject` starten oder verschärft werden. Eine Umstellung sollte zuerst mit gültigen Versandquellen und Berichten vorbereitet werden, damit legitime Dienste nicht versehentlich beeinträchtigt werden.

SPF, DKIM und DMARC erschweren bestimmte Spoofing-Szenarien. Sie verhindern nicht jedes Phishing, kompromittierte Konten oder betrügerische Nachrichten von korrekt konfigurierten Domains.

```mermaid
flowchart TD
  M["Eingehende Nachricht"]
  SPF["SPF: darf dieser Server für die Envelope-Domain senden?"]
  DKIM["DKIM: ist die Signatur gültig?"]
  DM["DMARC: Alignment und Richtlinie"]
  N["none: beobachten und berichten"]
  Q["quarantine: nachricht verdächtig behandeln"]
  R["reject: Zustellung ablehnen"]
  M --> SPF --> DM
  M --> DKIM --> DM
  DM --> N
  DM --> Q
  DM --> R

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class M gray;
  class SPF blue;
  class DKIM violet;
  class DM amber;
  class N green;
  class Q amber;
  class R violet;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## 3. Transportweg und Ende-zu-Ende-Schutz

TLS schützt eine Verbindung vor dem Mitlesen und Manipulieren durch Dritte, wenn Protokollversionen, Zertifikatsprüfung und Vertrauenskette stimmen. Zertifikatswarnungen dürfen nicht routinemäßig ignoriert werden.

Bei E-Mail ist zu unterscheiden zwischen:

- Verschlüsselung des Transportwegs zwischen Systemen
- Verschlüsselung des Inhalts für bestimmte Empfänger
- digitaler Signatur zur Prüfung von Integrität und Herkunft

Transportverschlüsselung bedeutet nicht, dass die Nachricht auf jedem beteiligten Mailserver verschlüsselt gespeichert bleibt.

Für den Inhalt selbst kommen Verfahren wie S/MIME oder OpenPGP infrage. Beide verschlüsseln oder signieren auf den Endgeräten von Absender und Empfänger. S/MIME stützt sich typischerweise auf Zertifikate einer PKI. OpenPGP arbeitet häufig mit einem Netz aus gegenseitigem Schlüsselvertrauen. In beiden Fällen müssen private Schlüssel geschützt und öffentliche Schlüssel zuverlässig zugeordnet werden.

## 4. Archivierung, Filter und Kontenschutz

- Mehr-Faktor-Authentifizierung für Konten aktivieren, wo verfügbar.
- Verdächtige Links und Anhänge melden statt unüberlegt öffnen.
- E-Mail-Domains mit SPF, DKIM und DMARC korrekt konfigurieren und überwachen.
- Schutzfilter für Anhänge und Makros einsetzen und aktuell halten.
- Berechtigungen und Weiterleitungsregeln regelmäßig kontrollieren.
- Gesetzliche Aufbewahrungspflichten von der technischen Archivierung trennen: Was aufbewahrt werden muss, sollte geschützt und zugriffsbeschränkt liegen. Was gelöscht werden darf, sollte auch wirklich entfernt werden.
- Sicherheitsvorfälle dokumentieren und einen klaren Meldeprozess bereitstellen.

## Merksätze

- SPF autorisiert Versandserver, DKIM prüft eine Signatur, DMARC setzt Richtlinie und Alignment darauf.
- TLS schützt die Verbindung, nicht automatisch jeden Speicherort einer Nachricht.
- Eine gültige technische Prüfung beweist noch nicht, dass eine Nachricht inhaltlich vertrauenswürdig ist.
