# M365-Security-Audit, rein lesend

> Sprache: Deutsch · [English version](README.en.md)

Referenzimplementierung der Bewertungslogik für einen lesenden Microsoft-365-Audit auf Basis der E3-Lizenz. Jeder Prüfpunkt endet als OK, Befund oder nicht prüfbar, und der Laufstatus steht getrennt davon. Konkrete Befunde und Tenant-Daten aus dem Betrieb gehören nicht zu dieser Veröffentlichung. Der Beispielbericht arbeitet mit neutralen Testdaten, PowerShell 7 und Pester, ohne Zugriff auf einen Tenant.

## Drei Ergebnisse je Prüfpunkt

Ein Audit darf nichts ändern. Das Modul enthält deshalb keinen schreibenden Aufruf, und ein AST-Test sucht im Modul nach bekannten Schreibmustern. Dieser Test schützt nur gegen die Muster, die er kennt.

Eine fehlgeschlagene DNS- oder API-Abfrage ergibt nicht prüfbar und wird an keiner Stelle zu OK. Der Laufstatus sagt nur, ob der Lauf fertig wurde. Ein einzelner nicht prüfbarer Punkt macht aus einem fertigen Lauf deshalb keinen Teillauf.

Bei DKIM trennt der Code Konfiguration und Veröffentlichung, denn DKIM kann im Dienst aktiv sein, obwohl der öffentliche Schlüssel im DNS fehlt. Er prüft zuerst den CNAME des Selektors und liest den Schlüssel am Ziel.

Maßstab ist E3. Funktionen aus E5 stehen als nicht lizenziert in der Liste und nicht als Lücke.

