# Project Coherence & Feasibility Assessment

**Date:** 2026-02-01
**Status:** Planning phase, no implementation yet

---

## Executive Summary

The project has a **strong conceptual foundation** with clear principles and a novel approach (CCRM as living knowledge graph). However, there are **significant tensions** between ambition and feasibility, and several **critical integration points** remain underspecified.

**Overall Assessment:** Coherent vision, feasible MVP if scope is ruthlessly controlled, high risk of scope creep given the breadth of concerns.

---

## Coherence Checklist

### ✅ What's Well-Defined

| Area | Status | Notes |
|------|--------|-------|
| Core philosophy | ✅ Complete | CLAUDE.md, principles clear and actionable |
| CCRM conceptual model | ✅ Complete | 4 layers, multi-perspective, well-articulated |
| Contribution flow | ✅ Complete | 5 stages documented |
| Query/introspection model | ✅ Complete | Apertures, sphere boundaries |
| Consent model | ✅ Complete | Explicit, auditable, revocable, re-optable |
| Personal Data Vault crypto | ✅ Complete | Serious threat model, strong primitives |
| Backend architecture options | ✅ Complete | 5 options with clear trade-offs |
| Data model (entities) | ✅ Complete | User, Sphere, Contribution, ConsentRecord |
| Phase 0 use case (expert feedback) | ✅ Complete | UC-001: First use case, proves system works |

### ⚠️ What's Partially Defined

| Area | Status | Gap |
|------|--------|-----|
| Probabilistic layer | ⚠️ Conceptual | No concrete integration with data model |
| Schema evolution | ⚠️ Conceptual | How do new types actually emerge and validate? |
| Multi-channel integration | ⚠️ Listed | No protocol spec for SMS/Telegram/etc. |
| Aperture rendering | ⚠️ Rules only | No algorithm for summarization |
| BYOAI integration | ⚠️ Mentioned | No interface defined |
| Suggestion engine | ⚠️ Mentioned | No algorithm or approach specified |
| Validation feedback loops | ⚠️ Conceptual | How does validation actually update confidence? |

### ❌ What's Not Defined

| Area | Impact |
|------|--------|
| Authentication flow details | Medium - Lucia Auth chosen, but no specifics |
| Deployment architecture | High - Docker mentioned, but no infrastructure |
| Testing strategy | High - Mentioned adversarial testing, no plan |
| Migration/versioning | Medium - Event schema versioning not addressed |
| Error handling | Medium - What happens when things fail? |
| Rate limiting/abuse prevention | Medium - No discussion |
| Monitoring/observability | Low for MVP, high for production |
| Accessibility implementation | High - Core principle, no concrete approach |
| Onboarding flow | High - Critical for target users, not designed |

---

## Feasibility Assessment

### Technical Feasibility

| Component | Feasibility | Risk | Notes |
|-----------|-------------|------|-------|
| Event-sourced backend | ✅ High | Low | Well-understood pattern |
| Graph storage (PostgreSQL+AGE) | ✅ High | Low | Mature technology |
| Client-side encryption (libsodium) | ✅ High | Low | Battle-tested library |
| Argon2id (1GB memory) | ⚠️ Medium | Medium | May be slow/impossible on some devices |
| Multi-channel (SMS/Telegram) | ✅ High | Low | APIs exist, integration straightforward |
| Probabilistic inference | ⚠️ Medium | Medium | Bayesian updates simple, complex models hard |
| Real-time subscriptions | ✅ High | Low | WebSockets/SSE well-supported |
| Offline-first with sync | ❌ Low | High | CRDT graphs are genuinely hard |
| Voice input | ⚠️ Medium | Medium | APIs exist, accuracy varies |
| Natural language query | ⚠️ Medium | Medium | LLM integration doable, quality uncertain |

### Resource Feasibility

| Concern | Assessment |
|---------|------------|
| Team size required | Unknown - no implementation team discussed |
| Timeline | Not estimated (per instructions, but planning needs this) |
| Budget | Unknown |
| External dependencies | Moderate - libsodium, graph DB, auth library |

### Principle Feasibility

