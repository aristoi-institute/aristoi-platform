# Aristoi Platform - Internal Collaboration & Governance Tooling

## Project Identity

This is the **Aristoi Institute's internal platform**: a collaboration space for the team (board, advisors, contractors, volunteers) to work on projects, share status, request support, give feedback, and participate in governance.

It is also a **laboratory**: a testing ground for concepts like Collaborative Consensus Reality Models, adaptive interfaces, and dignity-preserving cognitive prosthetics that will inform later projects (IEP Navigator, Ambient Assistive Tech).

**Users**: People with diverse cognitive styles, including people with intellectual and developmental disabilities. The system adapts to different ways of processing information—not by simplifying for some users, but by offering multiple valid paths to the same shared understanding.

## Core Philosophy

### The Aristoi Principle: Disability is Expertise

People with disabilities are the advanced pilots of human cognitive adaptation. We follow their lead in design, implementation, and prioritization. Their experience is not a constraint to work around—it is the expertise that shapes the solution.

### Prosthetics, Not Oracles

We build **cognitive prosthetics** (scaffolds that augment agency) rather than **oracles** (black boxes that replace cognition). The human remains in control. The tool extends capability without extracting autonomy.

> "We aren't building tools to make life easy; we are building tools to make independent life possible. We are building the harness so people can take the swing."

### The Discipline of Not Helping

> "A machine does not have the capability of impatience. It can not get overtired, however understandably. It will not accidentally sigh, however regretted."

The tool creates space for the person to step forward by allowing support people to take a half-step back with confidence. But the tool must never substitute for the person's own cognition—it scaffolds, it doesn't replace.

### Tools That Grow Quieter

A cognitive prosthetic succeeds when it can be leaned on when needed and recedes when not. Tools should grow quieter over time as confidence and competence increase.

> "A cognitive prosthetic becomes a moral failure when it stops acting as an interface to shared reality and starts acting as a world of its own."

### Collaborative Consensus Reality Models

This project is a laboratory for systems where all minds—regardless of cognitive style—can participate in building shared understanding. The goal is not consensus through averaging, but coherence through genuine inclusion of diverse perspectives.

---

## The Red Lines

These are hard stops. We do not build:

1. **Surveillance tools**: No passive behavioral tracking, no "check-in" systems that report to others, no compliance monitoring
2. **Behavior modification**: No gamification designed to shape behavior toward external goals
3. **Management interfaces**: No dashboards for institutions/employers to monitor "productivity" of people with disabilities
4. **Virtual institutions**: No technologies that turn a home into a facility through digital means
5. **Data grabs**: No centralized storage of sensitive data without explicit, affirmative, revocable consent

**The test**: If a feature would be creepy in a group home, it's creepy here.

---

## Technical Constraints

### Architecture: Separation of Concerns

```
┌─────────────────────────────────────────────────┐
│           Experience/Interface Layer            │
│  (swappable, composable, adaptable per user)    │
│   Website → Chatbot → Voice → Ambient → ???     │
└─────────────────────────────────────────────────┘
                          │ API / Contract
┌─────────────────────────────────────────────────┐
│              Data/Information Layer             │
│    (stable, semantic, presentation-agnostic)    │
│   Content, decisions, context, permissions      │
└─────────────────────────────────────────────────┘
```

- Data model is semantically rich but presentation-agnostic
- Interface layer is swappable without touching data layer
- Complexity apertures live in experience layer
- Same information can render as detailed doc, simple summary, audio, chat, etc.

### Adaptability (Bidirectional)

**Inbound (Understanding):**
- Tasks: what do I need to do?
- Information: what do I need to know?
- Asks: what's being requested of me?

**Outbound (Expression):**
- Needs: what do I require?
- Desires: what do I want?
- Ideas: what do I want to contribute?
- Plans: how will I implement this?

The system adapts in both directions: helps you understand what's coming at you (in your way), helps you articulate what's coming from you (in your way).

### Data Sovereignty

**Local-First**: Data lives on user's device/control by default. Sync is opt-in, not required.

**Bring Your Own AI (BYOAI)**: Any field where you put personal data can connect to your AI tools. Your data, your prosthetic, your choice.

**Edit Rights Scoped to Ownership**:
- You can edit your own inputs (nearly unlimited)
- You cannot overwrite others' inputs about you
- You can add context to anything (multiple perspectives coexist)

