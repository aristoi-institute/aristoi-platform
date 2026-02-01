# Technical Constraints

This document catalogs the technical constraints derived from the Aristoi Institute's ethical charter, philosophical foundations, and operational requirements.

These constraints are not suggestions. They are boundaries that shape every technical decision.

---

## 1. First-Party Primacy

**Principle**: The user is the person with the disability, not the caregiver or institution.

| Constraint | Implementation |
|------------|----------------|
| User = person with disability | Auth model: person is account owner; support people get delegated, revocable access |
| No surveillance | No passive behavioral tracking, no reporting to third parties |
| No compliance tracking | No features for making someone "manageable" |
| No behavior modification | No gamification toward external goals |

---

## 2. Data Sovereignty

**Principle**: Users control their own data.

### Local-First Architecture

- Data lives on user's device by default
- Sync is opt-in, not required
- Cloud is for convenience, not control
- System must function offline

### Consent Model

All data collection/sharing requires consent that is:

| Property | Meaning |
|----------|---------|
| Explicit | Actively granted, not default-on |
| Affirmative | Clear "yes," not absence of "no" |
| Informed | User understands what they're agreeing to |
| Revocable | Can withdraw anytime; revocation actually deletes |
| Granular | Can consent to some things, not others |
| Verified | Not just clicked through (especially for sensitive data) |

### BYOAI (Bring Your Own AI)

- Users can connect their own AI tools to personal data fields
- Platform doesn't mandate a single AI provider
- Personal cognitive assistance is personal choice

### Edit Rights

| Your content | Others' content about you |
|--------------|---------------------------|
| Full edit rights | Cannot overwrite |
| Can delete | Can add context |
| Can retract from CCRM | Multiple perspectives preserved |

---

## 3. CCRM Contribution Model

**Principle**: Process is private; outcomes are shared.

### Work Artifacts vs. Process Metadata

| Layer | Examples | Default | User Control |
|-------|----------|---------|--------------|
| Work output | Documents, decisions, code | Shared | Part of record |
| Process metadata | Duration, attempts, communications | Private | Opt-in to share |

### The Review Gate

Before any process metadata feeds the Collaborative Consensus Reality Model:
1. User sees list of items
2. User can remove anything with single action
3. Removal is irrevocable from CCRM (cannot be reconstructed)
4. Review must be fast/low-friction (not a chore)

---

## 4. Architecture: Separation of Concerns

**Principle**: Experience and data are independent layers.

```
┌─────────────────────────────────────────────────┐
│           Experience/Interface Layer            │
│  Swappable, composable, adaptable per user      │
├─────────────────────────────────────────────────┤
│  Responsibilities:                              │
│  - Render content at appropriate complexity     │
│  - Adapt to user's cognitive style              │
│  - Support multiple modalities                  │
│  - Handle input in user's preferred way         │
└─────────────────────────────────────────────────┘
                          │
                    API Contract
                          │
┌─────────────────────────────────────────────────┐
│              Data/Information Layer             │
│  Stable, semantic, presentation-agnostic        │
├─────────────────────────────────────────────────┤
│  Responsibilities:                              │
│  - Store content semantically                   │
│  - Manage permissions and ownership             │
│  - Track context and relationships              │
│  - Provide audit trail                          │
└─────────────────────────────────────────────────┘
```

### Implications

- Data model must be rich enough to support all presentation modes
- Interface layer can be swapped without touching data
- Same content renders as: detailed doc, simple summary, audio, chat, etc.
- New interfaces can be added without migration

---

## 5. Complexity Apertures

**Principle**: Different minds need different interfaces to the same information.

### Inbound (Understanding)

The system helps users understand:
- Tasks: what do I need to do?
- Information: what do I need to know?
- Asks: what's being requested of me?

...at their chosen level of detail and modality.

### Outbound (Expression)

The system helps users articulate:
- Needs: what do I require?
- Desires: what do I want?
- Ideas: what do I want to contribute?
- Plans: how will I implement this?

...with appropriate scaffolding for their cognitive style.

### Implementation Requirements

