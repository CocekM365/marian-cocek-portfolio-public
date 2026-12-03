# Secure Email and Network Communication

## 1. Email communication risks

Common risks include phishing, spoofed senders, malicious attachments, unsafe links, and unprotected transmission. Technical controls should be combined with reporting channels, awareness, and clear processes.

## 2. SPF, DKIM, and DMARC

These DNS-based email mechanisms complement each other but have different roles:

- SPF: Specifies which servers are allowed to send email for a domain. SPF primarily evaluates the sending server against the envelope sender domain. By itself, it does not guarantee that the visible From address is authentic.
- DKIM: Adds a cryptographic signature that allows recipients to verify selected message content and the signing domain.
- DMARC: Aligns SPF and/or DKIM with the visible From domain and defines a domain policy for messages that fail the checks. It also supports reporting.

DMARC policies can start with or be strengthened to values such as `p=none`, `p=quarantine`, or `p=reject`. Before changing a policy, validate legitimate sending sources and review reports so that valid services are not accidentally disrupted.

Important: SPF, DKIM, and DMARC make certain spoofing scenarios harder. They do not prevent all phishing, compromised accounts, or fraudulent messages sent from correctly configured domains.

## 3. TLS and man-in-the-middle attacks

TLS protects a connection from being read or modified by third parties when protocol versions, certificate validation, and the trust chain are configured correctly. Certificate warnings should not be routinely ignored.

For email, distinguish between:
- Encryption of the transport path between systems.
- Encryption of message content for specific recipients.
- Digital signatures that help verify integrity and origin.

Transport encryption does not automatically mean the message remains encrypted at rest on every mail server involved.

## 4. Practical safeguards

- Enable multifactor authentication for accounts where available.
- Report suspicious links and attachments instead of opening them without checking.
- Configure and monitor email domains using SPF, DKIM, and DMARC.
- Use protective filters and secure attachment and macro settings.
- Review permissions and forwarding rules regularly.
- Document security incidents and provide a clear reporting process.

## Key takeaways

- SPF authorizes sending servers, DKIM verifies a signature, and DMARC defines policy using alignment and authentication results.
- TLS protects the connection, not automatically every place where a message is stored.
- Successful technical authentication alone does not prove that a message is trustworthy in its content.
