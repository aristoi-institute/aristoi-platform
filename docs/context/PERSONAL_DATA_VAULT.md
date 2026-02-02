# Personal Data Vault

## Purpose

All activity data and telemetry from any Aristoi experience flows to the user's **Personal Data Vault** FIRST. The user—and only the user—controls this data. Sharing with the main Aristoi application is explicit, auditable, and opt-in.

This is not a feature. It is a constraint on the entire system architecture.

---

## Architecture: The Signal Model

The vault is a **separately deployed service** that Aristoi operates but **cannot access**.

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                        What Aristoi CAN do:                                  │
│                                                                             │
│  • Deploy and update the vault service                                      │
│  • Fix bugs and security issues                                             │
│  • Monitor service health and performance                                   │
│  • Back up encrypted blobs (still encrypted)                               │
│  • Delete data on user request                                              │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────┐
│                        What Aristoi CANNOT do:                               │
│                                                                             │
│  • Read any vault content (ever)                                            │
│  • Decrypt any blob (no keys)                                               │
│  • Access key material (client-side only)                                   │
│  • Correlate user activity across accounts                                  │
│  • Comply with decryption orders (technically impossible)                  │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

**This is not a policy choice. It is a cryptographic guarantee.**

The vault service runs in a separate deployment environment with no shared resources, secrets, or database access with the main application. Key material never exists on any Aristoi-controlled server.

---

## Threat Model

Before specifying crypto, we define what we're defending against:

### Adversaries

| Adversary | Capability | What We Defend |
|-----------|------------|----------------|
| **Aristoi (honest)** | Vault server access, code deployment | Cannot read vault data even if we wanted to |
| **Aristoi (compromised)** | Vault server access, malicious code push | Vault data remains encrypted; code signing prevents silent updates |
| **Aristoi insider** | Database access, logs | Zero knowledge: we never see plaintext or keys |
| **Network attacker** | MITM, traffic analysis | End-to-end encryption; metadata padding |
| **Device thief** | Physical device access | Encrypted at rest; key derived from user secret |
| **Malware on device** | Memory access, keylogging | Out of scope (compromised device = game over) |
| **State-level actor** | Legal compulsion, advanced resources | We cannot comply with decryption orders because we don't have keys |

### Security Goals

1. **Confidentiality**: Only the user can read their vault data
2. **Integrity**: Tampering is detectable
3. **Authenticity**: Data origin is verifiable
4. **Forward secrecy**: Compromise of current keys doesn't expose past data
5. **Zero knowledge**: Aristoi learns nothing from stored/transmitted ciphertext
6. **Plausible deniability** (optional): Hidden volumes for sensitive data

---

## Deployment Architecture

The vault is a **separate system** from the main Aristoi application:

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                          MAIN ARISTOI DEPLOYMENT                            │
│                                                                             │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐        │
│  │   Web App   │  │ API Gateway │  │   CCRM DB   │  │  Event Log  │        │
│  └─────────────┘  └─────────────┘  └─────────────┘  └─────────────┘        │
│                                                                             │
│  Shared secrets, databases, network access                                 │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
                                     │
                                     │ HTTPS only
                                     │ No shared resources
                                     │
┌─────────────────────────────────────────────────────────────────────────────┐
│                     SEQUESTERED VAULT DEPLOYMENT                            │
│                                                                             │
│  ┌─────────────────────────────────────────────────────────────────────┐   │
│  │                     VAULT SERVICE (SVC-14)                          │   │
│  │                                                                     │   │
│  │  • PUT /blobs/{user_id}/{blob_id} — store encrypted blob           │   │
│  │  • GET /blobs/{user_id}/{blob_id} — retrieve encrypted blob        │   │
│  │  • DELETE /blobs/{user_id}/{blob_id} — delete encrypted blob       │   │
│  │  • GET /blobs/{user_id} — list blob IDs (not contents)             │   │
│  │                                                                     │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
│                              │                                              │
│  ┌─────────────────────────────────────────────────────────────────────┐   │
│  │                    ENCRYPTED BLOB STORAGE (DS-6)                    │   │
│  │                                                                     │   │
│  │  • Encrypted blobs only (no plaintext ever)                        │   │
│  │  • User ID → list of blob IDs                                      │   │
│  │  • No key material stored                                          │   │
│  │  • Separate database, separate credentials                         │   │
│  │                                                                     │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
│                                                                             │
│  Separate docker-compose, separate secrets, separate network               │
│  No access to main application databases or services                       │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## Core Invariants

