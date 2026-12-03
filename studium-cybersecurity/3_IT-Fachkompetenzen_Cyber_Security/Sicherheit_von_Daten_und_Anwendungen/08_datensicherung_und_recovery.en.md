# Backup and recovery

A backup protects against data loss caused by mistakes, attacks or disruption. It serves its purpose only when a restore succeeds within the agreed time and with the agreed data state.

## 1. RTO and RPO

- Recovery time objective (RTO): How quickly must data and services be available again?
- Recovery point objective (RPO): How much data loss is acceptable at most, that is, how far back may the last usable state lie?

Both values drive how often backups run and which technique is suitable. A tight RPO requires more frequent backups. A tight RTO requires that the restore itself is practised and planned realistically.

## 2. Types of backup

- Full backup: A complete copy of the intended data is created. The restore is comparatively simple, but storage need and run time are high.
- Incremental backup: Only changes since the last backup are taken, whether that last backup was full or incremental. This saves storage and time when backing up. A restore needs the last full backup and every later incremental.
- Differential backup: All changes since the last full backup are taken. The restore needs the last full backup and the latest differential. Storage need and run time grow the further the last full backup recedes.

Virtual machines are often backed up as a unit. That requires a consistent state, for example through a snapshot while the machine is running or through a controlled shutdown. Databases inside the virtual machine also need a consistent database state, otherwise incomplete files can result.

```mermaid
flowchart TD
  F["Full backup as the starting point"]
  I1["Incremental 1: changes since the full backup"]
  I2["Incremental 2: changes since incremental 1"]
  D1["Differential: all changes since the full backup"]
  D2["Later differential: also since the full backup"]
  RF["Full restore: the full backup only"]
  RI["Incremental restore: full backup plus all incrementals"]
  RD["Differential restore: full backup plus the latest differential"]
  F --> I1 --> I2
  F --> D1 --> D2
  F --> RF
  I2 --> RI
  D2 --> RD

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class F gray;
  class I1 blue;
  class I2 blue;
  class D1 amber;
  class D2 amber;
  class RF green;
  class RI green;
  class RD green;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## 3. Planning cycles and retention

Planning takes data growth, storage, network and maintenance windows into account. A less frequent full backup is often combined with more frequent incrementals or differentials. Retention periods must fit legal duties and business needs. Old copies that nobody needs any more should be removed in a controlled way.

Backups themselves often hold the same sensitive data as the production system. They therefore need access protection, encryption and separate storage, so that an incident on the production system does not destroy the only remaining copy at the same time.

## 4. Disaster recovery and tests

A disaster recovery plan describes who does what in an emergency, which systems come first and how the success of the restore is checked. It includes contact details, technical prerequisites, the order of systems and criteria for returning to normal operation.

The integrity of restored data should be checked, for example with hash values, database checks or business samples. A plan that has never been practised remains uncertain. Restore tests therefore belong in operations. Documentation on its own is not enough.

Tools differ by database system and environment, for example built-in export functions or specialised backup products. The product name matters less than a restore that can be shown to work.

## Key points

- RTO describes the allowed downtime, RPO the allowed data loss.
- Incrementals save storage during backup and make the restore more dependent on the whole chain.
- A backup is only reliable once the restore has been tested.
