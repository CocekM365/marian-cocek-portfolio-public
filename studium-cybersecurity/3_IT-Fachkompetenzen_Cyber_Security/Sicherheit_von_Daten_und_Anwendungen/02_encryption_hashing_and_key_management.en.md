# Encryption, hashing and key management

## 1. Data at rest and data in transit

- Data at rest: Data sits on a disk, in a database or in a backup, for example.
- Data in transit: Data is sent across a network.

The control has to match the scenario. Encrypting database files does not automatically protect the connection during transfer. Likewise, TLS does not replace encryption of stored backups.

Transparent Data Encryption (TDE) typically encrypts database files on the storage medium. The protection matters most when files or disks are lost. It does not replace access control in the database, because authorised accounts can still read the data after the system has decrypted it.

## 2. Symmetric and asymmetric methods

| Method | Basic idea | Typical use | Watch-outs |
|---|---|---|---|
| Symmetric | The same secret key encrypts and decrypts | Efficient encryption of large amounts of data, for example with AES | Exchange and store the key safely |
| Asymmetric | A key pair of public and private key, for example RSA | Key exchange, digital signatures | Protect the private key and check the identity of the public key |
| Hybrid | An asymmetric method typically protects a session key, a symmetric method protects the payload | Many secure communication protocols | Both parts must be implemented correctly |

A public key infrastructure (PKI) binds public keys to identities through certificates. Without that check, a forged public key can pretend to be a safe connection.

TLS protects network connections and can provide confidentiality, integrity and server authenticity when it is configured and validated correctly. SSL is outdated and should not be used as a current protocol.

```mermaid
flowchart TD
  K["Plaintext"]
  S["Symmetric: one secret key"]
  A["Asymmetric: public key encrypts"]
  C1["Ciphertext"]
  C2["Ciphertext"]
  S2["Symmetric: same key decrypts"]
  A2["Asymmetric: private key decrypts"]
  P1["Plaintext"]
  P2["Plaintext"]
  K --> S --> C1 --> S2 --> P1
  K --> A --> C2 --> A2 --> P2

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class K gray;
  class S blue;
  class A violet;
  class C1 amber;
  class C2 amber;
  class S2 blue;
  class A2 violet;
  class P1 green;
  class P2 green;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## 3. Hashing, encryption and digital signatures

A cryptographic hash maps input data to a check value. The method is not meant to restore the original content with a key.

- Hashing: for example integrity checks of files.
- Encryption: protects confidentiality and can be reversed with the matching key.
- Digital signature: makes integrity and origin of a message verifiable.

A typical signature flow: A hash of the message is created. The hash is signed with the sender's private key. The receiving side checks the signature with the public key and compares the hash. A hash value alone does not show who created the data.

```mermaid
flowchart TD
  M["Message"]
  H["Create hash"]
  SIG["Sign with private key"]
  SEND["Send message and signature"]
  V["Receiver checks with public key"]
  OK["Integrity and origin confirmed"]
  M --> H --> SIG --> SEND --> V --> OK

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class M gray;
  class H blue;
  class SIG violet;
  class SEND amber;
  class V blue;
  class OK green;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## 4. Storing passwords safely

Passwords should not be stored in plaintext and not with fast general-purpose hash functions such as MD5. Suitable methods include Argon2id, bcrypt or PBKDF2, correctly parameterised and with an individual salt.

- Salt: An individual, non-secret value per password record. It makes precomputed mass attacks harder and ensures that identical passwords do not produce the same stored hash.
- Cost parameters: They raise the effort needed to try password candidates.
- Pepper: An extra secret value that must be protected separately from the password database. It replaces neither a salt nor a suitable hash method.

Password hashing is intentionally more expensive than an ordinary hash for files. The concrete parameters must fit the application and current requirements.

```mermaid
flowchart TD
  PW["Password at sign-in"]
  SALT["Read or create an individual salt"]
  KDF["Expensive method, for example Argon2id"]
  STORE["Store salt and hash"]
  CMP["Compare with the stored hash"]
  PW --> SALT --> KDF --> STORE
  KDF --> CMP

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class PW gray;
  class SALT amber;
  class KDF violet;
  class STORE blue;
  class CMP green;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## 5. Key management

Good cryptography helps little if keys are left unprotected. Important principles:

- Use keys only for defined purposes.
- Limit and log access strictly.
- Do not put keys or secrets into source code or Git commits.
- Plan rotation, revocation, backup and recovery.
- Protect private keys and production secrets especially carefully, in a hardware security module or a comparable key store if needed.

## Key points

- Encryption protects content. Hashing produces a check value.
- TLS protects the connection, TDE protects stored database files.
- Passwords need a special, intentionally expensive hash method.
- Keys and secrets are security objects in their own right.
