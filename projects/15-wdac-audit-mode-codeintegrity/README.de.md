# WDAC im Audit-Modus: CodeIntegrity-Ereignisse auswerten

> Sprache: Deutsch · [English version](README.en.md)

Auswertung von CodeIntegrity-Ereignissen aus dem Audit-Modus von App Control for Business (WDAC), umgesetzt als Referenzimplementierung in PowerShell 7 mit Pester. Die Ereignisse sind erzeugte XML-Texte. Es wird kein Ereignisprotokoll gelesen und nichts hochgeladen.

## Vom Ereignis zum Regelvorschlag

Im Audit-Modus meldet WDAC, was eine erzwungene Richtlinie blockieren würde. Das Modul liest diese Ereignisse aus ihrem XML, verbindet Signer-Daten über die Aktivitäts-ID, bildet eine Software-Liste und schlägt je Gruppe einen Regeltyp vor. Die gesammelte CSV geht per Graph an eine Bibliothek, und die Berechtigung dafür ist auf eine Site begrenzt.

```mermaid
flowchart LR
  DEV["Gerät im Audit-Modus<br/>CodeIntegrity-Protokoll"]
  COL["Collector<br/>Ereignisse 3076, 3077, 3089<br/>als CSV"]
  UP["Upload per Graph<br/>Sites.Selected, Schreibrecht<br/>auf genau eine Site"]
  LIB["Dokumentbibliothek"]
  PAR["Auswertung<br/>XML lesen, Signer verbinden"]
  GRP["Software-Liste<br/>nach Hersteller und Produkt"]
  Q{"Signiert, bekannt, nicht in<br/>benutzerschreibbarem Ordner?"}
  PUB["Vorschlag<br/>Herstellerregel"]
  MAN["Manuelle Prüfung<br/>keine Regel automatisch"]
  COV["Abdeckung<br/>Gerät ohne Meldung<br/>heißt NoData"]
  DEV --> COL
  COL --> UP
  UP --> LIB
  LIB --> PAR
  PAR --> GRP
  GRP --> Q
  Q -->|ja| PUB
  Q -->|nein| MAN
  PAR -.-> COV

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class COL,PAR,GRP blue;
  class PUB green;
  class UP,Q amber;
  class MAN red;
  class COV violet;
  class DEV,LIB gray;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## Regeln bei der Auswertung

3076 sagt, was passieren würde, 3077 sagt, was passiert ist. Deshalb zählt das Modul Audit und Erzwingung getrennt. Ein fehlendes Feld bleibt leer und wird nicht zur leeren Zeichenkette, weil die sonst bei der Gruppierung wie ein Wert aussähe.

Signer verbindet das Modul über Aktivitäts-ID und Gerät. Ohne Treffer bleibt die Datei in der Gruppe "Unknown" sichtbar. Ein Gerät ohne Ereignis bekommt den Status NoData, denn ein fehlendes Ereignis heißt nicht, dass nichts blockiert würde.

Für benutzerschreibbare Ordner schlägt das Modul nie eine Pfadregel vor, dort entscheidet ein Mensch. CSV-Zellen, die mit =, +, - oder @ beginnen, bekommen ein Hochkomma, damit ein Dateiname in einer Tabellenkalkulation nicht zur Formel wird. Die Upload-Anfrage trägt `conflictBehavior=fail` und überschreibt keine vorhandene Datei.

## Berechtigungen für den Upload

| Entscheidung | Grund | Folge |
|---|---|---|
| Sites.Selected mit Schreibrecht auf eine Site | Der Upload braucht Schreibzugriff auf eine Bibliothek und nicht auf alle Sites | Die Freigabe je Site ist ein zusätzlicher Schritt (`New-SiteGrantRequest` baut ihn) |
| Breite Rollen wie Sites.ReadWrite.All oder Files.ReadWrite.All gelten als Befund | Ein Upload-Konto mit diesen Rollen könnte weit mehr ändern als nötig | Das Prüfmodul meldet auch Konten, die aus Bequemlichkeit so angelegt wurden |
| Eine reine Leserolle genügt nicht und gilt ebenfalls als Befund | Mit Lesezugriff lässt sich nichts hochladen | Fehlkonfigurationen fallen früh auf |
| Credentials auf Geräten | Direkter Upload vom Gerät braucht eine Identität dort | Ein Zertifikat je Gerät oder ein gemeinsamer Schlüssel erhöht die Angriffsfläche. Ein Relay mit Managed Identity wäre die Alternative, die hier nicht gebaut ist |
| Einfacher PUT bis 4 MB | Ein Aufruf, wenig Zustand | Größere Dateien brauchen eine Upload-Sitzung |

## Was im Ordner liegt und was nicht

Im Repository liegen der XML-Parser für 3076 (Audit, würde blockieren), 3077 (erzwungen, blockiert) und 3089 (Signaturinformation), der Signer-Join, Gruppierung, Regelvorschlag, Abdeckungsprüfung, die CSV-Ausgabe mit Schutz vor Tabellenformeln, der Aufbau der Upload-Anfrage und der Site-Berechtigung sowie ein Beispiellauf.

Das Schema der 3089-Zeile ist hier auf PublisherName und IssuerName vereinfacht. Feldnamen können je Windows-Version abweichen und gehören vor dem Einsatz mit echten Ereignissen abgeglichen. Unbekannte Felder werden ignoriert.

Nicht dazu gehören das Lesen des Ereignisprotokolls auf dem Gerät, die Verteilung des Collectors, die Erzeugung der Richtlinien-XML und der Wechsel in den erzwungenen Modus. Der Regelvorschlag ist ein Ausgangspunkt für eine Entscheidung, das Modul schreibt keine Richtlinie. Upload-Sitzungen für Dateien über 4 MB sind nicht umgesetzt, die Anfrage dafür wird nur aufgebaut.

## Beispiel

`pwsh -NoProfile -File ./code/examples/Invoke-AuditDemo.ps1` wertet sieben erzeugte Ereignisse aus und zeigt Software-Liste, Regelvorschläge und Abdeckung.

```text
1. Software list from audit events

