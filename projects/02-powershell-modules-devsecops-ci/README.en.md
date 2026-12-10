# DevSecOps CI for PowerShell scripts

> Language: English · [Deutsche Fassung](README.de.md)

Technical implementation of a release gate for a PowerShell script collection. In operation, a CI of this kind is in use for scripts that call Microsoft Graph, without a deployment stage. This folder shows the gate as a reference implementation with neutral sample scripts. Tools: PowerShell 7, Pester, PSScriptAnalyzer and GitHub Actions.

## How a script gets released

Every change to the scripts runs through Pester, PSScriptAnalyzer and a secret scan. In parallel, a static gate searches the syntax tree for Graph write calls. If it finds one, the run stays red as long as the script is not individually on the allowlist. The release artifact is created only when the gate is green.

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

## Rules in the gate

Scripts that write are blocked until a review approves them individually. That is why the allowlist in the example is empty. If a Graph call cannot be classified as read with certainty, the gate treats it as a write.

A run without tests counts as red. A missing PSScriptAnalyzer also keeps the gate red. The search works on the AST instead of the text, so a write command in a comment or a string triggers nothing.

CI-Diagnostics describes the run, CI-Approved holds only the approved scripts. An old CI-Approved is removed before every run, so no stale artifact is left after a red run.

Before a writing script goes on the allowlist, it needs a named owner, functional tests for the normal case, the error case and an empty list, minimal Graph permissions, a non-interactive sign-in, `SupportsShouldProcess` with `-WhatIf`, a way back and a second review.

## Trade-offs

| Decision | Reason | Consequence |
|---|---|---|
| Pipeline without write permissions on targets | The CI should check and not change | Running the scripts happens outside the pipeline |
| Allowlist per path | A single review is traceable | Changes to an approved script need a process that reviews them again |
| Hosted runner in the workflow, self-hosted in the Azure example | The workflow runs without own infrastructure | A self-hosted agent needs its own service identity and must not receive production secrets for unreviewed changes |
| Conservative detection | A false alarm is easier to resolve than a missed write call | More manual approvals |

## What the gate does not do

The gate is a quality barrier against known patterns and not a runtime control. It does not stop anyone from running a script outside the pipeline.

It detects Graph commands other than `Get-Mg*` and pure session commands, and `Invoke-MgGraphRequest` with a method other than GET or with a method that cannot be resolved. According to the tests, it does not detect direct REST calls without the Graph module, calls through reflection or scripts that load more code.

The allowlist binds to the path and not to the content. An approved script therefore stays approved after a change. A hash in the allowlist would be the next step and is not implemented.

## Green and red example

`code/examples/scripts-green` holds `Get-SampleUserReport.ps1` with a read call. `code/examples/scripts-red` holds `New-SampleUser.ps1` with a write call.

```text
Gate green: CI-Approved published.

Gate red: CI-Approved NOT published.
  - Graph write script not individually approved: New-SampleUser.ps1
```

The red run still writes `CI-Diagnostics/gate-result.json` with the reasons, and `CI-Approved` is not created.

## Tests

| Layer | How it is checked | Status |
|---|---|---|
| Gate functions (secret scan, AST, release gate) | Pester with sample scripts | 25 tests in the project |
| CI entry point | a test starts `Invoke-CiGate.ps1` for real and checks both artifacts | green |
| Examples | tests for the green and the red folder | green |
| PowerShell 7 on Linux | all tests | green |
| GitHub Actions workflow | `.github/workflows/ci.yml` in the repository | runs on every push, status in the badge on the start page |
| Azure DevOps | example file only in this repository | not executed |

## Running it

```powershell
pwsh -NoProfile -File ./code/Invoke-CiGate.ps1 -SourcePath ./code/examples/scripts-green -OutputPath ./out/green
pwsh -NoProfile -File ./code/Invoke-CiGate.ps1 -SourcePath ./code/examples/scripts-red -OutputPath ./out/red
```
