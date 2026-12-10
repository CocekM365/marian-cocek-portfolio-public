# Hybrid Identity und Exchange: Prüfungen für die Migration

> Sprache: Deutsch · [English version](README.en.md)

Prüf- und Planungslogik für Postfachmigrationen in einer Exchange-Hybridumgebung, als Referenzimplementierung in PowerShell 7 mit Pester und neutralen Testdaten.

## Ablauf

```mermaid
flowchart LR
  ID["Identität zuerst<br/>Sync, UPN, Proxyadressen"]
  SCP["SCP-Einträge prüfen<br/>Test-AutodiscoverScp"]
  BAT["Batches planen<br/>Berechtigungsgruppen zusammen"]
  AUTO["Automapping erklären<br/>Gruppenzugriff erscheint nicht"]
  POST["Nachkontrolle je Batch"]
  ID --> SCP
  SCP --> BAT
  BAT --> AUTO
  AUTO --> POST

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class ID,SCP blue;
  class POST green;
  class AUTO amber;
  class BAT violet;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## SCP und Autodiscover

Im klassischen Autodiscover-Ablauf domänenverbundener Outlook-Clients wird zunächst der Service Connection Point im Active Directory ausgewertet, wie stark, hängt von der Clientkonfiguration ab. Einträge entfernter Server oder abweichende URLs aktiver Server können deshalb zu fehlgeschlagenen Autodiscover-Versuchen und Anmeldeabfragen führen. `Test-AutodiscoverScp` prüft jeden Eintrag gegen die erwartete URL und die Liste vorhandener Server und meldet OK, Finding oder Stale.

## Batches und Automapping

`New-MigrationBatchPlan` hält Postfächer zusammen, die über Vollzugriff, Senden als oder Stellvertretung verbunden sind. Eine Gruppe, die größer als die Batchgröße ist, bekommt einen eigenen Batch mit Hinweis. Berechtigungen auf Postfächer außerhalb des Umfangs werden ignoriert. `Get-AutomappingAdvice` benennt Zugriffe, die nach der Migration nicht automatisch erscheinen. Vollzugriff über eine Gruppe bindet Outlook nicht per Automapping ein. Liefert die Quelle bei einer direkten Berechtigung keinen Automapping-Status, lautet die Antwort unbekannt.

## Grenzen und Quellen

8 Pester-Tests mit erfundenen Servern und Postfächern unter PowerShell 7 auf Linux. Kein Zugriff auf Active Directory oder Exchange. Die Nachkontrolle nach einem Batch ist als Schritt beschrieben und nicht als Code vorhanden.

```powershell
Import-Module ./code/HybridExchange.psm1
$entries = @(
    [pscustomobject]@{ ServerName = 'SRV-EXAMPLE01'; Url = 'https://autodiscover.contoso.com/Autodiscover/Autodiscover.xml'; ServerExists = $true }
    [pscustomobject]@{ ServerName = 'SRV-EXAMPLE02'; Url = 'https://old.contoso.com/Autodiscover/Autodiscover.xml'; ServerExists = $false }
)
Test-AutodiscoverScp -Entries $entries -ExpectedUrl 'https://autodiscover.contoso.com/Autodiscover/Autodiscover.xml'
```

- [Autodiscover für Exchange](https://learn.microsoft.com/en-us/exchange/architecture/client-access/autodiscover)
- [Automapping und Vollzugriff](https://learn.microsoft.com/en-us/outlook/troubleshoot/profiles-and-accounts/remove-automapping-for-shared-mailbox)
- [Exchange-Hybridbereitstellungen](https://learn.microsoft.com/en-us/exchange/exchange-hybrid)
