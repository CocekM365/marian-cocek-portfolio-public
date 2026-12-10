# Hybrid identity and Exchange: checks for a migration

> Language: English · [Deutsche Fassung](README.de.md)

Check and planning logic for mailbox migrations in an Exchange hybrid environment, built as a reference implementation in PowerShell 7 with Pester and neutral test data.

## Flow

```mermaid
flowchart LR
  ID["Identity first<br/>sync, UPN, proxy addresses"]
  SCP["Check SCP entries<br/>Test-AutodiscoverScp"]
  BAT["Plan batches<br/>keep permission groups together"]
  AUTO["Explain automapping<br/>group access does not appear"]
  POST["Check after each batch"]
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

## SCP and Autodiscover

In the classic Autodiscover flow of domain-joined Outlook clients, the service connection point in Active Directory is evaluated first, how strongly depends on the client configuration. Entries of removed servers or differing URLs of active servers can therefore lead to failed Autodiscover attempts and sign-in prompts. `Test-AutodiscoverScp` checks every entry against the expected URL and the list of existing servers and reports OK, Finding or Stale.

## Batches and automapping

`New-MigrationBatchPlan` keeps mailboxes together that are linked by full access, send as or delegation. A group larger than the batch size gets a batch of its own with a warning. Permissions on mailboxes outside the scope are ignored. `Get-AutomappingAdvice` names access that does not appear automatically after the migration. Full access through a group does not add the mailbox to Outlook through automapping. If the source gives no automapping status for a direct permission, the answer is unknown.

## Limits and sources

8 Pester tests with invented servers and mailboxes under PowerShell 7 on Linux. No access to Active Directory or Exchange. The check after a batch is described as a step and exists as no code.

```powershell
Import-Module ./code/HybridExchange.psm1
$entries = @(
    [pscustomobject]@{ ServerName = 'SRV-EXAMPLE01'; Url = 'https://autodiscover.contoso.com/Autodiscover/Autodiscover.xml'; ServerExists = $true }
    [pscustomobject]@{ ServerName = 'SRV-EXAMPLE02'; Url = 'https://old.contoso.com/Autodiscover/Autodiscover.xml'; ServerExists = $false }
)
Test-AutodiscoverScp -Entries $entries -ExpectedUrl 'https://autodiscover.contoso.com/Autodiscover/Autodiscover.xml'
```

- [Autodiscover for Exchange](https://learn.microsoft.com/en-us/exchange/architecture/client-access/autodiscover)
- [Automapping and full access](https://learn.microsoft.com/en-us/outlook/troubleshoot/profiles-and-accounts/remove-automapping-for-shared-mailbox)
- [Exchange hybrid deployments](https://learn.microsoft.com/en-us/exchange/exchange-hybrid)
