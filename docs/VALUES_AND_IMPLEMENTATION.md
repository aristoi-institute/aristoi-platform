# Aristoi Platform: Values and How We Achieve Them

This document shows what we believe and how we're building it.

**Format:** Each section states a value, then shows the technical decisions that implement or enforce it.

---

## 1. Disability is Expertise

> People with disabilities are the advanced pilots of human cognitive adaptation. We follow their lead in design, implementation, and prioritization. Their experience is not a constraint to work around—it is the expertise that shapes the solution.

### How We Achieve This

| Implementation | Status | Reference |
|----------------|--------|-----------|
| **Accessibility-first platform choice**: Electron chosen over Tauri specifically because Chromium has consistent screen reader support across all platforms | Decided | ADR-004 |
| **Tablets as sweet spot**: Mobile/tablet UX prioritized because tablets work well for many users with diverse needs | Designed | ADR-004, PROJECT_PLAN |
| **Recursive constraint**: The tool must be usable by people with IDD to build the tool itself | Principle | CLAUDE.md |
| **Nothing about us without us**: Real user testing required, not simulated | Ongoing | Development principle |

---

## 2. Prosthetics, Not Oracles

> We build cognitive prosthetics (scaffolds that augment agency) rather than oracles (black boxes that replace cognition). The human remains in control.

### How We Achieve This

| Implementation | Status | Reference |
|----------------|--------|-----------|
| **Complexity apertures**: Same information rendered at different detail levels; user chooses, not system | Designed | SVC-13: Aperture Renderer |
| **Bidirectional adaptation**: System helps understand (inbound) AND express (outbound) | Designed | TECHNICAL_CONSTRAINTS |
| **No auto-decisions**: System suggests, human decides | Principle | All services |
| **BYOAI**: User can connect their own AI tools to their data—their prosthetic, their choice | Planned | PROJECT_PLAN |

---

## 3. Tools That Grow Quieter

> A cognitive prosthetic succeeds when it can be leaned on when needed and recedes when not. Tools should grow quieter over time as confidence and competence increase.

### How We Achieve This

| Implementation | Status | Reference |
|----------------|--------|-----------|
| **Task-Complete Quiescence**: When you're done, the tool is done with you. No engagement loops. | Designed | PROJECT_PLAN: Bounded Sessions |
| **Bounded sessions**: Sessions have endings. No forever scrolling. | Designed | PROJECT_PLAN: Session Design |
| **No notification harassment**: Notifications only for genuine need | Principle | Session Design |
| **No feeds to scroll**: No passive consumption mode | Principle | Session Design |

---

## 4. The Red Lines

> These are hard stops. We do not build surveillance tools, behavior modification, management interfaces, virtual institutions, or data grabs.

### How We Enforce This

| Red Line | Technical Enforcement | Status |
|----------|----------------------|--------|
| **No surveillance** | Vault architecture: Aristoi cannot read user data. Zero-knowledge design. | Designed |
| **No passive tracking** | All data collection requires explicit end-of-session consent prompt | Designed |
| **No compliance monitoring** | No admin dashboards showing user "productivity" | Principle |
| **No data grabs** | Sequestered vault (Signal model): separately deployed, Aristoi operates but cannot access | Designed |
| **The test** | "If it would be creepy in a group home, it's creepy here" | Principle |

**Technical architecture enforcing red lines:**

```
Vault Service (Sequestered):
├── Separately deployed environment
├── Zero-knowledge: only stores encrypted blobs
├── Aristoi maintains but CANNOT access data
├── User holds all decryption keys
└── Audit log of all access (including by operators)
```

See: PROJECT_PLAN SVC-14, SVC-15, DS-6

---

## 5. Data Sovereignty

> Users control their own data. Local-first. Consent is explicit, affirmative, informed, revocable, granular, and verified.

### How We Achieve This

| Implementation | Status | Reference |
|----------------|--------|-----------|
| **Vault architecture** | Client-side encryption with XChaCha20-Poly1305, Argon2id key derivation | Designed |
| **Keys never leave device** | Vault Client Library runs on user's device, encrypts before sending | Designed |
| **Historical opt-in sharing** | Users can share data retroactively, any scope, any time range | Designed |
| **End-of-session consent prompt** | Every session ends with transparent, no-pressure sharing request | Designed |
| **"Sleep on it"** | No pressure to decide now; data stays in vault regardless | Designed |
| **Revocation vs Deletion** | Clear line: we remove YOU, we don't give back what we LEARNED | Designed |

