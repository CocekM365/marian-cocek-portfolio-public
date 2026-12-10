# Studienarbeit: Von der Skriptablage zu Git und CI/CD

> Sprache: Deutsch · [English version](README.en.md)

Studienprojekt. Die Seite beschreibt die Methode einer Studienarbeit über die Einführung von Git und CI aus Sicht von IT-Fachkräften, dazu kommt ein kleines Werkzeug für den ersten Schritt einer Migration, das Inventar. Die Arbeit nennt keine Organisation, und die Befragten bleiben anonym. Das Werkzeug läuft unter PowerShell 7 mit Pester und neutralen Testdaten.

Eine Kurzfassung mit den fachlichen Grundlagen, der Methode und der Note steht unter [Studienarbeit zu CI/CD im DevSecOps-Kontext](../../studium-cybersecurity/1_Schluesselkompetenzen/Grundlagen_Wissenschaftlichen_Arbeitens/02_studienarbeit.md).

## Methode

```mermaid
flowchart LR
  LIT["Literatur und Methode"]
  CAT["Deduktive Kategorien<br/>vor den Interviews festgelegt"]
  INT["Leitfadeninterviews<br/>ohne Namen"]
  QCA["Qualitative Inhaltsanalyse"]
  REC["Dokumentation"]
  LIT --> CAT
  CAT --> INT
  INT --> QCA
  QCA --> REC

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class CAT,INT blue;
  class REC green;
  class QCA violet;
  class LIT gray;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

Qualitative Inhaltsanalyse nach Mayring (2022), Interviewführung und Gütekriterien nach Renner und Jacob (2020), ergänzt durch Döring (2023). Die Kategorien werden vor den Interviews festgelegt, damit die Analyse nachvollziehbar bleibt. Personen erscheinen ohne Namen.

## Nicht veröffentlicht

Volltext, Interviewinhalte, Transkripte, Namen, Kodierungen, Anhänge und Arbeitsdateien bleiben unveröffentlicht. Diese Seite beschreibt nur das Vorgehen und verweist auf die Kurzfassung.

## Werkzeug: das Inventar

Vor jeder Werkzeugdiskussion braucht eine Migration eine Liste: was gibt es, was ist doppelt, was ist kaputt, was nutzt veraltete Module. `Get-ScriptInventory` liefert je Skript Pfad, Größe, SHA256, Parse-Fehler, veraltete Module, einen Hinweis auf fest eingetragene Geheimnisse und ob ein Test daneben liegt. `Get-InventorySummary` fasst Status und Duplikate nach Hash zusammen. 8 Pester-Tests mit einer Beispiel-Skriptablage unter PowerShell 7 auf Linux.

```powershell
Import-Module ./code/ScriptInventory.psm1
$inv = Get-ScriptInventory -Path ./sample-share
$inv | Group-Object Status | Select-Object Name, Count
Get-InventorySummary -Inventory $inv
```

## Quellen

- Mayring, P. (2022). Qualitative Inhaltsanalyse. Grundlagen und Techniken (13. Aufl.). Beltz.
- Renner, K.-H. und Jacob, N.-C. (2020). Das Interview. Springer.
- Döring, N. (2023). Forschungsmethoden und Evaluation in den Sozial- und Humanwissenschaften (6. Aufl.). Springer.
