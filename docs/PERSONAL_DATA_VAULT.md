# Personal Data Vault

## Purpose

All activity data and telemetry from any Aristoi experience flows to the user's **Personal Data Vault** FIRST. The user—and only the user—controls this data. Sharing with Aristoi is explicit, auditable, and opt-in.

This is not a feature. It is a constraint on the entire system architecture.

---

## Core Invariants

These are non-negotiable:

### 1. Data Lands Locally First
```
User Activity → Encrypt with User Key → Local Vault → (optional) Share
                        ↑
                Never goes to Aristoi server first
```

Activity data is encrypted on the user's device before it touches any network. The vault exists locally. Backup/sync is the user's choice.

### 2. User Holds the Keys
- Encryption keys are derived from user-controlled secrets
- Aristoi does not have the keys
- Aristoi cannot recover the keys
- If user loses keys, data is lost (with recovery options they control)

### 3. Sharing is Explicit Action
- No automatic sharing
- No "opt-out" (must be opt-in)
- Every share action requires affirmative user choice
- Easy to share, but never accidental

### 4. Sharing is Auditable
- Every share event is logged in the vault
- User can see: "On [date], I shared [data type] with [recipient]"
- Audit log itself is in the vault, controlled by user

### 5. No Backdoors
- Architecture is open source and auditable
- Encryption happens client-side, in code the user can inspect
- Server has no capability to decrypt
- No "admin override" or "recovery key held by Aristoi"
- If we can't prove we can't access it, we haven't built it right

---

## Architecture

### Data Flow

```
┌─────────────────────────────────────────────────────────────────────┐
│                        User's Device                                │
│                                                                     │
│  ┌───────────────────────────────────────────────────────────────┐ │
│  │  Experience Layer (any Aristoi app/interface)                 │ │
│  │                                                               │ │
│  │  Activity happens:                                            │ │
│  │  - Page views, feature usage                                  │ │
│  │  - Time spent, interaction patterns                           │ │
│  │  - Errors encountered                                         │ │
│  │  - Draft edits, abandoned inputs                              │ │
│  └───────────────────────────────────────────────────────────────┘ │
│                              │                                      │
│                              ▼                                      │
│  ┌───────────────────────────────────────────────────────────────┐ │
│  │  Telemetry Collector (client-side)                            │ │
│  │                                                               │ │
│  │  - Collects activity events                                   │ │
│  │  - Structures into standard format                            │ │
│  │  - Adds timestamp, session context                            │ │
│  │  - IMMEDIATELY encrypts with user key                         │ │
│  └───────────────────────────────────────────────────────────────┘ │
│                              │                                      │
│                              ▼                                      │
│  ┌───────────────────────────────────────────────────────────────┐ │
│  │  Personal Data Vault (local encrypted storage)                │ │
│  │                                                               │ │
│  │  ┌─────────────────────────────────────────────────────────┐ │ │
│  │  │  Encrypted Activity Log                                 │ │ │
│  │  │  (IndexedDB / SQLite, AES-256-GCM encrypted)           │ │ │
│  │  └─────────────────────────────────────────────────────────┘ │ │
│  │  ┌─────────────────────────────────────────────────────────┐ │ │
│  │  │  Share Audit Log                                        │ │ │
│  │  │  "Shared X with Aristoi on Y"                          │ │ │
│  │  └─────────────────────────────────────────────────────────┘ │ │
│  │  ┌─────────────────────────────────────────────────────────┐ │ │
│  │  │  Key Material (encrypted with user passphrase)          │ │ │
│  │  └─────────────────────────────────────────────────────────┘ │ │
│  └───────────────────────────────────────────────────────────────┘ │
│                              │                                      │
│                    (user chooses to share)                         │
│                              │                                      │
│                              ▼                                      │
│  ┌───────────────────────────────────────────────────────────────┐ │
│  │  Share Flow                                                   │ │
│  │                                                               │ │
│  │  1. User reviews what will be shared                          │ │
│  │  2. User confirms (explicit action)                           │ │
│  │  3. Data decrypted locally                                    │ │
│  │  4. Sent to Aristoi (over TLS)                               │ │
│  │  5. Share event logged to audit log                           │ │
│  └───────────────────────────────────────────────────────────────┘ │
│                              │                                      │
└──────────────────────────────┼──────────────────────────────────────┘
                               │
                               ▼
                ┌───────────────────────────┐
                │    Aristoi Server         │
                │    (receives only what    │
                │     user explicitly       │
                │     chose to share)       │
                └───────────────────────────┘
```

### Key Management

