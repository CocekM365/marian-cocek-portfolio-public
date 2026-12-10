# Document libraries and approval process

> Language: English · [Deutsche Fassung](README.de.md)

Reference implementation of a state machine for document approvals with required metadata, a four-eyes rule and an audit entry for every transition, built in PowerShell 7 with Pester and neutral test data.

## States

```mermaid
flowchart LR
  DR["Draft"]
  IR["InReview"]
  AP["Approved"]
  PU["Published"]
  RJ["Rejected"]
  AR["Archived"]
  DR -->|Submit| IR
  IR -->|Approve| AP
  IR -->|Reject| RJ
  RJ -->|Rework| DR
  AP -->|Publish| PU
  PU -->|Revise| DR
  PU -->|Archive| AR

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class DR,RJ amber;
  class IR blue;
  class AP,PU green;
  class AR gray;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## Rules in the code

- Required metadata must be filled before Submit.
- The approver is neither the author nor the last editor, ignoring case, and is on the list of approvers. Without that list the code approves nothing.
- A rejection needs a comment.
- Every transition produces an audit entry with person, time, state before and after, version and comment. The caller stores it.
- `Get-ReviewDue` lists published documents with an expired or unreadable review date.

## Limits

The code decides transitions only. Who supplies the identity of the caller and stores the result stays the caller's business. Anyone who may write to the library outside the code bypasses the logic. Permission groups for editors, approvers and readers and the platform features (content approval, versioning) help against that, not this module. 12 Pester tests under PowerShell 7 on Linux.

```powershell
Import-Module ./code/DocumentApproval.psm1
$doc = [pscustomobject]@{
    Id = 'DOC-001'; Title = 'Sample procedure'; DocumentType = 'Procedure'; Owner = 'owner@contoso.com'
    ReviewDate = '2027-06-30'; Author = 'author@contoso.com'; LastEditor = 'author@contoso.com'
    State = 'Draft'; MajorVersion = 0; MinorVersion = 3
}
$r = Invoke-ApprovalAction -Document $doc -Action Submit -Actor 'author@contoso.com'
$r.Document.State
```
