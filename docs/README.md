# Aristoi Platform Documentation

## Values-Driven Systems Engineering

This project uses **values-driven systems engineering**: every technical decision traces back to a stated value, and every value has concrete technical implementations. This creates accountability in both directions—values without implementations are aspirational; implementations without values are arbitrary.

```
VALUES → constrain → IMPLEMENTATION → inform → PLAN → bounded by → COST
   ↑                        ↑                      ↑                  ↑
   └── "Should we?" ────────┴── "What exists?" ───┴── "What's next?" ┴── "Sustainable?"
```

---

## The Four Core Documents

All documentation flows from these four documents. They exist in productive tension—each keeps the others honest.

| Document | Purpose | Question | Role |
|----------|---------|----------|------|
| [VALUES.md](VALUES.md) | **Why we build** | Should we build this? | Constrains all decisions |
| [IMPLEMENTATION.md](IMPLEMENTATION.md) | **What we've built** | What's been decided? | Grounds values in reality |
| [planning/PROJECT_PLAN.md](planning/PROJECT_PLAN.md) | **What's next** | What are we building? | Defines the roadmap |
| [COST.md](COST.md) | **What it costs** | Is this sustainable? | Keeps ambition honest |

### How They Connect

**Downward flow** (abstract → concrete):
- VALUES.md links to how each value is implemented
- IMPLEMENTATION.md links to specific ADRs and service specs
- PROJECT_PLAN.md links to use cases and research
- COST.md links to technical decisions that drive cost

**Upward flow** (concrete → abstract):
- Every document has a footer linking back to the four core docs
- ADRs reference which values they serve
- Service specs trace to architectural decisions

### Navigation

| If you're asking... | Start here |
|---------------------|------------|
| "Should we build this feature?" | [VALUES.md](VALUES.md) — find which value it serves |
| "What have we decided so far?" | [IMPLEMENTATION.md](IMPLEMENTATION.md) — current state |
| "What are we building next?" | [PROJECT_PLAN.md](planning/PROJECT_PLAN.md) — roadmap |
| "Can we afford this?" | [COST.md](COST.md) — sustainability check |
| "How does X work conceptually?" | [/context](context/) — background models |
| "Why did we choose X over Y?" | [/strategic](strategic/decisions/) — ADRs |

---

## Document Hierarchy

```
docs/
├── VALUES.md                 # Why we build (12 principles)
├── IMPLEMENTATION.md         # What we've built (decisions, clusters)
├── COST.md                   # What it costs (sustainability)
│
├── context/                  # Conceptual foundations (stable)
│   ├── CCRM.md              # Core conceptual model
│   ├── CONSENT_AND_DATA_SOVEREIGNTY.md
│   ├── PERSONAL_DATA_VAULT.md
│   └── ...
│
├── strategic/decisions/      # Architecture decisions (ADRs)
│   ├── ADR-001-technology-stack.md
│   ├── ADR-002-tool-composition.md
│   ├── ADR-003-architecture-options.md
│   └── ADR-004-client-application.md
│
├── planning/                 # Active planning (evolving)
│   ├── PROJECT_PLAN.md      # What's next (core doc)
│   ├── MVP_SPEC.md
│   └── ...
│
├── tactical/                 # Implementation details
│   ├── use-cases/
│   └── research/
│
└── completed/                # Finalized work
```

---

## `/context` — Conceptual Foundations

Foundational documents that define *what we're building and why*. These evolve slowly.

| Document | Description |
|----------|-------------|
| [CORE_ABSTRACTION.md](context/CORE_ABSTRACTION.md) | The fundamental pattern: inclusive collaboration toward shared goals |
| [CCRM.md](context/CCRM.md) | Collaborative Consensus Reality Model — the core conceptual model |
| [CONTRIBUTION_SYSTEM.md](context/CONTRIBUTION_SYSTEM.md) | How input flows into the CCRM (5-stage flow) |
| [QUERY_SYSTEM.md](context/QUERY_SYSTEM.md) | How information comes out, introspection rights |
| [CONSENT_AND_DATA_SOVEREIGNTY.md](context/CONSENT_AND_DATA_SOVEREIGNTY.md) | Consent model, data ownership principles |
| [DISPUTE_RESOLUTION.md](context/DISPUTE_RESOLUTION.md) | How disagreements are surfaced and resolved |
| [PERSONAL_DATA_VAULT.md](context/PERSONAL_DATA_VAULT.md) | Encrypted user-controlled data store |
| [TECHNICAL_CONSTRAINTS.md](context/TECHNICAL_CONSTRAINTS.md) | Technical requirements and constraints |

→ These inform [IMPLEMENTATION.md](IMPLEMENTATION.md) and are referenced by [VALUES.md](VALUES.md)

---

## `/strategic` — Architecture Decisions

High-level decisions about *how* we build. Each ADR references the values it serves.

| ADR | Decision | Status | Values Served |
|-----|----------|--------|---------------|
| [ADR-001](strategic/decisions/ADR-001-technology-stack.md) | Technology stack | Proposed | Open Source, Simplicity |
| [ADR-002](strategic/decisions/ADR-002-tool-composition.md) | Build vs integrate vs fork | Proposed | Open Source, Pragmatism |
| [ADR-003](strategic/decisions/ADR-003-architecture-options.md) | Backend architecture | Proposed | Legibility, Data Sovereignty |
| [ADR-004](strategic/decisions/ADR-004-client-application.md) | Client application | Decided | Accessibility, Security |

