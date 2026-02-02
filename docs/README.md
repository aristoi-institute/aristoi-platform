# Documentation Structure

This directory organizes all planning, design, and specification work for the Aristoi Platform.

---

## Core Planning Documents

Everything flows from these four documents:

| Document | Purpose | Question It Answers |
|----------|---------|---------------------|
| [VALUES.md](VALUES.md) | **Why we build** | Should we build this? |
| [IMPLEMENTATION.md](IMPLEMENTATION.md) | **What we've built** | What's been decided? |
| [planning/PROJECT_PLAN.md](planning/PROJECT_PLAN.md) | **What's next** | What are we building? |
| [COST.md](COST.md) | **What it costs** | Is this sustainable? |

These four exist in productive tension: values prevent technical drift, implementation shows current state, the project plan defines next steps, and cost keeps everyone honest about sustainability.

**When navigating:**
- "Should we?" → Start with VALUES.md
- "What exists?" → Start with IMPLEMENTATION.md
- "What's next?" → Start with PROJECT_PLAN.md
- "Can we afford it?" → Start with COST.md

---

## Directory Structure

```
docs/
├── context/        # Background, principles, conceptual models (relatively stable)
├── strategic/      # High-level direction, architecture decisions
├── planning/       # Active specs and planning work in progress
├── tactical/       # Implementation details, use cases, research
├── completed/      # Finalized work (moved from other dirs when done)
└── README.md       # This file
```

---

## `/context` - Background & Principles

Foundational documents that define *what we're building and why*. These evolve slowly and inform everything else.

| Document | Description | Status |
|----------|-------------|--------|
| [CORE_ABSTRACTION.md](context/CORE_ABSTRACTION.md) | The fundamental pattern: fully inclusive collaboration toward shared goals | Active |
| [CCRM.md](context/CCRM.md) | Collaborative Consensus Reality Model - the core conceptual model | Active |
| [CONTRIBUTION_SYSTEM.md](context/CONTRIBUTION_SYSTEM.md) | How input flows into the CCRM (5-stage flow) | Active |
| [QUERY_SYSTEM.md](context/QUERY_SYSTEM.md) | How information comes out, introspection rights | Active |
| [CONSENT_AND_DATA_SOVEREIGNTY.md](context/CONSENT_AND_DATA_SOVEREIGNTY.md) | Consent model, data ownership principles | Active |
| [DISPUTE_RESOLUTION.md](context/DISPUTE_RESOLUTION.md) | How disagreements are surfaced, processed, and resolved | Active |
| [PERSONAL_DATA_VAULT.md](context/PERSONAL_DATA_VAULT.md) | Encrypted user-controlled telemetry store | Active |
| [TECHNICAL_CONSTRAINTS.md](context/TECHNICAL_CONSTRAINTS.md) | Technical requirements and constraints | Active |
| [principles/](context/principles/) | Core design principles | Active |

---

## `/strategic` - Architecture & Direction

High-level decisions about *how* we build. Architecture Decision Records (ADRs) live here.

| Document | Description | Status |
|----------|-------------|--------|
| [ADR-001-technology-stack.md](strategic/decisions/ADR-001-technology-stack.md) | Tech stack choices (SvelteKit, PostgreSQL, etc.) | Proposed |
| [ADR-002-tool-composition.md](strategic/decisions/ADR-002-tool-composition.md) | Build vs integrate vs fork decisions | Proposed |
| [ADR-003-architecture-options.md](strategic/decisions/ADR-003-architecture-options.md) | Backend architecture options (Event-Sourced API recommended) | Proposed |
| [ADR-004-client-application.md](strategic/decisions/ADR-004-client-application.md) | Client application architecture (Electron, mobile shells) | Decided |

---

## `/planning` - Active Planning

Specs and plans currently being developed. Move to `/completed` when finalized.

