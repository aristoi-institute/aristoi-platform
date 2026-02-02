# Project Coherence & Feasibility Assessment

**Date:** 2026-02-02
**Status:** Planning phase, no implementation yet
**Revision:** 2 (post-Core Abstraction, post-Phase 0)

---

## Executive Summary

The project now has a **strong unifying abstraction**: fully inclusive collaboration toward shared goals. Every Aristoi project is an instance of this pattern. This significantly improves conceptual coherence.

**What's improved since last assessment:**
- Core abstraction defined (CORE_ABSTRACTION.md)
- Phase 0 use case specified (expert feedback collection)
- Recursive proof: the tool's first job is making itself reviewable

**What remains unaddressed:**
- Redundancy and fault tolerance
- Scalability architecture
- Data model reconciliation (SYSTEM_REQUIREMENTS vs PROBABILISTIC_MODELS)
- Concrete implementation path

**Overall Assessment:** Conceptually coherent. Feasible MVP if scope is tightly controlled. **Critical gap: no redundancy/scalability design.**

---

## Coherence Checklist

### ✅ What's Well-Defined

| Area | Document | Status |
|------|----------|--------|
| Core abstraction | CORE_ABSTRACTION.md | ✅ Complete - unifying pattern for all projects |
| Core philosophy | CLAUDE.md | ✅ Complete - principles actionable |
| CCRM conceptual model | CCRM.md | ✅ Complete - 4 layers, multi-perspective |
| Contribution flow | CONTRIBUTION_SYSTEM.md | ✅ Complete - 5 stages |
| Query/introspection model | QUERY_SYSTEM.md | ✅ Complete - apertures, sphere boundaries |
| Consent model | CONSENT_AND_DATA_SOVEREIGNTY.md | ✅ Complete - explicit, auditable, revocable |
| Personal Data Vault crypto | PERSONAL_DATA_VAULT.md | ✅ Complete - serious threat model, strong primitives |
| Backend architecture options | ADR-003 | ✅ Complete - 5 options, clear recommendation |
| Data model (entities) | SYSTEM_REQUIREMENTS.md | ✅ Complete - User, Sphere, Contribution, ConsentRecord |
| Phase 0 use case | UC-001-EXPERT-FEEDBACK.md | ✅ Complete - proves system works |
| Probabilistic layer concept | PROBABILISTIC_MODELS.md | ✅ Complete - conceptually |

### ⚠️ What's Partially Defined

| Area | Gap | Impact |
|------|-----|--------|
| Probabilistic layer integration | Conceptual only, not integrated with data model | Medium - can defer to point estimates |
| Schema evolution mechanics | How new types emerge and validate | Medium - can start with fixed schema |
| Multi-channel integration | SMS/Telegram listed but no protocol | Low for MVP |
| Aperture rendering | Rules only, no summarization algorithm | Medium - can use templates initially |
| BYOAI integration | Interface not specified | Low for MVP |
| Validation feedback loops | How validation updates confidence | Medium |

### ❌ What's Not Defined

| Area | Impact | Notes |
|------|--------|-------|
| **Redundancy architecture** | **CRITICAL** | No HA/failover design |
| **Scalability plan** | **HIGH** | Single-instance assumed |
| **Backup/recovery** | **HIGH** | Only vault backup mentioned |
| Deployment architecture | High | Docker mentioned, no specifics |
| Testing strategy | High | Adversarial testing mentioned, no plan |
| Event schema versioning | Medium | How events evolve |
| Error handling | Medium | Failure modes not documented |
| Rate limiting/abuse prevention | Medium | Not discussed |
| Monitoring/observability | Medium | Not discussed |
| Onboarding flow | High | Critical for target users |
| Accessibility implementation | High | Principles defined, no concrete approach |

---

## Redundancy & Fault Tolerance Gap Analysis

This is the critical gap the user identified. Current state:

### What We Have

