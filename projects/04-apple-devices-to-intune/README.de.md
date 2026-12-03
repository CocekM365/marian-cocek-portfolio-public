# Apple-Geräte nach Intune migrieren

> Sprache: Deutsch · [English version](README.en.md)

Lab-Projekt mit synthetischen Daten. PowerShell 7 und Pester.

Zwei getrennte Teile: eine nur lesende Abnahmeprüfung je Stufe und eine Aktion, die einen ADE-Sync anfordert und nachliest. Das Lab bildet den Weg über Zurücksetzen und Re-Enrollment ab.

## Zwei Teile, getrennt

```mermaid
flowchart LR
  ABM["Zuweisung in ABM"]
  SYNC["ADE-Sync anfordern<br/>Invoke-AdeTokenSync"]
  RB{"Neuer Sync beim<br/>Nachlesen sichtbar?"}
  SO["SyncObserved"]
  RQ["Requested<br/>Status nicht bestätigt"]
  ACC["Abnahme je Stufe<br/>Get-MigrationAcceptance"]
  AOK["Accepted"]
  AF["Failed oder Incomplete<br/>mit erster offener Stufe"]
  ABM --> SYNC
  SYNC --> RB
  RB -->|ja| SO
  RB -->|nein| RQ
  ACC -->|alle Stufen Pass| AOK
  ACC -->|sonst| AF

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class SYNC,ACC blue;
  class SO,AOK green;
  class RB,RQ amber;
  class AF red;
  class ABM gray;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## Nur lesend: die Abnahme

`Get-MigrationAcceptance` bewertet jede Stufe eines Geräts mit Pass, Fail oder Unknown. Die Stufen sind ABM-Zuweisung, Aufnahme in Intune, Profil, Apps, Compliance und SSO. Fehlt eine Stufe, ist sie Unknown und nicht Pass. SSO ist eine eigene Stufe, denn installierte Apps belegen keine Anmeldung. Ergebnis ist Accepted, Failed oder Incomplete, dazu die erste offene Stufe in Prozessreihenfolge. Die Funktion liest nur die übergebenen Werte und ruft nichts ab.

## Mit Schreibwirkung: der ADE-Sync

`Invoke-AdeTokenSync` liest die Tokenliste, merkt sich den Zeitstempel der letzten Synchronisation, löst den Sync aus und liest danach bis zu dreimal nach. Ergebnis sind SyncObserved, Requested, Failed, NotFound, Ambiguous oder Cancelled. Requested heißt, dass die Anfrage angenommen wurde und kein neuer Sync sichtbar ist. Als Erfolg zählt das nicht. HTTP-Status, Ergebnis und Meldung stehen in getrennten Feldern. Mit `-WhatIf` liest die Funktion die Tokenliste und löst keinen Sync aus. Der Aufruf nutzt den beta-Endpunkt von Graph, der sich ändern kann.

## Berechtigungen

Der Sync braucht in dieser Fassung DeviceManagementServiceConfig.ReadWrite.All. Das ist weitreichend, denn es erlaubt Schreibzugriff auf die Registrierungskonfiguration und damit auf mehr als den Sync. Ein engeres Recht für genau diese Aktion kenne ich nicht und habe es nicht geprüft. Wer die Aktion braucht, sollte sie einer eigenen App-Registrierung zuweisen, die nur dafür dient, und das Recht nicht dem Audit geben. Die Abnahme selbst braucht keine Berechtigung, weil sie nichts abruft.

## Grenzen

14 Pester-Tests laufen mit ersetztem Graph-Transport unter PowerShell 7 auf Linux. Eine Abnahme gegen die echte Graph-API wurde nicht durchgeführt. Das Lab deckt Zurücksetzen und Re-Enrollment ab. Ob ein Wechsel ohne Zurücksetzen möglich oder schneller ist, wurde nicht untersucht.

```powershell
Import-Module ./code/AppleMigration.psm1
$device = [pscustomobject]@{ Device = 'IPAD-LAB01'; AbmAssigned = 'Pass'; IntuneEnrolled = 'Pass'; ProfileApplied = 'Pass'; AppsInstalled = 'Pass'; Compliant = 'Pass'; SsoVerified = 'Fail' }
Get-MigrationAcceptance -Device $device | Format-List Device, Result, FirstOpenStage
```
