# Application inventory and update detection

> Language: English · [Deutsche Fassung](README.de.md)

Reference implementation of an application inventory with update detection, built in PowerShell 7 with Pester and neutral test data. The inventory is built from lists of detected apps and compared against the minimum versions in a catalog, together with a packaging suggestion. The numbers of one source are not added to those of another.

## Flow

```mermaid
flowchart LR
  B["Read-only batch requests<br/>at most 20, GET only"]
  M["Merge<br/>normalise name,<br/>count a device once"]
  Q{"Version readable<br/>and catalog entry present?"}
  O["Outdated or Current"]
  NC["NotCheckable or<br/>NotInCatalog"]
  P["Packaging suggestion<br/>from catalog data only"]
  B --> M
  M --> Q
  Q -->|yes| O
  Q -->|no| NC
  O --> P

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class B,M blue;
  class O green;
  class Q amber;
  class NC red;
  class P violet;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## Decisions

- Names are normalised for grouping (spelling, architecture suffix), the original text stays for the report.
- Every device counts once per app, even if it reports several versions.
- A version that cannot be read is NotCheckable and never Current.
- Rows without name, publisher or device are discarded and not grouped under an empty key.
- A Graph batch request holds GET only and at most 20 requests.
- A packaging suggestion with an install command comes from catalog data only. If the silent install switch is missing, the entry goes to manual review.

## Limits and run it

The requests are built and not sent. There is no access to Intune and no packaging, only the suggestion. The catalog in the example is invented. 11 Pester tests under PowerShell 7 on Linux.

```powershell
Import-Module ./code/AppInventory.psm1
$rows = @(
    [pscustomobject]@{ DeviceId = 'd1'; Name = 'Sample Viewer'; Publisher = 'Contoso Software'; Version = '1.9.4' }
    [pscustomobject]@{ DeviceId = 'd2'; Name = 'Sample Viewer'; Publisher = 'Contoso Software'; Version = '2.1.0' }
)
$catalog = @{ 'contoso software|sample viewer' = @{ MinimumVersion = '2.0'; Installer = 'viewer-setup.exe'; SilentSwitch = '/quiet' } }
Get-AppUpdateStatus -Inventory (Merge-AppInventory -Rows $rows) -Catalog $catalog
```
