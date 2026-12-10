# PowerShell-Kern für ein Support-Werkzeug

> Sprache: Deutsch · [English version](README.en.md)

Referenzimplementierung der Kernmuster eines Support-Werkzeugs, dessen Version 1.0 im Betrieb läuft. Dieser Ordner zeigt exakte Zuordnung, verifizierte Änderungen und den Lebenszyklus von Runspaces in generischer Form mit neutralen Testdaten, umgesetzt in PowerShell 7 mit Pester. Oberfläche und Verbindungscode gehören nicht dazu.

## Ablauf

```mermaid
flowchart LR
  UI["Oberfläche<br/>zeigt an, legt Anfragen ab"]
  DRV["Treiber je Menüpunkt"]
  C{"Bestätigt?"}
  W["Worker im Runspace"]
  R["SUCCESS nur mit<br/>nachgelesenem Ergebnis"]
  U["UNKNOWN, PARTIAL,<br/>FAILURE, CANCELLED"]
  UI --> DRV
  DRV --> C
  C -->|ja| W
  C -->|nein| U
  W --> R
  W --> U

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class DRV,W blue;
  class R green;
  class C amber;
  class U red;
  class UI gray;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## Bausteine

- `Resolve-ExactDirectoryObject`: Zuordnung über ID, dann exakten Namen, dann Seriennummer. Bleiben mehrere Kandidaten, lautet das Ergebnis nicht eindeutig.
- `Get-OperationOutcome`: Ergebnisklassen. Ohne Nachlesen gibt es kein SUCCESS.
- `Invoke-VerifiedChange`: frisch lesen vor dem Schreiben, `-WhatIf`, Nachlesen danach.
- `Start-SupportWork` und `Receive-SupportWork`: Runspace-Lebenszyklus mit Ok, Failed, Stopped und Empty. `EndInvoke` läuft genau einmal.

## Nebenläufigkeit und die TOCTOU-Grenze

Das frische Lesen direkt vor dem Schreiben verkleinert das Zeitfenster zwischen Prüfung und Änderung, es schließt es nicht. Ändert eine zweite Person oder ein anderer Prozess den Zustand zwischen Lesen und Schreiben, gilt die Prüfung für einen Zustand, den es nicht mehr gibt (time of check, time of use). Das Nachlesen nach der Änderung zeigt, was am Ende gilt, kann die Änderung aber nicht verhindern. Zwei Bediener auf demselben Objekt werden im veröffentlichten Code nicht gegeneinander gesperrt. Eine Sperre oder eine Versionsprüfung (ETag) auf dem Ziel wäre der nächste Schritt und ist nicht umgesetzt.

Die Runspaces laufen parallel, jeder Auftrag hat einen eigenen Zustand und wird genau einmal abgeholt. Gemeinsamer veränderbarer Zustand zwischen Aufträgen ist nicht vorgesehen.

## Berechtigungen und Grenzen

App-only bedeutet, dass alle Aktionen mit den Rechten der Anwendung laufen und nicht mit denen der bedienenden Person. Wer das Werkzeug benutzen darf und wie das Zertifikat geschützt wird, regelt die Umgebung und nicht dieser Code. Rechte sollten nur dort vergeben werden, wo eine Fehlermeldung oder das Token den Bedarf zeigt.

Nicht im Repository: Oberfläche, Verbindungscode, Protokolldatei. 21 Pester-Tests laufen unter PowerShell 7 auf Linux, die Worker-Tests starten echte Runspaces und ersetzen nur Transport und Token.

## Ausführen

```powershell
Import-Module ./code/SupportToolkit.psm1
$devices = @(
    [pscustomobject]@{ Id = 'dev-001'; Name = 'NB-EXAMPLE01'; SerialNumber = 'SN1000' }
    [pscustomobject]@{ Id = 'dev-002'; Name = 'NB-EXAMPLE01'; SerialNumber = 'SN2000' }
)
Resolve-ExactDirectoryObject -Candidates $devices -Key 'NB-EXAMPLE01'
Invoke-Pester ./code/tests -Output Detailed
```

Das Beispiel liefert den Status Ambiguous.
