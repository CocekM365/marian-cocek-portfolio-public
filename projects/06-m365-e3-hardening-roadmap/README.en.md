# Hardening roadmap for Microsoft 365 E3

> Language: English · [Deutsche Fassung](README.de.md)

Checker for a roadmap of security measures on a Microsoft 365 E3 licence baseline, built as a reference implementation in PowerShell 7 with Pester and neutral test data. Every measure carries current state, target, licence, pilot, rollout and control point. A measure without an available licence may only be Idea or Planned.

## Stages

```mermaid
flowchart LR
  I["Idea"]
  P["Planned"]
  PI["Pilot"]
  A["Audit"]
  E["Enforced"]
  R["Rollout"]
  LIC["Licence missing:<br/>Idea or Planned only"]
  I --> P
  P --> PI
  PI --> A
  A --> E
  E --> R
  LIC -.-> P

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class P,PI blue;
  class E,R green;
  class A amber;
  class LIC red;
  class I gray;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## Licence matrix as a working basis

The table is a working basis and no licensing advice. Licence scope and availability change, so check the current Microsoft documentation and your own tenant before every decision (sources below).

| Component | Reference Microsoft 365 E3 | Beyond (E5 or add-on) | Note |
|---|---|---|---|
| Intune | Plan 1 | extensions for E3 and E5 according to a Microsoft announcement | check scope and timing of availability in the tenant |
| Entra ID | P1 with Conditional Access and authentication strengths | P2 with risk-based Conditional Access, ID Protection, PIM | check access reviews per package |
| Defender for Endpoint | Plan 1 | Plan 2 with EDR and hunting | check the package assignment in the licensing documentation |
| Defender for Office 365 | Exchange Online Protection | Plan 1 and 2 | check an inclusion of Plan 1 in E3 according to an announcement against the service description |
| Purview | DLP for Exchange, SharePoint and OneDrive, manual labels, retention, Audit Standard | auto-labeling, endpoint DLP, Audit Premium, Insider Risk | check per function |

## Order and rules

The order first uses what the existing licence contains: identity, devices, mail, hardening, updates, data, overview, then add-ons. New Conditional Access policies run in report-only mode first, attack surface reduction rules in audit first. Without excluded emergency accounts a policy can lock the tenant out. Every measure gets a measurable control point.

`Test-HardeningMeasure` checks licence, stages, pilot group, audit before enforcing and source per measure. `roadmap.example.json` is an invented sample roadmap, `Get-RoadmapReport` builds the report from it. 13 Pester tests, tested under PowerShell 7 on Linux.

## Run it

```powershell
Import-Module ./code/HardeningRoadmap.psm1
Import-HardeningRoadmap -Path ./code/roadmap.example.json |
    Test-HardeningMeasure -AvailableLicenses 'E3' | Where-Object { -not $_.Valid }
```

## Sources

- [Entra licensing P1 and P2](https://learn.microsoft.com/en-us/entra/fundamentals/licensing)
- [What is new in Microsoft Intune](https://learn.microsoft.com/en-us/intune/whats-new/)
- [Defender for Office 365 service description](https://learn.microsoft.com/en-us/office365/servicedescriptions/office-365-advanced-threat-protection-service-description)
- [Authentication strengths](https://learn.microsoft.com/en-us/entra/identity/authentication/concept-authentication-strengths)
- [Emergency access accounts](https://learn.microsoft.com/en-us/entra/identity/role-based-access-control/security-emergency-access)
- [Preset security policies](https://learn.microsoft.com/en-us/defender-office-365/preset-security-policies)
- [Microsoft Secure Score](https://learn.microsoft.com/en-us/defender-xdr/microsoft-secure-score)
