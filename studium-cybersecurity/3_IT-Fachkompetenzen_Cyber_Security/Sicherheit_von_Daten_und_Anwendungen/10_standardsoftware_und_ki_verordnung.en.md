# Standard software and the EU AI Act

Not every application is written in house. Many organisations use standard software, for example systems for human resources, finance or other business processes. In addition, the use of artificial intelligence in the EU is now subject to its own rules.

## 1. Security of standard software

With bought-in software, responsibility for safe operation is shared. The vendor supplies the code and typically the updates. The organisation that runs the software decides on configuration, rights, integration and the handling of data.

Important points:

- Keep an inventory: Which products, versions and interfaces are in use?
- Plan updates promptly and test them first in a test environment.
- Turn off default accounts, default passwords and modules that are open without need.
- Document customisations and extensions, because they can introduce weaknesses of their own.
- Protect interfaces and application programming interfaces (APIs) as carefully as the user interface.
- Review logs and define who handles incidents.
- Clarify contracts and data processing terms when personal data is processed.

## 2. Permissions in standard software

In such systems, role and permission models are often already prepared, but they still have to be adapted to the organisation. Practices that work well include:

- Align roles with the real need, not with historical individual rights.
- Separate duties in critical flows, for example creation and approval.
- Recertify rights regularly.
- Give technical accounts and interface accounts rights that are just as tight as those of personal accounts.
- Use federated sign-in where it fits, so that identities can be maintained centrally.

SAML is often used for sign-in across organisational boundaries. An identity provider issues an assertion about the signed-in person, and the application checks it. The quality of the sign-in then depends strongly on that identity provider and on the careful mapping of attributes.

ABAC can be used alongside roles when decisions depend on attributes, for example department, data class or time of day. Without maintained attributes and traceable rules the model quickly becomes opaque.

## 3. The EU AI Act

The EU AI Act follows a risk-based approach. The higher the risk to safety and fundamental rights, the stricter the duties. The broad grouping is:

1. Unacceptable risk: Certain practices are prohibited, for example social scoring by public authorities or systems designed to manipulate people in a harmful way.
2. High risk: Systems in particularly sensitive areas, for example in parts of education, law enforcement or critical infrastructure, are subject to strict requirements. These include transparency, data quality and human oversight, among others.
3. Limited risk with transparency duties: People who use the system must be able to see that they are interacting with AI. Typical examples are chatbots.
4. Low or minimal risk: For many ordinary applications few or no extra duties apply, for example for simple filters or games without a particular risk.

Additional duties can apply to general-purpose AI models, including evaluation and cybersecurity, especially where a systemic risk has to be assumed.

```mermaid
flowchart TB
  U["Unacceptable risk: prohibited"]
  H["High risk: strict duties"]
  T["Limited risk: transparency"]
  M["Low risk: few or no extra duties"]
  U --> H
  H --> T
  T --> M

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class U violet;
  class H amber;
  class T blue;
  class M green;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

For data and applications this means, in concrete terms: protect training and operational data, make origin and quality traceable, limit access, keep decisions explainable and provide human control where the risk is high. Existing duties, for example from the GDPR or from sector rules, remain in force alongside this.

The regulation is a legal framework and not a substitute for technical care. The exact classification of a system belongs in a reasoned assessment, not in a quick assignment based on a first impression.

## Key points

- With standard software, configuration, rights and updates remain the task of the organisation that runs it.
- SAML moves the sign-in, not the responsibility for the right permissions in the application.
- The EU AI Act classifies by risk and, especially at high risk, requires transparency, data quality and oversight.
