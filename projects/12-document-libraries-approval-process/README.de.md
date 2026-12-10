# Dokumentbibliotheken und Freigabeprozess

> Sprache: Deutsch · [English version](README.en.md)

Referenzimplementierung einer Zustandsmaschine für Dokumentfreigaben mit Pflichtmetadaten, Vier-Augen-Prinzip und Protokoll je Übergang, umgesetzt in PowerShell 7 mit Pester und neutralen Testdaten.

## Zustände

```mermaid
flowchart LR
  DR["Draft"]
  IR["InReview"]
  AP["Approved"]
  PU["Published"]
  RJ["Rejected"]
  AR["Archived"]
  DR -->|Submit| IR
  IR -->|Approve| AP
  IR -->|Reject| RJ
  RJ -->|Rework| DR
  AP -->|Publish| PU
  PU -->|Revise| DR
  PU -->|Archive| AR

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class DR,RJ amber;
  class IR blue;
  class AP,PU green;
  class AR gray;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## Regeln im Code

- Pflichtmetadaten müssen vor Submit gefüllt sein.
- Der Freigebende ist weder Autor noch letzter Bearbeiter, ohne Beachtung der Groß- und Kleinschreibung, und steht in der Liste der Freigebenden. Ohne diese Liste gibt der Code nichts frei.
- Eine Ablehnung braucht einen Kommentar.
- Jeder Übergang erzeugt einen Protokolleintrag mit Person, Zeit, Zustand vorher und nachher, Version und Kommentar. Gespeichert wird er vom Aufrufer.
- `Get-ReviewDue` listet veröffentlichte Dokumente mit abgelaufenem oder unlesbarem Prüfdatum.

## Grenzen

Der Code entscheidet nur über Übergänge. Wer die Identität des Aufrufers liefert und das Ergebnis speichert, bleibt Sache des Aufrufers. Wer außerhalb des Codes in der Bibliothek schreiben darf, umgeht die Logik. Dagegen helfen Berechtigungsgruppen für Bearbeitende, Freigebende und Lesende und die Funktionen der Plattform (Inhaltsgenehmigung, Versionierung), nicht dieses Modul. 12 Pester-Tests unter PowerShell 7 auf Linux.

```powershell
Import-Module ./code/DocumentApproval.psm1
$doc = [pscustomobject]@{
    Id = 'DOC-001'; Title = 'Sample procedure'; DocumentType = 'Procedure'; Owner = 'owner@contoso.com'
    ReviewDate = '2027-06-30'; Author = 'author@contoso.com'; LastEditor = 'author@contoso.com'
    State = 'Draft'; MajorVersion = 0; MinorVersion = 3
}
$r = Invoke-ApprovalAction -Document $doc -Action Submit -Actor 'author@contoso.com'
$r.Document.State
```
