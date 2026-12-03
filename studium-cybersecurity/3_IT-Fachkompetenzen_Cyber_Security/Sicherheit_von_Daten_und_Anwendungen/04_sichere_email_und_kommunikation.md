# Sichere E-Mail- und Netzwerkkommunikation

## 1. Risiken der E-Mail-Kommunikation

Typische Risiken sind Phishing, gefälschte Absender, Schadsoftware in Anhängen, unsichere Links und ungeschützte Übertragung. Technische Kontrollen sollten mit Meldewegen, Sensibilisierung und klaren Prozessen kombiniert werden.

## 2. SPF, DKIM und DMARC

Diese DNS-basierten E-Mail-Mechanismen ergänzen einander, erfüllen aber unterschiedliche Aufgaben:

- SPF: Legt fest, welche Server für eine Domain E-Mails versenden dürfen. SPF bewertet primär den sendenden Server anhand der Envelope-Absenderdomain. Es garantiert nicht allein, dass die sichtbare From-Adresse echt ist.
- DKIM: Fügt eine kryptografische Signatur hinzu, mit der Empfänger bestimmte Nachrichteninhalte und die zugehörige signierende Domain prüfen können.
- DMARC: Verknüpft SPF und/oder DKIM mit der sichtbaren From-Domain über Alignment und legt eine Domainrichtlinie für nicht bestandene Prüfungen fest. Es unterstützt außerdem Berichte.

DMARC-Richtlinien können unter anderem mit `p=none`, `p=quarantine` oder `p=reject` beginnen bzw. verschärft werden. Eine Umstellung sollte zunächst mit gültigen Versandquellen und Berichten vorbereitet werden, damit legitime Dienste nicht versehentlich beeinträchtigt werden.

Wichtig: SPF, DKIM und DMARC erschweren bestimmte Spoofing-Szenarien. Sie verhindern nicht jedes Phishing, kompromittierte Konten oder betrügerische Nachrichten von korrekt konfigurierten Domains.

## 3. TLS und Man-in-the-Middle

TLS schützt eine Verbindung vor dem Mitlesen und Manipulieren durch Dritte, wenn Protokollversionen, Zertifikatsprüfung und Vertrauenskette korrekt sind. Zertifikatswarnungen dürfen nicht routinemäßig ignoriert werden.

Bei E-Mail ist zu unterscheiden zwischen:
- Verschlüsselung des Transportwegs zwischen Systemen,
- Verschlüsselung des Inhalts für bestimmte Empfänger,
- digitaler Signatur zur Überprüfung von Integrität und Herkunft.

Transportverschlüsselung bedeutet nicht automatisch, dass die Nachricht auf jedem beteiligten Mailserver verschlüsselt gespeichert bleibt.

## 4. Praktische Schutzmaßnahmen

- Mehr-Faktor-Authentifizierung für Konten aktivieren, wo verfügbar.
- Verdächtige Links und Anhänge melden statt unüberlegt öffnen.
- E-Mail-Domains mit SPF, DKIM und DMARC korrekt konfigurieren und überwachen.
- Schutzfilter und sichere Einstellungen für Anhänge und Makros einsetzen.
- Berechtigungen und Weiterleitungsregeln regelmäßig kontrollieren.
- Sicherheitsvorfälle dokumentieren und einen klaren Meldeprozess bereitstellen.

## Merksätze

- SPF autorisiert Versandserver, DKIM prüft eine Signatur, DMARC definiert Richtlinien anhand von Alignment und Prüfergebnissen.
- TLS schützt die Verbindung, nicht automatisch jeden Speicherort einer Nachricht.
- Eine gültige technische Authentifizierung allein beweist nicht, dass eine Nachricht inhaltlich vertrauenswürdig ist.