```
┌─────────────────────────────────────────────────────────────────┐
│                    CURRENT ARCHITECTURE                          │
│                                                                  │
│  Single SvelteKit Instance ──► Single PostgreSQL Database       │
│                                                                  │
│  Single points of failure:                                       │
│  ├── Web server                                                  │
│  ├── Database                                                    │
│  ├── Event store (if separate)                                  │
│  └── Any projection service                                      │
│                                                                  │
│  No defined:                                                     │
│  ├── Failover strategy                                           │
│  ├── Data replication                                            │
│  ├── Geographic distribution                                     │
│  └── Backup restoration process                                  │
└─────────────────────────────────────────────────────────────────┘
```

### What We Need to Define

```
┌─────────────────────────────────────────────────────────────────┐
│                    REDUNDANCY QUESTIONS                          │
│                                                                  │
│  1. DATABASE LAYER                                               │
│     ├── Read replicas?                                           │
│     ├── Synchronous vs async replication?                        │
│     ├── Automatic failover?                                      │
│     └── Point-in-time recovery?                                  │
│                                                                  │
│  2. APPLICATION LAYER                                            │
│     ├── Multiple app instances?                                  │
│     ├── Load balancing strategy?                                 │
│     ├── Session handling (stateless or shared state)?           │
│     └── Graceful degradation on partial failure?                │
│                                                                  │
│  3. EVENT STORE                                                  │
│     ├── Event durability guarantees?                             │
│     ├── Replication lag tolerance?                               │
│     └── Projection rebuild on recovery?                          │
│                                                                  │
│  4. PERSONAL DATA VAULT                                          │
│     ├── User-controlled backups (already defined)                │
│     ├── What if device lost?                                     │
│     └── Multi-device sync reliability?                           │
│                                                                  │
│  5. EXTERNAL DEPENDENCIES                                        │
│     ├── Email/SMS provider failover?                             │
│     ├── AI service degradation?                                  │
│     └── CDN reliability?                                         │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

### Recommended Approach (To Be Specified)

| Component | MVP | Production |
|-----------|-----|------------|
| Database | Single instance + daily backups | Primary + sync replica + auto-failover |
| App Server | Single instance | 2+ instances behind load balancer |
| Event Store | PostgreSQL table | Replicated with lag < 100ms |
| Vault | User device only | Optional encrypted cloud sync |
| Monitoring | Basic healthchecks | Full observability stack |

**Key Design Decision Needed:** How much redundancy is required for Phase 0/1 vs later phases?

---

## Scalability Gap Analysis

### Horizontal Scaling Not Addressed

```
Current: Everything assumes single instance

