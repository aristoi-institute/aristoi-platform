# Project Coherence & Feasibility Assessment

**Date:** 2026-02-02
**Status:** Planning phase, no implementation yet
**Revision:** 3 (post-vault redesign, post-data-sovereignty policies)

---

## Executive Summary

The project has reached a **high level of architectural coherence**. Major decisions are documented and consistent.

**Since last assessment:**
- Vault redesigned as sequestered service (Signal model)
- Historical opt-in sharing model defined
- Deletion model clarified (remove you, not what we learned)
- Native app architecture specified
- Concrete datastores (DS-1 through DS-7) defined
- Concrete services (SVC-1 through SVC-15) specified
- Build order established
- Dispute resolution model added

**Current state:**
- Core abstraction: ✅ Complete
- Data model: ✅ Complete
- Service architecture: ✅ Complete
- Data sovereignty: ✅ Complete (vault, sharing, deletion)
- Deployment architecture: ✅ Complete (two environments)
- Client architecture: ✅ Complete (native app + webview)

**Remaining gaps:**
- No implementation yet
- Onboarding flow not designed
- BYOAI integration not specified
- Accessibility testing not done

**Overall Assessment:** Ready for Phase 0 implementation. Architecture is coherent and complete enough to build.

---

## Coherence Checklist

### ✅ What's Well-Defined

| Area | Document | Status |
|------|----------|--------|
| Core abstraction | CORE_ABSTRACTION.md | ✅ Unifying pattern for all projects |
| Philosophy | CLAUDE.md | ✅ Principles actionable |
| CCRM model | CCRM.md | ✅ 4 layers, multi-perspective |
| Contribution flow | CONTRIBUTION_SYSTEM.md | ✅ 5 stages |
| Query/introspection | QUERY_SYSTEM.md | ✅ Apertures, sphere boundaries |
| Consent model | CONSENT_AND_DATA_SOVEREIGNTY.md | ✅ Explicit, auditable, revocable |
| Personal Data Vault | PERSONAL_DATA_VAULT.md | ✅ Sequestered, zero-knowledge |
| Dispute resolution | DISPUTE_RESOLUTION.md | ✅ 6 levels, consent-based |
| Backend architecture | ADR-003 | ✅ Event-sourced + graph projection |
| Datastores | PROJECT_PLAN.md | ✅ DS-1 through DS-7 specified |
| Services | PROJECT_PLAN.md | ✅ SVC-1 through SVC-15 specified |
| Data sovereignty | PROJECT_PLAN.md | ✅ Historical sharing, deletion model |
| Client architecture | PROJECT_PLAN.md | ✅ Native app + embedded webview |
| Phase 0 use case | UC-001-EXPERT-FEEDBACK.md | ✅ Expert feedback collection |
| Deployment | PROJECT_PLAN.md | ✅ Two environments (main + vault) |
| Build order | PROJECT_PLAN.md | ✅ 5 stages defined |

### ⚠️ What's Partially Defined

| Area | Gap | Impact |
|------|-----|--------|
| Probabilistic layer | Point estimates only | Low - deferred by design |
| Aperture rendering | Template-based, no AI yet | Medium |
| BYOAI integration | Interface not specified | Low for MVP |
| Multi-channel (SMS/etc) | Listed but no protocol | Low for MVP |

### ❌ What's Not Defined

| Area | Impact | Notes |
|------|--------|-------|
| Onboarding flow | High | Critical for target users |
| Accessibility implementation | High | Principles defined, need concrete approach |
| Argon2id on constrained devices | Medium | Need testing on target devices |
| Monitoring/observability | Medium | Not discussed |
| Rate limiting | Medium | Not discussed |

---

## Architecture Coherence

### Vault Architecture: ✅ Coherent

The vault has a clear, defensible architecture:

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                    VAULT ARCHITECTURE (Signal Model)                         │
│                                                                             │
│  Separately deployed from main application                                  │
│  Aristoi operates but cryptographically cannot access                       │
│                                                                             │
│  What Aristoi CAN do:           What Aristoi CANNOT do:                    │
│  • Deploy, update, patch        • Read any vault content                    │
│  • Monitor health               • Decrypt any blob                          │
│  • Back up encrypted blobs      • Access key material                       │
│  • Delete on user request       • Comply with decryption orders             │
│                                                                             │
│  Key material stays on client devices, derived from user passphrase        │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

