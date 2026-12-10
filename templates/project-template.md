# [Project title]

> Status: [In operation / Reference version / Draft / Completed]  
> Project type: [Professional experience, anonymised / Technical reference implementation / Architecture draft / Study]  
> Period: [MM/YYYY to MM/YYYY or reference version MM/YYYY]  
> Role: [Role]  
> Deutsche Fassung: [README.de.md](README.de.md)

## Starting Point and Goal

Briefly describe the problem and the goal. Do not claim production use that is not evidenced.

## Approach and Architecture

Explain the approach, key decisions and how the parts work together. Add a diagram only if it is safe to share.

```mermaid
flowchart LR
    A[Input] --> B[Processing]
    B --> C[Result]
```

## Timeline and Milestones

| Date | Milestone |
|---|---|
| [MM/YYYY or work step] | [What was produced in this step] |

Describe unevidenced dates as a sequence of work steps. Do not estimate them.

## Result and Lessons Learned

### Result

Describe what is actually present. Do not claim unevidenced results.

### Lessons Learned

- [Lesson 1]
- [Lesson 2]

## Tech Stack

[Technologies, separated by middle dots]

## Representative Code

| File | Contents |
|---|---|
| [`code/Module.psm1`](code/Module.psm1) | [Short description] |
| [`code/tests/Module.Tests.ps1`](code/tests/Module.Tests.ps1) | Pester tests |

```powershell
Import-Module ./code/Module.psm1
# short example that runs with neutral test data
```

## Publication Limits

Not included: tenant URLs, real organisation names, user lists, credentials, internal paths or configuration. Examples use neutral test data.