Scaling questions not answered:
├── At what user count does current design fail?
├── What's the strategy for 10 users? 100? 1000?
├── Event store growth rate and compaction strategy?
├── Graph database scaling (nodes, edges, queries)?
└── Real-time subscription scaling?
```

### Specific Concerns

| Component | Scaling Challenge | When It Matters |
|-----------|-------------------|-----------------|
| Event Store | Log grows forever | 10K+ events |
| Graph Queries | Traversal gets slow | 10K+ nodes |
| Subscriptions | WebSocket connection limits | 100+ concurrent users |
| Projections | Rebuild time | 100K+ events |
| Probabilistic | Inference computation | Any non-trivial graph |

### Recommended Scaling Strategy (To Be Defined)

1. **Event Store**: Snapshotting + archival policy
2. **Graph**: Indexed queries, materialized views for common patterns
3. **Subscriptions**: Pub/sub with message broker (Redis, NATS)
4. **Projections**: Incremental updates, not full rebuilds

---

## Data Model Reconciliation

### Tension: SYSTEM_REQUIREMENTS vs PROBABILISTIC_MODELS

**SYSTEM_REQUIREMENTS defines:**
```
Contribution {
  id, contributor_id, sphere_id, created_at, updated_at,
  layer, content, content_type, relates_to, mentions,
  status, superseded_by, attribution
}
```

**PROBABILISTIC_MODELS expects:**
```
Edge {
  from, to, type,
  confidence: 0.85,              // Point estimate
  distribution: Beta(17, 3),     // Full belief
  sources: [...],                // Per-source beliefs
  updated: timestamp
}
```

**Resolution Options:**

| Option | Description | Trade-off |
|--------|-------------|-----------|
| A | Add probabilistic fields to Contribution | Schema complexity |
| B | Separate Edge entity from Contribution | Two systems to maintain |
| C | Contribution IS a node, edges derived | Cleaner but more processing |
| D | Defer probabilistic layer entirely | Faster MVP, later integration |

**Recommendation:** Option C for MVP (Contributions are nodes, relationships are edges with point estimates), add distributions in Phase 2.

---

## Internal Contradictions & Tensions

### 1. Data Sovereignty vs. Shared Understanding

**Tension:** Full user control AND collaborative knowledge graphs.

**Status:** Partially resolved via Personal Data Vault (telemetry private) and CCRM (contributions explicitly shared).

**Gap:** Revocation cascade still undefined. If Alice references Bob's contribution and Bob revokes, what happens to Alice's reference?

**Proposed Resolution:**
- Revoked node → replaced with tombstone: "This contribution was removed by its author"
- References to revoked node remain valid (point to tombstone)
- Alice's contribution still makes sense, just with missing context

### 2. Strong Crypto vs. Accessibility

**Tension:** 1GB Argon2id may be prohibitive on low-end devices used by some target users.

**Gap:** No concrete testing on target devices.

**Proposed Resolution:**
- Test Argon2id on representative devices before finalizing
- Tiered approach: WebAuthn/hardware key for high security, reduced Argon2 with explicit warning for constrained devices
- Progressive security: start simple, add hardware key option

### 3. Event-Sourced vs. Direct Graph

**Tension:** ADR-003 recommends event-sourced, SYSTEM_REQUIREMENTS describes direct entities.

**Status:** Resolved conceptually - events are source of truth, graph is projection.

**Gap:** No concrete event schema defined.

**Proposed Event Schema:**
```
ContributionCreated { contribution_id, contributor_id, sphere_id, layer, content, ... }
ContributionUpdated { contribution_id, new_content, updater_id, ... }
EdgeCreated { from_id, to_id, type, confidence, creator_id, ... }
EdgeValidated { edge_id, feedback, validator_id, ... }
ConsentGranted { user_id, scope, data_type, ... }
ConsentRevoked { user_id, scope, ... }
```

### 4. MVP Simplicity vs. Foundational Requirements

**Tension:** Fast shipping vs. non-negotiable crypto.

**Status:** Accepted - vault is foundational, will take time.

**Note:** Phase 0 (expert feedback) can start before vault is complete if feedback is on public documentation, not personal telemetry.

### 5. Cognitive Diversity vs. Single Interface

**Tension:** Serving users with genuinely different cognitive processing styles requires radical adaptation.

**Gap:** No concrete UX approach defined.

**Note:** This is the hardest challenge. Technology is tractable; inclusive UX requires iteration with real users.

---

## Technical Challenges

### 1. Aperture Summarization

**Problem:** "Simple" aperture needs to render complex content accessibly.

**Approaches:**
| Approach | Pros | Cons |
|----------|------|------|
| Rule-based templates | Predictable, fast | Limited flexibility |
| Pre-authored summaries | High quality | Doesn't scale |
| Local small models | Personalized | Uncertain quality |
| LLM via BYOAI | Powerful | Privacy concerns, dependency |

**Recommendation:** Start with rule-based templates, add BYOAI option for users who want it.

### 2. Schema Evolution

**Problem:** New node/edge types should emerge from usage.

**Proposed Mechanism:**
1. User uses non-standard type → logged as "proposed type"
2. N users (threshold TBD) use same proposed type → surfaces for validation
3. Validators (who?) approve → becomes standard type
4. Rejected types remain as custom (user-scoped)

**Open Questions:**
- What's the validation threshold?
- Who are validators? (Role-based? Reputation-based?)
- How to prevent schema pollution?

### 3. Confidence Update Mechanics

**Problem:** How do validations update edge confidence?

**Proposed Rules (Beta-based):**
```
Prior for new edge: Beta(1, 1)  // Uniform
Confirmation: Beta(α + 1, β)
Rejection: Beta(α, β + 1)
Nuance: Beta(α + 0.5, β + 0.5) + spawn new edge with nuanced type

