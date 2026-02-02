# Aristoi Platform: Values

**Status:** Active
**Last Updated:** 2026-02-02

This document states what we believe. It answers "should we build this?" before any technical discussion begins.

For how these values are implemented, see [IMPLEMENTATION.md](IMPLEMENTATION.md).

---

## 1. Disability is Expertise

> People with disabilities are the advanced pilots of human cognitive adaptation. We follow their lead in design, implementation, and prioritization. Their experience is not a constraint to work around—it is the expertise that shapes the solution.

**The test:** Are we designing *with* people who have IDD, or *for* them?

→ [How we implement this](IMPLEMENTATION.md#accessibility-cluster) | [Client application decision](strategic/decisions/ADR-004-client-application.md)

---

## 2. Prosthetics, Not Oracles

> We build cognitive prosthetics (scaffolds that augment agency) rather than oracles (black boxes that replace cognition). The human remains in control. The tool extends capability without extracting autonomy.

**The test:** Does this feature help the person think, or does it think for them?

→ [How we implement this](IMPLEMENTATION.md#value--implementation-mapping) | [Complexity apertures](context/TECHNICAL_CONSTRAINTS.md)

---

## 3. The Discipline of Not Helping

> "A machine does not have the capability of impatience. It can not get overtired, however understandably. It will not accidentally sigh, however regretted."

The tool creates space for the person to step forward by allowing support people to take a half-step back with confidence. But the tool must never substitute for the person's own cognition.

**The test:** Does this feature scaffold the person's agency, or replace it?

---

## 4. Tools That Grow Quieter

> A cognitive prosthetic succeeds when it can be leaned on when needed and recedes when not. Tools should grow quieter over time as confidence and competence increase.

**The test:** Can this feature fade into the background when not needed?

→ [How we implement this](IMPLEMENTATION.md#session-cluster) | [Bounded sessions spec](planning/PROJECT_PLAN.md)

---

## 5. The Red Lines

These are hard stops. We do not build:

| Red Line | We Will Not Build |
|----------|-------------------|
| **Surveillance** | Passive behavioral tracking, "check-in" systems that report to others, compliance monitoring |
| **Behavior modification** | Gamification designed to shape behavior toward external goals |
| **Management interfaces** | Dashboards for institutions/employers to monitor "productivity" of people with disabilities |
| **Virtual institutions** | Technologies that turn a home into a facility through digital means |
| **Data grabs** | Centralized storage of sensitive data without explicit, affirmative, revocable consent |

**The test:** If it would be creepy in a group home, it's creepy here.

→ [How we enforce this](IMPLEMENTATION.md#vault-cluster) | [Vault architecture](context/PERSONAL_DATA_VAULT.md)

---

## 6. Data Sovereignty

> Users control their own data. Local-first. Sync is opt-in, not required.

Consent must be:
- **Explicit** — actively granted, not default-on
- **Affirmative** — clear "yes," not absence of "no"
- **Informed** — user understands what they're agreeing to
- **Revocable** — can withdraw at any time, and it actually works
- **Granular** — can consent to some things, not others
- **Verified** — not just clicked through

**The test:** Can the user see, control, and delete their data at any time?

→ [How we implement this](IMPLEMENTATION.md#vault-cluster) | [Consent model](context/CONSENT_AND_DATA_SOVEREIGNTY.md) | [Vault spec](context/PERSONAL_DATA_VAULT.md)

---

## 7. Separation of Concerns

> Experience and data are independent layers. The interface is swappable without touching the data.

Same information can render as detailed document, simple summary, audio, chat, or ambient notification. The presentation serves the person, not the other way around.

**The test:** Can we change how something looks without changing what it means?

→ [How we implement this](IMPLEMENTATION.md#architecture-overview) | [Client architecture](strategic/decisions/ADR-004-client-application.md)

---

## 8. Legibility & Introspectability

> The system must be understandable. Audit trails. No hidden operations. Architecture should be explicable, not just functional.

**The test:** Can someone understand what the system is doing and why?

→ [How we implement this](IMPLEMENTATION.md#legibility-cluster) | [Event sourcing](planning/PROJECT_PLAN.md)

---

## 9. Security as Dignity

> Security is a dignity issue. We're handling personal data from vulnerable populations. One breach destroys trust.

**The test:** Would we be comfortable if this person's data were our own family's?

→ [How we implement this](IMPLEMENTATION.md#vault-cluster) | [Security config](strategic/decisions/ADR-004-client-application.md)

---

## 10. Open Source & Commons

> Cognitive infrastructure should be a public utility. No rent-seeking subscriptions on essential cognitive aids.

- Default to open source licenses (AGPL, MIT, Apache)
- Use existing OSS tools in appropriate roles
- The system is a composition of tools, not a monolith

**The test:** Could someone fork this and run it themselves?

→ [How we implement this](IMPLEMENTATION.md#decisions-made) | [Technology stack](strategic/decisions/ADR-001-technology-stack.md) | [Tool composition](strategic/decisions/ADR-002-tool-composition.md)

---

## 11. Honest Over Impressive

> Design for service, not impression. No theater of intelligence. No features that exist to seem smart rather than be useful.

**The test:** Is this feature genuinely useful, or does it just look impressive?

→ [How we implement this](IMPLEMENTATION.md#session-cluster)

---

## 12. Task-Complete Quiescence

> When your work is done, the tool is done with you. No engagement loops, no manufactured activity, no feeds to scroll. The tool respects your time by releasing you.

**The test:** Does this feature let people leave when they're done?

→ [How we implement this](IMPLEMENTATION.md#session-cluster) | [Bounded sessions](planning/PROJECT_PLAN.md)

---

## How to Use This Document

**When proposing a feature:** Find which value it serves. If it doesn't serve a stated value, question whether we should build it.

**When something feels wrong:** Check it against the red lines. If it would be creepy in a group home, it's creepy here.

**When making trade-offs:** Values are ordered roughly by priority. Earlier values constrain later ones.

---

> **Core Planning Documents:**
> - [VALUES.md](VALUES.md) — Why we build (this document)
> - [IMPLEMENTATION.md](IMPLEMENTATION.md) — What we've built
> - [PROJECT_PLAN.md](planning/PROJECT_PLAN.md) — What's next
> - [COST.md](COST.md) — What it costs