- Content stored with semantic structure (not just text blobs)
- Multiple renderings derivable from single source
- User preferences remembered and respected
- Support people can help configure but don't control

---

## 6. Open Source & Commons

**Principle**: Cognitive infrastructure should be a public utility.

| Constraint | Implementation |
|------------|----------------|
| Default to OSS licenses | AGPL, MIT, or Apache for all code |
| Use existing OSS tools | Don't reinvent; compose |
| No rent-seeking | Core cognitive aids not behind paywalls |
| Anti-enclosure | Don't contribute to data/algorithm hoarding |

---

## 7. Legibility & Introspectability

**Principle**: The system must be understandable.

### For Users

- Clear indication of what the system did and why
- Audit trail accessible to user for their own data
- No hidden operations affecting their experience

### For Operators

- System state visible and queryable
- Logs structured and meaningful
- Debugging is first-class concern
- Architecture documentable in understandable terms

### For Contributors

- Code is explicit over clever
- Every tool choice justifiable
- Documentation explains why, not just what

---

## 8. Security & Testing

**Principle**: Security is a dignity issue.

### Security as Architecture

- Secure by design, not bolted on
- Principle of least privilege throughout
- Secure defaults (easy path = safe path)
- Data minimization

### Testing Requirements

- Comprehensive test coverage (unit, integration, e2e)
- Tests document behavior
- Adversarial testing in CI/CD pipeline:
  - Dependency vulnerability scanning
  - Static analysis
  - Fuzzing
  - Automated security scanning
- Builds fail on security regressions

### Why This Matters Here

- Handling personal data from vulnerable populations
- Users may not detect when something is wrong
- One breach destroys trust
- Security failures are dignity failures

---

## 9. The Red Lines (Hard Stops)

These are not constraints to balance. They are things we do not build.

### 1. The Compliance Trap

> No tools designed to make disabled people "manageable" for institutions.

- No admin dashboards showing "productivity"
- No reporting to employers about user behavior
- No "management" interfaces for caregivers to control users

### 2. The Data Grab

> No centralized storage of sensitive data without explicit, affirmative, revocable consent.

- Sensitive data: local-first, encrypted, user-controlled
- Any cloud storage: explicit consent (not buried in ToS)
- Revocation means actual deletion
- No "we need this for the model" exceptions

### 3. The Virtual Institution

> No technologies that turn a home into a facility.

- No remote monitoring user doesn't control
- No algorithmic nudging toward "compliant" behavior
- No replication of institutional control dynamics

### The Test

> If a feature would be creepy in a group home, it's creepy here.

---

## 10. Task-Complete Quiescence

**Principle**: The tool respects your time by releasing you.

| Anti-pattern | Our pattern |
|--------------|-------------|
| Engagement loops | Work done = tool done |
| Manufactured activity | Nothing to do unless contributing |
| Feeds to scroll | No passive consumption mode |
| Notifications for retention | Notifications only for genuine need |

---

## 11. Integration & Interoperability

**Principle**: Work with existing tools; don't create silos.

- Integrate with tools teams already use
- Standard data formats (export, import)
- API-first design
- No lock-in strategies

---

## 12. Personalization Over Abstraction

**Principle**: Optimize for this user, not the average user.

> "The old keyboard used simple models trained on your specific typing patterns that were fast, efficient, and personalized. The new one uses massive models trained on everyone's data... It's 'smarter' in the abstract and dumber for you specifically."

- System should get better for the specific user over time
- Simple and tuned beats complex and generic
- Performance measured by usefulness to this person

---

## Decision Framework

When making technical decisions, check against these questions:

1. **First-party primacy**: Does this serve the person with disability, or someone else?
2. **Data sovereignty**: Does the user control their data?
3. **Consent**: Is consent explicit, informed, revocable, granular?
4. **Separation**: Are we keeping experience and data layers independent?
5. **Apertures**: Can this work for both Clay Shirky and someone with an associate's degree?
6. **Open source**: Are we using/creating OSS appropriately?
7. **Legibility**: Can someone understand what this does?
8. **Security**: Is this secure by design?
9. **Red lines**: Does this violate any hard stops?
10. **Quiescence**: Does this respect user's time, or extract it?