These are non-negotiable:

### 1. Client-Side Encryption Only
```
User Activity → Encrypt on Client (user key) → Vault Server (ciphertext only)
                        ↑
            Key material NEVER leaves client
```

Key derivation happens on the user's device. The vault server only ever sees encrypted blobs.

### 2. User Holds the Keys
- Encryption keys derived from user-controlled secrets on their device
- Vault server stores ciphertext but has no keys
- Aristoi does not have keys, cannot recover keys, cannot compel recovery
- Key loss = data loss (this is a feature)

### 3. Sharing is Explicit Action
- No automatic sharing to the main Aristoi application (opt-in)
- Every share from vault to main app requires affirmative user action
- Sharing uses zero-knowledge protocol (main app receives data, not keys)

### 4. Everything is Auditable
- Every vault operation logged client-side
- Audit log is encrypted and stored in vault
- Client can verify vault integrity at any time

### 5. No Backdoors
- Open source, reproducible builds, third-party audits
- Cryptographic proof we cannot access data
- No key escrow, no recovery keys, no admin override
- Vault service is stateless except for blob storage

---

## Cryptographic Architecture

### Primitives

```
Symmetric Encryption:     XChaCha20-Poly1305
                          - 256-bit key
                          - 192-bit nonce (no reuse risk)
                          - AEAD (authenticated encryption)

Key Derivation:           Argon2id
                          - Memory: 1 GiB (adjustable based on device)
                          - Iterations: 4
                          - Parallelism: 4
                          - Output: 256 bits
                          - Salt: 256 bits, random per user

Asymmetric Encryption:    X25519 + XChaCha20-Poly1305 (libsodium crypto_box)
                          - For sharing: encrypt to recipient's public key
                          - User generates keypair, public key can be shared

Digital Signatures:       Ed25519
                          - For audit log integrity
                          - For code signing verification

Hash Function:            BLAKE3
                          - For content hashing, Merkle trees
                          - Fast, secure, no length extension

Key Agreement:            X25519
                          - For multi-device sync
                          - For sharing with Aristoi
```

### Key Hierarchy

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                           KEY HIERARCHY                                     │
│                                                                             │
│  User Secret (passphrase + optional hardware key)                          │
│         │                                                                   │
│         ▼                                                                   │
│  ┌─────────────────────────────────────────────────────────────────────┐   │
│  │  Argon2id(secret, salt, 1GiB, 4 iterations, 4 parallel)             │   │
│  │  → Master Key (256 bits)                                            │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
│         │                                                                   │
│         ├─── HKDF-BLAKE3(master, "vault-encryption")                       │
│         │         → Vault Root Key                                          │
│         │                │                                                  │
│         │                ├─── Per-record keys (derived from root + record ID)
│         │                │                                                  │
│         │                └─── Record Key = HKDF(root, record_id)           │
│         │                                                                   │
│         ├─── HKDF-BLAKE3(master, "audit-signing")                          │
│         │         → Audit Signing Key (Ed25519 seed)                       │
│         │                                                                   │
│         ├─── HKDF-BLAKE3(master, "identity-keypair")                       │
│         │         → User Identity Keypair (X25519 + Ed25519)               │
│         │                                                                   │
│         ├─── HKDF-BLAKE3(master, "backup-encryption")                      │
│         │         → Backup Key (for encrypted exports)                     │
│         │                                                                   │
│         └─── HKDF-BLAKE3(master, "key-rotation-N")                         │
│                   → Rotation keys (for forward secrecy)                    │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

### Per-Record Encryption

