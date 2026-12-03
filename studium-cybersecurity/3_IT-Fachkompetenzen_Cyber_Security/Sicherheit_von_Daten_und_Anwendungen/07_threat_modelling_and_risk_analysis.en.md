# Threat modelling and risk analysis

Threat modelling helps look at attack surfaces deliberately, rather than only reacting to known single issues. First the system is sketched, then threats are sorted, then the risk is assessed, and only then are measures chosen.

## 1. A short sequence of steps

1. Sketch the system, the data and the trust boundaries.
2. Identify data flows and identities.
3. Name threats per component, for example with STRIDE.
4. Assess and prioritise risks, for example with DREAD.
5. Define countermeasures and tests.
6. Record decisions and open risks.

## 2. STRIDE

STRIDE comes from the Microsoft environment and sorts threats into six categories. Each category typically violates a particular protection goal.

| Letter | Category | Short meaning | Goal typically violated |
|---|---|---|---|
| S | Spoofing | Pretend to be another identity | Authentication |
| T | Tampering | Alter data or configuration | Integrity |
| R | Repudiation | Be able to deny an action later | Non-repudiation |
| I | Information disclosure | Reveal information without authorisation | Confidentiality |
| D | Denial of service | Impair availability | Availability |
| E | Elevation of privilege | Gain higher rights than intended | Authorisation |

```mermaid
flowchart TB
  S["Spoofing: fake an identity"]
  T["Tampering: alter data"]
  R["Repudiation: deny an action"]
  I["Information disclosure: data leak"]
  D["Denial of service"]
  E["Elevation of privilege"]
  SA["Authentication"]
  TI["Integrity"]
  RN["Non-repudiation"]
  IV["Confidentiality"]
  DA["Availability"]
  EZ["Authorisation"]
  S --> SA
  T --> TI
  R --> RN
  I --> IV
  D --> DA
  E --> EZ

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class S amber;
  class T amber;
  class R amber;
  class I amber;
  class D amber;
  class E amber;
  class SA blue;
  class TI green;
  class RN green;
  class IV blue;
  class DA violet;
  class EZ violet;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

STRIDE answers the question of what kind of threat is present. It does not yet say how serious a concrete risk is.

## 3. DREAD

DREAD is for assessment, not for sorting. For an identified threat one typically asks five questions and assigns scores. The sum or the average helps with prioritisation.

- Damage potential: How severe would the impact be?
- Reproducibility: How easily can the attack be repeated?
- Exploitability: How much effort does it take for an attacker?
- Affected users: How many users would be affected?
- Discoverability: How easy is the weakness to find?

The numbers are an aid to a decision. They do not replace a rationale or a record of the assumptions.

## 4. Cyber kill chain

The cyber kill chain describes typical phases of an attack, from first reconnaissance to action on the objective. The model comes from a military way of thinking and was later applied to cyber attacks. It is useful for planning defences along the sequence. An attack does not have to complete every phase, and not every incident fits this scheme.

```mermaid
flowchart LR
  R["Reconnaissance"]
  W["Weaponisation"]
  D["Delivery"]
  E["Exploitation"]
  I["Installation"]
  C["Command and control"]
  A["Actions on objectives"]
  R --> W --> D --> E --> I --> C --> A

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class R gray;
  class W amber;
  class D amber;
  class E violet;
  class I violet;
  class C blue;
  class A green;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

Briefly, the phases are:

1. Reconnaissance: Gather information about the target.
2. Weaponisation: Combine an exploit with a payload.
3. Delivery: Get the payload to the target, for example through a message or a website.
4. Exploitation: Use a weakness to run code.
5. Installation: Establish lasting access on the system.
6. Command and control: Set up a channel for remote control.
7. Actions on objectives: For example steal data, disrupt systems or extend control.

The earlier a phase is spotted and interrupted, the smaller the damage often is.

## 5. Risk assessment according to NIST

A well-known approach to risk assessment is described by NIST in Special Publication 800-30. The process has four phases:

1. Prepare: Define the scope, the method and the resources needed.
2. Conduct: Identify and assess threats, weaknesses and impact.
3. Communicate: Pass the results to the people who decide, in a form they can use.
4. Maintain: Keep the assessment current when systems or the situation change.

These four phases belong to the risk assessment. The broader NIST Risk Management Framework also describes how systems and controls are handled across the lifecycle, including categorisation, selection, implementation, assessment, authorisation and ongoing monitoring.

Qualitative, quantitative or mixed methods are possible. What matters is to keep the chosen scale consistent and to make uncertain assumptions visible.

## Key points

- STRIDE sorts threats, DREAD helps with weighting.
- The kill chain shows typical attack phases where defence can intervene.
- A risk assessment stays incomplete if results are not communicated and later not kept up to date.
