# Aristoi Platform - Board Participation Tooling

## Project Identity

This is **Project 0** of the Aristoi Institute: building governance scaffolding that enables full, substantive participation for board members with Intellectual and Developmental Disabilities (IDD).

This is not a token accessibility layer. This is the foundation.

## Core Philosophy

### The Aristoi Principle: Disability is Expertise

People with disabilities are the advanced pilots of human cognitive adaptation. We follow their lead in design, implementation, and prioritization. Their experience is not a constraint to work around—it is the expertise that shapes the solution.

### Prosthetics, Not Oracles

We build **cognitive prosthetics** (scaffolds that augment agency) rather than **oracles** (black boxes that replace cognition). The human remains in control. The tool extends capability without extracting autonomy.

### Collaborative Consensus Reality Models

This project is a laboratory for systems where all minds—regardless of cognitive style—can participate in building shared understanding. The goal is not consensus through averaging, but coherence through genuine inclusion of diverse perspectives.

## What We're Building

**The Governance Scaffolding**: Tools and protocols that transform exclusionary governance patterns (long PDFs, rapid verbal debate, assumed background knowledge) into accessible decision-making infrastructure:

- Accessible decision briefs
- Asynchronous voting and deliberation mechanisms
- Pre-meeting simulation/rehearsal protocols
- Multi-modal communication pathways

## Development Principles

### 1. Best Practices Before Technology

Adopt approaches from organizations doing inclusion correctly and joyfully, regardless of their domain. Technology amplifies—it should amplify good patterns, not substitute for them.

### 2. Grow From the Seed

This project is deliberately iterative. We start with the simplest thing that could work, observe how real people use it, and evolve based on what we learn. Premature optimization is the enemy of discovery.

### 3. Design for the Margins, Benefit the Center

When you design for someone who needs more scaffolding, everyone benefits. Curb cuts aren't just for wheelchairs.

### 4. Dignity Over Efficiency

Speed and polish are secondary to respect. If a feature is fast but feels condescending, it fails. If a feature is slower but preserves agency, it succeeds.

### 5. Nothing About Us Without Us

People with IDD must be involved in every phase: requirements gathering, design review, testing, and iteration. Simulated or assumed user needs are insufficient.

## Technical Guidance

### Architecture Philosophy

- **Simplicity first**: The right abstraction is the one you need today, not the one you might need someday
- **Evolvable over perfect**: Build for change, not for permanence
- **Observable**: Make system state visible and understandable to operators and, where appropriate, to users

### Code Patterns

When working in this codebase:

1. **Prefer explicit over clever** - Code is read more than written; optimize for the next person
2. **Handle the human edge cases** - The "unusual" case is often the most important one
3. **Document the why** - Implementation changes; intent persists
4. **Test from the user perspective** - Does this actually help someone participate?

### Accessibility as Architecture

Accessibility is not a feature to add later. It is a structural constraint that shapes every decision. If a component cannot be made accessible, the component is wrong.

## Project Phases

### Phase 0: Foundation (Current)
- Document use cases and foundational principles
- Establish development patterns
- Build understanding of necessary components

### Phase 1: Minimal Viable Scaffolding
- Simplest possible tools that enable one real board meeting with full participation
- Observe, learn, iterate

### Phase 2: Structured Iteration
- Formalize what works
- Expand capabilities based on observed needs
- Begin extracting patterns applicable to future projects (IEP Navigator, etc.)

## The Laboratory

This project serves as a testing ground for concepts we intend to apply more broadly:

- **Collaborative Consensus Reality Models**: How can diverse minds build shared understanding?
- **Multi-modal participation**: How do we support different communication styles and speeds?
- **Trusted support integration**: How do caregivers and support professionals participate without substituting for the person?
- **Dignity-preserving AI assistance**: How can AI augment without patronizing?

Lessons learned here will inform Project 2 (IEP Navigator) and Project 3 (Ambient Embedded Assistive Tech).

## Working in This Repository

When contributing:

1. Read existing code before modifying
2. Keep changes focused on the immediate need
3. Test with real users whenever possible (even informal testing counts)
4. Ask: "Does this preserve or enhance the agency of the person using it?"
5. When uncertain, prefer the option that gives the user more control

## Questions to Hold

As you work, keep these questions alive:

- Who is not in the room right now, and how would they experience this?
- What are we assuming about cognitive capacity that might not be true for everyone?
- Is this tool doing something *for* someone or *with* someone?
- What would it mean for this to succeed completely?