**CCRM Contribution (Opt-In)**:
- Work artifacts are shared (they're the work)
- Process metadata (how long, how many attempts, communications) is private by default
- Quick review before anything feeds the shared model
- Easy removal of anything you don't want contributing

### Consent Model

```
Consent must be:
├── Explicit (actively granted, not default-on)
├── Affirmative (clear "yes," not absence of "no")
├── Informed (user understands what they're agreeing to)
├── Revocable (can withdraw at any time, and it actually deletes)
├── Granular (can consent to some things, not others)
└── Verified (not just clicked through)
```

### Open Source & Commons

- Default to Open Source licenses (AGPL, MIT, Apache)
- Use existing OSS tools in appropriate roles
- No rent-seeking subscriptions on essential cognitive aids
- The system is a composition of tools, not a monolith

### Legibility & Introspectability

- The system of systems must be readable—someone can understand what's happening
- Audit trails: what happened, when, triggered by whom/what
- No hidden operations
- Architecture should be explicable, not just functional

### Security & Testing

- Secure by design, not bolted on
- Adversarial testing in CI/CD pipeline
- Automated security scanning on every build
- Tests document behavior—they're part of legibility
- Builds fail on security regressions

### The Keyboard Test

> "The old keyboard used simple models trained on your specific typing patterns that were fast, efficient, and personalized. The new one uses massive models trained on everyone's data... It's 'smarter' in the abstract and dumber for you specifically."

**Constraint**: Optimize for the specific user, not the statistical average. Simple and tuned beats complex and generic.

---

## Development Principles

### 1. Best Practices Before Technology
Adopt approaches from organizations doing inclusion correctly. Technology amplifies—it should amplify good patterns, not substitute for them.

### 2. Grow From the Seed
Start with the simplest thing that could work, observe how real people use it, evolve based on what we learn.

### 3. Design for the Margins, Benefit the Center
When you design for someone who needs more scaffolding, everyone benefits.

### 4. Dignity Over Efficiency
If a feature is fast but feels condescending, it fails. If a feature is slower but preserves agency, it succeeds.

### 5. Nothing About Us Without Us
People with IDD must be involved in every phase. Simulated or assumed user needs are insufficient.

### 6. Simple Script > Complex Tool
If a simple solution works better than a complex one, ship the simple one. Measure success by friction removed, not by sophistication.

### 7. Pragmatism Over Purity
If an iframe works, is secure, and doesn't violate constraints—use the iframe. We're not precious about elegance. Working code that serves users beats architecturally pure code that doesn't ship. "Inelegant" is not a reason to reject a solution.

### 8. Honest Over Impressive
Design for service, not impression. No theater of intelligence. No features that exist to seem smart rather than be useful.

### 9. Task-Complete Quiescence
When your work is done, the tool is done with you. No engagement loops, no manufactured activity, no feeds to scroll. The tool respects your time by releasing you.

### 10. The Playtest Aesthetic (Slay the Spire / Balatro Model)

The first thing this tool will be used to build is itself. The users are collaborators, not QA.

**What this means:**
- The system should feel *playable* and *worthwhile* before it's polished
- Use intentionally charming placeholders (like Slay the Spire's hand-drawn card art during development)
- "Work in progress" is the aesthetic, not an apology
- Build in small discoveries of delight (like Balatro's "wait, these combine?")
- Participation feels valuable *now*, not "once it's done"

**The recursive constraint:**
- The MVP must be good enough for people with IDD to participate in building the MVP
- If the tool fails its users, they'll tell us while using it
- This is a feature, not a bug

**Placeholder philosophy:**
- Placeholders should be honest ("this will be better") and charming ("but it's kind of cute")
- Never broken, just unfinished
- The unfinished state invites contribution, not criticism

---

## Working in This Repository

When contributing:

1. Read existing code before modifying
2. Keep changes focused on the immediate need
3. Test with real users whenever possible
4. Ask: "Does this preserve or enhance the agency of the person using it?"
5. When uncertain, prefer the option that gives the user more control
6. Prefer established OSS over custom implementations
7. Every tool choice should be justifiable: "we use X for Y because Z"

### Code Patterns

1. **Prefer explicit over clever** - Code is read more than written
2. **Handle the human edge cases** - The "unusual" case is often the most important one
3. **Document the why** - Implementation changes; intent persists
4. **Test from the user perspective** - Does this actually help someone participate?
5. **Fail predictably** - When wrong, be obviously wrong (not confidently wrong)

---

## Questions to Hold

As you work, keep these questions alive:

- Who is not in the room right now, and how would they experience this?
- What are we assuming about cognitive capacity that might not be true for everyone?
- Is this tool doing something *for* someone or *with* someone?
- Does this feature make the person more capable of participating in shared reality, or less?
- Would this feel dignified to use?
- What happens when this component fails?
