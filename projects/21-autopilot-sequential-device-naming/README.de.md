# Windows Autopilot: eindeutige, aufsteigende Gerätenamen aus CSV und Graph (Teil 1)

> Sprache: Deutsch · [English version](README.en.md)

Die Lösung läuft produktiv. Das Repository zeigt die Namenslogik mit neutralen Testdaten, weil Firmendaten nicht öffentlich gehören. Zielplattform ist Windows PowerShell 5.1. Die Tests laufen mit PowerShell 7 unter Linux. Windows PowerShell 5.1 ist in diesem Repository nicht getestet.

![Gesamtüberblick: CSV, Microsoft Graph, Entra ID, Intune und Win32-App bis zum benannten Gerät](images/autopilot-architecture-overview.png)

## Ausgangslage und Anforderung

Neue Notebooks sollten über Windows Autopilot hybrid eingerichtet werden und einen Namen mit eindeutiger, aufsteigender Inventarnummer bekommen, zum Beispiel PC-0042. Das Präfix ist hier ein Platzhalter.

Beim Microsoft Entra Join kann Autopilot den Namen über %SERIAL% oder %RAND:x% setzen. x legt die Anzahl der Zufallsziffern fest. Im Hybrid-Join ist diese Vorlage im Autopilot-Profil ausgegraut. Das Domain-Join-Profil nimmt nur ein Präfix, die restlichen Zeichen werden zufällig vergeben. %SERIAL% steht dort nicht zur Verfügung. Siehe [Autopilot-Profile](https://learn.microsoft.com/en-us/autopilot/profiles) und [Domain-Join-Profil](https://learn.microsoft.com/en-us/mem/intune/configuration/domain-join-configure).

Früher hing der Name davon ab, wer das Gerät aufgesetzt hat. Ich habe die Vergabe außerhalb von Autopilot entworfen und automatisiert. Die Lösung ist im Einsatz.

Der Hybrid-Join ist hier eine Vorgabe der bestehenden Umgebung. Für neue Geräte empfiehlt Microsoft den cloudnativen Microsoft Entra Join.

Die Rename-App, den Erkennungsmarker und den Bereinigungsplan beschreibt [Projekt 03](../03-autopilot-intune-app-deployment/README.de.md).

## Architekturentscheidungen

Die Nummer habe ich außerhalb von Intune gelegt, weil das Hybrid-Profil keine eindeutige, aufsteigende Inventarnummer hergibt.

Den Abgleich ziehe ich über drei Quellen: die bestehende CSV, Entra ID und Intune. Den ersten Ansatz, die Liste einfach hochzuzählen, habe ich verworfen. In Entra ID lagen schon Nummern, die in der Liste fehlten. Ein neues Gerät hätte sonst einen Namen bekommen können, den ein anderes bereits trägt. Belegt ist deshalb die Vereinigung aller drei Quellen.

Bestehende CSV-Zeilen bleiben stehen. Hat ein Gerät noch keine Zeile in der CSV, übernimmt der Plan einen gültigen Namen aus Entra ID oder Intune. Entra ID hat dabei Vorrang vor Intune. Erst wenn beides fehlt, gibt es die höchste belegte Nummer plus eins. Lücken fülle ich bewusst nicht. Eine freie Nummer kann zu einem Gerät gehören, das gerade außer Dienst ist. Zwei Geräte mit derselben Nummer sind ein Konflikt, dann wird nichts geschrieben.

Graph nutze ich nur lesend. Der Abgleich braucht Lesezugriff auf Autopilot-Identitäten, Entra-Geräte und Intune-Geräte. Das Anwenden des Plans auf die CSV und der Upload der App bleiben Handarbeit.

Ohne `-Apply` entsteht nur ein Plan. Mit `-Apply` wird nur angehängt, die alte Datei wird vorher gesichert. Eine leere Geräteliste oder eine fehlende Graph-Antwort bricht den Lauf ab. Eine leere Antwort darf nicht als "nichts zu tun" gelten.

Laut Microsoft-Dokumentation braucht die Vorabbereitstellung im Hybrid-Join keine Verbindung zum Domänencontroller. Der Domänenbeitritt soll erst im Benutzerablauf passieren. Das steht im [Technician Flow zur Hybrid-Vorabbereitstellung](https://learn.microsoft.com/en-us/autopilot/tutorial/pre-provisioning/hybrid-azure-ad-join-technician-flow). Im Betrieb sieht das anders aus: Ist der DC in der Technikerphase erreichbar, wird der Domänenbeitritt bereits dort mit dem Zufallsnamen aus dem Domain-Join-Profil abgeschlossen. Genau darauf baut die Umbenennung auf. Eine Win32-App benennt das Gerät um und startet es neu. Den Namen tippt niemand mehr ein. Bereinigt wird erst nach Prüfung des Dry-Runs. Der Plan dafür steht in Projekt 03.

Die CSV ist UTF-8 mit BOM, damit Windows PowerShell 5.1 sie richtig liest. Der Quelltext bleibt reines ASCII. Seriennummern mit Sonderzeichen lehne ich ab, damit eine Seriennummer die CSV-Struktur nicht verändern kann.

## Komponenten und Datenfluss

```mermaid
flowchart LR
  CSV["CSV<br/>Seriennummer und Name"]
  GRAPH["Graph-Abfragen<br/>Autopilot-Identitäten, Entra ID und Intune"]
  NUM["Nummer nach der höchsten belegten<br/>Lücken bleiben leer"]
  NAMEDCSV["Erweiterte Namens-CSV"]
  JOIN["Hybrid-Join mit Zufallsnamen<br/>in der Vorabbereitstellung<br/>(White Glove)"]
  APP["Win32-App<br/>setzt den Namen"]
  CSV --> NUM
  GRAPH --> NUM
  NUM --> NAMEDCSV
  NAMEDCSV --> APP
  JOIN --> APP

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class CSV gray;
  class GRAPH,NAMEDCSV violet;
  class NUM blue;
  class JOIN amber;
  class APP green;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

Im Repository liegen die Zahlenlogik, der Plan, das Lesen der drei Gerätelisten über einen eingesetzten Graph-Transport, die CSV-Sicherung und das Anhängen sowie eine Offline-Demo. Paketbau der Win32-App, Upload, Zuweisungen, Autopilot-Profile, Intune Connector für Active Directory und der Hybrid-Join selbst sind beschrieben und stehen nicht als Code in diesem Ordner.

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

![Bereitstellung mit Autopilot, Vorabbereitstellung (White Glove), Hybrid-Join und Rename-App](images/autopilot-provisioning.png)

```mermaid
flowchart LR
  REG["Registrierung<br/>Hardware-Hash in Autopilot<br/>Gruppentag setzen"]
  GRP["Dynamische Gerätegruppe<br/>Autopilot- und Join-Profil<br/>hängen an der Gruppe"]
  CON{"Intune Connector für Active Directory<br/>verfügbar?"}
  DC{"Gerät erreicht Domänencontroller?"}
  JOIN["Hybrid-Join<br/>mit Zufallsnamen"]
  JFAIL["Join scheitert<br/>noch vor dem Rename"]
  CSVN["Namens-CSV<br/>aus dem Abgleich"]
  APP["Rename-Win32-App<br/>setzt Namen aus CSV"]
  RST["Neustart"]
  DET["Erkennung"]
  REG --> GRP
  GRP --> CON
  CON -->|nein| JFAIL
  CON -->|ja| DC
  DC -->|ja| JOIN
  DC -->|nein| JFAIL
  JOIN --> APP
  CSVN --> APP
  APP --> RST
  RST --> DET

  subgraph WG["Vorabbereitstellung (White Glove)"]
    CON
    DC
    JOIN
    APP
    RST
    DET
  end

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class REG,GRP gray;
  class CON,DC amber;
  class JOIN blue;
  class JFAIL red;
  class CSVN violet;
  class APP,RST,DET green;
  class WG gray;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## Voraussetzungen

Zielplattform ist Windows PowerShell 5.1. Die Tests laufen mit PowerShell 7 unter Linux. Windows PowerShell 5.1 ist in diesem Repository nicht getestet.

Graph-Abfragen müssen unter der PowerShell-Version laufen, die das benötigte Modul laden kann. Der veröffentlichte Code fragt Graph nur über GET ab. Der Transport wird von außen übergeben.

Die drei Abfragen brauchen mindestens diese Leserechte, jeweils als Anwendungs- oder delegierte Berechtigung:

- `DeviceManagementServiceConfig.Read.All` für `/v1.0/deviceManagement/windowsAutopilotDeviceIdentities`
- `Device.Read.All` für `/v1.0/devices`
- `DeviceManagementManagedDevices.Read.All` für `/v1.0/deviceManagement/managedDevices`

## CSV-Format

Die Datei hat die Spalten `SerialNumber` und `ComputerName` und wird als UTF-8 mit BOM geschrieben. Zulässig sind Seriennummern aus A-Z, a-z, 0-9, Punkt, Unterstrich und Bindestrich, höchstens 64 Zeichen.

## Betrieb und Fehlerfälle aus der Produktion

Diese Punkte habe ich im laufenden Betrieb beobachtet.

PowerShell 5.1 ohne das Graph-Modul lieferte 0 Geräte. Graph-Abfragen müssen unter der PowerShell-Version laufen, die das benötigte Modul laden kann. Fehlt die Anmeldung, darf das Skript nicht mit einer leeren Liste weitermachen. Im veröffentlichten Code stoppt `Get-DeviceInventory` dann mit einer Fehlermeldung.

Die Umbenennung schlug mit Fehler 1603 fehl, weil ein vorhandenes AD-Computerkonto mit abhängigen Objekten im Weg war. Das hängt an der Umgebung und ist in den Testdaten nicht nachgebaut.

Der Hybrid-Join setzt einen verfügbaren Intune Connector für Active Directory voraus. Der Hybrid-Join muss stehen, bevor die Rename-App läuft.

Bereinigt wird erst nach Prüfung des Dry-Runs. Verwaiste Objekte werden mit engem Filter und Restore-Check angefasst, der Autopilot-Hash und das verknüpfte Entra-Gerät bleiben stehen. Der Plan dafür steht in Projekt 03.

Bei Hybrid kann es vorübergehend zwei Entra-Geräteobjekte geben: das durch Autopilot vorbereitete Objekt und das später synchronisierte Hybrid-Objekt. Im ESP blockieren nur die nötigen Apps, alles andere darf nachlaufen. Nach dem Paketbau blieben Upload, Erkennung und Zuweisung im Betrieb Handarbeit.

## Grenzen

Graph wird nur lesend abgefragt. Der veröffentlichte Code schreibt nichts in den Tenant. Geräte ohne Domänenbeitritt, die nur in Entra ID stehen, sind im Schema nicht abgedeckt. Das Präfix PC- und alle Seriennummern in diesem Repository sind Platzhalter.

Windows PowerShell 5.1 ist in diesem Repository nicht getestet. Ein Lauf gegen einen echten Tenant, Intune oder Autopilot ist hier ebenfalls nicht getestet.

## Was die Tests abdecken

Unter PowerShell 7 auf Linux laufen 29 Pester-Tests, alle grün.

Sie prüfen das Lesen gültiger Namen, die Vereinigung belegter Nummern aus CSV, Entra ID und Intune, den Plan (Behalten, Übernehmen, neue Nummer, Konflikt, Gruppentag, leere Liste, doppelte und ungültige Seriennummern, Wiederholung auf denselben Daten), das Schreiben der CSV (BOM, Sicherung, nur Anhängen, kein Schreiben ohne `-Apply`) und den Graph-Transport (Paging, fehlende Antwort, leere Autopilot-Liste). Die Offline-Demo wird gegen eine gespeicherte Ausgabe verglichen.

Offen bleiben Windows PowerShell 5.1 und ein Lauf gegen Graph, Intune, Autopilot oder eine Test-VM. Das gehört zu Teil 2.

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

## Roadmap, Teil 2

In Teil 2 plane ich eine CI/CD-Pipeline, die jede Änderung auf einer Test-VM mit Snapshot-Reset prüft. Das ist geplant. Gebaut ist bisher das Gerüst, nicht der volle Lauf.
