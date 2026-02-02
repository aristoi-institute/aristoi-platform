# UC-001: Expert Feedback Collection

**Status**: Core Use Case (First Priority)
**Principle**: The first thing this tool builds is itself

---

## Overview

The system's first use case is collecting expert feedback on the system itself. This is not a meta-exercise—it's the proving ground. If we can make it easy for a busy security expert to find holes in our architecture, we've proven the aperture system works. If we can make it easy for a disability expert to give credited, sourced feedback, we've proven the contribution system works.

**The recursive constraint**: The MVP must be good enough for experts to use it to critique the MVP.

---

## Expert Types (Initial)

| Expert Domain | What They Review | Aperture Needs |
|---------------|------------------|----------------|
| Security | Crypto architecture, threat model, attack surface | Technical depth, code paths, audit trails |
| Disability/IDD | UX patterns, dignity preservation, agency | Interaction flows, language, assumptions |
| Privacy/Legal | Consent model, data handling, GDPR/ADA | Policy docs, data flows, deletion paths |
| Accessibility | WCAG compliance, assistive tech compat | Component markup, interaction patterns |
| Architecture | System design, scalability, maintainability | Diagrams, ADRs, dependency graph |

---

## Requirements

### 1. Streamlined Entry

Experts are busy. The path from "I have 20 minutes" to "here's what I found" must be:

- **SSO authentication** - standard identity provider with MFA (support person can assist if needed)
- **Domain-specific landing** - security expert sees security-relevant materials first
- **Progressive disclosure** - start with summary, drill into detail on demand
- **Time-aware** - "You have 20 minutes? Here's what to focus on."
- **Persistent session** - once authenticated, re-entry is fast

### 2. Provenance & Credit

Every piece of expert feedback must be:

```
Contribution {
  content:      "XChaCha20-Poly1305 nonce handling looks correct, but..."
  contributor:  { name, affiliation, orcid?, how_to_credit }
  timestamp:    ISO8601
  context:      { document_reviewed, version_hash, time_spent }
  license:      CC-BY-4.0 | other (contributor chooses)
  permissions:  { attribute: required, derivative: allowed, ... }
}
```

