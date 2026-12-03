# Original exercises and self-check

These tasks are study exercises I wrote myself. They do not replace official exam preparation and they do not contain university assignments.

## Part A: Explain the terms

1. Explain confidentiality, integrity and availability using an example from a fictional organisation.
2. How do authentication and authorisation differ?
3. How do pseudonymisation and anonymisation differ?
4. Explain the difference between symmetric and asymmetric encryption.
5. How does a password hash differ from an encrypted password file?
6. What jobs do SPF, DKIM and DMARC each perform?
7. What distinguishes WAF, IDS and IPS?
8. What does shift left mean in DevSecOps?
9. How do DAC, MAC, RBAC and ABAC differ?
10. What do RTO and RPO describe in a backup strategy?
11. What question does each DREAD category ask?
12. What risk levels does the EU AI Act use, in broad terms?

## Part B: Judge the scenarios

### Scenario 1: Database access

A reporting account can delete customers in a database as well as run reports.

Task: Which security principles are affected and which measures do you suggest?

Hints for self-check:

- Least privilege and separation of duties are violated.
- Remove unnecessary write and delete rights.
- Review roles and permissions, record changes and recertify access regularly.
- Check audit logging and the ability to recover.

### Scenario 2: SQL injection risk

An application builds a query by appending the entered user name directly to SQL text.

Task: Why is this risky? Name at least three measures.

Hints for self-check:

- Input can change the structure of the query.
- Use parameterised queries.
- Give the database account minimal rights.
- Add input validation, safe error handling, tests and code review.

### Scenario 3: Spoofed sender

An organisation has set up SPF, but not yet DKIM signatures or a DMARC policy.

Task: Which gap remains?

Hints for self-check:

- SPF alone does not reliably authenticate the visible From domain in every scenario.
- Add DKIM signatures and DMARC with correct alignment and a suitable policy.
- Check sending sources, review reports and tighten the policy in a controlled way.
- Even with DMARC, phishing and compromised accounts remain possible.

### Scenario 4: Security testing only before release

A team tests security only manually, shortly before going live.

Task: How would you improve the process?

Hints for self-check:

- Capture security requirements already during planning and design.
- Integrate code review, static analysis, dependency and secret scans into CI.
- Automate tests and define clear criteria for critical findings.
- Add dynamic tests and targeted manual reviews where they make sense.
- Separate release and deployment permissions deliberately.

### Scenario 5: Backups without a restore test

An organisation creates incremental backups every day, but has not practised a restore for a year. The recovery time objective is four hours.

Task: Which risk remains, and what should be checked next?

Hints for self-check:

- The existence of backup files does not prove a successful restore within the required time.
- Test the restore, including the chain of a full backup and the incrementals.
- Compare RTO and RPO with the actual run times.
- Check retention, access protection and a documented process for a real incident.

## Part C: Apply STRIDE

Choose a fictional web application with sign-in and profile data. For at least four STRIDE categories, name:

- a possible threat
- a possible impact
- a suitable countermeasure
- a test or piece of evidence that can show the measure works

## Learning progress

- [ ] Explain CIA protection goals and risk analysis
- [ ] Place DAC, MAC, RBAC and ABAC in context
- [ ] Justify database roles and least privilege
- [ ] Distinguish encryption, hashing and signatures
- [ ] Explain SQL injection and parameterised queries
- [ ] Tell SPF, DKIM and DMARC apart
- [ ] Distinguish WAF, IDS and IPS
- [ ] Apply STRIDE and DREAD to a scenario of my own
- [ ] Explain DevSecOps, shift left and CI/CD with an example
- [ ] Recognise the pipeline, secrets and self-hosted agents as security risks
- [ ] Explain backup types as well as RTO and RPO
- [ ] Roughly assign the risk levels of the EU AI Act

## Learning method

Understand the term, write an example of my own, name the risk, choose a measure, check whether it works.

If an answer comes easily, try the same task afterwards without the hints and with a different scenario.