Each record is encrypted independently with a derived key:

```
Record Encryption:
  record_id = random_bytes(16)
  record_key = HKDF-BLAKE3(vault_root_key, record_id)
  nonce = random_bytes(24)  // XChaCha20 uses 24-byte nonce
  ciphertext = XChaCha20-Poly1305.encrypt(record_key, nonce, plaintext, aad)

  AAD (Additional Authenticated Data):
    - record_id
    - timestamp
    - record_type
    - schema_version

  Stored: { record_id, nonce, ciphertext, aad_hash }
```

### Forward Secrecy via Key Rotation

To limit exposure from key compromise:

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         KEY ROTATION                                        │
│                                                                             │
│  Rotation Epoch: Weekly (configurable)                                     │
│                                                                             │
│  epoch_key[N] = HKDF(master_key, "rotation-epoch-" || N)                   │
│                                                                             │
│  Records created in epoch N are encrypted with epoch_key[N]                │
│                                                                             │
│  Old epoch keys can be:                                                    │
│  1. Kept (full history access)                                             │
│  2. Deleted (forward secrecy - old data unrecoverable)                    │
│  3. Re-encrypted to new key (migration)                                    │
│                                                                             │
│  User chooses policy:                                                       │
│  - "Keep everything" (default)                                             │
│  - "Secure delete after N days"                                            │
│  - "Re-encrypt monthly"                                                    │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

### Integrity Protection

Merkle tree over all records:

```
                          Root Hash
                         /         \
                   Hash(L)          Hash(R)
                   /    \           /     \
              Hash(A)  Hash(B)  Hash(C)  Hash(D)
                |        |        |        |
             Record A  Record B  Record C  Record D

- Root hash signed with audit signing key
- Any tampering invalidates root
- Inclusion proofs possible (prove record exists without revealing others)
- Root hash included in share receipts (proves what was shared)
```

### Metadata Protection

Ciphertext should not leak information:

```
Padding:
  - All records padded to fixed sizes: 256B, 1KB, 4KB, 16KB, 64KB
  - Record size class chosen to fit content
  - Padding is random bytes

Timing:
  - Encryption/decryption in constant time (use libsodium)
  - No early-exit on validation failure

Storage:
  - Record IDs are random, not sequential
  - Timestamps encrypted (not in AAD for storage, only for auth)
  - File sizes uniform within size class
```

---

## Sharing Protocol

Zero-knowledge sharing: Aristoi receives data but never keys.

### Aristoi Public Key

```
Aristoi publishes:
  - Research public key (X25519): for sharing research data
  - Telemetry public key (X25519): for sharing usage data
  - Public keys are pinned in client code
  - Key rotation announced publicly, old keys deprecated gracefully
```

### Share Flow

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         SHARE PROTOCOL                                      │
│                                                                             │
│  1. User selects data to share                                             │
│                                                                             │
│  2. Client decrypts selected records locally                               │
│                                                                             │
│  3. Client generates ephemeral X25519 keypair                              │
│     ephemeral_secret, ephemeral_public = crypto_box_keypair()              │
│                                                                             │
│  4. Client computes shared secret with Aristoi public key                  │
│     shared_secret = crypto_box_beforenm(aristoi_public, ephemeral_secret)  │
│                                                                             │
│  5. Client encrypts data to Aristoi                                        │
│     share_ciphertext = crypto_box_easy(plaintext, nonce, shared_secret)    │
│                                                                             │
│  6. Client creates share envelope:                                         │
│     {                                                                       │
│       ephemeral_public: ...,     // Aristoi needs this to decrypt         │
│       nonce: ...,                                                          │
│       ciphertext: ...,                                                     │
│       share_id: ...,             // For correlation                        │
│       timestamp: ...,                                                       │
│       user_signature: ...        // Proves user authorized this           │
│     }                                                                       │
│                                                                             │
│  7. Client sends envelope to Aristoi over TLS                              │
│                                                                             │
│  8. Aristoi decrypts with their private key                                │
│     shared_secret = crypto_box_beforenm(ephemeral_public, aristoi_secret)  │
│     plaintext = crypto_box_open_easy(ciphertext, nonce, shared_secret)     │
│                                                                             │
│  9. Client logs share event to local audit log                             │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘

