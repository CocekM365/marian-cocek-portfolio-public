# Lab catalogue: modernized from my study exercises

This catalogue records the practical themes found in the four private study archives. It does not reproduce the original exercise sheets. Use current Microsoft Learn documentation for live instructions, because the source material includes older course versions and training-specific tenant details.

## MD-102: Endpoint management

| Lab theme found in archive | Updated learning outcome | Current guidance |
|---|---|---|
| Identity management in Entra ID | Create synthetic test identities and understand roles, authentication and tenant boundaries | [Microsoft Entra](https://learn.microsoft.com/de-de/entra/) |
| Entra Connect identity synchronization | Explain source of authority, sync scope, duplicate attributes and validation | [Hybrid identity](https://learn.microsoft.com/de-de/entra/identity/hybrid/) |
| Entra join and device registration | Compare registered, Entra-joined and hybrid-joined device models | [Device identity](https://learn.microsoft.com/de-de/entra/identity/devices/) |
| Intune enrollment and enrollment restrictions | Configure a supported test enrollment path and troubleshoot the first failure | [Intune enrollment](https://learn.microsoft.com/de-de/mem/intune/enrollment/) |
| Configuration profiles and kiosk | Deploy a reversible profile and validate effective settings and conflicts | [Device configuration](https://learn.microsoft.com/de-de/mem/intune/configuration/) |
| iOS/iPadOS Wi-Fi profile | Understand platform-specific payloads, certificates and assignment scope | [Apple enrollment](https://learn.microsoft.com/de-de/mem/intune/enrollment/device-enrollment-program-enroll-ios) |
| Group Policy Analytics | Inventory legacy GPO settings and map supported settings to Intune | [Group Policy Analytics](https://learn.microsoft.com/de-de/mem/intune/configuration/group-policy-analytics) |
| Device and user activity monitoring | Read device status, audit logs and sign-in evidence without exporting personal data | [Intune reports](https://learn.microsoft.com/de-de/mem/intune/fundamentals/reports) |
| Cloud app deployment | Deploy a harmless test app and validate assignment, requirements and detection | [Win32 app management](https://learn.microsoft.com/de-de/mem/intune/apps/apps-win32-app-management) |
| App protection for mobile devices | Test data-protection behavior for managed and unmanaged apps/devices | [App protection policies](https://learn.microsoft.com/de-de/mem/intune/apps/app-protection-policy) |
| MFA, SSPR and device compliance | Explain how identity controls, compliance and Conditional Access work together | [Conditional Access](https://learn.microsoft.com/de-de/entra/identity/conditional-access/) |
| Endpoint security and BitLocker | Pilot a security policy and verify actual device state and recovery process | [Endpoint security](https://learn.microsoft.com/de-de/mem/intune/protect/endpoint-security) |
| Windows Autopilot and reset | Validate profile assignment, ESP, app delivery and recovery on a test device | [Windows Autopilot](https://learn.microsoft.com/de-de/autopilot/) |
| MDT Windows deployment | Recognize the historical workflow, compare it with current Autopilot/Intune options before using it | [Windows deployment](https://learn.microsoft.com/de-de/windows/deployment/) |

## MS-102: Microsoft 365 administration

| Lab theme found in archive | Updated learning outcome | Current guidance |
|---|---|---|
| Tenant basics and groups | Manage synthetic users, groups, shared mailboxes and role scope | [Microsoft 365 admin](https://learn.microsoft.com/de-de/microsoft-365/admin/) |
| Group creation and bulk users | Use supported admin interfaces or Graph PowerShell with least privilege | [Microsoft Graph PowerShell](https://learn.microsoft.com/de-de/powershell/microsoftgraph/) |
| Mail-flow troubleshooting | Separate service health, message trace, recipient configuration and transport policy | [Exchange Online mail flow](https://learn.microsoft.com/de-de/exchange/mail-flow/mail-flow) |
| Service health | Check service incidents, advisories and tenant notifications before local troubleshooting | [Service health](https://learn.microsoft.com/de-de/microsoft-365/enterprise/view-service-health) |
| Microsoft 365 Apps deployment | Understand deployment choices and verify installation/update state | [Microsoft 365 Apps admin center](https://learn.microsoft.com/de-de/microsoft-365-apps/admin-center/overview) |
| AD DS to Entra synchronization | Trace identity lifecycle, sync scope, attribute conflicts and sign-in logs | [Hybrid identity](https://learn.microsoft.com/de-de/entra/identity/hybrid/) |
| TLS 1.2 reference note | Treat registry settings as application-specific, verify supported defaults before changes | [Windows TLS guidance](https://learn.microsoft.com/de-de/windows-server/security/tls/tls-registry-settings) |

The archive includes example users and tenant-specific CSV/TXT files. Do not upload these files or reuse their identities/domains. Recreate only the minimum required synthetic data in a disposable tenant.

## AZ-800: Windows Server core services

| Lab theme found in archive | Updated learning outcome | Current guidance |
|---|---|---|
| AD DS installation and domain controller promotion | Build a disposable lab domain and validate DNS and directory health | [AD DS](https://learn.microsoft.com/de-de/windows-server/identity/ad-ds/active-directory-domain-services) |
| Sites, replication and trusts | Explain topology, subnet mapping, replication health and trust boundaries | [AD DS replication](https://learn.microsoft.com/de-de/windows-server/identity/ad-ds/get-started/replication/active-directory-replication-concepts) |
| RODC and gMSA | Understand delegated access, service identity and prerequisites | [Group Managed Service Accounts](https://learn.microsoft.com/de-de/windows-server/identity/ad-ds/manage/group-managed-service-accounts/group-managed-service-accounts-overview) |
| Password policies and PSO | Model password policy scope and precedence in a lab | [Password policy](https://learn.microsoft.com/de-de/windows-server/identity/ad-ds/manage/understand-default-user-accounts) |
| DNS zones and DNSSEC | Configure a lab zone and validate resolution and DNSSEC behavior | [DNS on Windows Server](https://learn.microsoft.com/de-de/windows-server/networking/dns/dns-top) |
| DHCP failover and IPAM | Validate leases, failover state and address-management visibility | [DHCP](https://learn.microsoft.com/de-de/windows-server/networking/technologies/dhcp/dhcp-top) |
| Routing, VPN and NPS | Map routing, firewall, authentication and policy dependencies | [Remote Access](https://learn.microsoft.com/de-de/windows-server/remote/remote-access/) |
| Storage pools and iSCSI | Build a disposable storage lab and verify network and access boundaries | [Storage Spaces](https://learn.microsoft.com/de-de/windows-server/storage/storage-spaces/overview) |
| Deduplication and FSRM | Measure storage impact and test quotas/file screens with synthetic files | [Data deduplication](https://learn.microsoft.com/de-de/windows-server/storage/data-deduplication/overview) |

## AZ-801: Security, high availability and recovery

| Lab theme found in archive | Updated learning outcome | Current guidance |
|---|---|---|
| BitLocker and EFS | Compare encryption use cases and verify recovery in a disposable VM | [BitLocker](https://learn.microsoft.com/de-de/windows/security/operating-system-security/data-protection/bitlocker/) |
| Firewall connection security | Test narrowly scoped rules and prove expected and denied traffic | [Windows Firewall](https://learn.microsoft.com/de-de/windows/security/operating-system-security/network-security/windows-firewall/) |
| WSUS | Treat as a legacy exercise and verify current product lifecycle and update-management options | [Windows Server update guidance](https://learn.microsoft.com/de-de/windows-server/administration/windows-server-update-services/) |
| Failover clustering and file services | Understand quorum, cluster validation, storage/network prerequisites and failure handling | [Failover Clustering](https://learn.microsoft.com/de-de/windows-server/failover-clustering/failover-clustering-overview) |
| Storage Spaces Direct | Verify hardware and support requirements before planning a lab or design | [Storage Spaces Direct](https://learn.microsoft.com/de-de/windows-server/storage/storage-spaces/storage-spaces-direct-overview) |
| Hyper-V Replica | Explain replication intervals, recovery points and planned/unplanned failover | [Hyper-V Replica](https://learn.microsoft.com/de-de/windows-server/virtualization/hyper-v/replication) |
| Network Load Balancing | Review the legacy lab against current platform requirements and alternatives | [Windows Server networking](https://learn.microsoft.com/de-de/windows-server/networking/) |
| Performance monitoring and auditing | Establish a baseline, generate controlled events and document evidence | [Performance monitoring](https://learn.microsoft.com/de-de/windows-server/administration/performance-tuning/) |
| Migration and recovery | Inventory dependencies, define RPO/RTO, test restore and document rollback | [Azure Migrate](https://learn.microsoft.com/de-de/azure/migrate/) |

## Standard lab record template

For each lab, document:

1. Objective: what behavior or concept is being tested?
2. Scope: which disposable VMs, test tenant and synthetic identities are used?
3. Prerequisites: roles, licenses, network and supported versions.
4. Plan: key configuration decisions and expected result.
5. Validation: what status, log, query or test proves the outcome?
6. Troubleshooting: symptom, hypothesis, evidence, root cause and fix.
7. Security: permissions, data exposure, recovery and rollback.
8. Cleanup: remove temporary assignments, users, resources and test data.
9. References: current Microsoft Learn pages and the date checked.

## Publication boundary

This catalogue is a new summary of subject areas, not a copy of the source exercise sheets. Training provider logos, branded PDFs, PowerPoint decks, sample tenant files, CSV exports and user lists are deliberately not included in the portfolio.
