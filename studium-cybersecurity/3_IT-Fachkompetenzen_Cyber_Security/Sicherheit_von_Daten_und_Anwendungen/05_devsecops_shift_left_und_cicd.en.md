# DevSecOps, Shift Left, and CI/CD

## 1. From SDLC to DevSecOps

The Secure Development Lifecycle (SDLC) considers security requirements throughout development: planning, design, implementation, testing, release, and operations.

DevSecOps integrates security into collaboration between development (Dev), operations (Ops), and security (Sec). Security is not delegated to a team that checks only at the end. It is treated as a continuous shared responsibility.

Core principles:
- Shift left: Detect risks as early as possible.
- Automation: Integrate repeatable checks into development workflows.
- Collaboration: Communicate findings clearly and fix them together.
- Measurability: Make defects, trends, and exceptions traceable.
- Continuous improvement: Feed lessons from tests and incidents back into the process.

## 2. CI/CD and security checks

- Continuous Integration (CI): Changes are integrated regularly and checked automatically.
- Continuous Delivery: Changes are kept in a releasable state. Approval may still be manual.
- Continuous Deployment: Successfully checked changes are automatically deployed to the target environment.

Example of a security-focused CI pipeline:

1. Create a change in a feature branch.
2. Open a pull request and perform a review.
3. Run formatting, syntax, and quality checks.
4. Run unit and security tests.
5. Check for secrets, personal data, and unwanted content.
6. Check dependencies and configuration for known risks.
7. Document results and create a versioned artifact.
8. Decide on deployment only after release criteria are met.

Not every check must block every pipeline. Critical findings need clear rules. False positives and approved exceptions must be handled transparently.

## 3. Git and GitHub as security controls

- Commits document changes and improve traceability.
- Branches isolate work on changes.
- Pull requests support reviews and automated checks before merge.
- Protected branches can require reviews and successful checks.
- Tags and releases help identify versions.
- Access permissions should follow least privilege.

Git is not a secrets manager. A secret committed to a repository may remain in its history. Revoke or rotate it. Deleting the visible file alone is not enough.

## 4. Common checks and their limitations

| Check | Purpose | Limitation |
|---|---|---|
| SAST / static analysis | Detects certain risky code patterns without running the application | Does not find every logical or runtime vulnerability |
| DAST | Tests a running application from an external perspective | Requires a suitable test environment and cannot cover everything |
| Dependency scanning | Finds known risks in libraries | Not every vulnerability is known or directly exploitable |
| Secret scanning | Looks for possible credentials in code and history | Can produce false positives, detection does not replace rotation |
| Unit/integration tests | Check expected behavior | Only the tested cases are covered |
| Code review | Examines design, logic, and change risks | Quality depends on reviewers and review depth |

## 5. Securing the pipeline and agent

CI systems may access source code, artifacts, and secrets. They are therefore security-critical themselves.

- Isolate self-hosted agents and limit administrative access.
- Do not run untrusted pull requests with production secrets.
- Use short-lived, minimally privileged tokens only where needed.
- Review pipeline files and protect workflow changes.
- Version artifacts and make their provenance traceable.
- Keep the agent operating system and tools updated.
- Check logs for secrets and personal data.
- Grant deployment permissions separately and deliberately.

## 6. Connection to my own practice

A PowerShell module repository can initially use a CI-only pipeline: Pester tests, PSScriptAnalyzer, checks for credentials or personal data, and artifact creation. Automatic production deployment is a separate decision and should be considered only after checks are stable, approval rules are clear, and the target environment is secured.

## Key takeaways

- Shift left means checking early, not merely starting a tool earlier.
- CI/CD automates controls, but responsibility and risk assessment remain necessary.
- The pipeline, its identities, secrets, and agents must also be protected.
