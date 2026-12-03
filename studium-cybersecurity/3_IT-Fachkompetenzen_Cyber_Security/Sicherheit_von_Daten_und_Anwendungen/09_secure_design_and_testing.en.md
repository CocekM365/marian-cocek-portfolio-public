# Secure design and testing

Many weaknesses start in the design, not only in a single line of code. Security principles therefore belong in planning, and tests must later show that those decisions hold.

## 1. Principles of secure design

- Defence in depth: Several layers of protection work together. If one layer fails, others remain, for example network separation, access control, encryption and monitoring.
- Least privilege: People, services and processes receive only the rights they need for their task.
- Need to know: Even read access stays limited to the information required for the task.
- Security by design: Security requirements are considered from the start, not added just before release.
- Security by default: The starting configuration is restrictive. Anyone who wants to open more must do so deliberately.
- Privacy by design: Protection of personal data is built into the design, including purpose limitation and data minimisation.
- Fail securely: After an error the system stays in a safe state, for example by denying access rather than falling back to open default rights.
- Untrusted input: Input from outside a trust boundary is checked and is not processed further without that check.

```mermaid
flowchart TB
  A["Attacker or untrusted input"]
  N["Network and perimeter"]
  I["Identity and rights"]
  C["Application logic and validation"]
  D["Data and keys"]
  M["Logging and response"]
  A --> N --> I --> C --> D
  N --> M
  I --> M
  C --> M
  D --> M

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class A gray;
  class N blue;
  class I violet;
  class C amber;
  class D green;
  class M green;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## 2. Design and implementation flaws

Typical design flaws are missing trust boundaries, interfaces that are too wide, unclear states when data is deleted, or an architecture that gathers all rights in one account. They are expensive to correct later.

Typical implementation flaws are unsafe handling of input, unsafe storage of secrets, ignored error cases or the use of outdated libraries. Secure coding practice, reviews and automated checks reduce these flaws, but they do not replace the design.

A deletion concept defines what "deleted" actually means. It covers whether a record is only hidden in the business sense or also removed physically, how copies in backups, logs and replicas are treated, and how long legal retention delays the process. Without this concept, remnants often remain longer than assumed.

## 3. Testing and test environments

Security tests need an environment that is close enough to production without putting real personal or otherwise sensitive data at unnecessary risk. Incomplete test data or open test accounts create blind spots or new risks of their own.

Besides functional tests, this includes permission checks, tests of typical bad input, review of dependencies and targeted security tests. Automation makes recurring cases more reliable. Exploratory or manual checks remain useful where logic or abuse cases are hard to automate.

## 4. Automation test life cycle

The automation test life cycle describes how test automation is planned, built and operated. The sequence returns to the start at the end, so the process can be improved.

```mermaid
flowchart TD
  S["Define the scope of automation"]
  T["Select a tool"]
  P["Plan, design and strategy"]
  E["Set up the test environment"]
  X["Create and run scripts"]
  R["Results and reports"]
  S --> T --> P --> E --> X --> R
  R --> S

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class S gray;
  class T amber;
  class P blue;
  class E violet;
  class X green;
  class R green;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

The six steps in brief:

1. Define the scope: Which cases suit automation, and what is the goal?
2. Select a tool: Check platform support, CI/CD integration, learning effort and cost.
3. Plan, design and strategy: Describe order, test data and responsibilities.
4. Set up the test environment: Choose versions, rights and test data so that results are meaningful and remain protected.
5. Create and run scripts: Implement repeatable tests and attach them to the development flow.
6. Report results: Make findings traceable and take them into the next round of the cycle.

Automation pays off mainly for recurring cases. Cases that change constantly or have little repeat value often stay better as manual tests.

## Key points

- Several layers of protection and minimal rights already belong in the design.
- A deletion concept must include copies and retention duties.
- Test automation follows its own cycle of scope, tool, plan, environment, execution and report.
