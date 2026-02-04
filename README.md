# Aristoi Platform

**Internal Collaboration & Governance Tooling**

The Aristoi Institute's internal platform for team collaboration, project management, and inclusive governance. Also a laboratory for testing concepts like Collaborative Consensus Reality Models that will inform later projects.

---

## Values-Driven Systems Engineering

This project uses **values-driven systems engineering**: every technical decision traces back to a stated value, and every value has concrete technical implementations. Values without implementations are aspirational; implementations without values are arbitrary.

```
VALUES → constrain → IMPLEMENTATION → inform → PLAN → bounded by → COST
```

---

## The Four Core Planning Documents

All project planning flows from these four documents:

| Document | Purpose | Question It Answers |
|----------|---------|---------------------|
| [docs/VALUES.md](docs/VALUES.md) | **Why we build** | Should we build this? |
| [docs/IMPLEMENTATION.md](docs/IMPLEMENTATION.md) | **What we've built** | What's been decided? |
| [docs/planning/PROJECT_PLAN.md](docs/planning/PROJECT_PLAN.md) | **What's next** | What are we building? |
| [docs/COST.md](docs/COST.md) | **What it costs** | Is this sustainable? |

These exist in productive tension—each keeps the others honest.

→ Start here: [docs/README.md](docs/README.md) for full documentation navigation

---

## What This Is

A collaboration space for the Aristoi team (board, advisors, contractors, volunteers) to:
- See what projects exist and their status
- Understand what they need to do
- Request support or feedback
- Contribute ideas and updates
- Participate in governance decisions

**Users**: People with diverse cognitive styles, including people with intellectual and developmental disabilities. The system offers multiple valid paths to shared understanding—not a simplified version for some, but genuine adaptation to different ways of processing.

---

## The First Project Is Itself

The first thing this tool will be used to collaborate on is building this tool. This is intentional:
- The MVP must be good enough for people with IDD to participate in building the MVP
- Feedback loops are immediate
- The "playtest aesthetic" applies: it should feel worthwhile and welcoming even while unfinished

---

## Project Status

**Phase 0: Foundation** (Current)
- Core values and technical constraints documented
- Architecture decisions made (Electron client, SvelteKit, PostgreSQL)
- Service specifications defined
- Cost estimates established

**Next**: Phase 0 implementation (expert feedback collection)

→ See [docs/planning/PROJECT_PLAN.md](docs/planning/PROJECT_PLAN.md) for the full roadmap

---

## Repository Structure

```
aristoi-platform/
├── CLAUDE.md                           # Development philosophy & AI guidance
├── README.md                           # This file
│
├── docs/
│   ├── VALUES.md                       # Core planning: Why we build
│   ├── IMPLEMENTATION.md               # Core planning: What we've built
│   ├── COST.md                         # Core planning: What it costs
│   ├── README.md                       # Documentation index
│   │
│   ├── context/                        # Conceptual foundations
│   │   ├── CCRM.md                     # Collaborative Consensus Reality Model
│   │   ├── CONSENT_AND_DATA_SOVEREIGNTY.md
│   │   ├── PERSONAL_DATA_VAULT.md
│   │   └── ...
│   │
│   ├── strategic/decisions/            # Architecture Decision Records
│   │   ├── ADR-001-technology-stack.md
│   │   ├── ADR-002-tool-composition.md
│   │   ├── ADR-003-architecture-options.md
│   │   └── ADR-004-client-application.md
│   │
│   ├── planning/                       # Active planning
│   │   ├── PROJECT_PLAN.md             # Core planning: What's next
│   │   ├── MVP_SPEC.md
│   │   └── ...
│   │
│   └── tactical/                       # Implementation details
│       ├── use-cases/
│       └── research/
│
├── docker-compose.yml                  # Container orchestration (scaffold)
├── Dockerfile                          # Application container (placeholder)
└── src/                                # Implementation (pending)
```

---

## Core Values (Summary)

The full values are in [docs/VALUES.md](docs/VALUES.md). Key principles:

1. **Disability is Expertise** — People with disabilities are the advanced pilots of human cognitive adaptation
2. **Prosthetics, Not Oracles** — Scaffolds that augment agency, not black boxes that replace cognition
3. **Tools That Grow Quieter** — Recede when not needed; no engagement loops
4. **Data Sovereignty** — Users control their data; consent is explicit, revocable, granular
5. **The Red Lines** — No surveillance, no behavior modification, no management interfaces

**The test**: If it would be creepy in a group home, it's creepy here.

---

## Technical Decisions (Summary)

Full details in [docs/IMPLEMENTATION.md](docs/IMPLEMENTATION.md). Key choices:

| Decision | Choice | Why |
|----------|--------|-----|
| Desktop client | Electron | Consistent Chromium accessibility |
| Mobile | Native shells + WebView | Same app, platform-appropriate feel |
| Web framework | SvelteKit | Simplicity, progressive enhancement |
| Database | PostgreSQL | Proven, event-sourcing friendly |
| Data sovereignty | Client-side encryption | User holds keys, zero-knowledge vault |

---

## Getting Started

### Prerequisites

- Docker and Docker Compose
- Node.js 20+ (for local development)

### Development Setup

```bash
# Clone the repository
git clone <repo-url>
cd aristoi-platform

# Start services (once we have something to run)
docker compose up

# The app will be at http://localhost:3000
```

Note: The Docker setup is currently a scaffold. Implementation is pending.

### Working with Claude Code

This project is designed for AI-assisted development. The CLAUDE.md file provides context for Claude Code sessions.

```bash
# Start a Claude Code session
claude

# The CLAUDE.md will be automatically loaded as context
```

---

## Contributing

This project is in early formation. The first users are collaborators in building it.

**Before proposing changes**, check:
1. Does it serve a value in [VALUES.md](docs/VALUES.md)?
2. Does it conflict with the red lines?
3. Does it fit the existing architecture in [IMPLEMENTATION.md](docs/IMPLEMENTATION.md)?

→ See the [Values-Driven Loop](docs/README.md#the-values-driven-loop) for the full process

---

## License

[AGPL-3.0](LICENSE). You can use, modify, and distribute this code freely. If you run a modified version as a network service, you must make the source available to users. See the [full license](LICENSE) for details.

---

> **Core Planning Documents:**
> - [docs/VALUES.md](docs/VALUES.md) — Why we build
> - [docs/IMPLEMENTATION.md](docs/IMPLEMENTATION.md) — What we've built
> - [docs/planning/PROJECT_PLAN.md](docs/planning/PROJECT_PLAN.md) — What's next
> - [docs/COST.md](docs/COST.md) — What it costs
