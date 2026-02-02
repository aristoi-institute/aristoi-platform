# Aristoi Platform

**Internal Collaboration & Governance Tooling**

The Aristoi Institute's internal platform for team collaboration, project management, and inclusive governance. Also a laboratory for testing concepts that will inform later projects.

## What This Is

A collaboration space for the Aristoi team (board, advisors, contractors, volunteers) to:
- See what projects exist and their status
- Understand what they need to do
- Request support or feedback
- Contribute ideas and updates
- Participate in governance decisions

**Users**: People with diverse cognitive styles, including people with intellectual and developmental disabilities. The system offers multiple valid paths to shared understanding—not a simplified version for some, but genuine adaptation to different ways of processing.

## The First Project Is Itself

The first thing this tool will be used to collaborate on is building this tool. This is intentional:
- The MVP must be good enough for people with IDD to participate in building the MVP
- Feedback loops are immediate
- The "playtest aesthetic" applies: it should feel worthwhile and welcoming even while unfinished

## Project Status

**Phase 0: Foundation** (Current)
- Core philosophy and technical constraints documented
- MVP specification drafted
- Technology decisions pending

See [PROJECT_PLAN.md](PROJECT_PLAN.md) for the full roadmap.

## Repository Structure

```
aristoi-platform/
├── CLAUDE.md                    # Development philosophy & AI guidance
├── README.md                    # This file
├── PROJECT_PLAN.md              # Phased development roadmap
├── docker-compose.yml           # Container orchestration (scaffold)
├── Dockerfile                   # Application container (placeholder)
├── docs/
│   ├── TECHNICAL_CONSTRAINTS.md # All extracted constraints
│   ├── MVP_SPEC.md              # Feature specifications
│   ├── use-cases/               # User scenarios
│   ├── principles/              # Foundational principles & red lines
│   ├── decisions/               # Architecture Decision Records
│   └── research/                # Best practices research
└── src/                         # Implementation (pending)
```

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

Note: The Docker setup is currently a scaffold. See `docker-compose.yml` for the intended architecture.

### Working with Claude Code

This project is designed for AI-assisted development. The CLAUDE.md file provides context for Claude Code sessions.

```bash
# Start a Claude Code session
claude

# The CLAUDE.md will be automatically loaded as context
```

## Philosophy

### The Aristoi Principle
Disability is Expertise. People with disabilities are the advanced pilots of human cognitive adaptation. We follow their lead.

### Prosthetics, Not Oracles
We build cognitive prosthetics (scaffolds that augment agency) rather than oracles (black boxes that replace cognition).

### The Playtest Aesthetic
Like Slay the Spire's development: the system should feel playable and worthwhile before it's polished. Placeholders are charming, not broken. Participation feels valuable now, not "once it's done."

## Key Documents

- **[CLAUDE.md](CLAUDE.md)** - Philosophy, constraints, and guidance for development
- **[PROJECT_PLAN.md](PROJECT_PLAN.md)** - Phased roadmap and MVP features
- **[docs/TECHNICAL_CONSTRAINTS.md](docs/TECHNICAL_CONSTRAINTS.md)** - All technical constraints
- **[docs/MVP_SPEC.md](docs/MVP_SPEC.md)** - Feature specifications and user stories
- **[docs/principles/](docs/principles/)** - Foundational principles and red lines

## The Red Lines

Things we will not build:
1. **Surveillance tools** - No behavioral tracking or compliance monitoring
2. **Management interfaces** - No dashboards for institutions to monitor users
3. **Virtual institutions** - No technologies that turn a home into a facility
4. **Data grabs** - No centralized storage without explicit, revocable consent

See [docs/principles/](docs/principles/) for the full ethical charter.

## Contributing

This project is in early formation. The first users are collaborators in building it. If you're interested in contributing, reach out to the Aristoi Institute.

## License

Open source (specific license TBD). The Aristoi Institute defaults to permissive OSS licenses as part of the Commons Approach.