**Coherence check:** ✅ Consistent across PERSONAL_DATA_VAULT.md, PROJECT_PLAN.md

### Data Sovereignty: ✅ Coherent

Clear policies for sharing and deletion:

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                    DATA SOVEREIGNTY MODEL                                    │
│                                                                             │
│  HISTORICAL OPT-IN SHARING                                                  │
│  • User accumulates data privately                                          │
│  • Can share historical data retroactively (any time range)                 │
│  • Trust builds over time                                                   │
│  • Granular: by time, record type, purpose                                  │
│                                                                             │
│  REVOCATION vs DELETION                                                     │
│  • Revocation = stop future sharing (data stays in vault)                   │
│  • Deletion = remove you from system (you-shaped hole remains)              │
│                                                                             │
│  THE LINE                                                                   │
│  • We remove YOU from the system                                            │
│  • We don't give back what we LEARNED                                       │
│  • You don't own what other people learn from you                           │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

**Coherence check:** ✅ Consistent across PERSONAL_DATA_VAULT.md, PROJECT_PLAN.md, CONSENT_AND_DATA_SOVEREIGNTY.md

### Service Architecture: ✅ Coherent

15 services with clear boundaries:

| Service | Responsibility | Standalone |
|---------|----------------|------------|
| SVC-1 Event Store | Append-only log | Yes |
| SVC-2 Graph Service | Node/edge CRUD | Yes |
| SVC-3 Projector | Event → Graph sync | Yes |
| SVC-4 Contribution Service | Contribution lifecycle | Yes |
| SVC-5 Query Service | Graph traversal | Yes |
| SVC-6 Sphere Service | Sphere management | Yes |
| SVC-7 Attribution Service | Credit tracking | Yes |
| SVC-8 Consent Service | Consent management | Yes |
| SVC-9 Identity Service | SSO + MFA | Yes |
| SVC-10 Validation Service | Human-in-loop | Yes |
| SVC-11 Dispute Service | Conflict resolution | Yes |
| SVC-12 Audit Service | Tamper-evident log | Yes |
| SVC-13 Aperture Renderer | Complexity adaptation | Yes |
| SVC-14 Vault Service | Encrypted blob storage | Yes (separate deployment) |
| SVC-15 Vault Client Library | Client-side crypto | Yes |

**Coherence check:** ✅ Each service has defined inputs, outputs, and datastores

### Datastore Architecture: ✅ Coherent

7 datastores with clear separation:

| Datastore | Type | Location |
|-----------|------|----------|
| DS-1 Event Log | Append-only | Main app |
| DS-2 Graph Store | PostgreSQL+AGE | Main app |
| DS-3 Relational | PostgreSQL | Main app |
| DS-4 Key-Value Cache | Redis | Main app |
| DS-5 Document/Blob | Object storage | Main app |
| DS-6 Vault Store | PostgreSQL | **Sequestered** |
| DS-7 Client State | IndexedDB/localStorage | Client |

**Coherence check:** ✅ Clear ownership per service

---

## Remaining Tensions

### 1. Strong Crypto vs. Accessibility

**Tension:** 1GB Argon2id may be slow on low-end devices used by target users.

**Status:** Acknowledged, not tested.

**Proposed Resolution:**
- Test on representative devices before Phase 2
- Tiered approach with explicit warnings for lower security
- Hardware key option for those who want stronger security

### 2. Native App vs. Web Accessibility

**Tension:** Native app wrapper may have different accessibility characteristics than pure web.

**Status:** Not tested.

**Proposed Resolution:**
- Choose framework with strong accessibility support (Tauri/Electron)
- Test with screen readers early
- Maintain web app accessibility in embedded WebView

### 3. Cognitive Diversity vs. Single UX

**Tension:** Serving users with genuinely different cognitive processing needs radical adaptation.

**Status:** Aperture system designed, not implemented or tested.

**Note:** This remains the hardest challenge. Technology is tractable; inclusive UX requires iteration with real users.

---

## Feasibility Assessment

### Phase 0: Expert Feedback Collection

**Feasibility:** HIGH

