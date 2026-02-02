# Project Plan: Aristoi Internal Platform

## Overview

This document outlines the development approach for the Aristoi Institute's internal collaboration platform. The platform serves two purposes:

1. **Operational**: Enable the team (board, advisors, contractors, volunteers) to collaborate on projects, share status, request support, and participate in governance
2. **Laboratory**: Test concepts (CCRM, adaptive interfaces, cognitive prosthetics) that will inform later projects

**Users**: People with diverse cognitive styles, including people with intellectual and developmental disabilities. The system adapts to different ways of processing—not by simplifying, but by offering multiple valid paths to shared understanding.

**Timeline Target**: MVP ready for Q1 2026 internal use.

**Initial Projects to Support**:
- Project 0: Internal Inclusive Governance
- Project 1: IDD & AI Usage Study
- Project 2: IEP Navigator (planning/early development)
- Project 3: Ambient Assistive Tech (vision/research)

---

## Phase 0: Foundation (Current)

### Status: In Progress

### Completed
- [x] Core philosophy articulated
- [x] Technical constraints documented
- [x] Red lines established
- [x] Ethical charter translated to implementation constraints

### Remaining
- [ ] Validate constraints with stakeholders
- [ ] Identify existing tools already in use by team
- [ ] Determine build vs. compose vs. configure approach
- [ ] Identify initial user cohort for MVP testing

---

## Phase 1: MVP - Internal Collaboration Platform

### Objective

A working platform where the Aristoi team can:
- See what projects exist and their status
- Understand what they need to do
- Request support or feedback
- Contribute ideas and updates
- Participate in decisions

### Core MVP Features

#### 1.1 Project Space

**What it is**: A place for each project (0, 1, 2, 3) with its current state.

| Component | Description | Complexity Apertures |
|-----------|-------------|---------------------|
| Project overview | What is this project? Why does it matter? | Full context ↔ Simple summary |
| Current status | Where are we? What's happening now? | Detailed timeline ↔ Simple "phase" indicator |
| Key decisions | What's been decided? What's pending? | Full deliberation ↔ Outcome only |
| People | Who's involved? How to reach them? | Roles/responsibilities ↔ Names/photos |

**Constraints applied**:
- Separation of data/experience layers
- Same project info renders at multiple complexity levels
- Status is observable (what's real, not what's performed)

#### 1.2 Task/Ask Visibility

**What it is**: Users can see what's being asked of them and what they've committed to.

| Component | Description | Dignity considerations |
|-----------|-------------|----------------------|
| My tasks | What do I need to do? | Clear, not overwhelming |
| My asks | What am I waiting on from others? | Track without nagging |
| Requests for me | What has someone asked of me? | Can decline or defer |
| Support requests | I need help with something | Easy to ask, no stigma |

**Constraints applied**:
- Task-complete quiescence (done = released)
- No surveillance of how long tasks take (process metadata is private)
- Pace autonomy (fast or slow, your choice)

#### 1.3 Contribution Mechanisms

**What it is**: Ways to add to the shared understanding.

| Mechanism | Use case | Scaffolding |
|-----------|----------|-------------|
| Status update | "Here's where I am on X" | Structured prompts if wanted |
| Idea submission | "I have a thought about Y" | Help articulating if needed |
| Feedback response | "My reaction to Z" | Multiple input modes |
| Decision input | "My position on this question" | Clear options, async OK |

**Constraints applied**:
- Outbound adaptability (help expressing, not just consuming)
- CCRM opt-in (can exclude from shared model)
- Edit rights on own content
- Context layer for responding to others

#### 1.4 Proof of Concept Gallery

**What it is**: A place to expose prototypes for feedback.

| Component | Description |
|-----------|-------------|
| Demo/prototype display | Embed or link to working things |
| Structured feedback collection | What works? What doesn't? What's confusing? |
| Discussion thread | Async conversation about the prototype |

**Constraints applied**:
- Feedback is opt-in to give
- Multiple ways to respond (not just text)
- Gallery items can specify what feedback is wanted

#### 1.5 Adaptive Interface Layer

**What it is**: The experience layer that adapts to users.

| Capability | Implementation approach |
|------------|------------------------|
| Complexity apertures | User can choose detail level; system remembers preference |
| Multiple modalities | Text primary; audio/visual as progressive enhancement |
| Pace accommodation | No timeouts, no pressure, async-first |
| BYOAI integration points | Fields can connect to user's preferred AI for help |

**Constraints applied**:
- Separation of concerns (interface swappable)
- Personalization over abstraction
- User controls their own experience

---

### Technical Architecture (MVP)

```
┌─────────────────────────────────────────────────────────────┐
│                    Experience Layer                         │
│  ┌─────────────┐ ┌─────────────┐ ┌─────────────────────┐   │
│  │ Web App     │ │ (Future)    │ │ (Future)            │   │
│  │ (Primary)   │ │ Chat/Voice  │ │ Ambient/Mobile      │   │
│  └─────────────┘ └─────────────┘ └─────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
                              │
                         API Layer
                              │
┌─────────────────────────────────────────────────────────────┐
│                      Data Layer                             │
│  ┌─────────────┐ ┌─────────────┐ ┌─────────────────────┐   │
│  │ Projects    │ │ Tasks/Asks  │ │ Contributions       │   │
│  │ & Status    │ │ & Requests  │ │ & Decisions         │   │
│  └─────────────┘ └─────────────┘ └─────────────────────┘   │
│  ┌─────────────┐ ┌─────────────┐ ┌─────────────────────┐   │
│  │ Users &     │ │ Permissions │ │ Audit Trail         │   │
│  │ Preferences │ │ & Consent   │ │                     │   │
│  └─────────────┘ └─────────────┘ └─────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
                              │
                       Local-First Sync
                              │
┌─────────────────────────────────────────────────────────────┐
│                    User's Device                            │
│              (Primary data residence)                       │
└─────────────────────────────────────────────────────────────┘
```