Software                       Events Devices Files UserWriteable
--------                       ------ ------- ----- -------------
Contoso Software|Sample Viewer      2       2     2             0
Fabrikam Tools|Sample Helper        1       1     1             1
Unknown                             1       1     1             0

2. Rule suggestions

Software                       Rule
--------                       ----
Contoso Software|Sample Viewer PublisherRule
Fabrikam Tools|Sample Helper   ManualReview
Unknown                        ManualReview

3. Coverage, three devices expected

Device       Status
------       ------
PC-EXAMPLE01 Reported
PC-EXAMPLE02 Reported
PC-EXAMPLE03 NoData
```

## Tests

| Ebene | Wie geprüft | Stand |
|---|---|---|
| Parser, Signer-Join, Gruppierung, Regelvorschlag, Abdeckung | Pester mit erzeugtem Ereignis-XML | 24 Tests im Projekt |
| CSV-Ausgabe und Upload-Anfrage | Pester, Transport als Ersatz | grün |
| Berechtigungsprüfung und Site-Freigabe | Pester | grün |
| Beispiellauf | Test vergleicht die Ausgabe mit der gespeicherten Datei | grün |
| PowerShell 7 unter Linux | alle Tests | grün |
| Echte Ereignisse, Windows PowerShell 5.1, Graph-Aufrufe | nicht Teil dieses Repositorys | nicht getestet |

## Ausführen

```powershell
Import-Module ./code/WdacAudit.psm1
$events = Get-Content ./events.xml.txt | ConvertFrom-CodeIntegrityEvent
$groups = Group-AuditSoftware -Events (Join-SignerInfo -Events $events)
$groups | Get-AllowRuleSuggestion
Invoke-Pester ./code/tests -Output Detailed
```

`events.xml.txt` steht für eine Datei mit je einem Ereignis-XML pro Zeile.
