# Collaborative Consensus Reality Model (CCRM)

## What Problem Are We Solving?

Traditional collaboration tools assume a shared reality: everyone sees the same document, the same status, the same priority. But reality isn't singular—it's constructed differently by each mind that encounters it.

When the same board document lands in front of different people, they don't see the same thing. Not because one is "right" and one is "wrong," but because their cognitive tools for constructing meaning from symbols differ. This isn't about ability or capacity—it's about different valid ways of processing information.

Most software ignores this. It presents one reality and hopes everyone can adapt to it.

We're trying something different: **a system where multiple minds contribute to, and draw from, a shared model of reality—without requiring any single mind to conform to another's way of seeing.**

---

## Definition

A **Collaborative Consensus Reality Model (CCRM)** is:

> A living, multi-perspective representation of shared understanding—what we know, what we've decided, what we're trying to do—that can be rendered appropriately for different minds without losing coherence.

Key properties:

| Property | Meaning |
|----------|---------|
| **Collaborative** | Multiple people contribute; no single author owns the truth |
| **Consensus** | Not averaging or voting, but *coherence*—the model holds together even with disagreement |
| **Reality** | Represents something actual: decisions made, work done, goals pursued |
| **Model** | An abstraction that can be queried, rendered, and evolved |

---

## What CCRM Is Not

**Not a document.** Documents are static, linear, and assume a single reader. A CCRM is structured data that can render into many forms.

**Not a database.** Databases store facts. A CCRM stores meaning—including uncertainty, disagreement, and context.

**Not AI-generated consensus.** The model is built from human contributions. AI may help render or query it, but the substance comes from people.

**Not a voting system.** Consensus here doesn't mean majority rule. It means a model that coherently includes multiple perspectives, even contradictory ones.

---

## The Layers of CCRM

### Layer 1: Artifacts (What Happened)

The concrete outputs of work:
- Decisions made
- Documents created
- Tasks completed
- Commitments recorded

These are facts. They happened. They go into the model automatically when work is done.

**Example**: "On 2026-02-01, the team decided to use SvelteKit for the web framework."

### Layer 2: Context (Why and How)

The meaning around artifacts:
- Why a decision was made
- What alternatives were considered
- Who was involved
- What constraints applied

This layer is contributed by participants. It answers "what does this artifact mean?"

**Example**: "SvelteKit was chosen because simplicity aligned with our 'simple script > complex tool' principle. Next.js was considered but rejected due to React complexity."

### Layer 3: Perspectives (How Different Minds See It)

Multiple viewpoints on the same artifact:
- "I think this was the right call" (agreement)
- "I'm worried about ecosystem size" (concern)
- "I didn't understand the tradeoffs" (needs clarification)

Perspectives don't override each other. They coexist. Disagreement is information, not error.

**Example**: "Rob supported SvelteKit. Advisor X expressed concern about hiring. These perspectives are both part of the record."

### Layer 4: Implications (What It Means Going Forward)

How artifacts connect to goals and future work:
- What this decision enables
- What it constrains
- What needs to happen next

**Example**: "Choosing SvelteKit means we need to document patterns for contributors unfamiliar with Svelte."

---

## How CCRM Is Established

### Initial Seeding

A CCRM doesn't spring from nothing. It's seeded with:
- **Stated goals**: What are we trying to accomplish?
- **Foundational principles**: What values guide our decisions?
- **Initial participants**: Who is part of this shared reality?
- **Starting artifacts**: What already exists?

For Aristoi, the seed includes:
- The ethical charter and principles
- The four initial projects
- The initial team (board, advisors, etc.)
- This documentation

### Contribution Mechanisms

Anyone in the system can contribute:

| Contribution Type | What It Is | Example |
|-------------------|------------|---------|
| **Work artifact** | Something concrete you did | "Completed task X" |
| **Status update** | Where things stand | "Project 1 is in research design phase" |
| **Context addition** | Meaning around something | "The reason we chose Y was..." |
| **Perspective** | Your view on something | "I'm concerned about Z" |
| **Question** | Seeking shared understanding | "What did we decide about W?" |

### The Review Gate

Before process metadata enters the CCRM:
1. Work happens in your private sandbox
2. Artifacts (outputs) enter automatically
3. Process data (how long, how many tries, communications) is collected locally
4. You review a list of process items
5. You remove anything you don't want shared
6. Remaining items enter the CCRM

**Why this matters**: You can contribute your insights without exposing your struggles. The CCRM sees your capability, not your journey—unless you choose to share the journey.

---

## How CCRM Is Built and Maintained

### Incremental Construction

