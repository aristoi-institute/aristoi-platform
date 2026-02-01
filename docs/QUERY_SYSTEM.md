# Query & Retrieval System

How people get information back out of the CCRM. The read side of the frontend.

---

## The Problem

A shared model is useless if people can't access it. But access isn't simple:
- Different people need different views
- Some information is private, some is shared
- Too much information overwhelms; too little leaves gaps
- Users should be able to introspect what the system knows

---

## Core Queries

### 1. "What's happening?" (Orientation)

User needs to understand current state:
- What projects exist and their status
- What's active, what's waiting, what's blocked
- Recent activity and decisions

**Renders as**: Dashboard, status board, summary view

### 2. "What do I need to do?" (Task)

User needs to understand their obligations:
- Tasks assigned to them
- Requests awaiting their response
- Deadlines or "think about by" dates

**Renders as**: Task list, inbox, notification

### 3. "What happened with X?" (History)

User needs to understand how something evolved:
- Decisions made about X
- Who contributed what
- Context and rationale

**Renders as**: Timeline, audit trail, conversation history

### 4. "What do people think about X?" (Perspectives)

User needs to understand different viewpoints:
- Who has weighed in
- What positions exist
- Where there's agreement or disagreement

**Renders as**: Perspective map, comment thread, synthesis

### 5. "What does the system know about me?" (Introspection)

User needs to see their own data:
- Contributions they've made
- How they're represented
- What's public vs. private

**Renders as**: Personal data view, activity log, privacy dashboard

---

## Introspection Rights

### Your Own Data

You can always query:
- **"What have I contributed?"** - Every artifact, context, perspective you've added
- **"What is said about me?"** - Others' contributions that mention or relate to you
- **"What can others see about me?"** - Your public-facing data in each sphere
- **"What's private?"** - Your process metadata, drafts, removed items

This is a **right**, not a feature. The system must be able to answer these questions.

### Others' Data

You can see:
- **Public activity in spheres you belong to** - If you're part of Project 1, you see Project 1 activity
- **Others' contributions to shared work** - What they've added to shared understanding
- **Perspectives they've shared publicly** - Their stated views on shared matters

You cannot see:
- **Private data of others** - Their process metadata, drafts, removed items
- **Activity in spheres you're not part of** - If you're not on Project 2, you don't see Project 2 internals
- **Communications between others** - Unless they chose to share them

### Spheres

A **sphere** is a bounded context of shared activity:
- A project
- A committee
- A working group
- A decision process

You belong to spheres explicitly. Your visibility is bounded by your spheres.

