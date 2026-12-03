# Secure email and network communication

## 1. Risks in email communication

Typical risks are phishing, spoofed senders, malware in attachments, unsafe links and unprotected transfer. Attacks often start with a message that looks trustworthy and continue internally if attachments or links are opened without care.

Technical controls should be combined with reporting paths, awareness and clear processes. Training does not replace filters, and filters do not replace careful checking by the person who receives the message.

## 2. SPF, DKIM and DMARC

These DNS-based mechanisms complement each other, but they do different jobs.

- SPF: Defines which servers may send email for a domain. SPF mainly assesses the sending server against the envelope sender domain. It does not by itself prove that the visible From address is genuine.
- DKIM: Adds a cryptographic signature so recipients can check certain message parts and the signing domain.
- DMARC: Links SPF or DKIM to the visible From domain through alignment and sets a domain policy for failed checks. It also supports reporting.

DMARC policies can start or be tightened with `p=none`, `p=quarantine` or `p=reject`, among other options. A change should first be prepared with valid sending sources and reports, so that legitimate services are not harmed by accident.

SPF, DKIM and DMARC make certain spoofing scenarios harder. They do not stop every phishing attempt, compromised accounts or fraudulent messages from correctly configured domains.

```mermaid
flowchart TD
  M["Incoming message"]
  SPF["SPF: may this server send for the envelope domain?"]
  DKIM["DKIM: is the signature valid?"]
  DM["DMARC: alignment and policy"]
  N["none: observe and report"]
  Q["quarantine: treat the message as suspicious"]
  R["reject: refuse delivery"]
  M --> SPF --> DM
  M --> DKIM --> DM
  DM --> N
  DM --> Q
  DM --> R

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class M gray;
  class SPF blue;
  class DKIM violet;
  class DM amber;
  class N green;
  class Q amber;
  class R violet;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## 3. Transport protection and end-to-end protection

TLS protects a connection from being read or altered by a third party when protocol versions, certificate checks and the trust chain are correct. Certificate warnings must not be ignored as a matter of routine.

For email it helps to distinguish:

- encryption of the transport path between systems
- encryption of the content for specific recipients
- a digital signature to check integrity and origin

Transport encryption does not mean that the message stays encrypted on every mail server involved.

For the content itself, methods such as S/MIME or OpenPGP come into play. Both encrypt or sign on the endpoints of sender and recipient. S/MIME typically relies on certificates from a PKI. OpenPGP often works with a web of mutual key trust. In both cases private keys must be protected and public keys must be bound to the right identities.

## 4. Archiving, filtering and account protection

- Enable multi-factor authentication for accounts where it is available.
- Report suspicious links and attachments instead of opening them without thought.
- Configure and monitor email domains with SPF, DKIM and DMARC.
- Use protection filters for attachments and macros, and keep them up to date.
- Review permissions and forwarding rules regularly.
- Separate legal retention duties from technical archiving: what must be kept should be protected and access-restricted. What may be deleted should actually be removed.
- Record security incidents and provide a clear reporting process.

## Key points

- SPF authorises sending servers, DKIM checks a signature, DMARC applies policy and alignment to that.
- TLS protects the connection, not automatically every place a message is stored.
- A successful technical check does not yet prove that a message is trustworthy in its content.