| Document | Description | Status |
|----------|-------------|--------|
| [PROJECT_PLAN.md](planning/PROJECT_PLAN.md) | Meta project plan with separable concerns and component classes | Active |
| [MVP_SPEC.md](planning/MVP_SPEC.md) | MVP feature scope and requirements (Phase 0 + Phase 1) | In Progress |
| [SYSTEM_REQUIREMENTS.md](planning/SYSTEM_REQUIREMENTS.md) | Derived system requirements from CCRM model | In Progress |
| [PROJECT_ASSESSMENT.md](planning/PROJECT_ASSESSMENT.md) | Coherence, feasibility, gaps, risks | Active |

---

## `/tactical` - Implementation Details

Concrete implementation work: use cases, research, technical spikes.

| Document | Description | Status |
|----------|-------------|--------|
| [UC-001-EXPERT-FEEDBACK.md](tactical/use-cases/UC-001-EXPERT-FEEDBACK.md) | Expert feedback collection (Phase 0, first priority) | Active |
| [use-cases/](tactical/use-cases/) | Other user scenarios | In Progress |
| [research/](tactical/research/) | Research protocols and findings | In Progress |

---

## `/completed` - Finalized Work

Documents that are done and approved. Moved here from other directories when work is complete.

| Document | Description | Completed |
|----------|-------------|-----------|
| *(none yet)* | | |

---

## Workflow

1. **New planning work** starts in `/planning`
2. **Strategic decisions** go in `/strategic/decisions/` as ADRs
3. **Context documents** that define principles go in `/context`
4. **Implementation details** go in `/tactical`
5. **When work is finalized**, move to `/completed` with completion date

### Moving to Completed

When a document is finalized:

```bash
# Example: MVP spec is approved
mv docs/planning/MVP_SPEC.md docs/completed/
# Update this README to reflect the move
```

Add a completion note at the top of the moved document:
```markdown
> **Status: Completed** - Moved from `/planning` on YYYY-MM-DD
```

---

## Current State Summary

**Last Updated:** 2026-02-02

### What We Have Defined

- **Core abstraction** - Fully inclusive collaboration toward shared goals → [CORE_ABSTRACTION.md](context/CORE_ABSTRACTION.md)
- **CCRM conceptual model** - Knowledge graph with human-in-the-loop validation → [CCRM.md](context/CCRM.md)
- **Contribution system** - 5-stage input flow (Expression → Confirmation) → [CONTRIBUTION_SYSTEM.md](context/CONTRIBUTION_SYSTEM.md)
- **Query system** - Introspection rights, aperture-based depth → [QUERY_SYSTEM.md](context/QUERY_SYSTEM.md)
- **Consent model** - Explicit, auditable, revocable, re-optable → [CONSENT_AND_DATA_SOVEREIGNTY.md](context/CONSENT_AND_DATA_SOVEREIGNTY.md)
- **Personal Data Vault** - Encrypted user-controlled telemetry → [PERSONAL_DATA_VAULT.md](context/PERSONAL_DATA_VAULT.md)
- **Backend architecture** - Hybrid Event-Sourced API (recommended) → [ADR-003](strategic/decisions/ADR-003-architecture-options.md)
- **Client architecture** - Electron + native mobile shells → [ADR-004](strategic/decisions/ADR-004-client-application.md)
- **Phase 0 use case** - Expert feedback collection → [UC-001](tactical/use-cases/UC-001-EXPERT-FEEDBACK.md)

### What's In Progress

- MVP scope definition (Phase 0 + Phase 1)
- System requirements derivation
- Technology stack finalization
- Project coherence assessment

### What's Not Started

- Phase 0 implementation (expert feedback collection)
- Phase 1 implementation (board participation)
- Expert recruitment
- Deployment infrastructure

---

## Adding New Documents

### Planning/Specs
```
docs/planning/FEATURE_NAME.md
```

### Architecture Decisions
```
docs/strategic/decisions/ADR-NNN-short-description.md
```
Use the next available number. Follow the ADR template.

### Context/Principles
```
docs/context/TOPIC_NAME.md
```
These should be relatively stable. Don't add context docs for transient work.

### Use Cases
```
docs/tactical/use-cases/UC-NNN-short-description.md
```

### Research
```
docs/tactical/research/STUDY_NAME.md
```
