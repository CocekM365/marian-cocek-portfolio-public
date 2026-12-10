# Windows Hello for Business mit Cloud Kerberos Trust

> Sprache: Deutsch · [English version](README.en.md)

Technische Bereitschaftsprüfung für Windows Hello for Business mit Cloud Kerberos Trust auf hybrid eingebundenen Geräten, umgesetzt in PowerShell 7 mit Pester. Der Gerätezustand ist ein erzeugter Text im Format von dsregcmd. Es wird nichts auf einem Gerät oder in einem Tenant gelesen.

## Was die Prüfung beantwortet

Bevor Cloud Kerberos Trust ausgerollt wird, soll klar sein, welche Geräte bereit sind und warum die übrigen es nicht sind. Das Modul liest dafür den Zustand aus der Textausgabe von `dsregcmd /status`, bewertet Gerät und Mandant getrennt und fasst den Rollout zusammen. Jeder Punkt endet als OK, Befund oder nicht prüfbar.

```mermaid
flowchart LR
  TEN["Mandanten- und Domänenfakten<br/>Kerberos-Serverobjekt,<br/>Domänencontroller, Richtlinien"]
  DEV["Gerätezustand<br/>Text von dsregcmd /status"]
  PAR["Parser<br/>fehlende Zeile bleibt unbekannt"]
  J{"Hybrid<br/>verbunden?"}
  T{"Cloud-TGT und<br/>lokales TGT vorhanden?"}
  N{"Im Firmennetz<br/>bekannt?"}
  OK["OK"]
  FD["Befund"]
  NC["Nicht prüfbar<br/>zählt nie als OK"]
  SUM["Rollout-Zusammenfassung<br/>bereit, Befunde, nicht prüfbar"]
  DEV --> PAR
  PAR --> J
  J -->|nein| FD
  J -->|ja| T
  T -->|beide| OK
  T -->|kein Cloud-TGT| FD
  T -->|nur Cloud-TGT| N
  N -->|ja| FD
  N -->|nein oder unbekannt| NC
  TEN --> SUM
  OK --> SUM
  FD --> SUM
  NC --> SUM

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class TEN,DEV blue;
  class OK green;
  class J,T,N amber;
  class FD red;
  class NC violet;
  class PAR,SUM gray;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## Wie Tickets bewertet werden

Ohne Cloud-Ticket liegt immer ein Befund vor. Die Ursache sitzt dann beim Kerberos-Serverobjekt, bei der Richtlinie oder beim Token des Benutzers.

Das lokale Ticket hängt von der Netzposition ab. Fehlt es bei vorhandenem Cloud-Ticket, wertet das Modul das nur dann als Befund, wenn das Gerät sicher im Firmennetz liegt. Außerhalb oder bei unbekannter Position bleibt der Punkt nicht prüfbar, weil ein Test auf dem Gerät die Position nicht sicher erraten kann.

Ein Feld, das nicht in der Ausgabe steht, wird weder zu "ja" noch zu "nein", es bleibt unbekannt. Ein Gerät zählt erst als bereit, wenn es weder einen Befund noch einen nicht prüfbaren Punkt hat. Die Rollout-Zusammenfassung zählt nur Geräte, Mandantenfakten laufen getrennt.

## Abwägungen

| Entscheidung | Grund | Folge |
|---|---|---|
| Zustand aus dsregcmd statt aus dem Verzeichnis | Das Gerät kennt seine Tickets, das Verzeichnis nicht | Die Ausgabe gilt für den angemeldeten Benutzer und den Zeitpunkt des Aufrufs |
| Kein Schreibzugriff | Die Prüfung soll risikolos wiederholbar sein | Behebung bleibt Handarbeit oder ein anderes Werkzeug |
| Mandantenfakten kommen vom Aufrufer | Die nötigen Abfragen brauchen je nach Quelle andere Rechte | Die Rechte sind Sache des Sammlers. Lesezugriff genügt, die genauen Rollen in der aktuellen Dokumentation prüfen |
| Netzposition als Parameter | Ein Test auf dem Gerät kann sie nicht sicher erraten | Der Aufrufer muss sie kennen oder angeben, dass er sie nicht kennt |

## Grenzen

Im Repository liegen der Parser für dsregcmd, die Einstufung des Join-Typs, die Bewertung je Gerät (Join, Hello-Container, Primary Refresh Token, Kerberos-Tickets), die Bewertung von Mandantenfakten und die Rollout-Zusammenfassung.

Das Sammeln der Fakten gehört nicht dazu. Ob das Kerberos-Serverobjekt existiert, welche Domänencontroller laufen und welche Richtlinie zugewiesen ist, liefert der Aufrufer als Wert. Fehlt ein Wert, ergibt das nicht prüfbar. Mindeststände für Windows-Builds und Domänencontroller vergleicht das Modul nicht, sie stehen in der Microsoft-Dokumentation zu Cloud Kerberos Trust und können sich ändern. Das Modul liest und bewertet nur und ändert nichts an einem Gerät oder in einem Tenant.

## Tests

| Ebene | Wie geprüft | Stand |
|---|---|---|
| Parser, Join-Typ, Geräteprüfung, Mandantenprüfung, Zusammenfassung | Pester mit erzeugtem dsregcmd-Text | 14 Tests im Projekt |
| Unbekannte und fehlende Felder | eigene Tests | grün |
| Netzposition (bekannt, unbekannt, außerhalb) | eigene Tests | grün |
| PowerShell 7 unter Linux | alle Tests | grün |
| Echte Geräte, echter Mandant, Windows PowerShell 5.1 | nicht Teil dieses Repositorys | nicht getestet |

## Ausführen

```powershell
Import-Module ./code/HelloCloudTrust.psm1
$state = ConvertFrom-DsregStatus -Text (Get-Content ./dsregcmd-sample.txt -Raw)
Test-DeviceCloudTrust -Device 'PC-EXAMPLE01' -State $state -OnNetwork $true | Format-Table
Invoke-Pester ./code/tests -Output Detailed
```

`dsregcmd-sample.txt` steht für die gespeicherte Ausgabe von `dsregcmd /status`.