Threshold for "confident": mean(Beta) > 0.7 AND sample_size > 3
Threshold for removal: mean(Beta) < 0.3 AND sample_size > 3
```

### 4. Cross-Sphere References

**Problem:** Permissions for referencing nodes in other spheres.

**Proposed Model:**
```
Reference allowed if:
  - Referrer has read access to target sphere, OR
  - Target node is explicitly marked "cross-sphere referenceable", OR
  - Target sphere grants "outbound reference" permission

On access loss:
  - Reference still exists but renders as "Content in private sphere"
  - Metadata (existence, type) may or may not be visible (TBD)
```

### 5. Offline/Sync (Deferred)

**Problem:** CRDT graphs are genuinely hard.

**Decision:** Defer to Phase 3+. MVP is online-only with local draft storage.

### 6. Vault Key Loss

**Problem:** "Key loss = data loss" may be too harsh for target users.

**Options:**
| Option | Description | Trade-off |
|--------|-------------|-----------|
| Social recovery | Shamir secret sharing among trusted contacts | Complex UX |
| Support person escrow | Trusted person holds recovery key | Privacy risk |
| Graceful degradation | Lose history, keep identity | Partial loss |
| Hardware key + passphrase | Two factors, either can recover | Cost barrier |

**Recommendation:** Offer social recovery as option, default to graceful degradation (vault restarts empty if key lost, but user can continue).

### 7. Performance at Scale

**Problem:** Event-sourced graph with temporal queries.

**Mitigations:**
- Snapshotting: Periodic graph snapshots reduce replay depth
- Indexed queries: Common traversals materialized
- Pagination: All list queries paginated
- Async projections: Heavy computations happen in background

---

## Consolidated Open Questions

### Architecture (7)

1. **Redundancy model for MVP?** - Can we accept single instance for Phase 0/1?
2. **TypeDB vs PostgreSQL+AGE?** - Needs prototype comparison
3. **GraphQL vs REST?** - GraphQL natural for graphs, adds complexity
4. **Event schema versioning?** - How do event shapes evolve?
5. **Projection rebuild strategy?** - On-demand? Scheduled? Incremental?
6. **Monitoring stack?** - What do we instrument?
7. **Deployment target?** - Docker Compose on what infrastructure?

### Data Model (5)

8. **Probabilistic fields in Contribution?** - Or separate edge layer?
9. **Cross-sphere reference model?** - Permission structure
10. **Revocation cascade rules?** - Tombstone approach?
11. **Schema validation threshold?** - How many confirmations for new type?
12. **Event schema definition?** - Concrete event types

### Security (4)

13. **Argon2 on constrained devices?** - Need testing, acceptable minimums
14. **Hardware key ceremonies?** - How generate/protect Aristoi keys?
15. **Code signing workflow?** - Reproducible builds + verification
16. **Quantum resistance timeline?** - When to plan migration?

### UX (4)

17. **Summarization approach?** - Template-based for MVP?
18. **Onboarding flow?** - Critical for target users
19. **Accessibility checklist?** - Concrete WCAG+ requirements
20. **Complexity aperture UX?** - How users discover/switch?

### Operations (4)

21. **Backup strategy?** - Server data (not vault)
22. **Disaster recovery?** - RTO/RPO targets?
23. **Incident response?** - On-call, escalation?
24. **Capacity planning?** - When to scale?

### Governance (3)

25. **Schema governance?** - Who approves new types?
26. **Abuse handling?** - Bad-faith contributions
27. **Admin access audit?** - How transparent?

---

## Risk Register

| Risk | Likelihood | Impact | Mitigation |
|------|------------|--------|------------|
| **No redundancy in MVP** | Certain | Medium | Accept for Phase 0, plan for Phase 1 |
| Scope creep | High | High | Ruthless scoping, Phase 0 gate |
| Target user exclusion | Medium | Critical | Real user testing from day one |
| Crypto complexity delays | Medium | High | Accept timeline impact |
| Performance at scale | Low (MVP) | Medium | Design for it, don't build yet |
| Schema pollution | Medium | Medium | Validation thresholds, governance |
| Team doesn't materialize | Unknown | Critical | Can't assess without team |
| Principles compromised | Medium | High | Red lines are non-negotiable |
| Single point of failure causes outage | High (MVP) | Medium | Acceptable for internal tool, not later |

---

## Recommendations

### Immediate (Before Any Implementation)

1. **Decide redundancy approach for MVP**
   - Option A: Accept single instance for Phase 0/1, plan HA for Phase 2
   - Option B: Start with minimal redundancy (DB replica, multi-instance app)
   - Recommendation: Option A for speed, with documented recovery procedure

2. **Define event schema**
   - Concrete list of event types
   - Versioning strategy
   - Example payloads

3. **Reconcile data models**
   - Decide: Contribution as node, edges as relationships
   - Add confidence field (point estimate) to edges
   - Defer full probabilistic layer

4. **Create deployment spec**
   - Docker Compose configuration
   - Environment variables
   - Minimum resource requirements

### Before Phase 0 Implementation

5. **Design expert feedback interface**
   - Domain-specific landing pages
   - Contribution capture flow
   - Attribution mechanics

6. **Create accessibility checklist**
   - WCAG 2.1 AA requirements
   - Additional requirements for cognitive accessibility
   - Testing protocol

7. **Define onboarding flow**
   - First-run experience
   - Complexity aperture introduction
   - Account creation (or anonymous access for Phase 0)

### Before Phase 1 Implementation

8. **Test Argon2 on target devices**
   - Identify minimum viable parameters
   - Create fallback strategy

9. **Prototype aperture summarization**
   - Template-based approach
   - User testing of simple vs detailed views

10. **Specify cross-sphere permissions**
    - Reference model
    - Visibility rules

### Ongoing

11. **Real user testing** - Every phase, diverse users
12. **Documentation discipline** - Update docs with decisions
13. **Track open questions** - List should shrink

---

## Scalable Redundancy Options (For Later Specification)

The user asked about scalable redundancy. Here's a framework for later:

### Tier 1: MVP (Phase 0/1)

```
Single instance + daily backups + documented recovery
- RTO: 4 hours (restore from backup)
- RPO: 24 hours (daily backup)
- Acceptable for: Internal team tool with <20 users
```

### Tier 2: Early Production (Phase 2)

```
Primary + read replica + automated failover
- RTO: 15 minutes (auto-failover)
- RPO: Near-zero (sync replication)
- 2 app instances behind load balancer
- Acceptable for: 100 users, external experts
```

### Tier 3: Production (Phase 3+)

```
Multi-region with data sovereignty awareness
- Active-active or active-passive across regions
- User data stays in user's region (GDPR, etc.)
- Event stream replication with conflict resolution
- CDN for static assets
- Queue-based event processing for resilience
```

### Tier 4: Federation (Future)

```
Per Architecture C (Federated Graph)
- Local instances with selective sync
- Maximum data sovereignty
- CRDT-based conflict resolution
- No single point of failure by design
```

---

## Conclusion

The project is **more coherent** than the previous assessment:
- Core abstraction provides unifying frame
- Phase 0 creates concrete first goal
- Recursive property (tool builds itself) is elegant forcing function

The project is **feasible for MVP** if:
- Accept single-instance for Phase 0/1
- Defer probabilistic layer to point estimates
- Defer offline/sync
- Use template-based aperture rendering

**Critical gaps to address before implementation:**
1. Event schema definition
2. Deployment specification
3. Redundancy decision (accept risk or build minimal HA)

**Key risk:** The redundancy gap means any failure = downtime. Acceptable for internal Phase 0, but must be addressed before external experts or broader use.

**Recommendation:**
1. Accept single-instance for Phase 0
2. Document recovery procedure
3. Plan Tier 2 redundancy for Phase 1
4. Start with expert feedback collection - the recursive proof
