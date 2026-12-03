# Application Attacks and Secure Development

## 1. SQL injection

SQL injection occurs when untrusted input is inserted unsafely into an SQL statement, allowing the meaning of the query to be changed.

Unsafe pattern (conceptual only): Build SQL text by concatenating user input.

Safer pattern: Use parameterized queries. Input is treated as a value, not interpreted as SQL code.

```python
# Schematic example using a DB-API that supports this placeholder style.
cursor.execute(
    "SELECT id, name FROM users WHERE email = ?",
    (email,)
)
```

The placeholder depends on the database library. Not all libraries use `?`. Some use named parameters or other placeholder styles. True parameterization is the key, not manually escaping characters.

Additional controls:
- Use a database account with minimal permissions.
- Validate input for business plausibility.
- Do not expose detailed error messages to end users.
- Keep dependencies current and add tests for security-critical functions.

## 2. Other common vulnerabilities

- Broken access control: Users can access other people's data or functions.
- Authentication failures: Weak sign-in, missing safeguards, or insecure session management.
- Security misconfiguration: Unsafe defaults, unnecessarily exposed services, or overly detailed error messages.
- Vulnerable dependencies: Libraries with known vulnerabilities or unverified provenance.
- Sensitive data exposure: Data is unnecessarily disclosed, insufficiently protected, or written to logs.
- Cross-site scripting (XSS): Untrusted content is interpreted as active content in a browser. Context-aware output encoding and appropriate framework features help prevent this.

## 3. WAF, IDS, and IPS

| Technology | Purpose | Limitation |
|---|---|---|
| WAF (Web Application Firewall) | Checks and filters HTTP(S) requests using rules and patterns | Does not replace secure application design and cannot detect every vulnerability |
| IDS (Intrusion Detection System) | Detects and reports suspicious activity | Often primarily raises alerts |
| IPS (Intrusion Prevention System) | Can actively block detected activity | False positives and incorrect rules can disrupt legitimate traffic |
| Honeypot | Controlled decoy resource for observing suspicious access | Must be isolated and carefully monitored |

These systems complement each other. They are not substitutes for secure coding, updates, least privilege, and monitoring.

## 4. Threat modeling with STRIDE

STRIDE is a model for identifying threats systematically:

- S, Spoofing: Impersonating an identity.
- T, Tampering: Manipulating data or configuration.
- R, Repudiation: Being able to deny actions later because appropriate evidence is missing.
- I, Information disclosure: Exposing information without authorization.
- D, Denial of service: Reducing availability.
- E, Elevation of privilege: Obtaining more permissions than intended.

Practical workflow:
1. Sketch the system, data, and trust boundaries.
2. Identify data flows and identities.
3. Consider STRIDE threats for each component.
4. Prioritize risks.
5. Define mitigations and tests.
6. Document decisions and open risks.

## 5. Secure development lifecycle

Security belongs in planning, design, implementation, testing, release, and operations. A final security check can help, but finding and fixing a vulnerability early is often less expensive.

Useful controls include code review, static analysis (SAST), dynamic testing (DAST), dependency review, secret scanning, and targeted security tests. No single tool covers every risk.

## Key takeaways

- Use parameterized SQL queries instead of inserting input into SQL strings.
- WAF/IDS/IPS provide additional layers of protection. They are not a free pass.
- STRIDE helps assess threats systematically rather than relying only on intuition.
