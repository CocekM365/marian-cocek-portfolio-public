# Encryption, Hashing, and Key Management

## 1. Data at rest and data in transit

- Data at rest: Data stored on a drive, in a database, or in a backup.
- Data in transit: Data being transferred over a network.

The control must match the scenario. Database or disk encryption does not automatically protect a connection during transmission. Conversely, TLS does not replace encryption for stored backups.

TDE (Transparent Data Encryption) is an example of encrypting database files on storage media. It does not by itself protect against every access by authorized database accounts and is not a substitute for access control.

## 2. Symmetric and asymmetric encryption

| Method | Core idea | Typical use | Considerations |
|---|---|---|---|
| Symmetric | The same secret key encrypts and decrypts | Efficient encryption of large amounts of data | Exchange and store the key securely |
| Asymmetric | A key pair consists of a public and private key | Key exchange, digital signatures | Protect the private key, verify the identity associated with the public key |
| Hybrid | Asymmetric methods typically protect a session key, symmetric methods protect the data | Many secure communication protocols | Both parts must be implemented correctly |

TLS protects network connections and can provide confidentiality, integrity, and server authenticity when configured and validated correctly. SSL is obsolete and should not be used as a current security protocol.

## 3. Hashing and encryption compared

A cryptographic hash maps input data to a hash value. It is not designed to restore the original content using a key.

- Hashing: for example, integrity checks.
- Encryption: protects confidentiality and can be reversed with the correct key.
- Digital signature: can make the integrity and origin of a message verifiable.

A hash value alone does not prove who created the data. Additional trust mechanisms, such as a digital signature, are needed for that.

## 4. Storing passwords securely

Passwords should not be stored in plain text or with fast general-purpose hash algorithms such as MD5. Suitable password-hashing algorithms include Argon2id, bcrypt, and PBKDF2, with appropriate parameters.

- Salt: A unique, non-secret value for each password record. It makes precomputed mass attacks harder and ensures that identical passwords do not produce the same stored hash.
- Cost parameters: Increase the effort required to try password candidates.
- Pepper: An additional secret value that must be protected separately from the password database. It does not replace a salt or a suitable hashing algorithm.

Password hashing is intentionally more expensive than an ordinary file hash. Parameters must fit the application and current security requirements.

## 5. Key management

Strong cryptography provides little benefit if keys are unprotected. Key principles include:

- Use keys only for defined purposes.
- Strictly limit and log access.
- Never store keys or secrets in source code or Git commits.
- Plan rotation, revocation, backup, and recovery.
- Give special protection to private keys and production secrets.

## Key takeaways

- Encryption protects content. Hashing produces a verification value.
- TLS protects the connection, while TDE protects stored database files.
- Passwords require a specialized, deliberately expensive hashing algorithm.
- Keys and secrets are security assets that must themselves be protected.