The model grows over time:
- Each contribution adds to it
- Nothing is deleted (but things can be deprecated or superseded)
- History is preserved
- Evolution is visible

### Attribution

Every piece of the model knows where it came from:
- Who contributed it
- When it was added
- What it responds to (if applicable)
- Whether it's been updated

**Why this matters**: You can trust the model because you can trace it. You can ask "who said this?" and get an answer.

### Conflict Handling

When perspectives contradict:
- Both are preserved
- The contradiction is marked
- Resolution is optional, not required
- If resolved, the resolution is itself an artifact

**Example**: "Advisor A thinks we should launch in March. Advisor B thinks we need more testing. These perspectives coexist until a decision is made. When a decision is made, it becomes an artifact with both perspectives as context."

### Decay and Relevance

Not all information stays equally important:
- Recent contributions are more prominent
- Old artifacts can be marked as superseded
- Principles endure longer than task statuses
- Users can indicate "this is still relevant" or "this is outdated"

---

## How CCRM Is Interacted With

### Querying

Users can ask questions of the model:
- "What's the current status of Project 1?"
- "What did we decide about technology stack?"
- "Who is working on the IEP Navigator?"
- "What are the open concerns about X?"

The system retrieves relevant artifacts, context, and perspectives.

### Rendering (Complexity Apertures)

The same information renders differently based on user needs:

| Aperture | What It Shows | Who It Serves |
|----------|---------------|---------------|
| **Simple** | Core facts, clear language, minimal detail | Quick orientation, cognitive accessibility |
| **Standard** | Full context, related items, some history | Most users most of the time |
| **Detailed** | Everything: all perspectives, full history, implications | Deep analysis, audit needs |

Users choose their aperture. The system remembers preferences.

### Modalities

The model can render as:
- Text (default)
- Visual (diagrams, timelines, status boards)
- Audio (read aloud, summarized)
- Conversational (chat interface to query)

**Future**: ambient/environmental rendering for Project 3.

### Contributing While Interacting

Interaction is also contribution:
- Questions become part of the record (someone wanted to know X)
- Confusion signals gaps in the model
- Corrections update understanding

---

## How CCRM Is Utilized for Collective Goals

### Decision Support

When a decision needs to be made:
1. The model surfaces relevant context
2. Prior decisions on similar matters are shown
3. Open perspectives are visible
4. Implications are projected

The model doesn't decide—it informs.

### Alignment Tracking

The model can answer:
- "Are we on track toward goal X?"
- "What's blocking progress?"
- "Who needs to do what next?"
- "Where are we misaligned?"

### Gap Identification

The model reveals what's missing:
- "No one has weighed in on X"
- "This decision lacks context"
- "These two commitments conflict"
- "This goal has no owner"

### Onboarding

New participants can orient quickly:
- "Here's what we're doing and why"
- "Here's what's been decided"
- "Here's what's in progress"
- "Here's where you fit"

---

## CCRM and the Principles

How does CCRM embody our foundational principles?

| Principle | CCRM Implementation |
|-----------|---------------------|
| **First-Party Primacy** | The person with disability contributes on their own terms; support people can't override their contributions |
| **Nothing About Us Without Us** | People with IDD are contributors to the model, not just consumers of it |
| **Agency Over Efficiency** | Users control what they contribute; the model serves them, not extracts from them |
| **Scaffolding, Not Substitution** | The model helps you understand and contribute; it doesn't think for you |
| **Multiple Pathways** | Same model, different renderings for different minds |
| **Dignity in Process** | Process metadata is private by default; you share what you choose |
| **Tools That Grow Quieter** | The model is there when you need it, not demanding attention |

---

## Open Questions

These need to be answered through use:

1. **What's the right granularity?** How detailed should contributions be? Can we help users contribute meaningfully without overwhelming them?

2. **How do we represent uncertainty?** "We think X but aren't sure" is different from "X is true." How does the model capture confidence?

3. **What does "consensus" feel like?** When is the model coherent enough? How do we know?

4. **How do we handle bad-faith contributions?** What if someone tries to poison the model? What are the governance mechanisms?

5. **What's the relationship between CCRM and AI?** AI can help render and query, but should it help build? What are the risks?

6. **How does this scale?** The model works for a small team. What changes at 100 people? 1000?

---

## Next: System Requirements

Given this model, what systems do we need?

- **Contribution system**: How do people add to the model?
- **Storage layer**: How is the model persisted?
- **Query system**: How do people retrieve from the model?
- **Rendering system**: How does the model become interface?
- **Governance system**: How is the model protected and maintained?

These derive from the CCRM definition, not from technology choices.