| Principle | Implementation Challenge |
|-----------|-------------------------|
| "From Clay Shirky to Down syndrome" | **Very High** - This is the core challenge. No concrete UX approach yet. |
| "No backdoors" | **Achievable** - Crypto architecture supports this |
| "Tools that grow quieter" | **Medium** - Requires usage data to tune, but we're limiting telemetry |
| "Playtest aesthetic" | **Low risk** - Mindset, not technology |
| "Task-complete quiescence" | **Medium** - Requires discipline, not technology |

---

## Internal Contradictions & Tensions

### 1. Data Sovereignty vs. Shared Understanding

**Tension:** We want users to fully control their data AND we want to build collaborative knowledge graphs.

**Current resolution:** Personal Data Vault for telemetry; CCRM contributions are explicitly shared.

**Gap:** What about the boundary? If Alice's contribution references Bob's concern, and Bob revokes, what happens to Alice's contribution? Not specified.

### 2. Strong Crypto vs. Accessibility

**Tension:** 1GB Argon2id is strong but may be prohibitive on low-end devices used by some target users.

**Current resolution:** "Adjust down with warning" - but this weakens security for most vulnerable users.

**Possible fix:** Hardware key support as primary for high-security, simpler passphrase for low-end devices with explicit trade-off communication.

### 3. Probabilistic Model vs. CCRM Data Model

**Tension:** SYSTEM_REQUIREMENTS.md defines `Contribution` with no probabilistic fields. PROBABILISTIC_MODELS.md describes edges as distributions.

**Resolution needed:** Reconcile the data models. Either Contribution gets distribution fields, or probabilistic layer is truly separate.

### 4. Event-Sourced vs. Graph DB

**Tension:** ADR-003 recommends event-sourced API, but SYSTEM_REQUIREMENTS describes direct graph entities.

**Resolution needed:** Clarify if the Contribution entity IS the event, or if there's a separate event schema.

### 5. MVP Simplicity vs. Foundational Requirements

**Tension:** We want to ship fast, but Personal Data Vault crypto is non-negotiable and complex.

**Resolution:** Accept that MVP will take longer because vault is foundational, not optional.

---

## Key Technical Challenges

### 1. Aperture Summarization

**Problem:** "Simple" aperture needs to render complex content in 2 sentences without losing meaning.

