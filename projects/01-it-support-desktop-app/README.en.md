# PowerShell core for a support tool

> Language: English · [Deutsche Fassung](README.de.md)

Reference implementation of the core patterns of a support tool whose version 1.0 is in operation. This folder shows exact matching, verified changes and the lifecycle of runspaces in a generic form with neutral test data, built in PowerShell 7 with Pester. The window and the connection code are not part of it.

## Flow

```mermaid
flowchart LR
  UI["Window<br/>displays, files requests"]
  DRV["Driver per menu item"]
  C{"Confirmed?"}
  W["Background worker<br/>in a runspace"]
  R["SUCCESS only with<br/>a read-back result"]
  U["UNKNOWN, PARTIAL,<br/>FAILURE, CANCELLED"]
  UI --> DRV
  DRV --> C
  C -->|yes| W
  C -->|no| U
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

## Building blocks

- `Resolve-ExactDirectoryObject`: matching by ID, then exact name, then serial number. If several candidates remain, the result is ambiguous.
- `Get-OperationOutcome`: result classes. Without a read-back there is no SUCCESS.
- `Invoke-VerifiedChange`: fresh read before writing, `-WhatIf`, read-back afterwards.
- `Start-SupportWork` and `Receive-SupportWork`: runspace lifecycle with Ok, Failed, Stopped and Empty. `EndInvoke` runs exactly once.

## Concurrency and the TOCTOU limit

The fresh read right before the write narrows the window between check and change, it does not close it. If a second person or process changes the state between read and write, the check applies to a state that no longer exists (time of check, time of use). The read-back after the change shows what holds in the end, but it cannot prevent the change. Two operators on the same object are not locked against each other in the published code. A lock or a version check (ETag) on the target would be the next step and is not implemented.

The runspaces run in parallel, each job has a state of its own and is collected exactly once. Shared mutable state between jobs is not intended.

## Permissions and limits

App-only means that every action runs with the rights of the application and not with those of the operator. Who may use the tool and how the certificate is protected is up to the environment and not this code. Permissions should be granted only where an error message or the token shows the need.

Not in the repository: the window, the connection code, the log file. 21 Pester tests run under PowerShell 7 on Linux, the worker tests start real runspaces and replace only transport and token.

## Run it

```powershell
Import-Module ./code/SupportToolkit.psm1
$devices = @(
    [pscustomobject]@{ Id = 'dev-001'; Name = 'NB-EXAMPLE01'; SerialNumber = 'SN1000' }
    [pscustomobject]@{ Id = 'dev-002'; Name = 'NB-EXAMPLE01'; SerialNumber = 'SN2000' }
)
Resolve-ExactDirectoryObject -Candidates $devices -Key 'NB-EXAMPLE01'
Invoke-Pester ./code/tests -Output Detailed
```

The example returns the status Ambiguous.
