# DevSecOps, shift left and CI/CD

## 1. From the SDLC to DevSecOps

A secure development lifecycle takes security requirements through the whole development process: planning, design, implementation, testing, release and operations.

DevSecOps integrates security work into the collaboration between development (Dev), operations (Ops) and security (Sec). Security is not handed to a team that only checks at the very end. It is treated as a shared, ongoing task.

Core principles:

- Shift left: Find risks as early as possible, already in requirements and design.
- Automation: Build repeatable checks into development workflows.
- Collaboration: Communicate findings clearly and fix them together.
- Measurability: Make defects, trends and exceptions traceable.
- Continuous improvement: Feed lessons from tests and incidents back into the process.

Training and regular further learning belong here as well. Tools change little if teams do not recognise unsafe patterns or remain unsure how to fix a finding.

```mermaid
flowchart LR
  P["Planning"]
  D["Design"]
  I["Implementation"]
  T["Testing"]
  R["Release"]
  O["Operations"]
  P --> D --> I --> T --> R --> O
  O --> P

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class P amber;
  class D amber;
  class I blue;
  class T green;
  class R violet;
  class O gray;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

The earlier a risk is noticed in this chain, the lower the effort and the follow-on damage usually are. That is why requirements, threat thinking and design decisions already belong in the early phases, not only a test just before release.

## 2. CLASP and OWASP SAMM

Two well-known aids from the OWASP environment are CLASP and SAMM.

- CLASP (Comprehensive, Lightweight Application Security Process) describes activities that bring security into a development effort early. The model is deliberately flexible and offers guidance rather than a rigid order.
- SAMM (Software Assurance Maturity Model) is used to assess the maturity of software security and to improve it in a targeted way. It is useful for comparing against a desired state and for planning the next steps.

CLASP mainly helps with the question of which security work should happen in a project. SAMM helps with the question of how far an organisation has already come.

## 3. CI/CD and security checks

- Continuous integration (CI): Changes are integrated regularly and checked automatically.
- Continuous delivery: Changes are brought to a releasable state. The release itself can still be manual.
- Continuous deployment: Successfully checked changes are rolled out to the target environment automatically.

Example of a security-oriented CI pipeline:

1. Create the change on a feature branch.
2. Open a pull request and carry out a review.
3. Run format, syntax and quality checks.
4. Run unit and security tests.
5. Check for secrets, personal data and unwanted content.
6. Check dependencies and configurations for known risks.
7. Record the results and create a versioned artefact.
8. Decide on deployment only after the release criteria have been met.

Not every check has to block every pipeline. Critical findings should have clear rules. False alarms and approved exceptions must be handled in a traceable way.

## 4. Git and protection of source code

- Commits document changes and make it easier to trace them.
- Branches allow isolated work on a change.
- Pull requests support reviews and automated checks before a merge.
- Protected branches can require reviews and successful checks.
- Tags and releases help assign versions.
- Access rights should follow the least-privilege principle.
- Choose the visibility of the repository deliberately. Internal or confidential code does not belong in a public archive.

Git is not a place to keep secrets. A secret that enters a commit can remain in the history. It should be revoked or rotated. Deleting only the visible file is not enough.

## 5. Typical checks and their limits

| Check | Purpose | Limit |
|---|---|---|
| SAST / static analysis | Finds certain problematic code patterns without a running application | Does not catch every logical or runtime weakness |
| DAST | Tests a running application from the outside | Needs a suitable test environment and does not cover everything |
| Dependency scanning | Finds known risks in libraries | Not every weakness is known or directly exploitable |
| Secret scanning | Looks for possible credentials in code and history | Can raise false alarms, detection does not replace rotation |
| Unit and integration tests | Check expected behaviour | Only the cases that are tested are covered |
| Code review | Checks design, logic and change risk | Quality depends on the reviewers and the depth of the review |

## 6. Securing the pipeline and the agent

CI systems can have access to source code, artefacts and secrets. They are therefore a security-critical part of the system themselves.

- Isolate self-hosted agents and limit their administration.
- Do not run untrusted pull requests with production secrets.
- Keep tokens short-lived, minimally privileged and available only where they are needed.
- Review pipeline files and protect changes to workflows.
- Version artefacts and make their origin traceable.
- Keep agent operating systems and tools up to date.
- Check logs for secrets and personal data.
- Grant deployment rights separately and deliberately.

## 7. Link to my own practice

A repository for PowerShell modules can start with a CI pipeline only: Pester tests, PSScriptAnalyzer, checks for credentials or personal data, and the creation of an artefact. Automatic production deployment is a separate decision and should be considered only after stable checks, clear release rules and a hardened target environment.

## Key points

- Shift left means checking early. Starting a tool earlier is not enough on its own.
- CLASP organises security work in a project, SAMM describes the maturity of the organisation.
- The pipeline, its identities, secrets and agents must themselves be protected.
