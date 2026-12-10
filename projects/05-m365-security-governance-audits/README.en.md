# M365 security audit, read-only

> Language: English · [Deutsche Fassung](README.de.md)

Reference implementation of the evaluation logic for a read-only Microsoft 365 audit on an E3 licence baseline. Every check ends as OK, finding or not checkable, and the run status is kept separately. Specific findings and tenant data from operations are not part of this publication. The sample report works with neutral test data, PowerShell 7 and Pester, without access to a tenant.

## Three results per check

An audit must not change anything. The module therefore contains no writing call, and an AST test searches the module for known write patterns. That test only protects against the patterns it knows.

A failed DNS or API query gives not checkable and never turns into OK. The run status only says whether the run finished. A single not checkable item therefore does not turn a finished run into a partial one.

For DKIM the code keeps configuration and publication apart, because DKIM can be active in the service while the public key is missing from DNS. It checks the selector CNAME first and reads the key at its target.

E3 is the yardstick. Functions from E5 are listed as not licensed and not as a gap.

```mermaid
flowchart LR
  SRC["Sources, read only<br/>DNS, Graph, Exchange Online"]
  COL["Collectors<br/>not in the repository,<br/>data is injected"]
  MAIL["Mail<br/>SPF, DMARC, DKIM"]
  IDN["Identity<br/>Conditional Access"]
  Q{"Source answer<br/>complete?"}
  OK["OK or finding<br/>with severity"]
  NC["Not checkable<br/>never counts as OK"]
  SUM["Summary<br/>run status separate<br/>from the evaluation"]
  REP["Report"]
  SRC --> COL
  COL --> MAIL
  COL --> IDN
  MAIL --> Q
  IDN --> Q
  Q -->|yes| OK
  Q -->|no| NC
  OK --> SUM
  NC --> SUM
  SUM --> REP

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class MAIL,IDN blue;
  class OK green;
  class Q amber;
  class NC red;
  class SUM,REP violet;
  class SRC,COL gray;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## SPF per RFC 7208

The limit of 10 DNS queries counts the mechanisms include, a, mx, ptr and exists and the modifier redirect (section 4.6.4). a and mx count one lookup each, also with a prefix length such as a/24. With a resolver the module follows include and redirect recursively and detects cycles. The second limit of the RFC, at most two void lookups (queries without a result), is not implemented. A record that exceeds that limit can still be rated OK here.

## What the module checks and what it does not

| Area | Implemented in the module | Deliberately not implemented |
|---|---|---|
| SPF | DNS lookup count per RFC 7208, recursive resolution of include and redirect, multiple SPF records | void lookup limit, macro expansion, checks of individual MX targets |
| DMARC | version, policy (p) and a valid rua address with mailto | sp, pct, adkim, aspf, ruf and authorisation of external report recipients |
| DKIM | service configuration and DNS publication separate, CNAME per selector | telling a missing record from a resolver error in the example call |
| Conditional Access | block legacy authentication, MFA for all users, emergency accounts excluded, report-only counted separately | see the table on identity types |
| Defender, SharePoint, Purview, Secure Score | design only (diagram) | no code |
| Collectors for Graph, Exchange Online and DNS | not in the repository, resolver and data are injected | run against a real tenant |

Conditional Access by identity type:

| Identity type | What the module checks | Limit |
|---|---|---|
| Users | condition "All users" with all cloud apps, exclusions by user ID | an exclusion by group or role counts as a deviation, group membership is not resolved |
| Administrator roles | not evaluated separately | no check for phishing-resistant sign-in for roles |
| Guests and external users | only as far as they fall under "All users" | the guest condition is not read |
| Service principals | not evaluated | policies for workload identities are missing |
| Emergency accounts | exclusion in every enforced policy that applies to them | policies scoped by group or role give not checkable |

Further limits of the Conditional Access check: the legacy block check looks at client types and the block, not at the scope of the policy. An authentication strength counts as MFA without rating the strength itself. Report-only policies appear as a check of their own and never count as enforced.

## Trade-offs

| Decision | Reason | Consequence |
|---|---|---|
| Read-only permissions for the app registration | An audit must not change anything | Each source needs its own read permission, for example Policy.Read.All for Conditional Access policies according to the Graph documentation. Check against the current documentation before use |
| The resolver is injected | The tests run offline | The caller has to tell resolver errors from missing records |
| Recursive SPF resolution | The lookup count matches the real load | More DNS queries, plus protection against cycles and deep nesting |
| Exclusions by group count as a deviation | Nothing can be assured without resolved members | More findings that a person reviews |

## Sample report

`pwsh -NoProfile -File ./code/examples/Invoke-SampleAudit.ps1` produces the report without network access. The detail texts come unchanged from the module.

| Ziel | Bereich | Prüfpunkt | Status | Schweregrad | Detail |
|---|---|---|---|---|---|
| contoso.com | Mail | SPF | OK | Info | 1 DNS lookup in total |
| contoso.com | Mail | DMARC | Finding | Low | p=quarantine, next step reject after sender inventory |
| contoso.com | Mail | DKIM configuration | OK | Info | Signing enabled in the service |
| contoso.com | Mail | DKIM DNS | OK | Info | 1 of 2 selectors published |
| fabrikam.com | Mail | SPF | NotCheckable | Info | DNS lookup failed for fabrikam.com |
| fabrikam.com | Mail | DMARC | NotCheckable | Info | DNS lookup failed |
| fabrikam.com | Mail | DKIM configuration | NotCheckable | Info | Service configuration not reported |
| fabrikam.com | Mail | DKIM DNS | NotCheckable | Info | No selector could be resolved |
| Sample-Tenant | Identity | Block legacy authentication | OK | Info |  |
| Sample-Tenant | Identity | MFA for all users | Finding | Medium | Enforced MFA policy for All users has exclusions beyond the emergency accounts or does not cover all cloud apps |
| Sample-Tenant | Identity | Emergency access excluded | OK | Info |  |

## Tests

| Layer | How it is checked | Status |
|---|---|---|
| Evaluation logic for SPF, DMARC, DKIM, Conditional Access and summary | Pester with a replaced resolver and sample policies | 30 tests in the project |
| Read-only behaviour | AST test for known write patterns | green, covers only those patterns |
| Sample report | a test runs the example and checks OK, finding and not checkable | green |
| PowerShell 7 on Linux | all tests | green |
| Windows PowerShell 5.1 | not intended, the module requires PowerShell 7 | not applicable |
| Tenant and real DNS | not part of this repository | not tested |

## Run it

```powershell
Import-Module ./code/M365ReadOnlyAudit.psm1
Test-SpfRecord -Record 'v=spf1 include:spf.protection.outlook.com -all'
Invoke-Pester ./code/tests -Output Detailed
```

Without a resolver `Test-SpfRecord` counts only the terms of the record itself. With `-ResolveTxt` it follows include and redirect.