**Consent prompt principles:**
- Shows exactly what was collected
- Explains why we want it
- "You don't have to decide now" is prominent
- No dark patterns, equal visual weight on all options

See: PROJECT_PLAN: Data Sovereignty Policies, End-of-Session Consent Prompt

---

## 6. Separation of Concerns

> Experience and data are independent layers. Interface is swappable without touching data.

### How We Achieve This

| Implementation | Status | Reference |
|----------------|--------|-----------|
| **Two-layer architecture** | Experience layer (swappable) sits atop Data layer (stable) | Designed |
| **Same web app, different shells** | SvelteKit web app works in Electron (desktop), WKWebView (iOS), WebView (Android) | Designed |
| **Semantic data model** | Content stored with structure, multiple renderings derivable | Designed |
| **API contract** | Clean boundary between layers | Designed |

```
Experience Layer (swappable):
├── Desktop: Electron + SvelteKit
├── Tablet: Native shell + WebView + same SvelteKit
├── Phone: Native shell + WebView + same SvelteKit
└── Future: Voice, ambient, chat...

Data Layer (stable):
├── Event Store (source of truth)
├── Graph Store (CCRM projection)
├── Relational (users, spheres, consent)
└── Vault (encrypted, user-controlled)
```

See: PROJECT_PLAN: Datastore Architecture, Client Application Architecture

---

## 7. Legibility & Introspectability

> The system must be understandable. Audit trails. No hidden operations.

### How We Achieve This

| Implementation | Status | Reference |
|----------------|--------|-----------|
| **Event sourcing** | All mutations are immutable events in append-only log | Designed |
| **Audit Service** | Every access logged, queryable | Designed |
| **Vault audit log** | All access logged, including by Aristoi operators | Designed |
| **"Access your personal data" link** | Users can see what's in their vault anytime | Designed |
| **Share history** | Users can see what they shared, when, to whom | Designed |

See: PROJECT_PLAN: SVC-10 (Audit Service), SVC-15 (get_share_history)

---

## 8. Security as Dignity

> Security is a dignity issue. We're handling personal data from vulnerable populations. One breach destroys trust.

### How We Achieve This

| Implementation | Status | Reference |
|----------------|--------|-----------|
| **Electron security config** | nodeIntegration: false, contextIsolation: true, sandbox: true | Designed |
| **Vault encryption** | XChaCha20-Poly1305 (authenticated), Argon2id (1GB memory-hard) | Designed |
| **Sequestered deployment** | Vault runs in separate environment, no shared resources | Designed |
| **Native keychain integration** | Keys stored in OS keychain (keytar), Secure Enclave where available | Designed |
| **HSM option** | Aristoi's receive key can be in hardware security module (future) | Planned |

See: ADR-004: Security Configuration, PROJECT_PLAN: SVC-14, SVC-15

---

## 9. Open Source & Commons

> Cognitive infrastructure should be a public utility. No rent-seeking on essential cognitive aids.

### How We Achieve This

| Implementation | Status | Reference |
|----------------|--------|-----------|
| **OSS stack** | SvelteKit, PostgreSQL, Electron, libsodium—all open source | Decided |
| **Composition over monolith** | System is built from established OSS tools | Decided |
| **Justifiable choices** | Every tool choice documented: "we use X for Y because Z" | Ongoing |

See: ADR-001, ADR-002, ADR-004

---

## 10. Honest Over Impressive

> Design for service, not impression. No theater of intelligence.

### How We Achieve This

| Implementation | Status | Reference |
|----------------|--------|-----------|
| **Playtest aesthetic** | "Work in progress" is the aesthetic, not an apology | Principle |
| **Charming placeholders** | Unfinished is honest; never broken, just not done yet | Principle |
| **No engagement loops** | No metrics optimizing for time-on-platform | Designed |
| **Clear session endings** | "You're done for now" not "while you're here..." | Designed |

---

## The Mapping (Many-to-Many)

Values and implementations have a many-to-many relationship. One decision serves multiple values; one value requires multiple decisions.

### Technical Decisions → Values Served

