# Aristoi Platform: Implementation Status

**Status:** Active
**Last Updated:** 2026-02-02

This document shows **what we've built and decided**. It maps technical decisions to the values they serve.

For the values themselves, see [VALUES.md](VALUES.md).
For what's coming next, see [PROJECT_PLAN.md](planning/PROJECT_PLAN.md).

---

## Architecture Overview

```
┌─────────────────────────────────────────────────┐
│           Experience/Interface Layer            │
│  (swappable, composable, adaptable per user)    │
│   Desktop → Tablet → Phone → Voice → ???        │
└─────────────────────────────────────────────────┘
                          │ API / Contract
┌─────────────────────────────────────────────────┐
│              Data/Information Layer             │
│    (stable, semantic, presentation-agnostic)    │
│   Content, decisions, context, permissions      │
└─────────────────────────────────────────────────┘
```

---

## Decisions Made

### Client Application ([ADR-004](strategic/decisions/ADR-004-client-application.md))

| Decision | Choice | Values Served |
|----------|--------|---------------|
| Desktop shell | **Electron** | Accessibility (consistent Chromium), Security |
| Mobile shell | **Native + WebView** | Accessibility, Separation of Concerns |
| Web framework | **SvelteKit** | Simplicity, Progressive Enhancement |
| Same app, different shells | Yes | Separation of Concerns |

**Why Electron over Tauri:** Chromium has consistent accessibility across all platforms. Tauri uses system webviews which vary in screen reader support.

