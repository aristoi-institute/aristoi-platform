# Personal Data Vault

## Purpose

All activity data and telemetry from any Aristoi experience flows to the user's **Personal Data Vault** FIRST. The user—and only the user—controls this data. Sharing with Aristoi is explicit, auditable, and opt-in.

This is not a feature. It is a constraint on the entire system architecture.

---

## Threat Model

Before specifying crypto, we define what we're defending against:

### Adversaries

| Adversary | Capability | What We Defend |
|-----------|------------|----------------|
| **Aristoi (honest)** | Server access, code deployment | Cannot read vault data even if we wanted to |
| **Aristoi (compromised)** | Server access, malicious code push | Vault data remains encrypted; code signing prevents silent updates |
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

## Core Invariants

These are non-negotiable:

### 1. Data Lands Locally First
```
User Activity → Encrypt with User Key → Local Vault → (optional) Share
                        ↑
                Never goes to Aristoi server first
```

### 2. User Holds the Keys
- Encryption keys derived from user-controlled secrets
- Aristoi does not have keys, cannot recover keys, cannot compel recovery
- Key loss = data loss (this is a feature)

### 3. Sharing is Explicit Action
- No automatic sharing, no opt-out (must be opt-in)
- Every share requires affirmative user action
- Sharing uses zero-knowledge protocol (Aristoi receives data, not keys)

### 4. Sharing is Auditable
- Every share event cryptographically logged
- Audit log is part of the vault, tamper-evident

### 5. No Backdoors
- Open source, reproducible builds, third-party audits
- Cryptographic proof we cannot access data
- No key escrow, no recovery keys, no admin override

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

## Multi-Device Sync

If user wants vault on multiple devices:

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         MULTI-DEVICE SYNC                                   │
│                                                                             │
│  Approach: Device-to-device encrypted sync (no server plaintext)           │
│                                                                             │
│  Device Pairing:                                                            │
│  1. New device generates keypair                                            │
│  2. User authenticates on new device (passphrase + optional HW key)        │
│  3. New device displays pairing code (derived from public key)             │
│  4. User enters pairing code on existing device                            │
│  5. Existing device encrypts vault export to new device's public key       │
│  6. Transfer via:                                                           │
│     - Local network (peer-to-peer)                                         │
│     - Aristoi relay (encrypted, we can't read)                             │
│     - User's cloud storage                                                  │
│                                                                             │
│  Ongoing Sync:                                                              │
│  - Devices exchange encrypted deltas                                        │
│  - Conflict resolution: last-write-wins or manual                          │
│  - Each device has full copy (no server-side storage required)            │
│                                                                             │
│  Aristoi-Hosted Relay (Optional):                                          │
│  - We provide encrypted blob storage                                        │
│  - E2E encrypted: we see ciphertext only                                   │
│  - User can delete anytime                                                  │
│  - We cannot read, modify, or selectively delete                           │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## Implementation

### Libraries

```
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

Storage:
  - IndexedDB for web
  - SQLCipher for native (mobile/desktop)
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
│                                USER DEVICE                                  │
│                                                                             │
│  Activity ──► Collect ──► Encrypt (user key) ──► Vault (local)            │
│                                                                             │
│                                     │                                       │
│                          User chooses to share                              │
│                                     │                                       │
│                                     ▼                                       │
│                                                                             │
│  Decrypt (local) ──► Encrypt (to Aristoi pubkey) ──► Send                 │
│         │                                               │                   │
│         └──► Log to audit ◄─────────────────────────────┘                  │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
                                      │
                                      ▼
                        ┌───────────────────────────┐
                        │     ARISTOI SERVER        │
                        │                           │
                        │  Receives:                │
                        │  - Ciphertext (can decrypt│
                        │    with our private key)  │
                        │                           │
                        │  Never has:               │
                        │  - User vault keys        │
                        │  - Unshared data          │
                        │  - Ability to compel more │
                        └───────────────────────────┘
```

---

## Open Questions

1. **Plausible deniability** - Hidden volumes? Duress passwords?
2. **Quantum resistance** - Migrate to post-quantum when standards mature?
3. **Secure enclaves** - Use TEE where available (SGX, TrustZone)?
4. **Key ceremonies** - How do we generate and protect Aristoi's keys?
5. **Revocation** - If Aristoi private key is compromised, how do we rotate?
