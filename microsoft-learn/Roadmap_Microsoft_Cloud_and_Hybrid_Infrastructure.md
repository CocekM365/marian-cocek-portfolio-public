# Roadmap: Microsoft Cloud, Endpoints & Hybrid Infrastructure

Purpose: combine overlapping learning goals from MD-102, MS-102, AZ-800 and AZ-801 into one coherent technical path. This roadmap is about demonstrable competence, not memorizing question banks.

Reviewed: 12 October 2026  
Status note: AZ-800 and AZ-801 retired on 30 September 2026. Microsoft lists MS-102 retirement on 30 November 2026. MD-102 is the primary active exam track in this plan. Always confirm current status in Microsoft Learn.

## The roadmap at a glance

| Phase | Focus | Source archive contribution | Outcome |
|---|---|---|---|
| 1. Identity and foundations | AD DS, DNS, Entra ID, join models, synchronization, RBAC | AZ-800 AD/DNS/trust labs, MD-102 Entra and identity labs, MS-102 Connect/sync notes | Explain identity flow and diagnose common join/sync failures |
| 2. Device onboarding | Intune enrollment, Autopilot, Apple/Android enrollment, dynamic groups | MD-102 enrollment, Entra join and Autopilot exercises | Build and troubleshoot a repeatable test-device onboarding flow |
| 3. Configuration and apps | Configuration profiles, GPO Analytics, app deployment/detection, app protection | MD-102 profile, kiosk, Wi-Fi, GPO Analytics, app labs, MS-102 Apps lab | Deliver a configuration and application with verifiable status |
| 4. Security and access | MFA, Conditional Access, compliance, Defender, BitLocker, firewall, audit | MD-102 security labs, AZ-801 BitLocker/EFS/firewall/audit labs, MS-102 security themes | Apply layered controls and explain how each control is validated |
| 5. Microsoft 365 operations | Tenant, domains, service health, groups, licensing, mailflow, Purview | MS-102 tenant, groups, mailflow and service-health labs | Perform controlled administration with least privilege and audit evidence |
| 6. Windows Server services | DHCP, IPAM, routing/VPN/NPS, storage, FSRM, iSCSI | AZ-800 network and storage exercises | Operate core services in an isolated lab and document dependencies |
| 7. Resilience and recovery | Clustering, Hyper-V Replica, backup/restore, RPO/RTO, monitoring | AZ-801 cluster, S2D, replication, NLB and monitoring labs | Design and test a recovery plan with measurable outcomes |
| 8. Automation and operations | Graph, PowerShell, reports, proactive remediation, troubleshooting | PowerShell notes and cross-exam operational exercises | Produce a safe, repeatable and documented admin workflow |

## Recommended order and priorities

### Priority A: MD-102 current exam track

Use the current [MD-102 study guide](https://learn.microsoft.com/de-de/credentials/certifications/resources/study-guides/md-102) as the source of truth for exam scope. The reviewed guide organizes skills into preparing infrastructure, managing devices, protecting devices, managing/secure applications, and optimizing endpoint operations.

Work through:
1. Entra device identity and Intune enrollment.
2. Autopilot and ESP.
3. Configuration profiles, filters, compliance and Conditional Access.
4. App deployment, detection, app configuration and app protection.
5. Defender, BitLocker, update management and security baselines.
6. Graph/PowerShell, reports, endpoint analytics and proactive remediation.

### Priority B: MS-102 transition

The official [MS-102 study guide](https://learn.microsoft.com/de-de/credentials/certifications/resources/study-guides/ms-102) covers tenant administration, Entra identity/access, Defender XDR and Purview. If the exam is not scheduled before its announced retirement, keep the knowledge path but do not describe MS-102 as a future exam target after 30 November 2026. Verify current Microsoft guidance for any successor certification rather than assuming a direct replacement.

### Priority C: Windows Server hybrid knowledge archive

AZ-800 and AZ-801 are retired, so treat their overlapping subjects as one infrastructure learning path:
- Core services: AD DS, DNS, DHCP, replication, trusts, gMSA, routing and storage.
- Security and resilience: BitLocker/EFS, firewall, auditing, clustering, replication, backup/restore and monitoring.
- Hybrid operations: Windows Admin Center, PowerShell, Azure Arc and supported Azure management services.

The two archived exam names remain useful as historical labels for the material, but the roadmap outcome is technical competence, not an active AZ-800/AZ-801 exam attempt.

## Suggested portfolio evidence

For each completed phase, publish a short, original case study with:
- Objective and non-production scope
- Architecture or dependency diagram
- Prerequisites and least-privilege roles
- Implementation summary
- Validation evidence using synthetic data
- Troubleshooting notes and root cause
- Security considerations and rollback/cleanup
- Official Microsoft Learn references

Do not publish tenant IDs, user exports, device identifiers, certificates, tokens, production screenshots or licensed course materials.

## Completion gates

- [ ] I can explain the concept without reading the notes.
- [ ] I can configure it in a disposable test environment.
- [ ] I can prove the outcome with logs, status or a test.
- [ ] I can explain common failure modes and how I isolated them.
- [ ] I can identify required roles, licenses and security risks.
- [ ] I have linked the current official documentation and noted any legacy caveats.

## Official starting points

- [MD-102 Skills Measured](https://learn.microsoft.com/de-de/credentials/certifications/resources/study-guides/md-102)
- [MS-102 Skills Measured and retirement notice](https://learn.microsoft.com/de-de/credentials/certifications/resources/study-guides/ms-102)
- [AZ-800 archived exam guide](https://learn.microsoft.com/de-de/credentials/certifications/resources/study-guides/az-800)
- [AZ-801 archived exam guide](https://learn.microsoft.com/de-de/credentials/certifications/resources/study-guides/az-801)
- [Microsoft Intune documentation](https://learn.microsoft.com/de-de/mem/intune/)
- [Windows Server documentation](https://learn.microsoft.com/de-de/windows-server/)
- [Microsoft 365 documentation](https://learn.microsoft.com/de-de/microsoft-365/)