→ These are summarized in [IMPLEMENTATION.md](IMPLEMENTATION.md) and drive [COST.md](COST.md)

---

## `/planning` — Active Planning

Specs and plans currently being developed.

| Document | Description | Status |
|----------|-------------|--------|
| [PROJECT_PLAN.md](planning/PROJECT_PLAN.md) | Datastores, services, build order — **core planning doc** | Active |
| [MVP_SPEC.md](planning/MVP_SPEC.md) | MVP feature scope (Phase 0 + Phase 1) | In Progress |
| [SYSTEM_REQUIREMENTS.md](planning/SYSTEM_REQUIREMENTS.md) | Derived requirements from CCRM model | In Progress |
| [PROJECT_ASSESSMENT.md](planning/PROJECT_ASSESSMENT.md) | Coherence, feasibility, gaps, risks | Active |

→ PROJECT_PLAN.md is one of the four core docs

---

## `/tactical` — Implementation Details

Concrete implementation work: use cases, research, technical spikes.

| Document | Description | Status |
|----------|-------------|--------|
| [UC-001-EXPERT-FEEDBACK.md](tactical/use-cases/UC-001-EXPERT-FEEDBACK.md) | Expert feedback collection (Phase 0) | Active |
| [use-cases/](tactical/use-cases/) | User scenarios | In Progress |
| [research/](tactical/research/) | Research protocols and findings | In Progress |

→ These implement what's defined in [PROJECT_PLAN.md](planning/PROJECT_PLAN.md)

---

## The Values-Driven Loop

When proposing any change:

```
1. DOES IT SERVE A VALUE?
   └── Check VALUES.md — if no value supports it, question whether to build it

2. DOES IT CONFLICT WITH RED LINES?
   └── Check VALUES.md §5 — "if it would be creepy in a group home, it's creepy here"

3. HOW DOES IT FIT EXISTING DECISIONS?
   └── Check IMPLEMENTATION.md — does it align with architectural clusters?

4. WHERE DOES IT GO IN THE PLAN?
   └── Check PROJECT_PLAN.md — what phase, what dependencies?

5. WHAT DOES IT COST?
   └── Check COST.md — is this sustainable?
```

When reviewing decisions:

```
1. TRACE UP: Does this implementation serve a stated value?
2. TRACE DOWN: Is this value concretely implemented?
3. CHECK TENSION: Do values, implementation, plan, and cost agree?
```

---

## Current State

**Last Updated:** 2026-02-02

### Defined

| What | Where |
|------|-------|
| Core abstraction (inclusive collaboration) | [CORE_ABSTRACTION.md](context/CORE_ABSTRACTION.md) |
| CCRM conceptual model | [CCRM.md](context/CCRM.md) |
| Contribution system (5-stage flow) | [CONTRIBUTION_SYSTEM.md](context/CONTRIBUTION_SYSTEM.md) |
| Query system (introspection, apertures) | [QUERY_SYSTEM.md](context/QUERY_SYSTEM.md) |
| Consent model | [CONSENT_AND_DATA_SOVEREIGNTY.md](context/CONSENT_AND_DATA_SOVEREIGNTY.md) |
| Personal Data Vault | [PERSONAL_DATA_VAULT.md](context/PERSONAL_DATA_VAULT.md) |
| Backend architecture | [ADR-003](strategic/decisions/ADR-003-architecture-options.md) |
| Client architecture | [ADR-004](strategic/decisions/ADR-004-client-application.md) |
| Phase 0 use case | [UC-001](tactical/use-cases/UC-001-EXPERT-FEEDBACK.md) |

### In Progress

- MVP scope definition → [MVP_SPEC.md](planning/MVP_SPEC.md)
- System requirements → [SYSTEM_REQUIREMENTS.md](planning/SYSTEM_REQUIREMENTS.md)
- Technology stack finalization → [ADR-001](strategic/decisions/ADR-001-technology-stack.md)

### Not Started

- Phase 0 implementation
- Phase 1 implementation
- Deployment infrastructure

---

## Adding Documents

| Type | Location | Notes |
|------|----------|-------|
| Planning/specs | `docs/planning/FEATURE_NAME.md` | |
| Architecture decisions | `docs/strategic/decisions/ADR-NNN-*.md` | Use next available number |
| Conceptual foundations | `docs/context/TOPIC_NAME.md` | Should be stable, not transient |
| Use cases | `docs/tactical/use-cases/UC-NNN-*.md` | |
| Research | `docs/tactical/research/STUDY_NAME.md` | |

**Every new document must include:**
1. A footer linking to the four core planning documents
2. Upward links to the values/decisions it implements
3. Downward links to more detailed specs (if they exist)

---

## Workflow

1. **Propose** → Check against [VALUES.md](VALUES.md)
2. **Decide** → Record in ADR, update [IMPLEMENTATION.md](IMPLEMENTATION.md)
3. **Plan** → Add to [PROJECT_PLAN.md](planning/PROJECT_PLAN.md)
4. **Cost** → Update [COST.md](COST.md) if it affects sustainability
5. **Build** → Create tactical docs (use cases, research)
6. **Complete** → Move to `/completed` with date stamp

---

> **Core Planning Documents:**
> - [VALUES.md](VALUES.md) — Why we build
> - [IMPLEMENTATION.md](IMPLEMENTATION.md) — What we've built
> - [PROJECT_PLAN.md](planning/PROJECT_PLAN.md) — What's next
> - [COST.md](COST.md) — What it costs
