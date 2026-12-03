# Security Fundamentals and Database Security

## 1. Information security objectives

The three classic security objectives are often called the CIA triad:

- Confidentiality: Only authorized people or systems may read information.
- Integrity: Data and systems must not be changed without authorization or without detection.
- Availability: Authorized users can access data and services when needed.

Business example: A personnel file must be protected from unauthorized reading (confidentiality), must not be changed unnoticed (integrity), and must be available to the authorized HR team (availability).

Other important terms:

- Authentication: Proving the identity of a user or system.
- Authorization: Defining which actions that identity is allowed to perform.
- Accountability: Security-relevant actions are logged appropriately.
- Data protection: Protecting personal data and complying with applicable legal requirements.

## 2. Understanding risk

Risk arises when a threat can exploit a vulnerability and cause harm. In practice, likelihood and impact are among the factors assessed.

Examples:
- A shared administrator account makes it harder to attribute changes to a specific person.
- Missing updates can leave known vulnerabilities unaddressed.
- An unprotected backup can expose sensitive data.

Risk treatment can include avoiding, reducing, transferring, or consciously accepting a risk. The decision should be documented and reviewed regularly.

## 3. Securing databases

Important controls include:

1. Least privilege: Accounts receive only the permissions required for their tasks.
2. Role-based access control: Manage permissions through roles where possible, rather than assigning them individually and without oversight.
3. Separation of duties: Application, administration, and audit accounts should not be combined unnecessarily.
4. Data minimization: Store only necessary personal data and retain it only as long as required.
5. Backups and restore tests: Check backups regularly. A backup is dependable only when restoration has been tested.
6. Logging and monitoring: Make access and privileged changes appropriately traceable.
7. Patch and vulnerability management: Keep database software, operating systems, and dependencies up to date.

### GRANT and REVOKE

Depending on the database system, SQL permissions can be granted with `GRANT` and removed with `REVOKE`.

```sql
-- Schematic example; adapt it to the database system before use.
GRANT SELECT ON customers TO reporting_user;
REVOKE SELECT ON customers FROM reporting_user;
```

This example illustrates the concept only. Exact syntax and permission inheritance depend on the database system. Production permission changes must be reviewed and controlled.

## 4. Anonymization and pseudonymization

- Anonymization: The link to a person can no longer be re-established using the means reasonably available.
- Pseudonymization: Direct identifiers are replaced with substitute values. Re-identification may still be possible using additional information.

Pseudonymized data is therefore not automatically anonymous. Access controls, separate storage of mapping information, and a clear purpose remain important.

## Key takeaways

- Security is more than encryption: permissions, updates, logs, and recovery are also essential.
- An account should not have more permissions than its task requires.
- Creating a backup and successfully restoring from it are two different things.