→ [Full decision record](strategic/decisions/ADR-004-client-application.md) | [Platform matrix](strategic/decisions/ADR-004-client-application.md#platform-matrix)

### Technology Stack ([ADR-001](strategic/decisions/ADR-001-technology-stack.md))

| Component | Choice | Values Served |
|-----------|--------|---------------|
| Framework | **SvelteKit** | Simplicity, Accessibility |
| Styling | **Tailwind CSS** | Consistency, Accessibility utilities |
| Components | **Bits UI + custom** | Accessibility (headless), Control |
| Database | **PostgreSQL** | Proven, Legibility |
| ORM | **Drizzle** | Type-safe, Lightweight |
| Auth | **Lucia Auth** | Simplicity, Control |

→ [Full decision record](strategic/decisions/ADR-001-technology-stack.md) | [Tool composition strategy](strategic/decisions/ADR-002-tool-composition.md)

### Data Architecture

| Store | Purpose | Implementation |
|-------|---------|----------------|
| Event Log (DS-1) | Source of truth, immutable | PostgreSQL append-only table |
| Graph Store (DS-2) | CCRM projection, traversal | Derived from event log |
| Relational (DS-3) | Users, spheres, consent | PostgreSQL |
| Key-Value (DS-4) | Session cache, rate limiting | Redis or PostgreSQL |
| Document/Blob (DS-5) | Attachments, exports | S3-compatible |
| Encrypted Vault (DS-6) | User-controlled data | Client-side encryption, sequestered |

→ [Full datastore specs](planning/PROJECT_PLAN.md#datastore-architecture) | [Backend architecture options](strategic/decisions/ADR-003-architecture-options.md)

### Vault Architecture

```
Vault Service (Sequestered):
├── Separately deployed environment
├── Zero-knowledge: only stores encrypted blobs
├── Aristoi maintains but CANNOT access data
├── User holds all decryption keys
└── Audit log of all access (including by operators)

Vault Client Library:
├── Runs on user's device
├── XChaCha20-Poly1305 encryption
├── Argon2id key derivation (1GB memory-hard)
├── Keys stored in OS keychain (Keychain, Credential Manager)
└── Never sends unencrypted data
```

**Values served:** Data Sovereignty, Red Lines, Security as Dignity, Legibility

→ [Vault conceptual model](context/PERSONAL_DATA_VAULT.md) | [Consent model](context/CONSENT_AND_DATA_SOVEREIGNTY.md) | [Service specs](planning/PROJECT_PLAN.md#svc-14-vault-service)

### Session Design

| Pattern | Implementation | Values Served |
|---------|----------------|---------------|
| Bounded sessions | Sessions have explicit endings | Tools Grow Quieter |
| End-of-session consent | Transparent, no-pressure data sharing prompt | Data Sovereignty, Honest |
| Task-complete quiescence | When done, tool releases you | Tools Grow Quieter |
| No engagement loops | No feeds, no manufactured activity | Honest Over Impressive |

---

## Value → Implementation Mapping

| Value | How We Implement It |
|-------|---------------------|
| **Disability is Expertise** | Electron (consistent a11y), tablets prioritized, recursive constraint (tool usable to build itself) |
| **Prosthetics Not Oracles** | Complexity apertures (SVC-13), user chooses detail level, BYOAI |
| **Tools Grow Quieter** | Bounded sessions, no notifications by default, task-complete quiescence |
| **Red Lines** | Sequestered vault, zero-knowledge design, no admin dashboards |
| **Data Sovereignty** | Client-side encryption, end-of-session consent, historical opt-in, revocation support |
| **Separation of Concerns** | Two-layer architecture, same app different shells, semantic data model |
| **Legibility** | Event sourcing, audit service (SVC-10), share history, vault audit logs |
| **Security as Dignity** | Vault encryption, native keychain, Electron sandbox, sequestered deployment |
| **Open Source** | SvelteKit, PostgreSQL, Electron, libsodium—all OSS |
| **Honest Over Impressive** | Playtest aesthetic, no engagement loops, clear session endings |
| **Task-Complete Quiescence** | Bounded sessions, no feeds, tool releases you when done |

---

## Architectural Clusters

Technical decisions cluster around overlapping values:

```
VAULT CLUSTER (Data Sovereignty + Red Lines + Security + Legibility)
├── Vault Service (SVC-14)
├── Vault Client Library (SVC-15)
├── Data Intake Service (SVC-16)
├── Sequestered Deployment
├── Client-Side Encryption
└── Historical Opt-In Sharing

SESSION CLUSTER (Tools Grow Quieter + Honest + Prosthetics)
├── Bounded Sessions
├── End-of-Session Consent Prompt
├── Task-Complete Quiescence
└── No Engagement Loops

ACCESSIBILITY CLUSTER (Disability is Expertise + Separation + Prosthetics)
├── Electron (consistent Chromium a11y)
├── Native shells with WebView (mobile)
├── Responsive Design (tablet-first)
└── Aperture Renderer (SVC-13)

LEGIBILITY CLUSTER (Legibility + Security + Data Sovereignty)
├── Event Sourcing (DS-1)
├── Audit Service (SVC-10)
├── Share History
└── Vault Access Logging
```

---

## Services Specified

| Service | Responsibility | Status |
|---------|----------------|--------|
| SVC-01: Identity | User authentication, profiles | Specified |
| SVC-02: Spheres | Workspaces, membership | Specified |
| SVC-03: Contribution Intake | Five-stage input flow | Specified |
| SVC-04: Consent | Manage consent records | Specified |
| SVC-05: Query | Retrieve from CCRM | Specified |
| SVC-06: Notification | In-app + email | Specified |
| SVC-07: Session | Manage user sessions | Specified |
| SVC-08: Delegation | Delegated access | Specified |
| SVC-09: Task Coordinator | Task lifecycle | Specified |
| SVC-10: Audit | Access logging | Specified |
| SVC-11: Export | Data export bundles | Specified |
| SVC-12: Event Processor | Event log → projections | Specified |
| SVC-13: Aperture Renderer | Complexity levels | Specified |
| SVC-14: Vault Service | Encrypted blob storage | Specified |
| SVC-15: Vault Client Library | Client-side encryption | Specified |
| SVC-16: Data Intake | Receive shared vault data | Specified |

→ [Full service specifications](planning/PROJECT_PLAN.md#standalone-services)

---

## What's Not Yet Built

| Gap | Priority | Notes |
|-----|----------|-------|
| BYOAI integration points | Phase 2+ | Users connect own AI tools |
| Voice/ambient interfaces | Future | Only web + native shells now |
| Automated a11y testing | Phase 0 | Should be in CI |
| User preference learning | Future | "Keyboard test" personalization |
| Matrix integration | Phase 2 | Richer real-time messaging |
| Local-first sync | Phase 3 | PowerSync or ElectricSQL |

---

## Decision Records

All architecture decisions are documented in ADRs:

| ADR | Decision | Status |
|-----|----------|--------|
| [ADR-001](strategic/decisions/ADR-001-technology-stack.md) | Technology stack | Proposed |
| [ADR-002](strategic/decisions/ADR-002-tool-composition.md) | Build vs integrate vs fork | Proposed |
| [ADR-003](strategic/decisions/ADR-003-architecture-options.md) | Backend architecture | Proposed |
| [ADR-004](strategic/decisions/ADR-004-client-application.md) | Client application | Decided |

---

> **Core Planning Documents:**
> - [VALUES.md](VALUES.md) — Why we build
> - [IMPLEMENTATION.md](IMPLEMENTATION.md) — What we've built (this document)
> - [PROJECT_PLAN.md](planning/PROJECT_PLAN.md) — What's next
> - [COST.md](COST.md) — What it costs
