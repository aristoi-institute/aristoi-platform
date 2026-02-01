# Architecture Decision Records

This directory contains Architecture Decision Records (ADRs) documenting significant decisions made during the project.

## Why ADRs?

Decisions have context. Future contributors (including future-us) will want to know:
- What we decided
- Why we decided it
- What we considered and rejected
- Under what conditions we'd revisit

## ADR Template

Each decision should be documented using this structure:

```markdown
# ADR-NNN: Title

**Status**: Proposed | Accepted | Deprecated | Superseded by ADR-XXX

**Date**: YYYY-MM-DD

## Context

What is the situation that requires a decision?

## Decision

What did we decide?

## Principles in Tension

Which foundational principles were relevant? Did any conflict?

## Alternatives Considered

What other options did we evaluate?

## Consequences

What are the implications of this decision?
- Positive consequences
- Negative consequences / tradeoffs we're accepting
- Risks we're aware of

## Conditions for Revisiting

Under what circumstances would we reconsider this decision?
```

## Decisions Index

*Add decisions here as they are made*

| ID | Title | Status | Date |
|----|-------|--------|------|
| [ADR-001](./ADR-001-decision-template.md) | ADR Template Adoption | Accepted | TBD |

## Making Decisions

Not every choice needs an ADR. Use ADRs for:
- Choices that are hard to reverse
- Choices that significantly affect the user experience
- Choices where we're explicitly trading off between principles
- Choices we expect to be questioned later

For smaller decisions, a commit message or comment may be sufficient.