**Credit is non-negotiable**:
- Experts choose how they're credited (name, pseudonym, anonymous-but-tracked)
- Contributions are permanently attributed (can't be silently absorbed)
- If feedback leads to changes, the lineage is visible

### 3. Domain-Specific Views (Apertures)

The same underlying system renders differently for different experts:

**Security Expert View**:
```
┌─────────────────────────────────────────┐
│ ARISTOI SECURITY REVIEW                 │
├─────────────────────────────────────────┤
│ Threat Model          → [Review]        │
│ Crypto Primitives     → [Review]        │
│ Key Management        → [Review]        │
│ Data Flow Diagrams    → [Review]        │
│ Attack Surface        → [Review]        │
│ Known Gaps            → [Review]        │
├─────────────────────────────────────────┤
│ [Add Finding] [Flag Concern] [Approve]  │
└─────────────────────────────────────────┘
```

**Disability Expert View**:
```
┌─────────────────────────────────────────┐
│ ARISTOI INCLUSION REVIEW                │
├─────────────────────────────────────────┤
│ Core Philosophy       → [Review]        │
│ User Assumptions      → [Review]        │
│ Interaction Patterns  → [Review]        │
│ Language & Framing    → [Review]        │
│ Agency Preservation   → [Review]        │
│ Red Lines             → [Review]        │
├─────────────────────────────────────────┤
│ [Add Feedback] [Flag Concern] [Endorse] │
└─────────────────────────────────────────┘
```

### 4. Feedback Types

| Type | Description | Example |
|------|-------------|---------|
| **Finding** | Something wrong or risky | "Argon2id memory param too low for GPU attacks" |
| **Concern** | Not wrong, but worrying | "This pattern could feel patronizing" |
| **Question** | Needs clarification | "How does revocation cascade?" |
| **Suggestion** | Could be better | "Consider libsodium secretstream for large files" |
| **Endorsement** | This is good | "Threat model is thorough for this stage" |

### 5. Feedback Lifecycle

```
Expert Input
     │
     ▼
┌─────────────┐
│  Captured   │ ← Timestamped, attributed, versioned
└─────────────┘
     │
     ▼
┌─────────────┐
│  Triaged    │ ← Team acknowledges, categorizes
└─────────────┘
     │
     ▼
┌─────────────┐
│  Addressed  │ ← Action taken (or explained why not)
└─────────────┘
     │
     ▼
┌─────────────┐
│  Validated  │ ← Expert confirms resolution (optional)
└─────────────┘
```

**Key property**: Expert can always see what happened to their feedback.

### 6. Aggregation & Patterns

Feedback feeds the CCRM:

- Multiple experts flagging similar concerns increases confidence
- Endorsements from domain experts carry weight
- Patterns emerge: "3 security experts flagged key derivation"
- Disagreements are visible: "Expert A says X, Expert B says Y"

---

## Technical Implications

### For CCRM

Expert feedback is a contribution type with special properties:
- **Domain tag** (security, disability, privacy, etc.)
- **Expertise indicator** (self-declared, verifiable credentials optional)
- **Review target** (which document/component/decision)
- **Severity/priority** (for findings)

### For Contribution System

Must support:
- Anonymous-but-tracked contributions
- Credential attachment (optional)
- Structured finding templates
- Rich text with code/diagram support
- Version-pinned references ("I reviewed commit abc123")

### For Query System

Must support:
- "Show all security findings not yet addressed"
- "Show disability expert feedback on contribution flow"
- "Show documents with no expert review"
- "Show disagreements between experts"

### For Aperture System

This is the first real test:
- Same CCRM content, different expert views
- Complexity adjusted per domain (security expert gets crypto details, others get summary)
- Navigation optimized for review workflow

---

## Success Criteria

1. **Security expert completes meaningful review in <1 hour**
   - Without prior context on the project
   - Finds the security-relevant materials without hunting
   - Leaves actionable, attributed feedback

2. **Disability expert completes meaningful review in <1 hour**
   - Without prior context on the project
   - Finds the inclusion-relevant materials without hunting
   - Leaves actionable, attributed feedback

3. **Both experts can see each other's feedback**
   - Cross-domain visibility
   - Patterns visible: "Security says X, which affects accessibility because Y"

4. **Feedback provenance is permanent**
   - Can't be silently edited or removed
   - Attribution persists through changes
   - Lineage visible when feedback leads to changes

5. **Review coverage is visible**
   - Dashboard: "Security: 60% reviewed, Disability: 40% reviewed"
   - Gaps highlighted: "No security review of key derivation yet"

---

## Anti-Patterns to Avoid

1. **Expert-washing**: Collecting feedback but not acting on it
2. **Credit-stripping**: Absorbing contributions without attribution
3. **Domain silos**: Security and disability experts can't see each other's work
4. **Feedback graveyard**: Captured but never triaged or addressed
5. **Expertise theater**: Displaying credentials without substance

---

## Relationship to Other Use Cases

This use case is **foundational**:

- Proves Contribution System works → enables board participation
- Proves Aperture System works → enables complexity adjustment
- Proves CCRM works → enables shared understanding
- Proves Provenance works → enables trust and credit

If expert feedback collection fails, the whole project fails.

---

## Open Questions

1. **How to verify expertise without gatekeeping?**
   - Self-declaration sufficient?
   - Optional credential attachment?
   - Reputation emerges from contribution quality?

2. **Compensation model?**
   - Some experts should be paid
   - How to track in-kind contribution value?
   - Grant budget allocation for expert review?

3. **Disagreement resolution?**
   - When experts disagree, who decides?
   - Or is visible disagreement the point?

4. **Scope boundaries?**
   - Security expert reviews crypto, but what about UX of consent flow?
   - Overlap is valuable but needs coordination
