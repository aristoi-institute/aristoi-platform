# Contribution System

The frontend to the CCRM. How raw human input becomes structured contribution.

---

## The Problem

Getting information out of someone's head and into a shared system is hard. It's harder when:
- The person thinks differently than the system expects
- The system moves faster than the person can process
- The person isn't sure how to express what they mean
- The person can't see what they're actually contributing

Most systems optimize for speed: type, hit enter, done. This works for some people some of the time. It fails everyone else.

---

## The Contribution Flow

```
┌─────────────────────────────────────────────────────────────────────┐
│                         USER'S MIND                                 │
│   (has something to share: work done, idea, question, feedback)     │
└─────────────────────────────────────────────────────────────────────┘
                                │
                                ▼
┌─────────────────────────────────────────────────────────────────────┐
│                      1. EXPRESSION                                  │
│   User expresses in their way (text, voice, selection, etc.)        │
│   System provides scaffolding if wanted (prompts, templates)        │
│   Adaptive pacing - no rush, no timeout                             │
└─────────────────────────────────────────────────────────────────────┘
                                │
                                ▼
┌─────────────────────────────────────────────────────────────────────┐
│                      2. INTERPRETATION                              │
│   System applies heuristics to structure the input                  │
│   "This looks like a status update on Project 1"                    │
│   Heuristics are suggestions, not decisions                         │
└─────────────────────────────────────────────────────────────────────┘
                                │
                                ▼
┌─────────────────────────────────────────────────────────────────────┐
│                      3. PREVIEW                                     │
│   User sees what the contribution will look like                    │
│   "Here's what will be added to the shared understanding"           │
│   Plain language, appropriate complexity                            │
└─────────────────────────────────────────────────────────────────────┘
                                │
                                ▼
┌─────────────────────────────────────────────────────────────────────┐
│                      4. CORRECTION                                  │
│   User can adjust, rephrase, add context, remove parts              │
│   "Actually, I meant..." / "Don't include the part about..."        │
│   Easy to change, not a form to re-fill                             │
└─────────────────────────────────────────────────────────────────────┘
                                │
                                ▼
┌─────────────────────────────────────────────────────────────────────┐
│                      5. CONFIRMATION                                │
│   Explicit "yes, send this"                                         │
│   User is in control                                                │
│   Nothing enters CCRM without this step                             │
└─────────────────────────────────────────────────────────────────────┘
                                │
                                ▼
┌─────────────────────────────────────────────────────────────────────┐
│                         CCRM                                        │
│   Contribution becomes part of shared understanding                 │
│   Attributed to user, timestamped, linked to context                │
└─────────────────────────────────────────────────────────────────────┘
```

---

## 1. Expression Layer

### Multiple Input Modes

| Mode | Description | Use Case |
|------|-------------|----------|
| **Free text** | Type whatever you want | Quick updates, power users |
| **Structured prompts** | Guided questions ("What did you do?" "What's next?") | When you're not sure where to start |
| **Selection** | Pick from options | When options are known (status, category) |
| **Voice** | Speak, system transcribes | Hands-free, easier for some |
| **Template** | Fill in a pattern | Recurring contribution types |
| **Conversation** | Chat interface, back-and-forth | When you need to work through it |

### Scaffolding (Optional)

Scaffolding is offered, not imposed:
- "Would you like some prompts to help?"
- "Here's a template others have used"
- "I can ask you questions if that helps"

User can always say "no, I'll just write it"

### Adaptive Pacing