**Why it's hard:**
- Summarization is an open problem
- Context-dependent (what's simple for whom?)
- Can't use external LLMs without consent issues

**Approaches not yet evaluated:**
- Rule-based templates (limited but predictable)
- Local small models (uncertain quality)
- Pre-authored summaries (doesn't scale)
- User-authored simple versions (burden on contributors)

### 2. Schema Evolution Validation

**Problem:** How do new node/edge types "emerge from usage" and get "validated into the schema"?

**What's specified:** The concept.

**What's not specified:**
- What triggers a type proposal?
- Who validates? How many validations needed?
- What prevents schema pollution?
- How do we handle invalid types already in use?

### 3. Confidence Update Mechanics

**Problem:** PROBABILISTIC_MODELS describes distributions, but no concrete update rules.

**Questions:**
- What's the prior for a new edge?
- How much does one confirmation change confidence?
- How do we weight validators (expertise? stake?)
- When does an edge get removed vs. just low confidence?

### 4. Cross-Sphere Reference Permissions

**Problem:** Sphere A can reference Sphere B "if permissions allow" - but what are the permissions?

**Questions:**
- Can I reference a node I can't see?
- If I lose access to Sphere B, what happens to my references?
- Are cross-sphere references visible in both spheres?

### 5. Offline/Sync Conflict Resolution

**Problem:** We aspire to local-first but defer it. When we do it, CRDT graphs are hard.

**Why it's hard:**
- Graph structure has complex invariants
- Merging perspectives can create semantic nonsense
- Consent revocation during offline is especially thorny

### 6. Vault Key Loss Recovery

**Problem:** "Key loss = data loss" is a feature, but target users may be more likely to lose keys.

**Considerations:**
- Support person key escrow? (Violates principles)
- Social recovery (Shamir secret sharing)? (Complex)
- Graceful degradation (lose history, keep going)? (Possible)

### 7. Performance at Scale (Graph + Events)

**Problem:** Event-sourced graph with temporal queries on large graphs.

**Questions not answered:**
- How big will the event log get?
- How fast can we rebuild projections?
- Do we need materialized views? When do we rebuild?

---

## Open Questions Consolidated

### Architecture

1. **TypeDB vs PostgreSQL+AGE?** - Needs evaluation with actual data patterns
2. **GraphQL vs REST?** - GraphQL natural for graphs but adds complexity
3. **Event schema versioning?** - How do we evolve event shapes?
4. **Projection rebuild strategy?** - On-demand? Scheduled? Incremental?

### Data Model

5. **Probabilistic fields in Contribution?** - Or separate layer?
6. **Cross-sphere reference model?** - Permission structure needed
7. **Revocation cascade rules?** - What happens to dependent data?
8. **Schema validation threshold?** - How many confirmations to accept new type?

### Security

9. **Argon2 on constrained devices?** - Acceptable minimums?
10. **Hardware key ceremonies?** - How do we generate Aristoi's keypairs?
11. **Quantum resistance timeline?** - When do we migrate?

### UX (not experience layer, but backend-relevant)

12. **Summarization approach?** - Algorithm for aperture rendering
13. **Suggestion engine algorithm?** - How do we propose edges?
14. **Validation prompting strategy?** - How often? Which edges?

### Operations

15. **Monitoring strategy?** - What do we watch?
16. **Backup/recovery for server data?** - (Not vault, that's user-controlled)
17. **Multi-region deployment?** - Ever? What are the data sovereignty implications?

### Governance

18. **Schema governance?** - Who can accept new types?
19. **Abuse/bad-faith contributions?** - How do we handle?
20. **Admin access audit?** - How transparent?

---

## Risk Register

| Risk | Likelihood | Impact | Mitigation |
|------|------------|--------|------------|
| Scope creep | High | High | Ruthless MVP scoping, defer everything possible |
| Target user exclusion | Medium | Critical | Test with real users early and often |
| Crypto complexity blocks MVP | Medium | High | Vault is foundational; accept timeline impact |
| Performance issues at scale | Low (MVP) | Medium | Design for it, don't build until needed |
| Schema pollution | Medium | Medium | Validation thresholds, governance |
| Team doesn't materialize | Unknown | Critical | Can't assess without knowing team |
| Principles compromised for shipping | Medium | High | Red lines are red lines; slower is acceptable |

---

## Recommendations

### Immediate

1. **Build Phase 0 (expert feedback collection)** - First use case, proves foundation works
2. **Reconcile data models** - SYSTEM_REQUIREMENTS vs PROBABILISTIC_MODELS
3. **Spec schema evolution** - Concrete rules for type emergence
4. **Spec confidence updates** - Concrete Bayesian update rules
5. **Define cross-sphere permissions** - Before implementation starts

### Before Implementation

5. **Prototype aperture summarization** - Validate approach is feasible
6. **Test Argon2 on target devices** - Confirm 1GB is achievable or set acceptable minimum
7. **Design onboarding flow** - Critical for target users, currently unspecified
8. **Create accessibility checklist** - Concrete WCAG+ requirements for this user base

### Ongoing

9. **User testing from day one** - Playtest aesthetic means real users immediately
10. **Track open questions** - This list should shrink, not grow
11. **Update docs with decisions** - Coherence requires documentation discipline

---

## Conclusion

The project is **conceptually coherent** - the principles, CCRM model, and consent architecture fit together well. The Personal Data Vault crypto is serious and credible.

The project is **feasible for MVP** if:
- Scope is tightly controlled (Phase 1 from SYSTEM_REQUIREMENTS)
- Probabilistic layer is deferred or simplified (point estimates first)
- Offline-first/sync is deferred
- Aperture rendering uses simple rules, not ML

**Key risk:** The ambition to serve users "from Clay Shirky to Down syndrome" is the hardest part. Technology can be built. Inclusive UX that doesn't condescend is a design challenge that requires iteration with real users, not just specs.

**Recommendation:** Start with Phase 0 (expert feedback collection) - the system's first job is making itself reviewable. If experts can use the tool to critique the tool, everything else follows.
