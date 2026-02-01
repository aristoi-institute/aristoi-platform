# Project Plan: Board Participation Tooling

## Overview

This document outlines the development approach for Aristoi Institute's governance scaffolding. The goal is to enable full, substantive participation for Project Committee members with Intellectual and Developmental Disabilities.

**Timeline Target**: Immediate implementation with active recruitment for Q1 2026 meetings.

**Scope Acknowledgment**: The Project Committee is currently advisory, which allows for initial imperfection and iteration. This is not permission for delay—it is permission to learn by doing.

---

## Phase 0: Foundation (Current Phase)

### Objective
Build shared understanding before building software.

### Workstreams

#### 0.1 Use Case Development
Document the actual scenarios we're designing for:
- [ ] Pre-meeting preparation workflows
- [ ] During-meeting participation patterns
- [ ] Asynchronous deliberation needs
- [ ] Decision documentation and tracking
- [ ] Onboarding new members

#### 0.2 Principle Articulation
Make explicit the values that will guide design decisions:
- [ ] What does "full participation" actually mean?
- [ ] How do we balance structure with flexibility?
- [ ] What is the role of support people?
- [ ] How do we handle disagreement and conflict?
- [ ] What are the failure modes we're designing against?

#### 0.3 Landscape Research
Learn from those doing this well:
- [ ] Identify organizations with exemplary inclusive governance
- [ ] Document their practices (technology-independent)
- [ ] Interview self-advocates about their experiences with governance
- [ ] Review existing accessibility standards for meeting software

#### 0.4 Constraint Mapping
Understand the boundaries:
- [ ] Technical constraints (what platforms are already in use?)
- [ ] Human constraints (who are the real users? what are their actual capabilities?)
- [ ] Institutional constraints (what does the fiscal sponsor require?)
- [ ] Timeline constraints (what must be ready for Q1 meetings?)

### Deliverables
- Documented use cases with user stories
- Articulated foundational principles
- Research summary with applicable learnings
- Constraint inventory
- Decision: build vs. configure existing tools

---

## Phase 1: Minimal Viable Scaffolding

### Objective
Enable one real board meeting with full participation.

### Approach
Build only what's needed for the immediate next meeting. Observe. Learn. The goal is validated learning, not feature completeness.

### Candidate Components (to be prioritized based on Phase 0 findings)

#### Decision Briefs
- Simplified document format for agenda items
- Multiple modalities (text, audio, visual)
- Clear structure: What, Why, Options, Recommendation

#### Pre-Meeting Preparation
- Advance access to materials
- Simulation/rehearsal protocols
- Support person coordination

#### During-Meeting Participation
- Real-time accessible display
- Multiple input mechanisms (not just voice)
- Structured turn-taking (if needed)

#### Asynchronous Deliberation
- Time-extended discussion for those who need it
- Voting mechanisms that don't require synchronous presence
- Clear resolution pathways

### Deliverables
- Working tooling for one meeting
- Observation notes on what worked/didn't
- Prioritized list of improvements for Phase 2

---

## Phase 2: Structured Iteration

### Objective
Formalize what works. Expand based on observed needs.

### Activities
- Codify successful patterns
- Address gaps identified in Phase 1
- Begin developing reusable components
- Document architecture decisions
- Onboard one new committee member with IDD using developed tooling

### Deliverables
- Stable tooling for regular meeting cadence
- Onboarding materials for new members
- Pattern library for inclusive governance
- Lessons learned document for application to future projects

---

## Phase 3: Pattern Extraction

### Objective
Extract generalizable patterns for broader application.

### Focus Areas
- What UI/UX patterns transfer to Project 2 (IEP Navigator)?
- What collaboration models apply to the IDD & AI Usage Study methodology?
- What does this teach us about Collaborative Consensus Reality Models?
- What is reusable infrastructure vs. context-specific tooling?

### Deliverables
- Documented design patterns with rationale
- Component library (if applicable)
- Recommendations for Project 2 integration
- Published learnings (if appropriate for broader community)

---

## Success Criteria

### For Phase 0
- [ ] All core use cases documented and validated with at least one potential user
- [ ] Foundational principles articulated and agreed upon by project leadership
- [ ] Clear decision on build vs. configure approach
- [ ] Realistic scope defined for Phase 1

### For Phase 1
- [ ] At least one meeting conducted using the new tooling
- [ ] Feedback collected from all participants (including support people)
- [ ] Honest assessment: did participation improve? how do we know?

### For Phase 2
- [ ] Regular meeting cadence supported by tooling
- [ ] One new member with IDD successfully onboarded
- [ ] Tooling stable enough that we're iterating on features, not fighting infrastructure

### For Overall Project
- Members with IDD report that they can meaningfully participate
- Decisions reflect input from all members, not just those who can process quickly
- The process feels dignified, not performative

---

## Open Questions

These questions should be answered during Phase 0:

1. **Technology Platform**: Do we build custom tooling, configure existing platforms (Notion, Slack, etc.), or some hybrid?

2. **Synchronous vs. Asynchronous**: What is the right balance? Can decisions be made entirely asynchronously? Should they be?

3. **Support Person Role**: How do we enable support people to help without substituting their voice for the person's?

4. **Consent and Privacy**: How do we handle sensitive discussions? What are the privacy needs of participants?

5. **Conflict Resolution**: What happens when there's disagreement? How do we avoid "majority rules" dynamics that might disadvantage minority viewpoints?

6. **Scale**: This is designed for a small advisory committee. What changes if it needs to scale?

7. **Measurement**: How do we know if this is working? What does success look like, and who gets to define it?

---

## Risk Register

| Risk | Likelihood | Impact | Mitigation |
|------|------------|--------|------------|
| Over-engineering before understanding | High | High | Strict adherence to Phase 0 before building |
| Building for assumed rather than real needs | Medium | High | Involve actual users at every phase |
| Support people dominating instead of supporting | Medium | Medium | Explicit protocols and training |
| Technology solving the wrong problem | Medium | High | Start with low-tech solutions; add technology only when needed |
| Tokenism disguised as inclusion | Medium | High | Regular check-ins with participants about felt experience |
| Scope creep from laboratory ambitions | Medium | Medium | Keep Phase 1 ruthlessly minimal |

---

## Next Actions

1. Schedule conversation to game through initial use cases
2. Draft foundational principles for review
3. Identify 2-3 organizations to research for best practices
4. Clarify who the actual Q1 participants will be
5. Establish constraints (timeline, technical, institutional)
