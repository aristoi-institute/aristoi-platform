# Dispute Resolution & Consensus Model

**Status:** Working Model
**Scope:** How disagreements are surfaced, processed, and resolved while preserving dignity and multiple perspectives

---

## Core Principles

### 1. Disagreement Is Data

When people disagree, that's information about the problem space—not a failure to be fixed. The system should make disagreement visible and valuable, not suppress it.

### 2. Perspectives Persist

No resolution mechanism should erase or overwrite someone's perspective. Even when a decision goes against someone's position, their dissent remains part of the record.

### 3. Decisions vs. Understanding

Not everything needs a decision. Some disputes are about shared understanding (multiple valid views can coexist). Some require a choice (we can only build one thing). The resolution process differs.

### 4. Minimum Viable Decision

When a decision IS needed, make the smallest decision that unblocks progress. Preserve optionality. Avoid locking in more than necessary.

### 5. Dignity Throughout

No resolution process should make someone feel stupid, dismissed, or steamrolled. The process matters as much as the outcome.

---

## Types of Disputes

| Type | Description | Resolution Approach |
|------|-------------|---------------------|
| **Factual** | Disagreement about what's true | Evidence gathering, expert input |
| **Interpretive** | Different readings of same information | Multiple perspectives coexist |
| **Preference** | Different values or priorities | Explicit trade-off discussion |
| **Technical** | Different approaches to implementation | Prototyping, criteria-based evaluation |
| **Process** | Disagreement about how to proceed | Facilitated meta-discussion |
| **Interpersonal** | Conflict between people | Private mediation, not platform |

---

## Resolution Levels

Disputes escalate through levels only as needed. Most should resolve at Level 1 or 2.

### Level 1: Visible Coexistence

**When:** Different perspectives on understanding (not blocking decisions)

**Process:**
1. Both perspectives are captured as contributions
2. They're linked to the same artifact with "different view" relationship
3. Anyone viewing the artifact sees both perspectives
4. No resolution needed—the disagreement IS the resolution

**Example:**
```
Decision: "Use PostgreSQL for graph storage"
  ├── Perspective (Alice): "Right choice - mature, team knows it"
  └── Perspective (Bob): "Concerned about query performance at scale"

Both persist. Future readers see both.
```

### Level 2: Clarification Dialog

**When:** Disagreement may stem from misunderstanding

**Process:**
1. Facilitator (or system prompt) asks clarifying questions
2. Each party restates their understanding of the other's position
3. Often reveals the disagreement is smaller than it appeared
4. If resolved: capture the clarified shared understanding
5. If not: escalate to Level 3

**Facilitation Prompts:**
- "Can you restate what you think [other person] is saying?"
- "What would need to be true for [other position] to make sense?"
- "Are you disagreeing about facts, values, or approach?"

### Level 3: Explicit Trade-off Discussion

**When:** Real disagreement about values/priorities that affects a decision

**Process:**
1. Name the trade-off explicitly: "We're trading X for Y"
2. Each party states what they value and why
3. Look for creative options that satisfy both (expand the pie)
4. If no creative solution: make the trade-off explicit and decide
5. Record the trade-off reasoning, not just the outcome

**Template:**
```
Trade-off Decision:
  Issue: [what we're deciding]
  Option A: [description] - Values: [what this prioritizes]
  Option B: [description] - Values: [what this prioritizes]

  Decision: [which option]
  Reasoning: [why this trade-off]
  Dissent: [who disagreed and why - preserved]
  Revisit trigger: [when/if we'd reconsider]
```

### Level 4: Consent-Based Decision

**When:** Need a decision, but not full consensus

**Process:** (Adapted from sociocracy)

