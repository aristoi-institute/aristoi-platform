# Core Abstraction: Fully Inclusive Collaboration Toward Shared Goals

**The platform is a general-purpose system for enabling fully inclusive collaboration toward a shared goal.**

Every Aristoi project is an instance of this pattern.

---

## The Pattern

```
┌─────────────────────────────────────────────────────────────────┐
│                         SHARED GOAL                             │
│           (what we're all trying to accomplish together)        │
└─────────────────────────────────────────────────────────────────┘
                              ▲
                              │
        ┌─────────────────────┼─────────────────────┐
        │                     │                     │
        ▼                     ▼                     ▼
   ┌─────────┐          ┌─────────┐          ┌─────────┐
   │Participant│        │Participant│        │Participant│
   │    A    │          │    B    │          │    C    │
   │         │          │         │          │         │
   │ (unique │          │ (unique │          │ (unique │
   │cognitive│          │cognitive│          │cognitive│
   │ style)  │          │ style)  │          │ style)  │
   └─────────┘          └─────────┘          └─────────┘
        │                     │                     │
        └─────────────────────┼─────────────────────┘
                              │
                              ▼
                    ┌─────────────────┐
                    │    PLATFORM     │
                    │                 │
                    │ Adapts to each  │
                    │ participant's   │
                    │ needs while     │
                    │ keeping all     │
                    │ contributions   │
                    │ toward the      │
                    │ shared goal     │
                    └─────────────────┘
```

---

## Instances of the Pattern

| Project | Participants | Shared Goal |
|---------|--------------|-------------|
| **IEP Navigator** | Student, family, educators, advocates | Educational success for the student |
| **Ambient Assistive Tech** | User, support network, tools | Independent living |
| **Board Participation** | Team members across cognitive styles | Building Aristoi |
| **Expert Feedback** | Domain experts, team | Better systems |
| **[Future project]** | [Participants with diverse needs] | [Shared goal they define] |

---

## What "Fully Inclusive" Means

**Not**: Everyone uses the same interface
**But**: Everyone can participate meaningfully in their own way

**Not**: Simplifying for the lowest common denominator
**But**: Complexity apertures that let each person engage at their level

**Not**: Helping people despite their differences
**But**: Valuing diverse cognitive styles as different kinds of expertise

**Not**: Accessibility as an afterthought
**But**: Designing from the margins so everyone benefits

---

## What the Platform Must Do

### 1. Understand Diverse Input
People contribute in different ways:
- Some write detailed documents
- Some speak in fragments
- Some draw pictures
- Some need to express ideas over multiple attempts

The platform must accept all of these and understand what the person means.

### 2. Render to Diverse Needs
People consume information differently:
- Some want dense, detailed text
- Some need summaries first
- Some need visual representations
- Some need information in small pieces

The platform must show the same underlying content in whatever form serves each person.

### 3. Preserve Attribution and Agency
Every contribution is:
- Attributed to its author
- Editable only by its author
- Part of the shared understanding
- Creditable when it leads to outcomes

No one's input gets absorbed without credit. No one's voice gets overwritten.

### 4. Enable Collaboration, Not Just Communication
The goal isn't for people to talk to each other. The goal is for people to **work together toward a shared outcome**.

The platform must:
- Make the shared goal visible and clear
- Show progress toward the goal
- Surface what each person can contribute
- Coordinate without controlling

---

## The Recursive Property

The platform is built using the platform.

- **Phase 0**: Experts collaborating with the team toward better systems
- **Phase 1**: Team collaborating toward building Aristoi
- **Phase N**: Users collaborating toward their own goals

If the platform can't enable inclusive collaboration on building itself, it can't do anything else.

---

## Implications for Design

### Every Feature Must Answer

1. **Who are the participants?** (What cognitive diversity must we accommodate?)
2. **What's the shared goal?** (What are they trying to accomplish together?)
3. **How does each person contribute?** (What input modalities do they need?)
4. **How does each person benefit?** (What output modalities do they need?)
5. **How is the goal advanced?** (What does successful collaboration look like?)

### Red Lines (From CLAUDE.md, Reframed)

These aren't just ethical constraints—they're violations of the core abstraction:

| Red Line | Why It Violates the Pattern |
|----------|----------------------------|
| Surveillance | Undermines trust needed for collaboration |
| Behavior modification | Replaces shared goals with external goals |
| Management interfaces | Makes some participants watchers, not collaborators |
| Virtual institutions | Removes agency from participants |
| Data grabs | Extracts value from collaboration rather than enabling it |

---

## The Test

For any proposed feature, ask:

> Does this help people with different cognitive styles collaborate toward a shared goal they've chosen?

If yes, it might belong.
If no, it doesn't.
