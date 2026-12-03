# Windows Autopilot: fortlaufende Gerätenamen aus CSV und Graph (Teil 1)

> Sprache: Deutsch · [English version](README.en.md)

Lab mit Testdaten. Der Code ist für Windows PowerShell 5.1 geschrieben und mit PowerShell 7 unter Linux getestet.

![Gesamtüberblick: CSV, Microsoft Graph, Entra ID, Intune und Win32-App bis zum benannten Gerät](images/autopilot-architecture-overview.png)

## Worum es geht

Neue Notebooks sollen über Windows Autopilot hybrid eingerichtet werden und einen Namen mit fortlaufender Inventarnummer bekommen, zum Beispiel PC-0042. Das Präfix ist hier ein Platzhalter.

Bei Entra Join kann Autopilot den Namen über %SERIAL% oder %RAND% setzen. Im Hybrid-Join ist diese Vorlage im Autopilot-Profil ausgegraut. Das Domain-Join-Profil nimmt nur ein Präfix, die restlichen Zeichen werden zufällig vergeben. %SERIAL% steht dort nicht zur Verfügung. Eine fortlaufende Inventarnummer muss man deshalb außerhalb von Autopilot vergeben. Früher hing der Name davon ab, wer das Gerät aufgesetzt hat.

Das steht in der Microsoft-Dokumentation zu [Autopilot-Profilen](https://learn.microsoft.com/en-us/autopilot/profiles) und zum [Domain-Join-Profil](https://learn.microsoft.com/en-us/mem/intune/configuration/domain-join-configure).

Ich habe die Vergabe automatisiert. Eine CSV ordnet Seriennummern und Namen zu. Der Abgleich mit Entra ID und Intune läuft über Microsoft Graph. Vergebene Nummern bleiben, neue Geräte bekommen die nächste freie, Lücken werden nicht gefüllt. Eine Win32-App setzt den Namen nach dem Hybrid-Join in der Vorabbereitstellung (White Glove). Den Namen tippt niemand mehr ein.

Das Vorbild aus der Praxis lief im ersten Rollout mit 40 Geräten. Dieses Lab bildet die Namenslogik ab.

Das ist Teil 1 einer Reihe. In Teil 2 wird daraus eine CI/CD-Pipeline, die jede Änderung auf einer Test-VM prüft. Das ist geplant. Gebaut ist bisher das Gerüst, nicht der volle Lauf.

Die Rename-App selbst, den Erkennungsmarker und den Bereinigungsplan beschreibt [Projekt 03](../03-autopilot-intune-app-deployment/README.de.md).

## Ablauf

```mermaid
flowchart LR
  CSV["CSV<br/>Seriennummer und Name"]
  GRAPH["Abgleich per Graph<br/>Entra ID und Intune"]
  NUM["Nächste freie Nummer<br/>Lücken bleiben leer"]
  JOIN["Hybrid-Join in der<br/>Vorabbereitstellung<br/>(White Glove)"]
  APP["Win32-App<br/>setzt den Namen"]
  CSV --> GRAPH
  GRAPH --> NUM
  NUM --> JOIN
  JOIN --> APP

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class CSV gray;
  class GRAPH violet;
  class NUM blue;
  class JOIN amber;
  class APP green;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## Nummernvergabe

Der erste Ansatz, die Liste einfach hochzuzählen, funktionierte nicht. In Entra ID waren Nummern schon vergeben, die in der Liste fehlten. Ein Gerät hätte dann einen Namen bekommen, den ein anderes bereits trägt.

![Ablauf der Nummernvergabe mit Abgleich von CSV, Entra ID und Intune](images/autopilot-naming-flow.png)

```mermaid
flowchart LR
  AP["Autopilot-Geräte<br/>Seriennummer, Gruppentag"]
  CSV["Bestehende CSV<br/>Seriennummer zu Name"]
  ENT["Entra ID<br/>Anzeigename"]
  INT["Intune<br/>Gerätename"]
  USED["Belegte Nummern<br/>Vereinigung aus CSV, Entra ID, Intune"]
  Q1{"Zeile in der CSV?"}
  KEEP["Behalten<br/>Zeile bleibt unverändert"]
  Q2{"Gültiger Name in<br/>Entra ID oder Intune?"}
  ADOPT["Übernehmen<br/>Entra ID zuerst, dann Intune"]
  NEW["Neue Nummer<br/>höchste belegte plus 1<br/>Lücken bleiben leer"]
  PLAN["Plan<br/>mit Quelle je Gerät"]
  APPLY{"Anwenden?"}
  OUT["CSV erweitern<br/>Sicherung vorher<br/>nur Zeilen anhängen"]
  STOP["Nur Plan<br/>nichts geschrieben"]
  AP --> Q1
  CSV --> USED
  ENT --> USED
  INT --> USED
  CSV --> Q1
  Q1 -->|ja| KEEP
  Q1 -->|nein| Q2
  ENT --> Q2
  INT --> Q2
  Q2 -->|ja| ADOPT
  Q2 -->|nein| NEW
  USED --> NEW
  KEEP --> PLAN
  ADOPT --> PLAN
  NEW --> PLAN
  PLAN --> APPLY
  APPLY -->|ja| OUT
  APPLY -->|nein| STOP

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class AP,CSV,ENT,INT gray;
  class USED,PLAN violet;
  class Q1,Q2,APPLY amber;
  class KEEP,ADOPT,OUT green;
  class NEW blue;
  class STOP red;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

Deshalb gilt:

- Belegt ist, was in der CSV, in Entra ID oder in Intune steht. Erst die Vereinigung aller drei verhindert doppelte Namen.
- Bestehende Zeilen bleiben stehen. Ein Gerät, das schon einen Namen hat, behält ihn.
- Ein Gerät mit gültigem Namen in Entra ID oder Intune übernimmt diesen Namen. Entra ID hat Vorrang, Intune kommt danach. Erst wenn beides fehlt, gibt es eine neue Nummer. Die Ausgabe nennt die Quelle.
- Neue Geräte bekommen die höchste belegte Nummer plus eins. Lücken werden nicht gefüllt, weil eine freie Nummer zu einem Gerät gehören kann, das gerade außer Dienst ist.
- Zwei Geräte mit derselben Nummer ergeben einen Konflikt. Dann wird nichts geschrieben.
- Ohne `-Apply` entsteht nur ein Plan. Mit `-Apply` wird nur angehängt, und die alte Datei wird vorher gesichert.
- Eine leere Geräteliste oder eine fehlende Graph-Antwort stoppt den Lauf. Eine leere Liste darf nie als "nichts zu tun" gelesen werden.
- Die CSV ist UTF-8 mit BOM, damit Windows PowerShell 5.1 sie richtig liest. Der Quelltext bleibt reines ASCII.
- Seriennummern mit Sonderzeichen werden abgelehnt, damit eine Zeile nicht aus der CSV ausbrechen kann.

## Bereitstellung

![Bereitstellung mit Autopilot, Vorabbereitstellung (White Glove), Hybrid-Join und Rename-App](images/autopilot-provisioning.png)

```mermaid
flowchart LR
  REG["Registrierung<br/>Hardware-Hash in Autopilot<br/>Gruppentag setzen"]
  GRP["Dynamische Gerätegruppe<br/>Autopilot- und Join-Profil<br/>hängen an der Gruppe"]
  PRE["Vorabbereitstellung<br/>(White Glove)"]
  CON{"Intune Connector für Active Directory<br/>und Domain Controller<br/>erreichbar?"}
  JOIN["Hybrid-Join<br/>Gerät tritt der Domäne bei<br/>und kommt in Intune"]
  JFAIL["Join scheitert<br/>noch vor dem Rename"]
  ESP["Enrollment Status Page<br/>nur nötige Win32-Apps<br/>blockieren"]
  CSVN["Namens-CSV<br/>aus dem Abgleich"]
  APP["Rename-Win32-App<br/>läuft nach dem Join"]
  RST["Neustart<br/>der Name wirkt"]
  DET["Erkennung<br/>Namensschema und<br/>Seriennummer"]
  REG --> GRP
  GRP --> PRE
  PRE --> CON
  CON -->|ja| JOIN
  CON -->|nein| JFAIL
  JOIN --> ESP
  CSVN --> APP
  ESP --> APP
  APP --> RST
  RST --> DET

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class REG,GRP,PRE gray;
  class CON amber;
  class JOIN,ESP blue;
  class JFAIL red;
  class CSVN violet;
  class APP,RST,DET green;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## Was im Lab steckt

- Im Repository: Zahlenlogik (belegte Nummern, Plan, nächste freie Nummer), CSV mit Sicherung und Anhängen, Lesen der drei Gerätelisten über einen eingesetzten Graph-Transport, Offline-Demo.
- Nicht im Repository: Paketbau der Win32-App, Upload in Intune, Zuweisungen, Autopilot-Profile, Intune Connector für Active Directory und Hybrid-Join. Diese Teile stehen im Diagramm, nicht als Code.
- Graph wird nur lesend abgefragt (GET). Das Modul schreibt nichts in den Tenant.
- Geräte ohne Domänenbeitritt, die nur in Entra ID stehen, sind im Schema nicht abgedeckt.
- Das Präfix PC- und alle Seriennummern im Repository sind Platzhalter.

## Was in der Praxis schiefging

Diese Punkte stammen aus dem ersten Rollout.

- PowerShell 5.1 ohne das Graph-Modul lieferte 0 Geräte. Graph-Abfragen gehören unter die PowerShell-Version mit dem benötigten Modul. Fehlt die Anmeldung, darf das Skript nicht mit einer leeren Liste weitermachen. Im Lab stoppt `Get-DeviceInventory` dann mit einer Fehlermeldung.
- Die Umbenennung schlug mit Fehler 1603 fehl. Als Ursache gefunden wurde ein altes AD-Computerkonto mit einem BitLocker-Kindobjekt. Ein altes Konto mit abhängigen Objekten kann die Umbenennung blockieren. Das ist eine Eigenschaft der Umgebung und im Lab nicht nachgebaut.
- Der Join scheiterte, wenn der Intune Connector für Active Directory fehlte. Der Hybrid-Join muss stehen, bevor die Rename-App läuft. Ohne funktionierenden Connector kommt es gar nicht bis zum Rename.
- Bereinigt wurde nur mit Dry-Run. Verwaiste Objekte werden mit engem Filter und Restore-Check angefasst, der Autopilot-Hash und das verknüpfte Entra-Gerät bleiben stehen. Der Plan dafür steht in Projekt 03.
- Bei Hybrid sind zwei Entra-Geräteobjekte normal: die Vorbereitung durch Autopilot und später das synchronisierte Hybrid-Objekt.
- Im ESP blockieren nur die nötigen Apps. Alles andere darf nachlaufen.
- Nach dem Paketbau blieben Upload, Erkennung, Zuweisung und Neustart im Betrieb Handarbeit.

## Kompromisse

| Entscheidung | Grund | Preis |
|---|---|---|
| Graph nur lesend | Der Abgleich braucht nur Lesezugriff auf Autopilot-Identitäten, Entra-Geräte und Intune-Geräte | Die Anwendung der CSV und der Upload der App bleiben Handarbeit |
| Namen als Plan, Schreiben nur mit `-Apply` | Ein Plan lässt sich prüfen, ein falscher Name im Gerät lässt sich nicht mehr billig zurückholen | Ein zusätzlicher Schritt pro Lauf |
| Sicherung vor jedem Schreiben | Die CSV ist die einzige Quelle für vergebene Nummern | Alte Sicherungsdateien muss jemand aufräumen |
| Nur anhängen | Bestehende Namen dürfen sich nie ändern | Ein Fehler in einer alten Zeile wird nicht automatisch korrigiert |
| Lücken nicht füllen | Eine freie Nummer kann zu einem stillgelegten Gerät gehören | Die Nummern laufen mit der Zeit höher als die Zahl der Geräte |
| Mapping mit Seriennummern in der CSV | Die Rename-App liest sie mit Bordmitteln | Die Datei gehört in ein geschütztes Paket, sie enthält Seriennummern |

## Beispiel

`pwsh -NoProfile -File ./code/examples/Invoke-NamingDemo.ps1` rechnet acht erzeugte Geräte durch. Drei haben eine Zeile in der CSV, eines einen Namen in Entra ID, eines einen in Intune, drei sind neu. Ein neuntes Gerät hat einen anderen Gruppentag und bleibt außen vor.

```text
1. Numbers in use (CSV, Entra ID and Intune together)
1, 2, 3, 5, 7

2. Plan for group tag Standard, nothing is written

SerialNumber ComputerName Action Source
------------ ------------ ------ ------
LAB-SN-001   PC-0001      Keep   CSV
LAB-SN-002   PC-0002      Keep   CSV
LAB-SN-003   PC-0003      Keep   CSV
LAB-SN-004   PC-0008      New    Next free number
LAB-SN-005   PC-0005      Adopt  Entra ID
LAB-SN-006   PC-0009      New    Next free number
LAB-SN-007   PC-0007      Adopt  Intune
LAB-SN-008   PC-0010      New    Next free number
```

Die Nummern 4 und 6 bleiben frei. Ein zweiter Lauf auf denselben Daten ändert nichts. Die vollständige Ausgabe steht in `code/examples/expected-output.txt`.

## Tests

| Ebene | Wie geprüft | Stand |
|---|---|---|
| Namen lesen, belegte Nummern, Plan, nächste freie Nummer, Konflikte, Wiederholung | Pester mit erzeugten Listen | 29 Tests im Projekt |
| CSV mit BOM, Sicherung, Anhängen, kein Schreiben ohne Anwendung | Pester in einem temporären Ordner | grün |
| Graph-Abfrage mit Paging, leere Antwort, leere Autopilot-Liste | Pester, Transport als Ersatz | grün |
| Offline-Demo | Test vergleicht die Ausgabe mit der gespeicherten Datei | grün |
| PowerShell 7 unter Linux | alle Tests | ja |
| Windows PowerShell 5.1 | Code geschrieben dafür, nicht getestet | offen |
| Graph, Intune, Autopilot, virtuelle Maschine | nicht getestet | offen, geplant für Teil 2 |

## Ausführen

```powershell
Import-Module ./code/DeviceNaming.psm1
$inventory = Get-Content ./code/examples/lab-inventory.json -Raw | ConvertFrom-Json
$plan = New-NumberingPlan -Mapping @() -AutopilotDevice $inventory.autopilot `
    -EntraDevice $inventory.entra -IntuneDevice $inventory.intune -Prefix 'PC-' -GroupTag 'Standard'
$plan | Format-Table
Invoke-Pester ./code/tests -Output Detailed
```

Mit einem echten Tenant würde `Get-DeviceInventory -GraphGet { param($Uri) Invoke-MgGraphRequest -Method GET -Uri $Uri }` die Listen holen. Das ist hier nicht getestet.