- No timeouts (session doesn't expire while typing)
- No "hurry up" indicators
- Draft auto-saves locally
- Can return to partial contributions later
- Speed is user-controlled, not system-controlled

---

## 2. Interpretation Layer

### Heuristics

The system makes educated guesses to help structure input:

| Heuristic | Example | Fallback |
|-----------|---------|----------|
| **Contribution type** | "This sounds like a status update" | "What kind of contribution is this?" |
| **Related project** | "Seems related to Project 1" | "Which project is this about?" |
| **Mentioned people** | "You mentioned Rob and Shea" | (just show, don't assume action) |
| **Sentiment** | "This seems like a concern" | "Is this a concern, or just a note?" |
| **Urgency** | "This sounds time-sensitive" | "How urgent is this?" |

### Heuristics Are Suggestions

Every heuristic shows:
- What the system inferred
- Why it inferred that (brief)
- Easy way to change it

**Example:**
```
I think this is: Status update on Project 1
(because you mentioned "IDD study" and "research design")
[Change ▼]
```

### Learning from Corrections

When user corrects a heuristic:
- Correction applies immediately
- System may learn (user's patterns differ from default)
- Learning is local to user, not global
- User can say "don't try to guess this for me"

---

## 3. Preview Layer

### Show What Will Be Contributed

Before anything enters CCRM, user sees:
- The structured contribution
- Where it will appear
- Who will be able to see it
- What context it will carry

### Appropriate Complexity

Preview renders at user's chosen complexity level:
- Simple: "You're sharing a status update on Project 1"
- Detailed: Full structured view with all fields

### Plain Language

No jargon, no system-speak:
- ❌ "This will be persisted to the Contribution table with type=status and project_id=1"
- ✓ "This will be added as a status update for Project 1. Everyone on the team will see it."

---

## 4. Correction Layer

### Easy to Adjust

User can:
- Edit the text of their contribution
- Change the type (status → question)
- Change the related project
- Add or remove context
- Mark parts as "don't share" (moves to private note)

### Not a Form to Re-Fill

Correction is:
- ✓ Inline editing of the preview
- ✓ "Actually, change this part..."
- ✓ Conversational refinement
- ❌ Starting over with a blank form
- ❌ Going back through wizard steps

### Support for "I Don't Know How to Fix This"

If user is stuck:
- "Help me rephrase this"
- "I'm not sure what category this is"
- "Can someone else help me finish this?"

The system can bring in support or save as draft for later.

---

## 5. Confirmation Layer

### Explicit Consent

Nothing enters CCRM without:
- User seeing the full contribution
- User explicitly confirming ("Send" / "Share" / "Add")
- Clear indication that this is the final step

### What Confirmation Looks Like

**Simple mode:**
```
Ready to share?
"Project 1 is in the research design phase. We're working on
partnership discussions with Ryan Broderick."

[Share this] [Edit] [Cancel]
```

**Detailed mode:**
```
You're about to add this status update:

Content: "Project 1 is in the research design phase. We're
working on partnership discussions with Ryan Broderick."

Type: Status update
Project: Project 1 (IDD & AI Usage Study)
Visibility: Team (all project members)
Related to: Previous update from Jan 28

[Share this] [Edit] [Save as draft] [Cancel]
```

### Post-Confirmation Feedback

After sending:
- Clear confirmation it worked
- Link to see the contribution in context
- Option to edit (within reasonable window) or add context

---

## Adaptive Information Flow

### Speed Adapts to User

| User Signal | System Response |
|-------------|-----------------|
| Types quickly, hits send | Fast path, minimal interruption |
| Types slowly, pauses often | No rush, offer help |
| Uses scaffolding | More structured experience |
| Skips scaffolding | Minimal interface |
| Corrects heuristics often | Reduce guessing, ask more |
| Accepts heuristics often | Lean into suggestions |

### Remembering Preferences

System remembers (locally):
- Preferred input mode
- Complexity level
- Common contribution types
- Projects user works on most
- Whether user likes scaffolding

Preferences can be explicitly set or learned from behavior.

### Adjustable by User

User can always say:
- "Slow down" (more confirmation steps)
- "Speed up" (fewer steps)
- "Ask me more" (more scaffolding)
- "Let me just type" (less scaffolding)

---

## The BYOAI Integration Point

Where does user's own AI plug in?

### In Expression
- Help formulate what they want to say
- "Help me explain this better"
- Transcription/translation

### In Interpretation
- Alternative to system heuristics
- User's AI knows their patterns better

### In Correction
- "Help me rephrase this"
- "Make this clearer"
- "Is this what I mean?"

**Key constraint**: User's AI talks to user. System AI (if any) talks to system. The contribution itself comes from the user, with AI as prosthetic, not author.

---

## Composability

### Swappable Input Components

The contribution system is built from composable pieces:

```
┌─────────────────────────────────────────────────────────────────────┐
│                     Input Mode Selector                             │
│   [Free text] [Guided] [Voice] [Template]                          │
└─────────────────────────────────────────────────────────────────────┘
        │           │         │          │
        ▼           ▼         ▼          ▼
┌───────────┐ ┌───────────┐ ┌──────┐ ┌──────────┐
│ TextInput │ │ PromptFlow│ │Voice │ │ Template │
│           │ │           │ │Input │ │ Picker   │
└───────────┘ └───────────┘ └──────┘ └──────────┘
        │           │         │          │
        └───────────┴─────────┴──────────┘
                      │
                      ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    Interpretation Engine                            │
│   (heuristics, structure recognition)                               │
└─────────────────────────────────────────────────────────────────────┘
                      │
                      ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    Preview/Edit Component                           │
│   (shows structured contribution, allows correction)                │
└─────────────────────────────────────────────────────────────────────┘
                      │
                      ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    Confirmation Component                           │
│   (final review, explicit consent)                                  │
└─────────────────────────────────────────────────────────────────────┘
```

### Future Interface Adaptations

The same contribution flow can render as:
- Web form (current)
- Chat interface
- Voice assistant
- Ambient prompt ("What did you just do?")
- Mobile quick-capture

The flow is the same; the interface is the variable.

---

## Open Questions

1. **How much should the system guess?** More guessing = faster for some, annoying for others. User-controllable, but what's the default?

2. **What's the minimum viable contribution?** Can someone just say "done" and have the system figure it out? Or is structure always required?

3. **How do we handle partial contributions?** User starts, gets interrupted, comes back. How long do drafts live?

4. **What about contributions on behalf of others?** Support person helping—how do we attribute correctly?

5. **How do we prevent contribution fatigue?** If contributing feels like work, people won't do it. How do we make it feel natural?

---

## Relationship to CCRM

The Contribution System is the **input mechanism** for the CCRM.

| CCRM Layer | Contribution System Support |
|------------|----------------------------|
| Artifacts | Work completion flows ("I did X") |
| Context | "Why I did X" / "What this means" flows |
| Perspectives | Opinion/reaction flows ("I think Y about X") |
| Implications | "What happens next" prompts |

The Contribution System ensures that what enters the CCRM is:
- Intentional (user confirmed)
- Attributed (we know who contributed)
- Structured (heuristics + correction got it right)
- Contextual (linked to relevant entities)