```
┌─────────────────────────────────────────────────────────────────────┐
│                          All CCRM Data                              │
├─────────────────────────────────────────────────────────────────────┤
│  ┌─────────────────────┐  ┌─────────────────────┐                  │
│  │     Project 0       │  │     Project 1       │                  │
│  │  (You're a member)  │  │  (You're a member)  │                  │
│  │  ✓ Can see          │  │  ✓ Can see          │                  │
│  └─────────────────────┘  └─────────────────────┘                  │
│                                                                     │
│  ┌─────────────────────┐  ┌─────────────────────┐                  │
│  │     Project 2       │  │     Project 3       │                  │
│  │  (Not a member)     │  │  (Not a member)     │                  │
│  │  ✗ Cannot see       │  │  ✗ Cannot see       │                  │
│  │    internals        │  │    internals        │                  │
│  └─────────────────────┘  └─────────────────────┘                  │
│                                                                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │                    Your Private Space                        │   │
│  │  ✓ Only you can see (drafts, process data, removed items)   │   │
│  └─────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Complexity Apertures in Retrieval

Same information, different renderings:

### Simple Aperture

- Core facts only
- Plain language
- Minimal detail
- Current state (not full history)

**Example query**: "What's happening with Project 1?"
**Simple response**: "Project 1 is in the research design phase. The team is working on partnership discussions."

### Standard Aperture

- Full context
- Related items linked
- Recent history
- People involved

**Example query**: "What's happening with Project 1?"
**Standard response**: "Project 1 (IDD & AI Usage Study) is in research design. Recent activity includes partnership discussions with Ryan Broderick and methodology review with Shea Tanis. Last updated 3 days ago. Open concerns: timeline for IRB approval."

### Detailed Aperture

- Everything
- Full history
- All perspectives
- Audit trail

**Example query**: "What's happening with Project 1?"
**Detailed response**: Complete timeline, all contributions, all perspectives, decision rationale, links to related artifacts, contributor attribution...

### Aperture Selection

- User chooses default aperture
- Can switch per-query
- System remembers preference
- Some contexts may suggest aperture ("You're in a hurry, showing simple view")

---

## Query Mechanisms

### Direct Query (Ask)

User asks a question:
- Natural language: "What did we decide about the tech stack?"
- Structured: Filter by project, date range, contributor, type

System retrieves relevant CCRM content and renders appropriately.

### Browse (Navigate)

User explores the model:
- Start from a project, drill into details
- Start from a person, see their contributions
- Start from a decision, see context and implications

### Push (Notify)

System proactively surfaces relevant content:
- "A decision was made that affects you"
- "Someone responded to your contribution"
- "This task is waiting for you"

Push is opt-in and controllable. No notification spam.

### Watch (Subscribe)

User subscribes to updates on specific things:
- "Tell me when Project 1 status changes"
- "Tell me when anyone adds perspective to X"

Watches are explicit and manageable.

---

## Privacy Boundaries in Queries

### What's Always Visible to You

| Data | Visibility |
|------|------------|
| Your contributions | Always |
| Your drafts | Always |
| Your process metadata | Always |
| Your settings/preferences | Always |
| Who you are in the system | Always |

### What's Visible Within Your Spheres

| Data | Visibility |
|------|------------|
| Public contributions by others | Yes |
| Project status and decisions | Yes |
| Others' stated perspectives | Yes |
| Meeting notes, shared documents | Yes |
| Who is in the sphere | Yes |

### What's Never Visible to You

| Data | Visibility |
|------|------------|
| Others' private process data | Never |
| Others' drafts | Never |
| Others' removed/excluded items | Never |
| Activity in spheres you're not in | Never |
| Private communications between others | Never |

### What Admins Can See

Even system administrators are constrained:
- Can see system health metrics
- Can see aggregate patterns (for debugging)
- **Cannot** see individual private data without explicit consent
- **Cannot** export user data without user authorization
- Audit trail of admin access is visible to users

---

## The Introspection Interface

A dedicated view for "what does the system know about me?"

### My Contributions

- Everything I've added to the CCRM
- Filterable by sphere, type, date
- Editable (where edit rights apply)

### My Public Profile

- What others see about me in shared spheres
- My role, my stated perspectives, my activity
- Can preview "how I appear to others"

### My Private Space

- Drafts not yet submitted
- Process metadata I've kept private
- Items I removed from CCRM contribution

### My Data Rights

- Export my data (full or by sphere)
- Delete my data (with consequences explained)
- Revoke consent for specific data uses
- See history of access to my data

### Mentions of Me

- Contributions by others that reference me
- Context added about me
- My ability to add context in response (not override, but respond)

---

## Query Performance Considerations

### Responsive for Core Queries

These must be fast:
- "What do I need to do?" (< 500ms)
- "What's the status of X?" (< 500ms)
- "Show me my recent activity" (< 500ms)

### Acceptable Latency for Deep Queries

These can take longer:
- "Show me all history of X" (< 3s)
- "What are all perspectives on Y?" (< 3s)
- "Export my data" (async, background job)

### Caching Strategy

- User's task list: cached, updated on change
- Project status: cached, invalidated on contribution
- Personal introspection: computed on demand
- Historical queries: cacheable, rarely changes

---

## Open Questions

1. **How do we handle sphere overlap?** If I'm in Project 1 and Project 2, and a contribution relates to both, what's the visibility rule?

2. **What about cross-sphere insights?** Can the system surface patterns across spheres you're in, or only within each sphere?

3. **Who can create spheres?** Is this admin-only, or can users create working groups?

4. **What's the notification philosophy?** Push can be invasive. What's the right default?

5. **How do we explain visibility?** Users should understand why they can/can't see something. How do we make this clear without being overwhelming?

---

## Relationship to CCRM

The Query/Retrieval System is the **output mechanism** for the CCRM.

| CCRM Layer | Query Support |
|------------|---------------|
| Artifacts | "What happened?" / "What was decided?" |
| Context | "Why?" / "What led to this?" |
| Perspectives | "What do people think?" / "Who disagrees?" |
| Implications | "What does this mean for X?" / "What's next?" |

The Query System ensures that what comes out of the CCRM is:
- Appropriately scoped (you see what you should see)
- Appropriately rendered (at your complexity level)
- Trustworthy (you can verify through introspection)
- Actionable (you know what to do with it)