| Technical Decision | Values It Serves |
|-------------------|------------------|
| **Vault Architecture** (SVC-14, 15, DS-6) | Data Sovereignty, Red Lines, Security as Dignity, Legibility |
| **Sequestered Deployment** | Red Lines, Data Sovereignty, Security as Dignity |
| **Electron** (ADR-004) | Accessibility First, Security as Dignity, Separation of Concerns |
| **End-of-Session Consent Prompt** | Data Sovereignty, Tools Grow Quieter, Honest Over Impressive |
| **Bounded Sessions** | Tools Grow Quieter, Honest Over Impressive, Prosthetics Not Oracles |
| **Aperture Renderer** (SVC-13) | Prosthetics Not Oracles, Accessibility First, Separation of Concerns |
| **Event Sourcing** (DS-1) | Legibility, Data Sovereignty, Security as Dignity |
| **Two-Layer Architecture** | Separation of Concerns, Prosthetics Not Oracles, Accessibility First |
| **Historical Opt-In Sharing** | Data Sovereignty, Tools Grow Quieter, Honest Over Impressive |
| **Native Keychain Integration** | Security as Dignity, Data Sovereignty |
| **Responsive Design** | Accessibility First, Separation of Concerns |
| **Data Intake Service** (SVC-16) | Data Sovereignty, Legibility |

### Values → Technical Decisions Required

| Value | Decisions That Implement It |
|-------|----------------------------|
| **Disability is Expertise** | Electron, Responsive Design, Aperture Renderer, Tablets |
| **Prosthetics Not Oracles** | Aperture Renderer, Bounded Sessions, Two-Layer Architecture, BYOAI |
| **Tools Grow Quieter** | Bounded Sessions, End-of-Session Prompt, Historical Opt-In |
| **Red Lines** | Sequestered Vault, Zero-Knowledge Design, Audit Logging |
| **Data Sovereignty** | Vault Architecture, Historical Opt-In, Consent Prompt, Event Sourcing, Data Intake |
| **Separation of Concerns** | Two-Layer Architecture, Electron, Responsive Design, Aperture Renderer |
| **Legibility** | Event Sourcing, Audit Service, Share History, Vault Audit Logs |
| **Security as Dignity** | Vault Encryption, Keychain, Sequestered Deployment, Electron Security |
| **Open Source** | SvelteKit, PostgreSQL, Electron, libsodium |
| **Honest Over Impressive** | Bounded Sessions, No Engagement Loops, End-of-Session Prompt |

### Architectural Clusters

Some technical decisions cluster together because they serve overlapping values:

```
VAULT CLUSTER (Data Sovereignty + Red Lines + Security + Legibility)
├── Vault Service (SVC-14)
├── Vault Client Library (SVC-15)
├── Sequestered Deployment
├── Client-Side Encryption
├── Historical Opt-In
└── Data Intake Service (SVC-16)

SESSION CLUSTER (Tools Grow Quieter + Honest + Prosthetics)
├── Bounded Sessions
├── End-of-Session Consent Prompt
├── Task-Complete Quiescence
└── No Engagement Loops

ACCESSIBILITY CLUSTER (Disability is Expertise + Separation + Prosthetics)
├── Electron (consistent Chromium a11y)
├── Responsive Design
├── Aperture Renderer
└── Tablet-First Mobile UX

LEGIBILITY CLUSTER (Legibility + Security + Data Sovereignty)
├── Event Sourcing (DS-1)
├── Audit Service (SVC-10)
├── Share History
└── Access Logging
```

---

## What's Not Yet Implemented

| Value | Gap | Priority |
|-------|-----|----------|
| BYOAI | Integration points not specified | Phase 2+ |
| Voice/ambient interfaces | Only web + native shells designed | Future |
| Full accessibility testing | Need automated a11y in CI | Phase 0 |
| User preference learning | "Keyboard test" personalization | Future |

---

## How to Use This Document

**When proposing a feature:** Find which value it serves. If it doesn't serve a stated value, question whether we should build it.

**When making a technical decision:** Show which value it implements. The technical docs are "how we achieve [value]."

**When something feels wrong:** Check it against the red lines. If it would be creepy in a group home, it's creepy here.

---

## Companion Document

This values-first view exists in productive tension with [PROJECT_PLAN.md](planning/PROJECT_PLAN.md), which maps the same work from a technical roadmap perspective. The values document prevents technical drift from purpose; the technical plan grounds values in implementation reality. Both views are necessary—they keep each other honest.