Properties:
  - Aristoi never sees user's vault keys
  - Ephemeral keys provide forward secrecy for shares
  - User signature proves consent (non-repudiation)
  - TLS provides transport security
```

### Audit Log

```
Audit Entry (signed):
{
  entry_id: random_uuid(),
  timestamp: unix_ms(),
  action: "share",
  recipient: "aristoi-research",
  recipient_key_fingerprint: "...",
  data_summary: {
    record_count: 169,
    record_types: ["page_view", "feature_use", "error"],
    time_range: { start: ..., end: ... }
  },
  merkle_root_at_share: "...",      // Proves what vault contained
  records_shared_ids: [...],         // Which records were shared
  content_hash: "BLAKE3(...)",       // Hash of shared plaintext
  user_signature: "Ed25519(...)"     // Proves user authorized
}

Audit log is:
  - Append-only (cryptographically enforced)
  - Each entry signs previous entry's hash (chain)
  - Cannot delete or modify without detection
```

---

## Historical Opt-In Sharing

The sequestered vault architecture enables a powerful trust-building pattern: **retroactive consent**.

### The Pattern

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                     TRUST BUILDS OVER TIME                                  │
│                                                                             │
│  Day 1: User starts using system                                           │
│         → Data accumulates in vault (private, encrypted)                   │
│         → Aristoi cannot see any of it                                     │
│                                                                             │
│  Month 3: User decides "I trust Aristoi with my usage patterns"           │
│           → User can share HISTORICAL data from months 1-3                 │
│           → Or just month 2                                                │
│           → Or just specific record types                                  │
│                                                                             │
│  Month 6: User revokes sharing                                             │
│           → Future data stops being shared                                 │
│           → Past shares are time-boxed (Aristoi keeps what was shared)    │
│           → New data accumulates privately again                           │
│                                                                             │
│  Month 12: User decides to share again                                     │
│            → Can share months 7-12 (the gap period)                        │
│            → Or start fresh from now                                       │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

### Why This Matters

1. **No pressure at onboarding** - User doesn't need to decide about data sharing when they first sign up
2. **History is preserved** - Data isn't lost just because user was cautious initially
3. **Trust is earned** - Aristoi must demonstrate trustworthiness before users share
4. **Reversible** - Users can stop sharing anytime without losing their data
5. **Granular** - Share specific time periods, not all-or-nothing

### Share Scopes

Users can scope their shares by:

```
Time Range:
  - "Share everything from [date] to [date]"
  - "Share last 30 days"
  - "Share since I started"
  - "Share only going forward"

Record Type:
  - "Share usage patterns but not content"
  - "Share errors/bugs I encountered"
  - "Share feature usage but not timing"

Purpose:
  - "Share for research purposes"
  - "Share for product improvement"
  - "Share for my support team"
```

### Revocation Model

```
When user revokes sharing:

1. Future data stops being shared immediately
2. User's audit log shows exactly what was shared and when
3. User can see "Share #47: Jan 1 - Mar 15, usage patterns, research purpose"

Revocation = "stop NEW sharing"
```

### Deletion Model (Separate from Revocation)

```
When user requests DELETION (GDPR-style "right to erasure"):

What we CAN and WILL delete:
├── Your vault data (all encrypted blobs)
├── Your account and profile
├── Your raw contributions (with attribution removed)
├── Your personal identifiers
├── Data ABOUT you
└── Direct records of your activity