Required components:
- SVC-1 Event Store ✅ Defined
- SVC-2 Graph Service ✅ Defined
- SVC-4 Contribution Service ✅ Defined
- SVC-5 Query Service ✅ Defined
- SVC-9 Identity Service ✅ Defined
- DS-1, DS-2, DS-3 ✅ Defined

Not required yet:
- Vault (Phase 2)
- BYOAI (Phase 3+)
- Probabilistic layer (deferred)

**Blocking questions:** None. Ready to implement.

### Phase 1: Board Participation

**Feasibility:** HIGH

Additional components needed:
- SVC-8 Consent Service
- SVC-10 Validation Service
- SVC-13 Aperture Renderer
- DS-4 Cache

**Blocking questions:**
- Onboarding flow for diverse users (needs design)
- Aperture UX (needs prototyping)

### Phase 2: Personal Data Vault

**Feasibility:** MEDIUM

Required:
- SVC-14 Vault Service (separate deployment)
- SVC-15 Vault Client Library
- DS-6 Vault Store
- Argon2id testing on target devices

**Blocking questions:**
- Passphrase recovery approach (needs decision)
- Vault UX (opaque blobs vs. visible content)
- Deployment isolation level (needs specification)

---

## Risk Register (Updated)

| Risk | Likelihood | Impact | Mitigation |
|------|------------|--------|------------|
| Onboarding excludes target users | High | Critical | Design with users before building |
| Crypto UX too complex | Medium | High | Progressive disclosure, support flow |
| Native app accessibility issues | Medium | High | Early testing with screen readers |
| Vault passphrase loss | Medium | High | Social recovery or graceful degradation |
| Scope creep | High | High | Phase 0 gate before Phase 1 |
| Single instance failure (MVP) | High | Medium | Accept for Phase 0/1, documented recovery |
| Team doesn't materialize | Unknown | Critical | Can't assess without team |

---

## Open Questions (Consolidated)

### Architecture (3)

1. **Deployment isolation for vault?** - Separate VPC? Cloud account? Provider?
2. **Vault operator access controls?** - Who can deploy? How prevent logging?
3. **Monitoring stack?** - What to instrument?

### UX (4)

4. **Onboarding flow?** - Critical for target users
5. **Aperture discovery UX?** - How users find/switch complexity levels
6. **Support person mode?** - What does "helping without substituting" look like?
7. **Vault visibility?** - Should users see what's in vault easily?

### Security (3)

8. **Argon2id on constrained devices?** - Need testing
9. **Passphrase recovery approach?** - Social recovery? Graceful degradation?
10. **Key ceremonies?** - Aristoi sharing key generation/protection

### Operations (2)

11. **Backup strategy?** - Server data (not vault)
12. **Incident response?** - On-call, escalation

---

## Recommendations

### Before Phase 0 Implementation

1. **Design onboarding flow** - First-run experience for diverse users
2. **Create accessibility checklist** - WCAG 2.1 AA + cognitive accessibility
3. **Decide deployment target** - Cloud provider, infrastructure

### During Phase 0 Implementation

4. **Test with real experts** - Security and disability experts
5. **Iterate on aperture UX** - Based on expert feedback
6. **Document recovery procedure** - For single-instance failure

### Before Phase 1

7. **Design support person mode** - Helping without substituting
8. **Prototype aperture rendering** - Template-based initially
9. **Test with IDD users** - From day one of Phase 1

### Before Phase 2

10. **Test Argon2id on target devices** - Identify minimum viable parameters
11. **Decide passphrase recovery approach** - Social recovery or graceful degradation
12. **Specify vault deployment isolation** - Separate VPC/account

---

## Conclusion

**The project is ready for Phase 0 implementation.**

Architecture is coherent:
- Core abstraction unifies all projects
- Vault separation is clear (sequestered, zero-knowledge)
- Data sovereignty is well-defined (historical sharing, honest deletion)
- Service boundaries are clean
- Build order is specified

Remaining work is UX and operations, not architecture:
- Onboarding flow needs design
- Accessibility needs testing
- Monitoring needs specification

**Recommendation:** Start Phase 0. Build expert feedback collection. Use it to prove the system works. The recursive constraint (tool builds itself) will surface issues early.

**Key insight from this planning phase:** The data sovereignty model is now honest and defensible. "You don't own what other people learn from you" is the right line. The vault architecture (Signal model) makes it enforceable.