### Technology Candidates (To Be Evaluated)

**Principle**: Use existing OSS in appropriate roles. Don't reinvent.

| Need | Candidates | Evaluation criteria |
|------|------------|---------------------|
| Container orchestration | Docker Compose | Required - simple, self-hostable, reproducible |
| Local-first sync | CRDTs (Automerge, Yjs), Replicache, PowerSync | Conflict resolution, offline support |
| Web framework | SvelteKit, Next.js, Remix | Accessibility, simplicity, SSR |
| Data layer | SQLite (local), Postgres (sync target) | Local-first compatibility |
| Auth | Existing OSS auth, custom minimal | Delegated access support |
| AI integration | API abstraction over multiple providers | BYOAI requirement |
| Hosting | Self-hostable first, managed option | Data sovereignty |

**Decided**: Docker Compose for development and deployment orchestration.

**Decision needed**: Build custom vs. adapt existing platform (Notion, Linear, etc.) vs. hybrid.

### The Bootstrap Problem

The first thing this tool will be used to collaborate on is itself. This creates a constraint:

- The MVP must be good enough for people with IDD to participate in building the MVP
- The tool's first project is Project 0: building inclusive governance tooling
- Feedback loops are immediate - if the tool fails its users, they'll tell us while using it

This is a feature, not a bug. It enforces discipline.

---

## Phase 2: Governance Scaffolding

### Objective

Layer governance-specific features onto the collaboration platform.

### Features

| Feature | Description |
|---------|-------------|
| Decision briefs | Structured format for agenda items with complexity apertures |
| Async deliberation | Time-extended discussion before decisions |
| Voting mechanisms | Multiple input modes, async-friendly |
| Pre-meeting prep | Simulation/rehearsal protocols |
| Meeting support | Real-time accessible display, multiple input mechanisms |
| Decision record | What was decided, who decided, what context |

### Constraints

- Governance serves first-party (person with disability is the voter, not their support person)
- Support people can help understand/express but not substitute
- Decisions can be made asynchronously by default
- No time pressure that disadvantages slower processors

---

## Phase 3: CCRM Foundation

### Objective

Build the infrastructure for Collaborative Consensus Reality Model.

### Components

| Component | Description |
|-----------|-------------|
| Contribution collection | Opt-in process metadata from work |
| Review gate | Fast UI for users to exclude items before CCRM ingestion |
| Model building | Aggregation of shared understanding |
| Context layer | Attach perspective without overwriting |
| Multi-perspective preservation | Disagreement as data, not error |

### Research Questions

- What does a useful CCRM actually look like?
- How do we represent shared understanding without flattening difference?
- What can be automated vs. what requires human curation?
- How does this inform later projects?

---

## Phase 4: Pattern Extraction

### Objective

Extract reusable patterns for Project 2 (IEP Navigator) and beyond.

### Deliverables

- Component library for adaptive interfaces
- Data model patterns for consent-aware, local-first systems
- UX patterns for complexity apertures
- Integration patterns for BYOAI
- Documentation of what worked and what didn't

---

## MVP Success Criteria

### Functional

- [ ] Team members can see all projects and their status
- [ ] Team members can see their tasks and requests
- [ ] Team members can request support
- [ ] Team members can contribute ideas/updates
- [ ] At least 2 complexity levels work for the same content
- [ ] At least one non-text input mode works

### Technical

- [ ] Local-first data architecture operational
- [ ] Experience/data layer separation clean
- [ ] Security scanning in CI/CD
- [ ] Test coverage meaningful (not just percentage)
- [ ] System is self-hostable

### Human

- [ ] Person with IDD has successfully used the system (with support if needed)
- [ ] Person with IDD reports it felt dignified
- [ ] Power user (e.g., researcher) reports it doesn't feel dumbed down
- [ ] Support person reports they could help without substituting

---

## Risk Register

| Risk | Likelihood | Impact | Mitigation |
|------|------------|--------|------------|
| Over-engineering before use | High | High | Ruthlessly minimal MVP; add only after observation |
| Building for assumed needs | Medium | High | Real users involved at every stage |
| Accessibility as afterthought | Medium | High | Accessibility in architecture, not features |
| Technology choice lock-in | Medium | Medium | Separation of concerns; swappable components |
| Scope creep from laboratory ambitions | High | Medium | MVP serves operational need first; laboratory second |
| Privacy/security incident | Low | Critical | Security by design; adversarial testing; data minimization |
| Platform becomes a silo | Medium | Medium | Integration-first; standard formats; no lock-in |

---

## Open Questions

### Immediate (Answer Before Building)

1. **What tools does the team already use?** (Email, Slack, Notion, etc.)
2. **Who is the initial user cohort?** (Names, roles, support needs)
3. **What's the first real task to support?** (Concrete scenario to build toward)
4. **Build vs. compose vs. configure?** (Custom code vs. existing platforms)

### Ongoing (Answer Through Use)

5. **What complexity apertures actually help?** (Observe, don't assume)
6. **How do support people actually support?** (Learn the real patterns)
7. **What does CCRM contribution feel like?** (Is opt-in sufficient? Too much friction?)
8. **What breaks for whom?** (Find the edges)

---

## Next Actions

1. [ ] Review this plan with project leadership
2. [ ] Inventory existing tools in use by team
3. [ ] Identify 3-5 initial users across the capability range
4. [ ] Pick one concrete scenario (e.g., "share status on Project 1") as first target
5. [ ] Evaluate technology candidates against constraints
6. [ ] Make build/compose/configure decision
7. [ ] Set up development environment with CI/CD
8. [ ] Build first vertical slice
