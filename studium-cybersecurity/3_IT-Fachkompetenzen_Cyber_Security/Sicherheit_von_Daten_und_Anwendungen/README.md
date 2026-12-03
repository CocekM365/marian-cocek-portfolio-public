# Security of Data and Applications

> Language: English · [Deutsche Fassung](README.de.md)

This folder holds my own study notes for the module on the security of data and applications. The texts are written in my own words. Course scripts, assignment texts, sample answers and personal data do not belong here.

## Learning path

1. [Security fundamentals and database security](01_security_fundamentals_and_database_security.en.md)
2. [Encryption, hashing and key management](02_encryption_hashing_and_key_management.en.md)
3. [Application attacks and protection](03_application_attacks_and_protection.en.md)
4. [Secure email and network communication](04_secure_email_and_network_communication.en.md)
5. [DevSecOps, shift left and CI/CD](05_devsecops_shift_left_and_cicd.en.md)
6. [Original exercises and self-check](06_exercises_and_self_check.en.md)
7. [Threat modelling and risk analysis](07_threat_modelling_and_risk_analysis.en.md)
8. [Backup and recovery](08_backup_and_recovery.en.md)
9. [Secure design and testing](09_secure_design_and_testing.en.md)
10. [Standard software and the EU AI Act](10_standard_software_and_eu_ai_act.en.md)

## What the module covers

The module has two parts. The first part covers protection goals, database security, typical attacks, backup and recovery, encryption, auditing and secure email. The second part covers threat models, security in the development process, secure design, test automation, standard software and requirements of the EU AI Act.

The diagram shows how I organise the topics. Protection goals come first, then technical and organisational controls, then development, testing and regulation.

```mermaid
flowchart TD
  A["Protection goals and risk"]
  B["Access, databases and data protection"]
  C["Cryptography and keys"]
  D["Application protection and email"]
  E["Threat modelling"]
  F["Backup and recovery"]
  G["Secure development and testing"]
  H["Standard software and AI rules"]
  A --> B
  B --> C
  C --> D
  A --> E
  B --> F
  D --> G
  E --> G
  G --> H

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class A gray;
  class B blue;
  class C violet;
  class D amber;
  class E amber;
  class F blue;
  class G green;
  class H green;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## Progress

- [x] Study notes on fundamentals, cryptography, application protection, email and DevSecOps written
- [x] Study notes on threat models, backup, secure design and the EU AI Act added
- [x] Original exercises for self-check written
- [ ] Recheck statements against publicly available technical sources where needed
- [ ] Course scripts, exam questions and sample answers remain unpublished

## Content policy

All explanations are written in my own words. I do not upload university materials, assignment texts, sample answers or personal data. Unpublished exam content and confidential information will not be published. Practical exercises belong only in authorised learning environments.
