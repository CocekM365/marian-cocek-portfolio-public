# Application attacks and protection

## 1. SQL injection

SQL injection arises when untrusted input is built into a SQL statement in an unsafe way. The meaning of the query can then be changed.

Unsafe pattern, for explanation only: SQL text is assembled by concatenating input.

Safer pattern: Use parameterised queries. The input is treated as a value and is not interpreted as SQL code.

```python
# Schematic example with a database API that supports placeholders.
cursor.execute(
    "SELECT id, name FROM users WHERE email = ?",
    (email,)
)
```

The placeholder depends on the database library. Not every library uses `?`. Some use named parameters or other placeholders. What matters is real parameterisation, not manual escaping of characters.

Additional measures:

- Use a database account with minimal rights.
- Check input for business plausibility.
- Do not show error details to end users.
- Keep dependencies up to date and add tests for security-critical functions.

## 2. Other typical weaknesses

- Broken access control: Users can reach other people's data or functions.
- Broken authentication: Weak sign-in, missing safeguards or unsafe session handling.
- Security misconfiguration: Insecure defaults, unnecessarily open services or overly detailed error messages.
- Unsafe dependencies: Libraries with known weaknesses or an unchecked origin.
- Sensitive data exposure: Data is disclosed without need, protected poorly or written into logs.
- Cross-site scripting (XSS): Untrusted content is interpreted in the browser as active content. Context-aware output encoding and suitable framework functions help avoid this.
- Weak password practice: Reused or short passwords, storage in plaintext or with unsuitable hash methods. Countermeasures are in the [note on hashing](02_encryption_hashing_and_key_management.en.md).

The Open Web Application Security Project (OWASP) regularly publishes overviews of common risks, such as the OWASP Top 10. They are useful as a checklist, but they do not replace an analysis of the concrete application.

## 3. Vulnerability management

Known gaps stay dangerous if they are not found and closed. A simple loop is often a sufficient starting point:

1. Inventory systems and software versions.
2. Check regularly for known weaknesses, for example through vendor advisories or the National Vulnerability Database.
3. Assess risks and plan updates.
4. Test patches in a test environment and then roll them out in a controlled way.
5. Track open items until they are closed or consciously accepted.

## 4. WAF, IDS and IPS

| Control | Role | Limit |
|---|---|---|
| WAF (web application firewall) | Checks and filters HTTP(S) requests against rules and patterns | Does not replace a secure application and does not catch every weakness |
| IDS (intrusion detection system) | Detects and reports suspicious activity | Often reacts mainly by raising an alert |
| IPS (intrusion prevention system) | Can actively block detected activity | False alarms and bad rules can disrupt legitimate traffic |
| Honeypot | A controlled decoy resource for watching suspicious access | Must be isolated and carefully monitored |

These systems complement each other. They do not replace secure programming, updates, limited rights and monitoring.

## 5. Think about threats early

Many application failures start because trust boundaries and data flows are considered only late. STRIDE and related models help sort threats before implementation. The full discussion is in the [note on threat modelling](07_threat_modelling_and_risk_analysis.en.md).

Security belongs in planning, design, implementation, testing, release and operations. Useful controls include code review, static analysis (SAST), dynamic tests (DAST), dependency checks, secret scanning and targeted security tests. No single tool covers every risk. The development process is in the [note on DevSecOps](05_devsecops_shift_left_and_cicd.en.md).

## Key points

- Use parameterised SQL queries instead of building input into SQL text.
- WAF, IDS and IPS are additional layers of protection.
- Vulnerability management needs an inventory, assessment, testing and tracked remediation.
