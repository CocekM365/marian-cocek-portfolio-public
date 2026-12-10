# SharePoint sites and teams by request

> Language: English · [Deutsche Fassung](README.de.md)

Architecture concept with reference code for SharePoint sites and Teams on request, built in PowerShell 7 with Pester and neutral test data. A request produces an ordered plan for site, team, libraries and sharing rules. The code shows validation, planning and the HTTP entry of an Azure Function. Running the steps is not part of the code.

## Flow

```mermaid
flowchart LR
  REQ["Request"]
  FN["HTTP trigger<br/>validates only"]
  V{"Valid?"}
  E400["HTTP 400<br/>with error list"]
  Q["Queue<br/>HTTP 202"]
  WK["Worker runs the plan<br/>first step that is not Done"]
  REQ --> FN
  FN --> V
  V -->|yes| Q
  V -->|no| E400
  Q --> WK

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class FN,WK blue;
  class V amber;
  class E400 red;
  class Q violet;
  class REQ gray;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## Idempotency, precisely

The plan uses an alias derived from project number and title (umlauts and special characters are rewritten by fixed rules). The alias is the stable key a worker can search for before creating anything. `Get-NextProvisioningStep` returns the first step that is not Done, so a run after a failure resumes there. That shows repeatability of the plan logic and not of the execution. Open and not tested are an abort between creating and saving the status, duplicate delivery from the queue and two workers at the same time. For that, a worker would have to check through the alias before every step whether the object exists.

## Permissions and trade-offs

- The function contains no secret and runs with a managed identity.
- The permissions of that identity are the delicate part. A permission such as Group.ReadWrite.All would be broad. Sites.Selected limits SharePoint access to individual sites. The reference code sets no permissions.
- The template decides the sharing. Without guests in the template the plan lets no request with guests through. The site may be stricter than the tenant and not more permissive.
- Intake and execution separated: the answer stays fast, at the price of a queue and a worker.
- At least two owners, so a site does not become orphaned when one leaves.

## Limits and run it

18 Pester tests, including a test of the real `run.ps1` with replaced bindings, under PowerShell 7 on Linux. No run in Azure, no access to SharePoint or Teams.

```powershell
Import-Module ./code/Provisioning.psm1
$request = [pscustomobject]@{
    Template = 'project'; Title = 'Sample Project'; ProjectNumber = 'P-2026-014'
    Owners = @('owner1@contoso.com', 'owner2@contoso.com'); AllowGuests = $true; RequestedBy = 'requester@contoso.com'
}
Test-ProvisioningRequest -Request $request
(New-ProvisioningPlan -Request $request).Steps | Format-Table Order, Step, Target
```
