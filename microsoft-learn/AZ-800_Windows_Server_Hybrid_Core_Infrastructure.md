# AZ-800: Windows Server Hybrid Core Infrastructure

Status: Retired exam, 30 September 2026. This is now a technical knowledge archive, not an active exam plan.

- [Official AZ-800 study guide and status](https://learn.microsoft.com/de-de/credentials/certifications/resources/study-guides/az-800)
- [Windows Server documentation](https://learn.microsoft.com/de-de/windows-server/)
- [Windows Admin Center](https://learn.microsoft.com/de-de/windows-server/manage/windows-admin-center/overview)

## What the archived exercises cover

The supplied exercise set focuses on AD DS deployment, DNS and DNSSEC, sites and replication, forest/domain trusts, RODC, managed service accounts, password policies, DHCP failover, IPAM, routing/VPN/NPS, storage pools, iSCSI, deduplication, FSRM and disk management.

These are useful Windows Server skills, but some steps and screenshots come from older course environments. Use current Microsoft Learn documentation to validate supported versions, commands and architecture.

## 1. Active Directory Domain Services

- Domain controllers, domains and forests
- AD DS functional levels and supported upgrade paths
- Sites, subnets, replication topology and replication troubleshooting
- Domain/forest trusts and DNS name resolution
- Read-only domain controllers (RODC) and delegated administration
- Group Managed Service Accounts (gMSA) and KDS root-key prerequisites
- Password policy, fine-grained password policies (PSO) and account lockout

Validation: inspect domain/forest functional level, DNS records, replication health, site/subnet mapping and the intended scope of each administrative change.

## 2. DNS and network services

- DNS zones, delegation, conditional forwarding and zone transfers
- DNSSEC signing and validation
- DHCP scopes, reservations, failover and split-scope concepts
- IP Address Management (IPAM)
- Routing, VPN, Network Policy Server (NPS) and RADIUS concepts
- Network ports, name resolution, time and routing dependencies

Troubleshooting order: client configuration, DNS resolution, route and firewall, service binding, authentication/policy, event logs.

## 3. Storage and file services

- Storage Spaces and storage pools
- iSCSI targets/initiators and network separation
- Data deduplication and volume planning
- File Server Resource Manager (FSRM): quotas, file screens and storage reports
- Disk management and resilience
- Share and NTFS permissions, with least privilege

Use synthetic data and disposable VMs. Do not recreate the original training domain or use its account names, domain suffixes, CSVs or tenant details.

## 4. Hybrid management

- Windows Admin Center and supported remote management
- PowerShell administration and remoting
- Azure Arc for supported hybrid management scenarios
- Azure Update Manager, Azure Monitor and policy concepts where relevant
- Secure administrative access and auditability

Use current documentation for supported Windows Server releases and Azure integration. Older course links and scripts are references only.

## Lab sequence based on the archive

1. AD DS baseline: deploy a lab domain. Document DNS, domain/forest levels and domain-controller health.
2. Sites and replication: create lab subnets and sites. Verify replication and name resolution.
3. Trusts and RODC: model the use case and security boundary before implementing in an isolated lab.
4. gMSA and password policy: document prerequisites, permissions, service identity and validation.
5. DNS/DNSSEC: configure a lab zone and validate resolution and DNSSEC behavior.
6. DHCP/IPAM/networking: test scope assignment, failover, routes and VPN/NPS dependencies.
7. Storage: create a disposable storage pool/iSCSI lab and verify access boundaries.
8. File services: configure a test quota, file screen and deduplication policy. Record measured results.
9. Hybrid management: compare local administration with Windows Admin Center and Azure Arc for a defined scenario.

## Safe PowerShell practice

Use a lab-specific search base and export only synthetic data. Example command shape for an isolated lab:

    Get-ADComputer -Filter * -SearchBase "OU=Lab,DC=example,DC=invalid" |
        Select-Object Name, Enabled, DistinguishedName

Replace the example search base with the OU in your own isolated lab. Never copy course-domain strings such as wbstraining.internal into production automation.

## Completion checklist

- [ ] Explain AD DS, DNS, sites, replication and trust relationships
- [ ] Diagnose domain join and name-resolution failures
- [ ] Explain DHCP failover, IPAM, routing and VPN/NPS dependencies
- [ ] Configure a lab gMSA and explain its security requirements
- [ ] Explain Storage Spaces, iSCSI, deduplication and FSRM use cases
- [ ] Administer a lab server through supported tools and PowerShell
- [ ] Document current-version compatibility and cleanup

## Official references

- [AZ-800 study guide (archived exam)](https://learn.microsoft.com/de-de/credentials/certifications/resources/study-guides/az-800)
- [AD DS overview](https://learn.microsoft.com/de-de/windows-server/identity/ad-ds/active-directory-domain-services)
- [AD DS functional levels](https://learn.microsoft.com/de-de/windows-server/identity/ad-ds/active-directory-functional-levels)
- [Windows Admin Center](https://learn.microsoft.com/de-de/windows-server/manage/windows-admin-center/overview)
- [Azure Arc](https://learn.microsoft.com/de-de/azure/azure-arc/)