```
┌─────────────────────────────────────────────────────────────────────┐
│                        Key Derivation                               │
│                                                                     │
│  User provides:                                                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │  Option A: Passphrase                                        │   │
│  │  "correct horse battery staple"                              │   │
│  │                                                               │   │
│  │  Option B: Hardware key (WebAuthn/FIDO2)                     │   │
│  │  YubiKey, phone biometric, etc.                              │   │
│  │                                                               │   │
│  │  Option C: Passphrase + Hardware (2-factor)                  │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                              │                                      │
│                              ▼                                      │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │  Key Derivation Function (Argon2id)                          │   │
│  │                                                               │   │
│  │  - High memory cost (resist GPU attacks)                     │   │
│  │  - Salt stored locally (unique per user)                     │   │
│  │  - Derives 256-bit master key                                │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                              │                                      │
│                              ▼                                      │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │  Master Key → Derived Keys                                   │   │
│  │                                                               │   │
│  │  - Vault Encryption Key (for activity data)                  │   │
│  │  - Audit Log Key (for share audit)                           │   │
│  │  - Backup Encryption Key (if user enables backup)            │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  ARISTOI NEVER SEES:                                               │
│  - The passphrase                                                   │
│  - The master key                                                   │
│  - Any derived keys                                                 │
│  - The salt (unless user shares backup with us)                    │
└─────────────────────────────────────────────────────────────────────┘
```

### What Gets Collected

Activity data is structured but comprehensive:

```typescript
interface ActivityEvent {
  // Identity
  id: string                    // UUID, generated client-side
  session_id: string            // Links events in a session
  timestamp: number             // Unix ms

  // What happened
  event_type: string            // 'page_view', 'feature_use', 'error', etc.
  event_data: object            // Type-specific payload

  // Context (optional, user can disable)
  duration_ms?: number          // How long on page/feature
  interaction_count?: number    // Clicks, keypresses, etc.

  // Never collected
  // - Keystrokes or input content (unless explicitly part of contribution)
  // - Clipboard data
  // - Other tabs/apps
  // - Location (unless user explicitly shares)
}

// Examples:
{ event_type: 'page_view', event_data: { page: '/projects/alpha' } }
{ event_type: 'contribution_started', event_data: { sphere: 'board' } }
{ event_type: 'contribution_abandoned', event_data: { after_ms: 30000 } }
{ event_type: 'error', event_data: { code: 'NETWORK_TIMEOUT' } }
{ event_type: 'feature_used', event_data: { feature: 'complexity_toggle', value: 'simple' } }
```

### The Share Flow (Detailed)

```
┌─────────────────────────────────────────────────────────────────────┐
│                     Share Request Initiated                         │
│                                                                     │
│  Trigger: User clicks "Share activity data with Aristoi"           │
│           or responds to periodic "Want to help us improve?"        │
└─────────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────────┐
│                     Step 1: Review Screen                           │
│                                                                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │  "You're about to share activity data with Aristoi"          │   │
│  │                                                               │   │
│  │  What will be shared:                                         │   │
│  │  ├── 127 page view events                                    │   │
│  │  ├── 34 feature usage events                                 │   │
│  │  ├── 8 error events                                          │   │
│  │  └── Session timing data                                      │   │
│  │                                                               │   │
│  │  Time range: Jan 15 - Jan 22, 2026                           │   │
│  │                                                               │   │
│  │  [View Details] [Download Copy]                              │   │
│  │                                                               │   │
│  │  This data helps us:                                          │   │
│  │  - Find bugs and errors                                       │   │
│  │  - Understand which features work well                        │   │
│  │  - Improve accessibility                                      │   │
│  │                                                               │   │
│  │  [Cancel]                        [Share with Aristoi]        │   │
│  └─────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────────┐
│                     Step 2: Confirmation                            │
│                                                                     │
│  User must take explicit action:                                    │
│  - Click/tap confirmation button                                    │
│  - Or enter passphrase (higher security option)                    │
│  - Or biometric confirmation (if available)                        │
│                                                                     │
│  NOT accepted:                                                      │
│  - Timer-based auto-accept                                          │
│  - Single click from notification                                   │
│  - API call without user presence                                   │
└─────────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────────┐
│                     Step 3: Local Processing                        │
│                                                                     │
│  1. Decrypt selected data from vault (using user's key)            │
│  2. Generate share receipt:                                         │
│     {                                                               │
│       share_id: "share-uuid-here",                                 │
│       timestamp: 1706000000000,                                    │
│       recipient: "aristoi",                                        │
│       event_count: 169,                                            │
│       time_range: { start: ..., end: ... },                        │
│       data_hash: "sha256-of-shared-data"                           │
│     }                                                               │
│  3. Append receipt to audit log (encrypted)                        │
└─────────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────────┐
│                     Step 4: Transmission                            │
│                                                                     │
│  - Data sent over TLS to Aristoi endpoint                          │
│  - Receipt ID included for correlation                              │
│  - Server acknowledges receipt                                      │
│  - Local UI confirms: "Shared successfully. Receipt: [id]"         │
└─────────────────────────────────────────────────────────────────────┘
```

### Audit Log (User's View)

The user can always see what they've shared:

```
┌─────────────────────────────────────────────────────────────────────┐
│  Your Sharing History                                               │
│                                                                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │  Jan 22, 2026 - Shared with Aristoi                         │   │
│  │  169 activity events (Jan 15-22)                            │   │
│  │  Receipt: share-abc123                                       │   │
│  │  [View what was shared] [Download copy]                      │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │  Jan 8, 2026 - Shared with Aristoi                          │   │
│  │  84 activity events (Jan 1-8)                               │   │
│  │  Receipt: share-def456                                       │   │
│  │  [View what was shared] [Download copy]                      │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  Total shared: 253 events across 2 shares                          │
│  Vault contains: 1,247 events (994 not shared)                     │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Backup & Recovery

### User-Controlled Backup

The vault can be backed up, but backup is also encrypted and user-controlled:

```
┌─────────────────────────────────────────────────────────────────────┐
│                     Backup Options                                  │
│                                                                     │
│  Option 1: Export encrypted backup file                            │
│  - User downloads .vault file                                       │
│  - Encrypted with their key                                         │
│  - They store wherever they want                                    │
│                                                                     │
│  Option 2: Sync to user's cloud storage                            │
│  - Connect to Dropbox/iCloud/Google Drive                          │
│  - Encrypted vault syncs automatically                              │
│  - Aristoi never has access to their cloud                         │
│                                                                     │
│  Option 3: Aristoi-hosted encrypted backup                         │
│  - We store encrypted blob                                          │
│  - We do NOT have the key                                          │
│  - User can retrieve and decrypt locally                           │
│  - We cannot read it, ever                                         │
└─────────────────────────────────────────────────────────────────────┘
```

### Recovery

```
If user loses device but has:
├── Passphrase → Can recover from any backup
├── Backup file → Restore to new device with passphrase
└── Nothing → Data is lost (this is a feature, not a bug)

If user forgets passphrase:
├── No recovery possible from Aristoi
├── If they shared data before, we have that copy
└── Vault data is cryptographically lost
```

**We cannot help recover lost keys. This is intentional.**

If we could recover keys, we would have a backdoor. We don't have a backdoor.

---

## Implementation

### Technologies

```
Client-side:
├── Web Crypto API (encryption, key derivation)
├── Argon2id (via argon2-browser WASM)
├── IndexedDB (encrypted vault storage)
├── Optional: SQLite via sql.js (for complex queries)

Encryption:
├── AES-256-GCM (symmetric encryption)
├── Each record encrypted individually (not whole DB)
├── Random IV per encryption operation
├── Authentication tag prevents tampering

Key Derivation:
├── Argon2id with high memory cost
├── Minimum: 64MB memory, 3 iterations
├── Salt: 16 bytes, randomly generated per user
```

### Code Structure

```
src/
├── lib/
│   └── vault/
│       ├── crypto.ts        # Encryption primitives
│       ├── keys.ts          # Key derivation, storage
│       ├── storage.ts       # IndexedDB wrapper
│       ├── collector.ts     # Activity event collection
│       ├── share.ts         # Share flow logic
│       └── audit.ts         # Audit log management
├── components/
│   └── vault/
│       ├── UnlockPrompt.svelte
│       ├── ShareReview.svelte
│       ├── AuditLog.svelte
│       └── BackupRestore.svelte
```

### Verification

The architecture must be verifiable:

1. **Open source** - All client code is public and auditable
2. **No obfuscation** - Build process is transparent
3. **Reproducible builds** - Anyone can verify the deployed code matches source
4. **Network inspection** - Users can verify no data leaves unencrypted
5. **Third-party audit** - We should get a security audit

---

## What This Means for Aristoi

### We Get Less Data
Yes. That's the point.

We only get activity data that users explicitly choose to share. This will be less than if we collected automatically. But:
- The data we get is higher quality (users who care enough to share)
- We have clear consent (legal and ethical)
- Users trust us more (because we earned it)
- We can ask for what we need (rather than hoovering everything)

### We Ask, Not Take

```
Instead of:
  "We collect telemetry to improve your experience" (buried in ToS)

We do:
  "Hey, you used the complexity toggle 47 times this week.
   That's really useful for us to know - it helps us prioritize
   making that feature better. Want to share that with us?"
   [Share this] [Not now] [Never ask about this]
```

### Research Participation

For formal research (like the IDD & AI Usage Study), the vault becomes the mechanism:

1. Participant uses the tool normally
2. Activity goes to their vault
3. At consent points, we ask: "Want to contribute this to the study?"
4. They review and share
5. We have clean, consented research data
6. IRB is happy, participants are respected

---

## Red Lines (What We Never Do)

1. **Never transmit unencrypted activity data** - Not even to ourselves
2. **Never hold user keys** - Not in escrow, not in backup, not anywhere
3. **Never auto-share** - No "share by default" settings
4. **Never dark-pattern the share flow** - No confusing UI, no guilt trips
5. **Never correlate vault data with identity without consent** - If shared data is anonymized, we keep it that way
6. **Never sell or share with third parties** - Shared data is for Aristoi's improvement only

---

## Open Questions

1. **Mobile implementation** - IndexedDB works, but native apps need different approach
2. **Key rotation** - How do users change their passphrase?
3. **Multi-device** - How does vault sync across user's devices?
4. **Granular sharing** - Can users share some event types but not others?
5. **Aggregate sharing** - Can users share statistics without raw events?
