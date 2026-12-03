# MD-102: Endpoint Administrator

Track: Current certification preparation  
Official study guide: [MD-102 Skills Measured](https://learn.microsoft.com/de-de/credentials/certifications/resources/study-guides/md-102)  
Course information: [MD-102T00](https://learn.microsoft.com/de-de/training/courses/md-102t00)  
Documentation: [Microsoft Intune](https://learn.microsoft.com/de-de/mem/intune/), [Windows Autopilot](https://learn.microsoft.com/de-de/autopilot/)

Objective baseline: On 12 October 2026, the Microsoft Learn guide identified the skills measured from 24 July 2026. Re-check the live guide before the exam. Microsoft updates objectives and localized versions may lag behind English.

## Current exam-domain map

| Domain | Weight in the guide reviewed | Study focus |
|---|---:|---|
| Prepare infrastructure for devices | 20 to 25% | Entra join/registration, Intune enrollment, identity, compliance and roles |
| Manage and maintain devices | 25 to 30% | Autopilot, Windows servicing, profiles, remote actions and Intune Suite |
| Protect devices | 15 to 20% | Endpoint security, Defender for Endpoint, BitLocker and updates |
| Manage and secure applications | 15 to 20% | App deployment, app configuration and app protection |
| Optimize endpoint operations with automation, monitoring and reporting | 10 to 15% | Graph, PowerShell, reports, endpoint analytics and proactive remediations |

## 1. Prepare infrastructure for devices

### Identity and join models

- Microsoft Entra registered: commonly used for BYOD scenarios where the device is associated with a work identity without the same ownership/join model as a corporate Entra-joined device.
- Microsoft Entra joined: cloud-first organizational device identity.
- Microsoft Entra hybrid joined: device identity is joined to on-premises AD DS and represented in Entra ID.

Choose based on ownership, application dependencies, network requirements, user experience and management goals-not only on the availability of a setting.

### Enrollment and Apple/Android integration

Study automatic Windows enrollment, enrollment restrictions, platform-specific enrollment and troubleshooting. For Apple corporate enrollment, understand Apple Business Manager, MDM server assignment, APNs, Apps and Books/VPP tokens, enrollment profiles and Intune assignments. For Android, distinguish fully managed, dedicated, corporate-owned work profile and personally owned work profile scenarios.

Lab evidence: join type, enrollment status, assigned profile, policy assignment, device check-in and the first relevant error. Exclude personal identifiers and production screenshots.

### Identity, compliance and access

- Intune RBAC, scope tags and delegated administration
- Compliance policies across supported platforms
- Conditional Access requiring a compliant device
- Windows Hello for Business, Windows LAPS and local group membership
- Multi-admin approval where supported and appropriate

Key distinction: a configuration profile sets a device setting. A compliance policy evaluates a requirement. Conditional Access makes an access decision using identity and device signals. Successful assignment does not prove the setting was applied.

## 2. Manage and maintain devices

### Windows Autopilot and provisioning

Study Autopilot profiles and deployment modes (user-driven, pre-provisioning and self-deploying), device naming, Enrollment Status Page (ESP), Windows 11 upgrades and recovery. Understand how device registration, group membership, profile assignment, network access, identity, enrollment and app/policy delivery depend on one another.

Troubleshooting sequence: confirm hardware registration and profile assignment, validate Entra group membership and filters, inspect network/proxy and identity prerequisites, review the ESP phase, examine enrollment, policy and app status, isolate the first failing dependency.

### Configuration and device actions

- Windows, macOS, iOS/iPadOS, Android and specialized-device configuration profiles
- Settings Catalog, imported ADMX and Group Policy Analytics
- Assignment filters and enrollment-time grouping
- Sync, restart, retire, wipe/reset and bulk actions, including their different effects
- Device diagnostics, logs, KQL-based device queries and BitLocker/LAPS key rotation

Use destructive remote actions only on test devices or with explicit authorization and a documented recovery plan.

### Intune Suite capabilities

Know the intended use and licensing dependencies of Endpoint Privilege Management, Enterprise App Management, Remote Help, Cloud PKI, Microsoft Tunnel for MAM and Advanced Analytics. Verify availability and licensing against current documentation before recommending a design.

## 3. Protect devices

- Antivirus, firewall, attack-surface reduction and security baselines
- Defender for Endpoint onboarding, EDR policy and incident investigation
- BitLocker configuration, recovery-key handling and encryption compliance
- App Control for Business
- Windows, iOS/iPadOS, macOS and Android update management
- Windows Autopatch, hotpatch and Delivery Optimization where applicable

Design rule: define the security objective, apply a supported policy to a pilot group, verify effective settings and reporting, then expand in controlled rings.

## 4. Manage and secure applications

- Win32, Microsoft Store, line-of-business and Microsoft 365 Apps deployment
- Requirements, dependencies, supersedence and detection rules
- App assignment intent and installation context
- App configuration and app protection policies
- Conditional Access for app access
- Apple Apps and Books and Google Play distribution
- Troubleshooting installation and detection failures

App troubleshooting checklist: assignment, inclusion/exclusion groups and filters, license and platform prerequisites, installer context and return code, detection rule, dependency/supersedence, device logs and Intune status.

## 5. Optimize operations with automation and reporting

- Microsoft Graph and PowerShell for repeatable administration
- Endpoint analytics, device health and application reliability
- Reports, workbooks, dashboards, exports and operational baselines
- Proactive remediations: detection, remediation, assignment, execution context and reporting
- Intune service health, Message Center and alerts for compliance, enrollment and configuration changes
- Security Copilot and Intune agents: validate recommendations and retain human oversight

Use least-privilege Graph permissions, document each script's purpose, keep secrets out of source control, and test against a small device group before fleet-wide assignment.

## Lab roadmap derived from my exercise archive

The archive covers identity synchronization, Entra join/registration, Intune enrollment, configuration profiles, kiosk, iOS/iPadOS Wi-Fi, Group Policy Analytics, device monitoring, app deployment, app protection, MFA, SSPR, compliance, Defender configuration, BitLocker and Autopilot.

Recommended updated sequence:

1. Identity foundation: use synthetic test identities. Understand Entra join versus registration and hybrid join.
2. Enrollment: configure a test enrollment flow and validate device identity and enrollment records.
3. Configuration: deploy one reversible profile. Confirm assignment, effective state and conflict reporting.
4. Applications: deploy a harmless test app. Verify detection and troubleshoot a deliberately incorrect detection rule.
5. Identity protection: compare MFA, SSPR, compliance and Conditional Access responsibilities in a test tenant.
6. Endpoint security: pilot Defender and BitLocker policies. Verify device state and recovery process.
7. Autopilot: validate profile assignment, ESP, app delivery and reset/redeployment in a disposable VM or test device.
8. Operations: export a report with Microsoft Graph, remove sensitive fields, and document errors and remediation.

### Legacy material warning

The archive contains an MDT-based Windows deployment lab. Treat MDT instructions as legacy course material, not the default modern endpoint deployment design. For current Windows client provisioning, prioritize current Autopilot and Intune documentation. Verify support status before investing in older deployment components.

## Completion checklist

- [ ] Explain Entra registration, Entra join and hybrid join
- [ ] Configure and troubleshoot a test Intune enrollment
- [ ] Explain Autopilot profiles, deployment modes and ESP
- [ ] Distinguish configuration, compliance and Conditional Access
- [ ] Deploy and troubleshoot apps using detection and assignment evidence
- [ ] Configure endpoint security and validate device state
- [ ] Explain update rings and platform-specific update management
- [ ] Use Graph/PowerShell with least privilege and safe output handling
- [ ] Interpret Intune reporting, endpoint analytics and proactive remediation results

## Official references

- [MD-102 study guide](https://learn.microsoft.com/de-de/credentials/certifications/resources/study-guides/md-102)
- [Intune documentation](https://learn.microsoft.com/de-de/mem/intune/)
- [What's new in Intune](https://learn.microsoft.com/de-de/intune/whats-new/)
- [Windows Autopilot](https://learn.microsoft.com/de-de/autopilot/)
- [Microsoft Graph](https://learn.microsoft.com/de-de/graph/)
- [Microsoft Defender for Endpoint](https://learn.microsoft.com/de-de/defender-endpoint/)
