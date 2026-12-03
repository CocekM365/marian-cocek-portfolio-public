# Windows Autopilot und Intune-App-Bereitstellung

> Sprache: Deutsch · [English version](README.en.md)

Lab-Projekt mit synthetischen Daten. Der Code ist für Windows PowerShell 5.1 geschrieben und mit PowerShell 7 unter Linux getestet.

## Kurzbeschreibung

Wie die laufenden Nummern entstehen, beschreibt [Projekt 21 (Teil 1)](../21-autopilot-sequential-device-naming/README.de.md).

Hybrid-Bereitstellung von Notebooks mit einer Rename-App als Win32-App. Eine CSV ordnet Seriennummern Zielnamen zu. Der Erkennungsmarker entsteht erst nach erfolgreicher Umbenennung. Die Bereinigung alter Geräteobjekte rechnet einen Plan im Dry-Run und lässt Autopilot-Identitäten und Testgeräte stehen.

## Umfang und Grenzen

- Im Repository: Nummerierung und CSV-Export, Zielnamen-Lookup, Rename-Einstieg mit Marker, Bereinigungsplan, Offline-Demo.
- Nicht im Repository: Paketbau für die Win32-App, Intune-Zuweisungen, Autopilot-Profile und Hybrid-Join. Diese Teile sind im Diagramm beschrieben und nicht als Code vorhanden.
- Der automatisierte End-to-End-Test in einer virtuellen Maschine mit Intune ist geplant und noch nicht umgesetzt.
- Der Bereinigungsplan berechnet nur. Ein Pfad, der Objekte tatsächlich löscht, gehört nicht zum Projekt.

## Ansatz

```mermaid
flowchart LR
  CSV["Zuordnung<br/>Seriennummer zu Name<br/>CSV mit BOM"]
  APP["Rename-App<br/>Win32, Windows PowerShell 5.1"]
  Q{"Seriennummer<br/>eindeutig im Mapping?"}
  REN["Umbenennen"]
  R{"Umbenennung<br/>erfolgreich?"}
  MARK["Marker schreiben<br/>Erkennung meldet installiert"]
  FAIL["FAILURE<br/>kein Marker"]
  CLEAN["Bereinigungsplan<br/>Dry-Run"]
  KEEP["Behalten<br/>Autopilot-Identität,<br/>verknüpftes Gerät, Testgeräte"]
  DEL["Entfernen im Dry-Run<br/>nur verwaiste Objekte"]
  CSV --> APP
  APP --> Q
  Q -->|ja| REN
  Q -->|nein| FAIL
  REN --> R
  R -->|ja| MARK
  R -->|nein| FAIL
  CLEAN --> KEEP
  CLEAN --> DEL

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class APP,REN blue;
  class MARK,KEEP green;
  class Q,R amber;
  class FAIL,DEL red;
  class CLEAN violet;
  class CSV gray;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## Entscheidungen

- Marker nach Erfolg. Die Erkennungsregel prüft den Marker und nicht den Installationspfad. Ein alter Marker wird vor jedem neuen Lauf entfernt.
- CSV mit BOM. Die Rename-App liest die Datei unter Windows PowerShell 5.1, das UTF-8 ohne BOM als ANSI liest. Der Skript-Quelltext bleibt reines ASCII.
- Duplikate sind ein Fehler. Taucht eine Seriennummer im Mapping mehrfach auf, benennt die App nicht um.
- Hybrid-Join als gewähltes Szenario. Für den Domänenbeitritt über das Autopilot-Profil gilt die Dokumentation von Microsoft, das Lab bildet nur die Benennung ab.
- Im ESP blockiert nur, was nötig ist. Jede blockierende App verlängert die Einrichtung.

### Erkennung nach der Installation und Installationsfehler

Zwei Fehlerbilder sehen ähnlich aus und haben verschiedene Ursachen. 0x87D1041C meldet Intune, wenn die Erkennungsregel nach der Installation nicht erfüllt ist. Marker, Pfad oder Versionsvergleich sind dann der erste Prüfpunkt. MSI 1603 ist ein allgemeiner Fehler des Installers. Die Ursache steht im MSI-Protokoll und nicht in der Erkennungsregel.

## Berechtigungen und Trade-offs

| Entscheidung | Grund | Preis |
|---|---|---|
| Rename-App läuft im Gerätekontext | Das Umbenennen braucht lokale Rechte | Das Mapping liegt mit den Seriennummern auf dem Gerät und gehört in ein geschütztes Paket |
| Mapping als CSV | Die App liest sie mit Bordmitteln | Kein Schema und keine Signatur, die Eindeutigkeit prüft der Code |
| Bereinigung nur als Plan | Löschen lässt sich nicht zurückholen | Ein Mensch führt den Plan aus. Für Lese- und Löschzugriff auf Entra-Geräte wären getrennte Berechtigungen nötig |
| Autopilot-Identität nie im Plan | Das Entfernen würde die Neuregistrierung erzwingen | Verwaiste Objekte mit Verknüpfung bleiben stehen, bis jemand sie bewertet |

## Offline-Demo

`pwsh -NoProfile -File ./code/examples/Invoke-OfflineDemo.ps1` zeigt Mapping, Umbenennung mit Ersatzaktion und den Bereinigungsplan. Nichts wird umbenannt und kein Tenant kontaktiert.

```text
1. Mapping, device with group tag LabTest is left out

SerialNumber ComputerName
------------ ------------
LAB-SN-0001  NB0001
LAB-SN-0003  NB0002
LAB-SN-0004  NB0003

2. Rename for serial LAB-SN-0004, rename action is a stand-in
Status SUCCESS, DESKTOP-LAB01 to NB0003, marker present: True

3. Rename for serial LAB-SN-0002 (excluded device)
Status FAILURE, marker present: False, message: Serial number not in mapping: LAB-SN-0002

4. Cleanup plan (dry run)

DisplayName Action           Reason
----------- ------           ------
NB0001      Keep             Recently active
OLD-NB-07   Remove (dry run) No sign-in for 90 days or more
NB0009      Keep             Linked to Autopilot identity
```

## Testmatrix

| Ebene | Wie geprüft | Stand |
|---|---|---|
| Nummerierung, BOM, Eindeutigkeit, Marker nur nach Erfolg, WhatIf, Schutz der Autopilot-Identität | Pester mit Ersatzaktionen | 15 Tests im Projekt |
| Offline-Demo | Test vergleicht die Ausgabe mit der gespeicherten Datei | grün |
| PowerShell 7 unter Linux | alle Tests | ja |
| Windows PowerShell 5.1 | Code geschrieben dafür, nicht getestet | offen |
| Intune, Autopilot, virtuelle Maschine | nicht getestet | offen, End-to-End-Test geplant |

## Ausführen

```powershell
Import-Module ./code/AutopilotRename.psm1
$devices = Get-Content ./code/examples/lab-devices.json -Raw | ConvertFrom-Json
$map = New-RenameMapping -Devices $devices -NamePrefix 'NB' -StartNumber 1 -ExcludeGroupTag 'LabTest'
$map | Format-Table
Invoke-Pester ./code/tests -Output Detailed
```
