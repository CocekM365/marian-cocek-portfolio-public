# DevSecOps CI for PowerShell scripts

> Language: English · [Deutsche Fassung](README.de.md)

Lab project with synthetic data. PowerShell 7, Pester, PSScriptAnalyzer, GitHub Actions.

## Summary

A pipeline checks PowerShell scripts before release. A static gate objects to detected Graph write calls as long as the script is not individually on the allowlist. The release artifact is created only when the gate is green. Two examples ship with it, a green script with a read call and a red one with a write call.

## Scope and limits

- In the repository: secret scan, AST detection of Graph write calls, release gate with allowlist, CI entry point `Invoke-CiGate.ps1`, workflow file, example pipeline for Azure DevOps.
- The gate is a quality barrier against known patterns and no runtime control. It does not stop someone from running a script outside the pipeline.
- Detected are Graph commands other than `Get-Mg*` and pure session commands, and `Invoke-MgGraphRequest` with a method other than GET or with a method that cannot be resolved.
- Not covered as far as the tests show: direct REST calls without the Graph module, calls through reflection, scripts that load more code.
- The allowlist binds to the path and not to the content. An approved script stays approved after a change. A hash in the allowlist would be the next step and is not implemented.

## Approach

```mermaid
flowchart LR
  PR["Pull request<br/>change to scripts"]
  QG["Quality gates<br/>Pester, PSScriptAnalyzer,<br/>secret scan"]
  AST["AST gate<br/>Graph write calls"]
  AL{"Script individually<br/>on the allowlist?"}
  G{"All gates green?"}
  DIAG["CI-Diagnostics<br/>written as soon as the run<br/>reaches the write step"]
  APP["CI-Approved<br/>only when the gate is green"]
  RED["Red<br/>no release artifact,<br/>old one is removed"]
  PR --> QG
  PR --> AST
  AST --> AL
  AL -->|yes| G
  AL -->|no| RED
  QG --> G
  G -->|yes| APP
  G -->|no| RED
  G -.-> DIAG
  RED -.-> DIAG

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class QG,AST blue;
  class APP green;
  class AL,G amber;
  class RED red;
  class DIAG violet;
  class PR gray;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## Decisions

- Writing is blocked until the opposite is shown. The allowlist is empty in the example.
- Classify conservatively. If a Graph call cannot be classified as read with certainty, it counts as write.
- An empty test run is red. If the pipeline finds no tests, it has proven nothing.
- Separate artifacts. CI-Diagnostics describes the run, CI-Approved holds the approved scripts. An old CI-Approved is removed before every run.
- AST instead of text search. A write command in a comment or string triggers nothing.
- A missing PSScriptAnalyzer keeps the gate red.

Definition of done for a writing script: named owner, functional tests (normal case, error case, empty list), minimal Graph permissions, non-interactive sign-in, `SupportsShouldProcess` with `-WhatIf`, a way back, a second review.

## Permissions and trade-offs

| Decision | Reason | Price |
|---|---|---|
| Pipeline without write permissions on targets | The CI should check and not change | Running the scripts happens outside the pipeline |
| Allowlist per path | A single review is traceable | Changes to an approved script need a process that reviews them again |
| Hosted runner in the workflow, self-hosted in the Azure example | The workflow runs without own infrastructure | A self-hosted agent needs its own service identity and must not receive production secrets for unreviewed changes |
| Conservative detection | A false alarm beats a missed write call | More manual approvals |

## Examples: green and red

`code/examples/scripts-green` holds `Get-LabUserReport.ps1` with a read call. `code/examples/scripts-red` holds `New-LabUser.ps1` with a write call.

```text
Gate green: CI-Approved published.

Gate red: CI-Approved NOT published.
  - Graph write script not individually approved: New-LabUser.ps1
```

The red run still writes `CI-Diagnostics/gate-result.json` with the reasons, `CI-Approved` is not created.

## Test matrix

| Layer | How it is checked | State |
|---|---|---|
| Gate functions (secret scan, AST, release gate) | Pester with synthetic scripts | 25 tests in the project |
| CI entry point | a test starts `Invoke-CiGate.ps1` for real and checks both artifacts | green |
| Examples | tests for the green and the red folder | green |
| PowerShell 7 on Linux | all tests | yes |
| GitHub Actions workflow | stored as `.github/workflows/ci.yml` in the repository, runs in the Actions tab | checked with the first push |
| Azure DevOps | example file only, not executed | open |

## Run it

```powershell
pwsh -NoProfile -File ./code/Invoke-CiGate.ps1 -SourcePath ./code/examples/scripts-green -OutputPath ./out/green
pwsh -NoProfile -File ./code/Invoke-CiGate.ps1 -SourcePath ./code/examples/scripts-red -OutputPath ./out/red
```
