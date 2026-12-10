# Windows Autopilot und Intune-App-Bereitstellung

> Sprache: Deutsch · [English version](README.en.md)

Neue Notebooks werden im Betrieb hybrid über Windows Autopilot bereitgestellt, danach setzt eine Win32-App den Gerätenamen. Dieser Ordner enthält die anonymisierte Logik dafür mit neutralen Testdaten: die Zuordnung per CSV, die Umbenennung mit Erkennungsmarker und einen Bereinigungsplan, der nur rechnet. Der Code ist für Windows PowerShell 5.1 geschrieben. Die Tests in diesem Repository laufen unter PowerShell 7 auf Linux.

Wie die laufenden Nummern entstehen, beschreibt [Projekt 21](../21-autopilot-sequential-device-naming/README.de.md).

## Ablauf auf dem Gerät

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

## Warum der Marker erst nach dem Erfolg entsteht

Die Erkennungsregel in Intune prüft einen Marker und nicht den Installationspfad. Die App schreibt ihn erst, wenn die Umbenennung geklappt hat, und entfernt einen alten Marker vor jedem neuen Lauf. Solange der Name nicht stimmt, meldet Intune die App also nicht als installiert.

Die Zuordnung liegt als CSV mit BOM vor, weil Windows PowerShell 5.1 eine UTF-8-Datei ohne BOM als ANSI liest. Der Quelltext des Skripts bleibt reines ASCII. Steht eine Seriennummer mehrfach im Mapping, benennt die App das Gerät nicht um, denn sie kann nicht entscheiden, welcher Name gilt.

Für den Domänenbeitritt über das Autopilot-Profil gilt die Dokumentation von Microsoft, dieser Ordner bildet nur die Benennung ab. In der Enrollment Status Page blockieren nur die Apps, die für den ersten Start nötig sind, weil jede blockierende App die Einrichtung verlängert.

## Zwei Fehlerbilder, die sich ähneln

0x87D1041C meldet Intune, wenn die Erkennungsregel nach der Installation nicht erfüllt ist. Dann sind Marker, Pfad oder Versionsvergleich der erste Prüfpunkt. MSI 1603 ist dagegen ein allgemeiner Fehler des Installers, dessen Ursache im MSI-Protokoll steht und nicht in der Erkennungsregel.

## Abwägungen

| Entscheidung | Grund | Folge |
|---|---|---|
| Rename-App läuft im Gerätekontext | Das Umbenennen braucht lokale Rechte | Das Mapping liegt mit den Seriennummern auf dem Gerät und gehört in ein geschütztes Paket |
| Mapping als CSV | Die App liest sie mit Bordmitteln | Kein Schema und keine Signatur, die Eindeutigkeit prüft der Code |
| Bereinigung nur als Plan | Löschen lässt sich nicht zurückholen | Ein Mensch führt den Plan aus. Für Lese- und Löschzugriff auf Entra-Geräte wären getrennte Berechtigungen nötig |
| Autopilot-Identität nie im Plan | Das Entfernen würde die Neuregistrierung erzwingen | Verwaiste Objekte mit Verknüpfung bleiben stehen, bis jemand sie bewertet |

## Was dieser Ordner enthält

Im Repository liegen Nummerierung und CSV-Export, der Zielnamen-Lookup, der Rename-Einstieg mit Marker, der Bereinigungsplan und ein Beispiellauf. Paketbau der Win32-App, Intune-Zuweisungen, Autopilot-Profile und Hybrid-Join sind im Diagramm beschrieben und liegen nicht als Code vor. Der Bereinigungsplan rechnet nur, ein Pfad, der Objekte tatsächlich löscht, gehört nicht dazu.

## Beispiellauf

`pwsh -NoProfile -File ./code/examples/Invoke-SampleRun.ps1` zeigt Mapping, Umbenennung mit Ersatzaktion und den Bereinigungsplan. Nichts wird umbenannt und kein Tenant kontaktiert.

```text
1. Mapping, device with group tag SampleTag is left out

SerialNumber ComputerName
------------ ------------
SN-TEST-0001 NB0001
SN-TEST-0003 NB0002
SN-TEST-0004 NB0003

2. Rename for serial SN-TEST-0004, rename action is a stand-in
Status SUCCESS, DESKTOP-TEST01 to NB0003, marker present: True

3. Rename for serial SN-TEST-0002 (excluded device)
Status FAILURE, marker present: False, message: Serial number not in mapping: SN-TEST-0002

4. Cleanup plan (dry run)

DisplayName Action           Reason
----------- ------           ------
NB0001      Keep             Recently active
OLD-NB-07   Remove (dry run) No sign-in for 90 days or more
NB0009      Keep             Linked to Autopilot identity
```

## Tests

| Ebene | Wie geprüft | Stand |
|---|---|---|
| Nummerierung, BOM, Eindeutigkeit, Marker nur nach Erfolg, WhatIf, Schutz der Autopilot-Identität | Pester mit Ersatzaktionen | 15 Tests im Projekt |
| Beispiellauf | Test vergleicht die Ausgabe mit der gespeicherten Datei | grün |
| PowerShell 7 unter Linux | alle Tests | grün |
| Windows PowerShell 5.1 | Zielplattform im Betrieb, hier nicht automatisiert getestet | im Betrieb |
| Intune, Autopilot, virtuelle Maschine | im Betrieb, hier nicht automatisiert getestet | End-to-End-Test als nächster Schritt geplant |

## Ausführen

```powershell
Import-Module ./code/AutopilotRename.psm1
$devices = Get-Content ./code/examples/sample-devices.json -Raw | ConvertFrom-Json
$map = New-RenameMapping -Devices $devices -NamePrefix 'NB' -StartNumber 1 -ExcludeGroupTag 'SampleTag'
$map | Format-Table
Invoke-Pester ./code/tests -Output Detailed
```
