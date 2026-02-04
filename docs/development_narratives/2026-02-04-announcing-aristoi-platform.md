# Building the Aristoi Platform: An Internal Tool That Might Be Useful to Others

The Aristoi Institute needs internal collaboration tooling. We have a team that includes board members, advisors, contractors, and volunteers—some of whom have intellectual and developmental disabilities. We need a way for everyone to see project status, understand their tasks, contribute ideas, and participate in governance decisions.

So we're building it. This post describes what we're making, why we're making the architectural choices we are, and where we are in the process.

This is the beginning of the codebase, before much of the implementation. Some of it is in flight. This is intentional. We want useful feedback—on the approach, the architecture, the assumptions. If something here seems wrong or naive, we want to know now.

**The repository is at [github.com/aristoi-institute/aristoi-platform](https://github.com/aristoi-institute/aristoi-platform)**

---

## What We're Building

A collaboration platform for our team to:

- See what projects exist and their current status
- Know what they need to do
- Request support or give feedback
- Contribute updates and ideas
- Participate in decisions

The first project we're using it for is building the platform itself. If the tool isn't accessible enough for our team members with IDD to participate in its own development, it isn't accessible enough. We call this the [recursive constraint](https://github.com/aristoi-institute/aristoi-platform/blob/claude/setup-board-participation-dpfdo/docs/VALUES.md)—the MVP must be good enough for people with IDD to participate in building the MVP.

---

## The Core Design Constraint

Our users process information in genuinely different ways. This isn't about simplified interfaces for some people and "real" interfaces for others. It's about the same underlying information being presentable at different levels of detail—what we're calling "[complexity apertures](https://github.com/aristoi-institute/aristoi-platform/blob/claude/setup-board-participation-dpfdo/docs/context/TECHNICAL_CONSTRAINTS.md)."

A project update is a project update. But how it renders might be a detailed document, a simple summary, or an audio explanation, depending on what the person needs at that moment. These might be the same person at different times, with different amounts of cognitive bandwidth available.

We've been joking internally about "the lettuce"—the idea that a status update could be [rendered as a talking head of lettuce reading from notes](https://github.com/aristoi-institute/aristoi-platform/blob/claude/setup-board-participation-dpfdo/docs/strategic/decisions/ADR-002-tool-composition.md), if that's genuinely the presentation format that works for someone. The point isn't that we're building a lettuce. The point is that rendering is completely decoupled from data—same content, radically different presentations, user's choice.

This requirement shapes everything else. The [data layer stores information semantically](https://github.com/aristoi-institute/aristoi-platform/blob/claude/setup-board-participation-dpfdo/docs/IMPLEMENTATION.md), separate from presentation. The interface layer renders it appropriately for whoever's looking. Same reality, different lenses.

(We're internally calling the underlying data model a "[Collaborative Consensus Reality Model](https://github.com/aristoi-institute/aristoi-platform/blob/claude/setup-board-participation-dpfdo/docs/context/CCRM.md)"—everyone looking at shared truth, just through the aperture that works for them.)

---

## How We're Keeping Ourselves Honest

We're calling our documentation approach "values-driven systems engineering," which sounds more impressive than it is. The idea is simple: every technical decision should trace back to a stated value, and every stated value should have concrete technical implementations. If you can't draw the line in both directions, something's wrong.

(There's a saying we keep coming back to: "The more beautiful your documentation, the more beautiful your product." Corny, sure. But with the tools available now, it's becoming literally true—documentation that's clear enough can become a constraint on implementation, not just a description of it.)

We've seen too many projects where the principles live in one document and the architecture lives in another and they slowly drift apart until the readme says "privacy-first" and the codebase is logging everything to a third-party analytics service. The point of being annoyingly explicit about the linkage is to make that drift harder.

The [documentation](https://github.com/aristoi-institute/aristoi-platform/blob/claude/setup-board-participation-dpfdo/docs/README.md) is organized around four core documents that exist in tension with each other:

- **[Values](https://github.com/aristoi-institute/aristoi-platform/blob/claude/setup-board-participation-dpfdo/docs/VALUES.md)** — twelve principles, each with a test you can apply ("if it would be creepy in a group home, it's creepy here")
- **[Implementation](https://github.com/aristoi-institute/aristoi-platform/blob/claude/setup-board-participation-dpfdo/docs/IMPLEMENTATION.md)** — what we've actually decided, with explicit links to which values each decision serves
- **[Project Plan](https://github.com/aristoi-institute/aristoi-platform/blob/claude/setup-board-participation-dpfdo/docs/planning/PROJECT_PLAN.md)** — what we're building next
- **[Cost](https://github.com/aristoi-institute/aristoi-platform/blob/claude/setup-board-participation-dpfdo/docs/COST.md)** — what it costs to run, because principles don't matter if you can't sustain them

The values doc links down to implementations. The implementation doc links up to values. Every architecture decision record explains which values it serves. It's a bit obsessive, but it means you can ask "why is this designed this way?" and actually get an answer that traces back to something we believe, not just "because that's how we built it."

We're not claiming this is novel—it's basically just being disciplined about documentation. But we're finding it useful, especially for a project where the ethical constraints are genuinely load-bearing. When someone proposes a feature, the first question is "[which value does this serve?](https://github.com/aristoi-institute/aristoi-platform/blob/claude/setup-board-participation-dpfdo/docs/README.md)" If the answer is "none of them," that's worth knowing before you build it.

---

## Why These Technical Choices

**Electron for the desktop application.** We need consistent accessibility across platforms. Chromium's screen reader support is the same whether you're on Windows, Mac, or Linux. Native webviews vary. Tauri would be lighter, but [accessibility consistency wins](https://github.com/aristoi-institute/aristoi-platform/blob/claude/setup-board-participation-dpfdo/docs/strategic/decisions/ADR-004-client-application.md).

**SvelteKit for the web framework.** Simple mental model, small bundles, good accessibility primitives, progressive enhancement by default. We're optimizing for maintainability by a small team, not impressive architecture. The full rationale is in [ADR-001](https://github.com/aristoi-institute/aristoi-platform/blob/claude/setup-board-participation-dpfdo/docs/strategic/decisions/ADR-001-technology-stack.md).

**PostgreSQL for the database.** Proven, boring, does what we need. We're using event sourcing—all changes are immutable events in an append-only log, with other views derived from that. This gives us full audit trails and the ability to replay history. Want to know exactly what the system looked like last Tuesday at 3pm? [Replay from the event log](https://github.com/aristoi-institute/aristoi-platform/blob/claude/setup-board-participation-dpfdo/docs/planning/PROJECT_PLAN.md). See the [datastore architecture](https://github.com/aristoi-institute/aristoi-platform/blob/claude/setup-board-participation-dpfdo/docs/planning/PROJECT_PLAN.md) for specifics.

**Client-side encryption for personal data.** Users hold their own keys. We operate the infrastructure but cannot read their data. When they choose to share something with the organization, that's an active choice with a clear prompt. They can see exactly what they're sharing and why, and they can decline without pressure. The [vault architecture](https://github.com/aristoi-institute/aristoi-platform/blob/claude/setup-board-participation-dpfdo/docs/context/PERSONAL_DATA_VAULT.md) explains how this works; the [consent model](https://github.com/aristoi-institute/aristoi-platform/blob/claude/setup-board-participation-dpfdo/docs/context/CONSENT_AND_DATA_SOVEREIGNTY.md) explains why.

This last one adds significant complexity. We're building a [separate vault service](https://github.com/aristoi-institute/aristoi-platform/blob/claude/setup-board-participation-dpfdo/docs/IMPLEMENTATION.md) with a zero-knowledge architecture—deployed in its own environment, following the Signal model. The vault stores encrypted blobs; only the user can decrypt them. If a user decides three years from now to share historical data with us, they can—it's been sitting encrypted in their vault the whole time, and they can opt in retroactively to any scope they want. Worth the complexity.

---

## The Session Model

Sessions have endings. When you're done with what you came to do, the tool is done with you. No engagement loops, no feeds to scroll, no notifications trying to pull you back in. We call this "[task-complete quiescence](https://github.com/aristoi-institute/aristoi-platform/blob/claude/setup-board-participation-dpfdo/docs/VALUES.md)."

At the end of each session, there's a consent prompt: "Do you want to share data from this session with us?" It shows exactly what was collected, explains why we're asking, and makes clear that declining is fine—the data stays in their vault either way. They can sleep on it and decide later. The [session design](https://github.com/aristoi-institute/aristoi-platform/blob/claude/setup-board-participation-dpfdo/docs/IMPLEMENTATION.md) documents how this works.

This is partly values-driven (people with disabilities have historically had very little control over their own data) and partly practical (trust is the foundation; one creepy interaction destroys it). We have explicit [red lines](https://github.com/aristoi-institute/aristoi-platform/blob/claude/setup-board-participation-dpfdo/docs/VALUES.md) about what we won't build—no surveillance, no behavior modification, no management dashboards. The test: if it would be creepy in a group home, it's creepy here.

---

## Mobile and Tablet

The same web application runs everywhere. Different native shells wrap it—Electron on desktop, native iOS and Android shells with WebViews on mobile. Same app, platform-appropriate feel. The [platform matrix](https://github.com/aristoi-institute/aristoi-platform/blob/claude/setup-board-participation-dpfdo/docs/strategic/decisions/ADR-004-client-application.md) shows how this breaks down.

Tablets are particularly important for our user base. The architecture supports this without requiring separate implementations.

---

## Some Details That Might Be Interesting

**Contributions flow through a [five-stage pipeline](https://github.com/aristoi-institute/aristoi-platform/blob/claude/setup-board-participation-dpfdo/docs/context/CONTRIBUTION_SYSTEM.md)**: expression, interpretation, enrichment, integration, confirmation. The system helps structure and contextualize input without replacing human judgment. The person always confirms before anything becomes part of the shared model. This is the "prosthetics not oracles" value made concrete—the tool assists cognition, it doesn't substitute for it.

**The architecture clusters around overlapping values.** We noticed that certain technical decisions kept serving the same combinations of values, so we documented them as [architectural clusters](https://github.com/aristoi-institute/aristoi-platform/blob/claude/setup-board-participation-dpfdo/docs/IMPLEMENTATION.md)—the vault cluster (data sovereignty + red lines + security + legibility), the session cluster (tools grow quieter + honest + prosthetics), and so on. It's a useful way to see which pieces of the system are doing the most ethical load-bearing.

**We're tracking [what we're not paying for](https://github.com/aristoi-institute/aristoi-platform/blob/claude/setup-board-participation-dpfdo/docs/COST.md) as explicitly as what we are.** No per-seat SaaS licensing (open source stack). No Kubernetes (overkill). No dedicated DevOps (simple enough for one maintainer). The whole thing should run on $30-80/month for our current scale, and we're not optimizing for hypothetical massive scale we don't need.

---

## Current Status

We're in planning and early implementation. The architecture is documented, technology choices are made, [sixteen services are specified](https://github.com/aristoi-institute/aristoi-platform/blob/claude/setup-board-participation-dpfdo/docs/IMPLEMENTATION.md), cost estimates are established. Phase 0 focuses on expert feedback collection.

The documentation is more developed than the code right now. That's deliberate—we're trying to think through the hard problems before writing implementations that bake in the wrong assumptions. The [values-driven systems engineering](https://github.com/aristoi-institute/aristoi-platform/blob/claude/setup-board-participation-dpfdo/docs/README.md) approach (yes, we're still workshopping the name) is partly about making sure the thinking happens before the coding.

---

## We Want Feedback

This is genuinely early. The [repository](https://github.com/aristoi-institute/aristoi-platform) is public. If you're working on collaboration tools for neurodiverse teams, accessible software design, or consent-first data architecture, we want to hear from you. If something in our approach seems wrong, we want to hear that too. Now is when feedback is most useful.

Start with the [README](https://github.com/aristoi-institute/aristoi-platform/blob/claude/setup-board-participation-dpfdo/README.md) or dive into the [documentation](https://github.com/aristoi-institute/aristoi-platform/blob/claude/setup-board-participation-dpfdo/docs/README.md). Comments, issues, and suggestions welcome.

---

*The Aristoi Institute works on tools and approaches that support people with intellectual and developmental disabilities in living self-directed lives. If you find value in this work and want to support its continued development, you can [contribute here](https://www.aristoi.institute/support).*