What we CANNOT and WON'T delete:
├── Knowledge the system learned FROM you
├── Aggregate patterns your data contributed to
├── Decisions that were influenced by your input
├── CCRM nodes that synthesized your contributions with others
├── The fact that "someone" contributed to a conclusion
└── Downstream effects of your participation
```

**The honest line:**

We will remove **you** from the system. We will not give back **what we learned**.

If your feedback helped us discover a security vulnerability, that discovery persists. If your usage patterns contributed to an aggregate understanding, that understanding persists. If your contribution was synthesized into a CCRM node that others built upon, the synthesis persists (though your attribution is removed).

**Why this is the line:**

1. **Technically feasible** - We can delete your records. We cannot unwind influence on derived knowledge.
2. **Ethically defensible** - You consented to contribute to shared understanding. The understanding is now shared.
3. **Practically necessary** - Allowing "un-learning" would let any single user destabilize the knowledge graph.
4. **Honest** - We tell you this upfront. No pretense that deletion erases influence.

**Analogy:** You can withdraw from a research study. We delete your individual data. But the conclusions of the study (which your data contributed to) remain published. You can't "un-discover" a finding.

```
User's choice at deletion:
┌─────────────────────────────────────────────────────────────────────────────┐
│                                                                             │
│  "I want to leave the system"                                              │
│                                                                             │
│  We will:                                                                   │
│  ✓ Delete all your personal data                                           │
│  ✓ Remove your identity from contributions                                 │
│  ✓ Remove your access                                                      │
│  ✓ Stop any ongoing shares                                                 │
│                                                                             │
│  We won't:                                                                  │
│  ✗ Unwind decisions your input influenced                                  │
│  ✗ Remove knowledge derived from your contributions                        │
│  ✗ Delete aggregate patterns you contributed to                            │
│                                                                             │
│  This is the deal. Is it acceptable?                                       │
│                                                                             │
│  [Yes, delete my account]    [No, I'll stay]    [Tell me more]            │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

### Implementation Notes

```
Share Request includes:
{
  scope: {
    time_range: { start: "2026-01-01", end: "2026-03-15" },
    record_types: ["usage", "errors"],
    purpose: "research"
  },
  expiry: "2027-03-15",  // Optional: share auto-expires
  user_signature: "..."
}

Aristoi stores:
- The shared data (decrypted, in research database)
- The share receipt (proves what was shared, when, by whom)
- The scope and purpose (can only use for stated purpose)
```

---

## Hardware Key Support

For users who want stronger authentication:

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         HARDWARE KEY INTEGRATION                            │
│                                                                             │
│  Supported:                                                                 │
│  - FIDO2/WebAuthn security keys (YubiKey, etc.)                            │
│  - Platform authenticators (Touch ID, Windows Hello)                        │
│  - Smart cards (PIV)                                                        │
│                                                                             │
│  Key Wrapping Mode:                                                         │
│  1. Master key encrypted with hardware-bound key                           │
│  2. Hardware key required to unwrap master key                             │
│  3. Passphrase can be secondary factor or recovery                         │
│                                                                             │
│  Secret Derivation Mode:                                                    │
│  1. Hardware key contributes entropy to key derivation                     │
│  2. master = Argon2id(passphrase || hmac(hw_secret, salt))                │
│  3. Both factors required                                                   │
│                                                                             │
│  Recovery:                                                                  │
│  - User can set up recovery codes (encrypted with passphrase)              │
│  - Recovery codes can unwrap master key if hardware key lost               │
│  - This is optional and user-controlled                                    │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## Multi-Device Access

Since the vault is server-side, multiple devices can access the same vault:

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         MULTI-DEVICE ACCESS                                 │
│                                                                             │
│  Model: Server-side vault, client-side encryption                          │
│                                                                             │
│  Each device:                                                               │
│  1. User authenticates to Aristoi (SSO + MFA)                              │
│  2. User enters vault passphrase (+ optional HW key)                       │
│  3. Client derives keys locally from passphrase                            │
│  4. Client connects to vault server, fetches encrypted blobs               │
│  5. Client decrypts locally                                                │
│                                                                             │
│  Key Material:                                                              │
│  - Same passphrase → same derived keys on any device                       │
│  - Passphrase never sent to any server                                     │
│  - Each device derives keys independently                                  │
│                                                                             │
│  Device-Specific Features:                                                  │
│  - Hardware key binding (optional): master key wrapped by device HW key   │
│  - If hardware key used, that device can't access vault without it        │
│  - Passphrase-only devices still work (just less secure)                  │
│                                                                             │
│  Conflict Resolution:                                                       │
│  - Vault stores immutable encrypted records                                │
│  - New records get new IDs (no overwrites)                                 │
│  - Client maintains local index of records                                 │
│  - Merge on sync: union of all records, newest metadata wins              │
│                                                                             │
│  Offline Support:                                                           │
│  - Client can cache encrypted blobs locally                                │
│  - New records queue for upload when back online                           │
│  - Sync is eventually consistent                                           │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## Implementation

### Libraries

```
Vault Client Library (SVC-15):
  Primary: libsodium (via libsodium.js for web)
    - XChaCha20-Poly1305: crypto_aead_xchacha20poly1305_ietf_*
    - X25519: crypto_box_*
    - Ed25519: crypto_sign_*
    - Argon2id: crypto_pwhash_*
    - Random: randombytes_buf
    - Constant-time comparison: sodium_memcmp

  Supplementary:
    - BLAKE3: via @noble/hashes or official WASM
    - HKDF: crypto_kdf_* in libsodium or @noble/hashes

  Client-side cache (optional):
    - IndexedDB for web (encrypted blobs only)
    - SQLite for native apps (encrypted blobs only)
    - Cache is expendable (vault server is source of truth)

Vault Service (SVC-14):
  - Simple blob storage API
  - PostgreSQL or object storage for encrypted blobs
  - No crypto operations (blobs are opaque)
  - Minimal dependencies (small attack surface)
```

### Argon2id Parameters

Minimum parameters (adjust up based on device capability):

```
Interactive (unlock vault):
  - Memory: 1 GiB
  - Iterations: 4
  - Parallelism: 4
  - Time target: 1-3 seconds on modern device

If device is constrained (low-end mobile):
  - Memory: 256 MiB (absolute minimum)
  - Iterations: 8 (compensate for lower memory)
  - Parallelism: 2
  - Must warn user about reduced security

Sensitive operations (key rotation, export):
  - Memory: 2 GiB
  - Iterations: 6
  - Can take longer (5-10 seconds acceptable)
```

### Code Verification

```
Build Process:
  1. Open source repository (auditable)
  2. Reproducible builds (deterministic output)
  3. Build artifacts signed with Aristoi release key
  4. Release key fingerprint published, pinned in multiple locations

Client Verification:
  1. Client can verify its own code hash
  2. Hash compared against signed manifest
  3. Mismatch = refuse to unlock vault

Subresource Integrity:
  - All scripts loaded with SRI hashes
  - CSP prevents inline scripts
  - No dynamic code loading
```

---

## What We Cannot Do

These are **cryptographic guarantees**, not policies:

1. **We cannot read vault data** - We don't have the keys
2. **We cannot recover lost keys** - No key escrow, no backdoor
3. **We cannot comply with decryption orders** - We lack capability
4. **We cannot silently update client** - Code signing and verification
5. **We cannot access shares after the fact** - Ephemeral keys, forward secrecy
6. **We cannot modify audit logs** - Cryptographic chaining

If we could do any of these, the architecture would be broken.

---

## Verification & Audit

### Self-Audit

Users can verify their vault integrity:

```
Verify Command:
  1. Recompute Merkle tree from all records
  2. Verify root matches signed root
  3. Verify audit log chain (each entry signs previous)
  4. Report any inconsistencies

Runs automatically on unlock, manually on demand.
```

### Third-Party Audit

We commit to:
1. Annual security audit by independent firm
2. Publish audit reports publicly
3. Bug bounty program for crypto issues
4. Respond to security disclosures within 48 hours

---

## Limitations & Honest Caveats

### What This Doesn't Protect Against

1. **Compromised device** - If device has malware, game over
2. **User coercion** - If user is forced to unlock, we can't help
3. **Weak passphrase** - Argon2id helps but can't fix "password123"
4. **Side channels** - Theoretical attacks on crypto implementations
5. **Future cryptanalysis** - If XChaCha20 is broken, old data at risk

### What We Recommend

1. **Strong passphrase** - 6+ random words (diceware)
2. **Hardware key** - Especially for high-risk users
3. **Regular backups** - User-controlled, encrypted
4. **Device security** - Full disk encryption, updates, etc.

---

## Data Flow Summary

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                              USER DEVICE                                    │
│                                                                             │
│  ┌─────────────────────────────────────────────────────────────────────┐   │
│  │  Activity ──► Collect ──► Encrypt (user key) ──► Store to Vault     │   │
│  │                                                        │            │   │
│  │                                                        ▼            │   │
│  │                                                  ┌──────────┐       │   │
│  │                                                  │  Client  │       │   │
│  │                                                  │  Library │       │   │
│  │                                                  └──────────┘       │   │
│  │                                                        │            │   │
│  └────────────────────────────────────────────────────────│────────────┘   │
│                                                           │                 │
│  Key material stays here ▲                                │ Encrypted blob  │
│                          │                                ▼                 │
└──────────────────────────│──────────────────────────────────────────────────┘
                           │
┌──────────────────────────│──────────────────────────────────────────────────┐
│                SEQUESTERED VAULT SERVICE                  │                 │
│                                                           │                 │
│  Receives: encrypted blob only                            │                 │
│  Stores: encrypted blob (cannot decrypt)                  ▼                 │
│  Returns: encrypted blob on request           ┌───────────────────┐        │
│                                               │  Encrypted Blob   │        │
│  Never has:                                   │     Storage       │        │
│  - Key material                               └───────────────────┘        │
│  - Plaintext data                                                          │
│  - Ability to read content                                                 │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘


User chooses to share with main Aristoi app:

┌─────────────────────────────────────────────────────────────────────────────┐
│                              USER DEVICE                                    │
│                                                                             │
│  1. Fetch encrypted blob from vault server                                 │
│  2. Decrypt locally with user key                                          │
│  3. User selects data to share                                             │
│  4. Re-encrypt to Aristoi public key                                       │
│  5. Send to main Aristoi application                                       │
│  6. Log share event to vault (encrypted)                                   │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
                                      │
                                      ▼
                        ┌───────────────────────────┐
                        │  MAIN ARISTOI APPLICATION │
                        │                           │
                        │  Receives:                │
                        │  - Shared data (can       │
                        │    decrypt with our key)  │
                        │                           │
                        │  Never has:               │
                        │  - User vault keys        │
                        │  - Unshared data          │
                        │  - Direct vault access    │
                        └───────────────────────────┘
```

---

## Open Questions

### Sequestered Architecture Questions

1. **Deployment isolation** - How isolated does the vault deployment need to be? Separate VPC? Separate cloud account? Different provider?
2. **Access controls** - Who can deploy to the vault service? How do we prevent Aristoi operators from adding logging that captures data?
3. **Audit of vault service** - How do we prove the vault service is running the audited code? Reproducible builds + attestation?
4. **Backup strategy** - How do we back up encrypted blobs without gaining the ability to exfiltrate them?
5. **Disaster recovery** - If vault service goes down, what's the recovery process? How do we test it?
6. **Cost allocation** - How do we handle storage costs for users with large vaults without creating billing relationships that leak usage patterns?

### Cryptographic Questions

7. **Plausible deniability** - Hidden volumes? Duress passwords?
8. **Quantum resistance** - Migrate to post-quantum when standards mature?
9. **Secure enclaves** - Use TEE where available (SGX, TrustZone)?
10. **Key ceremonies** - How do we generate and protect Aristoi's sharing keys?
11. **Revocation** - If Aristoi private key is compromised, how do we rotate?

### User Experience Questions

12. **Passphrase recovery** - User forgets passphrase = data loss. Is this acceptable? Do we offer any recovery path?
13. **Support access** - Support person helping user can see screen. Do we need a "support mode" that's more opaque?
14. **Vault visibility** - Should users be able to see what's in their vault easily, or is the opaque blob model acceptable?
