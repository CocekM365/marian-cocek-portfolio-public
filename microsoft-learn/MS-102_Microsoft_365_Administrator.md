# MS-102: Microsoft 365 Administrator

Track: Transitioning exam. Technical knowledge remains useful  
Official study guide: [MS-102 Skills Measured](https://learn.microsoft.com/de-de/credentials/certifications/resources/study-guides/ms-102)  
Exam information: [Exam MS-102](https://learn.microsoft.com/de-de/credentials/certifications/exams/ms-102)

 > Retirement notice: Microsoft’s English exam page lists 30 November 2026, while the localized study guide has shown different retirement wording. Verify the current exam booking page and current localized notice before booking. This repository retains the technical topics as a Microsoft 365 administration learning track after the exam retires.

Objective baseline: Microsoft Learn's guide reviewed here measures skills from 28 April 2026.

## Current exam-domain map

| Domain | Weight | Main topics |
|---|---:|---|
| Deploy and manage a Microsoft 365 tenant | 25 to 30% | Tenant, domains, service health, users, groups, licensing and roles |
| Implement and manage identity and access with Microsoft Entra | 25 to 30% | Hybrid identity, authentication, secure access, Conditional Access and PIM |
| Manage security and threats using Microsoft Defender XDR | 30 to 35% | Defender XDR, alerts, incidents, endpoint protection and response |
| Manage compliance using Microsoft Purview | 10 to 15% | Information protection, retention, audit and DLP |

## 1. Tenant administration

- Tenant setup, verified domains and organizational settings
- Microsoft 365 service health, Message Center and service notifications
- Network connectivity insights, usage/adoption and update administration
- Users, external users, contacts, Microsoft 365 groups and shared mailboxes
- Direct and group-based licensing
- Bulk administration using Microsoft Graph PowerShell and Microsoft Entra PowerShell
- Microsoft 365, Entra, Defender and Purview roles. Administrative units and PIM

Before changing a tenant-wide setting, identify scope, required role, affected users, audit trail and rollback option.

## 2. Identity and access

- Microsoft Entra Connect Sync and Cloud Sync concepts
- Source of authority, synchronization scope, duplicate attributes and sync errors
- Authentication methods, MFA, password reset and secure access
- Conditional Access policies and report-only evaluation
- Privileged Identity Management and just-in-time role activation
- Hybrid identity dependencies such as AD DS, DNS, network connectivity and time

Troubleshooting sequence: establish whether the identity is cloud-only or synchronized, inspect source object and scope, check connector/sync health, review attribute conflicts and sign-in logs, validate the intended access policy.

Do not reuse the archive's WBS tenant, example usernames or imported CSV records. Build new synthetic test data for practice.

## 3. Microsoft Defender XDR

- Relationship between Defender XDR and its security workloads
- Alerts, incidents, evidence, investigation and response
- Defender for Endpoint onboarding, device risk and endpoint response
- Security reports, exposure and secure-score signals
- Role permissions and separation of duties
- Correlating identity, endpoint, email and collaboration signals
- Documenting containment, recovery and lessons learned

Incident workflow: validate the alert, establish scope and affected entities, investigate evidence, choose proportionate containment, remediate the cause, verify recovery, record the timeline and lessons.

## 4. Microsoft Purview and compliance

- Sensitivity labels and information classification
- Data Loss Prevention (DLP) policies and policy tips
- Retention policies/labels and records-management concepts
- Audit and compliance investigation
- Role groups and delegated compliance administration
- Balancing data protection, usability, legal requirements and evidence preservation

## Lab roadmap derived from my archive

The archive covers tenant basics, groups, user administration, mail-flow troubleshooting, service health, Microsoft 365 Apps deployment, identity synchronization and TLS notes.

Updated practice sequence:

1. Tenant and access baseline: document domains, roles, licenses and service health in a test tenant.
2. Users and groups: create synthetic users/groups and validate role, license and group-based access behavior.
3. Service operations: inspect service health and construct a troubleshooting record for a simulated mail-flow issue.
4. Hybrid identity: map synchronization from AD DS to Entra ID, identify common attribute/scope failures, and document how to validate synchronization.
5. Defender XDR: use an authorized demonstration or test alert to practice investigation and incident documentation.
6. Purview: design a non-disruptive label or DLP test and record intended outcome, scope and limitations.

### Legacy notes

- Older course references may use Azure AD naming. Use Microsoft Entra ID in new documentation while recognizing historical terminology.
- The TLS 1.2 registry note in the archive is environment-specific and should not be applied as a blanket script. Validate supported .NET/Windows defaults and application requirements before changing cryptographic settings.
- Do not publish the supplied Users.txt, CSV data, sample tenant records, course slides or branded PDFs.

## Completion checklist

- [ ] Explain tenant administration, domains, service health and licensing
- [ ] Choose least-privilege roles and explain administrative units/PIM
- [ ] Diagnose identity synchronization and sign-in problems
- [ ] Explain MFA, Conditional Access and secure access
- [ ] Investigate a Defender XDR incident and document response
- [ ] Explain Purview labels, DLP, retention and audit
- [ ] Use Microsoft Graph PowerShell safely for repeatable administration

## Official references

- [MS-102 study guide](https://learn.microsoft.com/de-de/credentials/certifications/resources/study-guides/ms-102)
- [Microsoft 365 documentation](https://learn.microsoft.com/de-de/microsoft-365/)
- [Microsoft Entra](https://learn.microsoft.com/de-de/entra/)
- [Microsoft Defender XDR](https://learn.microsoft.com/de-de/defender-xdr/)
- [Microsoft Purview](https://learn.microsoft.com/de-de/purview/)
