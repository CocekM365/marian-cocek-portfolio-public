# AZ-801: Windows Server Hybrid Advanced Services

Status: Retired exam, 30 September 2026. Retain these topics as a Windows Server security and resilience reference, not as an active exam plan.

- [Official AZ-801 study guide and status](https://learn.microsoft.com/de-de/credentials/certifications/resources/study-guides/az-801)
- [Windows Server security](https://learn.microsoft.com/de-de/windows-server/security/)
- [Failover Clustering](https://learn.microsoft.com/de-de/windows-server/failover-clustering/failover-clustering-overview)

## What the archived exercises cover

The supplied exercises focus on BitLocker and EFS, Windows Server Update Services (WSUS), Windows Defender Firewall connection-security rules, failover clusters, Storage Spaces Direct, Hyper-V Replica, Network Load Balancing (NLB), performance monitoring, audit policies and access auditing. Supporting notes also reference migration and Azure services.

The material is a historical course archive. Validate current product lifecycle, supported operating-system versions, and Microsoft recommendations before using any procedure.

## 1. Server and data protection

- BitLocker, recovery keys and TPM-related considerations
- EFS and recovery planning
- Windows Defender Firewall rules and connection security
- Audit policy, file-system access auditing and directory-service auditing
- Secure update management and validation of update compliance
- Privileged access, least privilege and hardened server configuration

Encryption is only one layer. Document recovery-key custody, access control, monitoring and tested recovery procedures.

### WSUS and update-management caveat

The archive contains a WSUS exercise. Treat it as a legacy/compatibility topic and check the current Microsoft lifecycle and update-management guidance before selecting a new design. Compare requirements with supported Windows Server update management and Azure Update Manager where appropriate. Do not assume every older lab workflow remains the preferred approach.

## 2. High availability and resilience

- Failover clustering, cluster validation, quorum and network/storage prerequisites
- File Server role on a cluster
- Storage Spaces Direct (S2D) concepts and support requirements
- Hyper-V Replica and recovery point planning
- Network Load Balancing and traffic distribution
- Distinguishing high availability from backup and disaster recovery

Planning measures:
- RPO: acceptable amount of data loss measured in time.
- RTO: target time to restore a service.
- Availability: whether a service continues or resumes within defined business requirements.

A cluster does not replace backups. A replicated workload can also replicate corruption or malicious changes, so independent recovery remains necessary.

## 3. Monitoring and audit

- Performance Monitor, Data Collector Sets and baseline comparisons
- Performance thresholds and alerting
- Windows Event Forwarding and event subscriptions where supported
- Object-access and directory-service auditing
- Evidence collection and event correlation
- Documenting a hypothesis, evidence, root cause and verification

## 4. Migration and hybrid recovery

- Inventory and dependency assessment before migration
- Assessing supported targets and migration paths
- Azure Migrate and supported Azure IaaS scenarios
- Backup and recovery strategy, restore testing and runbooks
- Rollback criteria and post-migration verification

## Lab sequence based on the archive

1. Encryption: configure BitLocker in a disposable VM and validate recovery-key recovery.
2. Firewall: create a narrowly scoped lab rule and verify expected and denied traffic.
3. Audit: enable targeted auditing, generate controlled events and confirm the evidence.
4. Updates: evaluate the existing WSUS exercise against current lifecycle guidance. Document a supported alternative for a new design.
5. Cluster: plan and validate a two-node lab cluster only where the virtualization host supports the required configuration.
6. Replication: configure a test Hyper-V Replica relationship and document recovery-point behavior.
7. Load distribution: compare the historical NLB exercise with current platform requirements and alternative load-balancing choices.
8. Monitoring: create a baseline and threshold alert, then document a repeatable troubleshooting workflow.
9. Recovery: define RPO/RTO, test restoration, and record the measured result and gaps.

## Completion checklist

- [ ] Explain BitLocker versus EFS and their recovery considerations
- [ ] Build a narrowly scoped firewall policy and validate expected traffic
- [ ] Explain failover clustering, quorum and cluster storage dependencies
- [ ] Distinguish clustering, replication, backup and disaster recovery
- [ ] Define and test RPO/RTO for a lab service
- [ ] Interpret performance and audit evidence
- [ ] Verify lifecycle and support status before reusing older lab steps

## Official references

- [AZ-801 study guide (archived exam)](https://learn.microsoft.com/de-de/credentials/certifications/resources/study-guides/az-801)
- [Windows Server security](https://learn.microsoft.com/de-de/windows-server/security/)
- [Failover Clustering](https://learn.microsoft.com/de-de/windows-server/failover-clustering/failover-clustering-overview)
- [Storage Spaces Direct](https://learn.microsoft.com/de-de/windows-server/storage/storage-spaces/storage-spaces-direct-overview)
- [Azure Backup](https://learn.microsoft.com/de-de/azure/backup/)
- [Azure Site Recovery](https://learn.microsoft.com/de-de/azure/site-recovery/)