1. Proposal is presented
2. Clarifying questions (understand, don't debate)
3. Quick reactions (feelings, not arguments)
4. Objections (only: "this will cause harm" or "this blocks the mission")
5. Integration (modify proposal to address objections)
6. Consent round: "Is this good enough for now, safe enough to try?"

**Key distinction:**
- Consensus: "Do you agree this is the best option?"
- Consent: "Can you live with this? Does it harm the mission?"

Consent is achievable when consensus isn't.

**Objection Criteria:**
Valid objections must be:
- Based on harm to the mission or people (not preference)
- Specific and addressable
- Within the scope of the decision

"I don't like it" is not an objection. "This will exclude users who can't do X" is.

### Level 5: Advice Process

**When:** Someone needs to make a decision that affects others

**Process:**
1. Decision-maker identifies who is affected
2. Decision-maker seeks advice from affected parties (required, not optional)
3. Decision-maker considers advice seriously
4. Decision-maker decides (they own it)
5. Decision is published with advice received and reasoning

**Key properties:**
- Advice is required, not compliance
- Decision-maker bears responsibility for outcome
- Transparency about advice received and how it was weighed

### Level 6: Time-Boxed Fallback

**When:** Deadlock despite good-faith efforts

**Process:**
1. Set explicit deadline for resolution
2. If no resolution by deadline, pre-agreed fallback applies
3. Fallbacks should be minimum-commitment (preserve optionality)

**Example fallbacks:**
- "If no agreement, we defer the decision and proceed without this feature"
- "If no agreement, [named person] decides, with dissent recorded"
- "If no agreement, we prototype both and decide based on results"

**Anti-pattern:** Fallback should never be "majority wins" (creates voting dynamics that poison earlier levels)

---

## Special Cases

### Disputes About Red Lines

If someone believes a proposal violates a red line (from CLAUDE.md), this is not a normal dispute.

**Process:**
1. Claim is surfaced: "[proposal] violates red line [X]"
2. Discussion focuses only on: does it or doesn't it?
3. If it does → proposal must change (red lines are non-negotiable)
4. If judgment is unclear → err on the side of the red line

### Disputes Involving Power Differentials

When disputants have unequal power (staff vs. volunteer, neurotypical vs. IDD), extra care is needed.

**Safeguards:**
- Anonymous option for raising concerns
- Third-party facilitation
- Explicit check: "Does the less-powerful party feel heard?"
- Outcome review: "Did power dynamics distort this?"

### Disputes About Inclusion/Accessibility

When someone claims a decision excludes or harms people with disabilities:

**Process:**
1. This is treated as a potential red line violation
2. Burden of proof is on the decision, not the objector
3. "Nothing about us without us" applies—affected people must be consulted
4. Default to caution: if we're unsure, don't proceed

---

## Platform Support for Disputes

The platform should make dispute resolution visible and tractable.

### Contribution Types for Disputes

```
Dispute Node Types:
├── Disagreement: "I see this differently"
├── Objection: "This causes harm / blocks mission"
├── Clarification Request: "Help me understand"
├── Trade-off Proposal: "Let's make this explicit"
├── Consent Check: "Can everyone live with this?"
└── Dissent Record: "I disagreed, here's why"
```

### Visibility

- Disagreements are visible on the artifact they concern
- Resolved disputes show resolution AND the path taken
- Dissent is never hidden
- Decision provenance includes objections considered

### Facilitation Prompts

The system can offer facilitation prompts:
- "It looks like there are different perspectives on this. Would a clarification dialog help?"
- "This seems to be a trade-off between X and Y. Would you like to make that explicit?"
- "You've been discussing this for a while. Ready for a consent check?"

(Always optional—the system suggests, humans decide)

---

## Anti-Patterns to Avoid

| Anti-Pattern | Why It's Bad | Alternative |
|--------------|--------------|-------------|
| Majority voting | Silences minorities, creates factions | Consent-based decisions |
| Veto power | Creates gridlock, power concentration | Objection must be specific/addressable |
| "Agree to disagree" without record | Loses the information | Visible coexistence |
| Escalation as punishment | Discourages raising issues | Escalation is neutral, not shameful |
| Speed over inclusion | Excludes people who process differently | Time-box, but don't rush |
| Forced consensus | Fake agreement, suppressed dissent | Consent ≠ consensus |
| Debate format | Performative, creates winners/losers | Dialogue format, facilitated |

---

## Facilitation Roles

### Facilitator

**Responsibilities:**
- Guide process, not outcome
- Ensure all voices are heard
- Name dynamics ("I notice we haven't heard from...")
- Keep discussion on track
- Suggest when to escalate levels

**Who:** Rotates. Not always the most senior person. Can be supported role.

### Objection Holder

**Responsibilities:**
- In consent process, holds an objection until addressed
- Works with group to integrate objection into proposal
- Can withdraw objection if satisfied

**Key:** Objection holder is not "the problem"—they're doing the group a service by surfacing concerns.

---

## Metrics / Health Indicators

How do we know the dispute resolution system is working?

**Healthy signs:**
- Disagreements are surfaced early (people feel safe to disagree)
- Most disputes resolve at Level 1-2 (visible coexistence or clarification)
- Dissent is recorded but doesn't block progress
- People whose positions "lost" still feel heard
- Decisions include reasoning and trade-offs

**Warning signs:**
- No disagreements visible (probably suppressed)
- Everything escalates to Level 4+ (earlier levels not working)
- Same people always "win" or "lose"
- Decisions lack reasoning or dissent records
- People disengage rather than disagree

---

## Integration with CCRM

Disputes are part of the knowledge graph:

```
Artifact: "API Design Decision"
  │
  ├── Context: "We needed to choose REST vs GraphQL"
  │
  ├── Perspective (Alice): "GraphQL better for graph data"
  │
  ├── Perspective (Bob): "REST simpler, team knows it"
  │
  ├── Trade-off: "Flexibility vs. simplicity"
  │
  ├── Decision: "REST for MVP, revisit for Phase 2"
  │     └── Consent: Achieved at Level 4
  │     └── Dissent: Alice preferred GraphQL (preserved)
  │
  └── Implication: "May need to add GraphQL later"
```

The dispute process generates CCRM artifacts. The resolution is not the end—it's a contribution to shared understanding.

---

## Open Questions

1. **Anonymity in disputes?** Sometimes needed for safety, but reduces accountability. When?

2. **Time limits per level?** Prevents stuck disputes, but may rush important discussions.

3. **Facilitator selection?** Self-selected? Assigned? Random?

4. **Dispute about dispute process?** Meta-disputes need resolution too. Separate track?

5. **Cross-sphere disputes?** When disagreement spans multiple spheres/projects, who facilitates?
