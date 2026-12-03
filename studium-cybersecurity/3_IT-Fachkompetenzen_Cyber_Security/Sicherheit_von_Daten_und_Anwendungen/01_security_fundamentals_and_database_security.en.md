# Security fundamentals and database security

## 1. Protection goals of information security

The three classic protection goals are often called the CIA triad.

- Confidentiality: Only authorised people or systems may read the information.
- Integrity: Data and systems must not be changed unnoticed or without authorisation.
- Availability: Authorised users can use data and services when they need them.

Further goals are often just as important in practice.

- Authentication: Proof of who a user or system is.
- Authorisation: A decision on which actions that identity may perform.
- Non-repudiation: An action can later be tied to the person who performed it.
- Accountability: Security-relevant actions are logged in an appropriate way.
- Data protection: Protection of personal data and compliance with applicable legal rules.

Example: A personnel file must be protected from unauthorised reading (confidentiality), must not be changed unnoticed (integrity) and must be available to the responsible team (availability). Anyone who opens it must be signed in and entitled to do so.

```mermaid
flowchart TB
  P["Information security"]
  C["Confidentiality"]
  I["Integrity"]
  A["Availability"]
  AU["Authentication"]
  AZ["Authorisation"]
  N["Non-repudiation"]
  L["Accountability"]
  P --> C
  P --> I
  P --> A
  P --> AU
  P --> AZ
  P --> N
  P --> L

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class P gray;
  class C blue;
  class I green;
  class A amber;
  class AU violet;
  class AZ violet;
  class N green;
  class L amber;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## 2. Understanding risk

A risk arises when a threat can exploit a weakness and cause harm. In practice one assesses likelihood and impact, among other factors.

Examples:

- A shared administrator account makes it hard to attribute changes.
- Missing updates can leave known weaknesses open.
- An unprotected backup can expose sensitive data.

Risk treatment can avoid, reduce, transfer or consciously accept a risk. The decision should be recorded and reviewed regularly. Common frameworks include ISO/IEC 27001 and the NIST Cybersecurity Framework. The concrete steps of a risk assessment are in the [note on threat modelling](07_threat_modelling_and_risk_analysis.en.md).

## 3. Access control

Access control combines authentication and authorisation. The identity is checked first, then a rule decides whether the requested access is allowed.

```mermaid
flowchart LR
  U["User or service"]
  N1["Authentication"]
  Z["Authorisation"]
  R["Resource"]
  P["Logging"]
  U --> N1
  N1 --> Z
  Z --> R
  Z --> P

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class U gray;
  class N1 blue;
  class Z violet;
  class R green;
  class P amber;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

Common models:

- Discretionary Access Control (DAC): Someone who holds rights to an object can often grant them to others. This is flexible, but can become hard to oversee.
- Mandatory Access Control (MAC): A fixed policy controls access. Users usually cannot change it themselves. The model is common in tightly regulated environments.
- Role-Based Access Control (RBAC): Rights are bundled into roles and assigned according to a person's task. This is easier to manage when roles match the real need.
- Attribute-Based Access Control (ABAC): The decision uses attributes of the person, the object and the context, for example department, data class or time of day.

Relational databases often add views. A view shows only the columns and rows that a role is supposed to see. This does not replace the grant of rights, but it limits the visible data.

### GRANT and REVOKE

SQL rights can, depending on the database system, be granted with `GRANT` and withdrawn with `REVOKE`.

```sql
-- Schematic example. Adapt the syntax to the database system before use.
GRANT SELECT ON customers TO reporting_user
REVOKE SELECT ON customers FROM reporting_user
```

The example only shows the idea. Exact syntax and inheritance of rights depend on the database system. Changes to production rights must be reviewed and carried out in a controlled way.

## 4. Securing databases

Important measures:

1. Least privilege: Accounts receive only the rights they need for their task.
2. Role-based grants: Permissions are managed through roles where possible, not in an uncontrolled way per person.
3. Separation of duties: Application, administration and audit accounts should not be combined without need.
4. Data minimisation: Store only the personal data that is necessary, and only for as long as required.
5. Backups and restore tests: A backup is only reliable once a restore has been tested. Details are in the [note on backup and recovery](08_backup_and_recovery.en.md).
6. Logging and auditing: Make access and privileged changes traceable. Evaluation needs clear ownership, otherwise logs stay unused.
7. Baseline hardening: Turn off unused services and default accounts, choose a secure starting configuration and keep the attack surface small.
8. Patch and vulnerability management: Keep database software, operating systems and dependencies up to date.

## 5. Data protection and legal requirements

The General Data Protection Regulation (GDPR) requires, among other things, lawfulness, purpose limitation, data minimisation, accuracy, storage limitation, as well as integrity and confidentiality. For databases this means storing only necessary personal data, limiting access, documenting safeguards and honouring erasure or retention duties.

Database security and data protection work together. Technical controls are not enough if the purpose of the processing is unclear. Organisational rules are not enough if accounts are over-privileged or backups are left unprotected.

## 6. Anonymisation and pseudonymisation

- Anonymisation: A link to a person can no longer be established with the means available.
- Pseudonymisation: Direct identifiers are replaced by substitute values. A link may still be possible with additional information.

Pseudonymised data is therefore not automatically anonymous. Access rights, separate storage of the mapping data and a clear purpose remain important.

## Key points

- Rights, updates, logs and recovery belong to security just as encryption does.
- An account should not be allowed to do more than its task requires.
- Creating a backup and restoring successfully are two different things.