```mermaid
flowchart LR
  SRC["Quellen, nur lesend<br/>DNS, Graph, Exchange Online"]
  COL["Sammler<br/>nicht im Repository,<br/>Daten werden injiziert"]
  MAIL["Mail<br/>SPF, DMARC, DKIM"]
  IDN["Identität<br/>Conditional Access"]
  Q{"Antwort der Quelle<br/>vollständig?"}
  OK["OK oder Befund<br/>mit Schweregrad"]
  NC["Nicht prüfbar<br/>zählt nie als OK"]
  SUM["Zusammenfassung<br/>Laufstatus getrennt<br/>von der Auswertung"]
  REP["Bericht"]
  SRC --> COL
  COL --> MAIL
  COL --> IDN
  MAIL --> Q
  IDN --> Q
  Q -->|ja| OK
  Q -->|nein| NC
  OK --> SUM
  NC --> SUM
  SUM --> REP

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class MAIL,IDN blue;
  class OK green;
  class Q amber;
  class NC red;
  class SUM,REP violet;
  class SRC,COL gray;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## SPF nach RFC 7208

Auf das Limit von 10 DNS-Abfragen zählen die Mechanismen include, a, mx, ptr und exists sowie der Modifikator redirect (Abschnitt 4.6.4). a und mx zählen je einen Lookup, auch mit Präfixlänge wie a/24. Mit einem Resolver löst das Modul include und redirect rekursiv auf und erkennt Zyklen. Nicht umgesetzt ist das zweite Limit der RFC, höchstens zwei Void-Lookups (Abfragen ohne Ergebnis). Ein Eintrag, der dieses Limit reißt, kann hier trotzdem OK erhalten.

## Was das Modul prüft und was nicht

| Bereich | Im Modul umgesetzt | Bewusst nicht umgesetzt |
|---|---|---|
| SPF | Zählung der DNS-Lookups nach RFC 7208, rekursive Auflösung von include und redirect, mehrere SPF-Einträge | Void-Lookup-Limit, Makroauflösung, Prüfung einzelner MX-Ziele |
| DMARC | Version, Policy (p) und gültige rua-Adresse mit mailto | sp, pct, adkim, aspf, ruf und die Freigabe externer Berichtsempfänger |
| DKIM | Dienstkonfiguration und DNS-Veröffentlichung getrennt, CNAME je Selektor | Unterscheidung zwischen fehlendem Eintrag und Resolverfehler im Beispielaufruf |
| Conditional Access | Legacy-Authentifizierung blockieren, MFA für alle Benutzer, Notfallkonten ausgenommen, Report-only getrennt gezählt | siehe Tabelle zu den Identitätstypen |
| Defender, SharePoint, Purview, Secure Score | nur im Entwurf (Diagramm) | kein Code |
| Sammler für Graph, Exchange Online und DNS | nicht im Repository, Resolver und Daten werden injiziert | Lauf gegen einen echten Tenant |

Conditional Access nach Identitätstyp:

| Identitätstyp | Was das Modul prüft | Grenze |
|---|---|---|
| Benutzer | Bedingung "Alle Benutzer" mit allen Cloud-Apps, Ausschlüsse nach Benutzer-ID | Ausschluss per Gruppe oder Rolle gilt als Abweichung, die Gruppenmitgliedschaft wird nicht aufgelöst |
| Administratorrollen | nicht getrennt bewertet | keine Prüfung auf phishing-resistente Anmeldung für Rollen |
| Gäste und externe Benutzer | nur soweit sie unter "Alle Benutzer" fallen | die Bedingung für Gäste wird nicht gelesen |
| Service Principals | nicht bewertet | Richtlinien für Workload-Identitäten fehlen |
| Notfallkonten | Ausschluss in jeder erzwungenen Richtlinie, die sie trifft | Richtlinien mit Gruppen- oder Rollenbezug ergeben nicht prüfbar |

Weitere Grenzen der Conditional-Access-Prüfung: Die Prüfung der Legacy-Blockade betrachtet Client-Typen und die Blockade, nicht den Geltungsbereich der Richtlinie. Eine Authentifizierungsstärke zählt als MFA, ohne dass die Stärke selbst bewertet wird. Report-only-Richtlinien erscheinen als eigener Prüfpunkt und gelten nie als erzwungen.

## Abwägungen

| Entscheidung | Grund | Folge |
|---|---|---|
| Nur lesende Berechtigungen für die App-Registrierung | Ein Audit darf nichts ändern | Je Quelle ist ein eigenes Leserecht nötig, zum Beispiel Policy.Read.All für Conditional-Access-Richtlinien laut Graph-Dokumentation. Vor dem Einsatz gegen die aktuelle Dokumentation prüfen |
| Resolver wird injiziert | Die Tests laufen offline | Der Aufrufer muss Resolverfehler und fehlende Einträge selbst trennen |
| Rekursive SPF-Auflösung | Die Lookup-Zahl entspricht der echten Belastung | Mehr DNS-Abfragen, dazu Schutz gegen Zyklen und große Tiefe |
| Ausschlüsse per Gruppe zählen als Abweichung | Ohne aufgelöste Mitglieder lässt sich nichts zusichern | Mehr Befunde, die ein Mensch prüft |

## Beispielbericht

`pwsh -NoProfile -File ./code/examples/Invoke-SampleAudit.ps1` erzeugt den Bericht ohne Netzwerk. Die Detailtexte kommen unverändert aus dem Modul.

| Ziel | Bereich | Prüfpunkt | Status | Schweregrad | Detail |
|---|---|---|---|---|---|
| contoso.com | Mail | SPF | OK | Info | 1 DNS lookup in total |
| contoso.com | Mail | DMARC | Finding | Low | p=quarantine, next step reject after sender inventory |
| contoso.com | Mail | DKIM configuration | OK | Info | Signing enabled in the service |
| contoso.com | Mail | DKIM DNS | OK | Info | 1 of 2 selectors published |
| fabrikam.com | Mail | SPF | NotCheckable | Info | DNS lookup failed for fabrikam.com |
| fabrikam.com | Mail | DMARC | NotCheckable | Info | DNS lookup failed |
| fabrikam.com | Mail | DKIM configuration | NotCheckable | Info | Service configuration not reported |
| fabrikam.com | Mail | DKIM DNS | NotCheckable | Info | No selector could be resolved |
| Sample-Tenant | Identity | Block legacy authentication | OK | Info |  |
| Sample-Tenant | Identity | MFA for all users | Finding | Medium | Enforced MFA policy for All users has exclusions beyond the emergency accounts or does not cover all cloud apps |
| Sample-Tenant | Identity | Emergency access excluded | OK | Info |  |

## Tests

| Ebene | Wie geprüft | Stand |
|---|---|---|
| Bewertungslogik für SPF, DMARC, DKIM, Conditional Access und Zusammenfassung | Pester mit ersetztem Resolver und Beispielrichtlinien | 30 Tests im Projekt |
| Lesende Arbeitsweise | AST-Test auf bekannte Schreibmuster | grün, deckt nur diese Muster ab |
| Beispielbericht | Test führt das Beispiel aus und prüft OK, Befund und nicht prüfbar | grün |
| PowerShell 7 unter Linux | alle Tests | grün |
| Windows PowerShell 5.1 | nicht vorgesehen, das Modul verlangt PowerShell 7 | nicht zutreffend |
| Tenant und echtes DNS | nicht Teil dieses Repositorys | nicht getestet |

## Ausführen

```powershell
Import-Module ./code/M365ReadOnlyAudit.psm1
Test-SpfRecord -Record 'v=spf1 include:spf.protection.outlook.com -all'
Invoke-Pester ./code/tests -Output Detailed
```

Ohne Resolver zählt `Test-SpfRecord` nur die Terme des Eintrags selbst. Mit `-ResolveTxt` folgt es include und redirect.
