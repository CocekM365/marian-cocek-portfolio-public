# Original Exercises and Knowledge Check

These are self-written learning exercises. They do not replace official exam preparation.

## Part A: Explain the terms

1. Explain confidentiality, integrity, and availability using a business example.
2. What is the difference between authentication and authorization?
3. Why are pseudonymization and anonymization not the same?
4. Explain the difference between symmetric and asymmetric encryption.
5. Why is a password hash not the same as an encrypted password file?
6. What are the respective purposes of SPF, DKIM, and DMARC?
7. How do WAF, IDS, and IPS differ?
8. What does “shift left” mean in DevSecOps?

## Part B: Assess scenarios

### Scenario 1: Database access

A reporting account can not only read reports in a database but can also delete customers.

Task: Which security principles are affected, and what measures would you propose?

Self-check guidance:
- Least privilege and separation of duties are violated.
- Remove unnecessary write and delete permissions.
- Review roles and permissions, document changes, and periodically recertify access.
- Review audit logging and recovery capability.

### Scenario 2: SQL injection risk

An application builds a query by directly appending the entered username to an SQL string.

Task: Why is this risky? Name at least three controls.

Self-check guidance:
- Input can change the structure of the query.
- Use parameterized queries.
- Give the database account minimal permissions.
- Add input validation, safe error handling, tests, and code review.

### Scenario 3: Spoofed sender

An organization has configured SPF but has no DKIM signatures or DMARC policy yet.

Task: What gap remains?

Self-check guidance:
- SPF alone does not reliably authenticate the visible From domain in all scenarios.
- Add DKIM signatures and DMARC with correct alignment and an appropriate policy.
- Validate sending sources, review reports, and strengthen the policy carefully.
- Phishing and compromised accounts remain possible even with DMARC.

### Scenario 4: Security testing only before release

A team tests security manually only shortly before production release.

Task: How would you improve the process?

Self-check guidance:
- Capture security requirements during planning and design.
- Integrate code review, static analysis, dependency scanning, and secret scanning into CI.
- Automate tests and define clear criteria for critical findings.
- Add dynamic tests and targeted manual reviews where useful.
- Deliberately separate approval from deployment permissions.

## Part C: Apply STRIDE

Choose a fictional web application with sign-in and profile data. For at least four STRIDE categories, identify:
- A possible threat.
- A possible impact.
- An appropriate mitigation.
- A test or evidence that could validate the mitigation.

## Learning progress

- [ ] Explain CIA objectives and risk analysis.
- [ ] Justify database roles and least privilege.
- [ ] Distinguish encryption, hashing, and signatures.
- [ ] Explain SQL injection and parameterized queries.
- [ ] Distinguish SPF, DKIM, and DMARC.
- [ ] Differentiate WAF, IDS, and IPS.
- [ ] Apply STRIDE to an original scenario.
- [ ] Explain DevSecOps, shift left, and CI/CD with an example.
- [ ] Recognize pipeline, secrets, and self-hosted agents as security risks.

## Learning method

Understand the concept, create an example, identify the risk, choose a control, verify its effectiveness.

Once an example answer feels easy, try solving the task without a template and with a different scenario.
