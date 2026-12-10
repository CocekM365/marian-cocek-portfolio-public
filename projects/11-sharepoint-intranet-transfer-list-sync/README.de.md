# SharePoint-Listenabgleich und Transferbibliothek

> Sprache: Deutsch · [English version](README.en.md)

Referenzimplementierung für einen SharePoint-Listenabgleich und die Bereinigung einer Transferbibliothek, umgesetzt in PowerShell 7 mit Pester und neutralen Testdaten. Der Abgleich vergleicht eine führende Liste mit einer Zielliste und überträgt Änderungen erst nach Prüfung. Für die Transferbibliothek entsteht ein Bereinigungsplan nach Ablaufdatum.

## Abgleich

```mermaid
flowchart LR
  SRC["Führende Liste"]
  CMP["Vergleich über Schlüssel<br/>Compare-ListItem"]
  PLAN["Plan<br/>Add, Update, Remove,<br/>Unchanged, Conflict"]
  G{"Remove freigegeben<br/>und Schwelle nicht überschritten?"}
  GO["Übertragen"]
  STOP["Stopp<br/>keine Löschung"]
  SRC --> CMP
  CMP --> PLAN
  PLAN --> G
  G -->|ja| GO
  G -->|nein| STOP

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class CMP blue;
  class GO green;
  class G amber;
  class STOP red;
  class PLAN violet;
  class SRC gray;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

Der Vergleich läuft über eine Schlüsselspalte ohne Beachtung der Groß- und Kleinschreibung. Mehrfachwerte werden unabhängig von der Reihenfolge verglichen. Doppelte Schlüssel und Zeilen ohne Schlüssel ergeben Conflict. Fehlt der Schlüssel in der Quelle, sperrt das jede Löschung.

## Schutz vor Massenlöschung

`Invoke-ListSyncPlan` läuft standardmäßig als Dry-Run. Remove wird nur mit `-AllowRemove` übertragen. Ohne bekannte Zielgröße (`-TargetCount`) wird nichts gelöscht. Würde ein Lauf mehr als einen festgelegten Anteil der Zielliste löschen, stoppt er, denn dann ist meist die Quelle unvollständig. Eine leere Quelle löst keine Löschung aus.

## Transferbibliothek

`Get-TransferCleanupPlan` schlägt Dateien nach Ablauf der Frist zum Löschen vor. Dateien mit Aufbewahrungssperre und ausgecheckte Dateien bleiben. Der Plan löscht nichts. Der Zustand kann sich zwischen Plan und Ausführung ändern, deshalb müsste die Ausführung vor jedem Löschen neu prüfen. Das ist nicht Teil des Codes.

## Grenzen und Ausführen

14 Pester-Tests mit Beispiellisten unter PowerShell 7 auf Linux. Kein Zugriff auf SharePoint.

```powershell
Import-Module ./code/ListSync.psm1
$source = @([pscustomobject]@{ Code = 'A01'; Title = 'Sample Unit North'; Manager = 'user01@contoso.com' })
$target = @([pscustomobject]@{ Id = 1; Code = 'a01'; Title = 'Sample Unit Nord'; Manager = 'user01@contoso.com' })
$plan = Compare-ListItem -Source $source -Target $target -Key 'Code' -Fields 'Title', 'Manager'
$plan | Format-Table Key, Action, Changes
```
