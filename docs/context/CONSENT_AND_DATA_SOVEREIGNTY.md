# Consent & Data Sovereignty

How users control their data, what they share, and how they can change their minds.

---

## The Problem

Most systems treat consent as a gate:
- Click "I agree" once → data is theirs forever
- Revoke → data is deleted, relationship ends
- No middle ground, no nuance, no forgiveness

This fails people:
- They didn't understand what they agreed to
- Their needs changed
- They want to help but not right now
- They regret a decision either way

We need consent that is:
- **Transparent**: You know what you're sharing and why
- **Revocable**: You can take it back
- **Re-optable**: You can change your mind again
- **Forgiving**: Neither sharing nor not-sharing is permanent
- **Respectful**: We ask, we don't assume

---

## The Consent Moment

Every time data might leave your control, you see:

```
┌─────────────────────────────────────────────────────────────────────┐
│                     What you're sharing                             │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  You helped us test a new tool today for interacting with your     │
│  own IEP documents.                                                 │
│                                                                     │
│  We tracked:                                                        │
│  • Which features you used                                          │
│  • Where you got stuck or confused                                  │
│  • How long different parts took                                    │
│                                                                     │
│  Why we want this:                                                  │
│  So we can learn from it and make these tools better for           │
│  everyone.                                                          │
│                                                                     │
│  [More details...]                                                  │
│                                                                     │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Are you okay with us keeping this?                                 │
│                                                                     │
│  [Yes, keep it]    [No, delete it]    [Decide later]               │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

### Key Elements

1. **Plain language summary** - What happened, in terms the user understands
2. **What was tracked** - Specific, not vague "usage data"
3. **Why we want it** - Honest about our purposes
4. **Details available** - "More details" expands to full technical breakdown
5. **Clear options** - Yes, No, and Defer are all valid
6. **No pressure** - "Decide later" is fine

---

## User Scoping: Overlapping Sets

### The Sphere Model

Users belong to spheres. Spheres can overlap and nest:

```
┌─────────────────────────────────────────────────────────────────────┐
│                        All Users                                    │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │                    Board Members                             │   │
│  │  ┌─────────────────────────────────────────────────────┐    │   │
│  │  │              Project 0 Team                          │    │   │
│  │  │  ┌─────────────────────────────────────────────┐    │    │   │
│  │  │  │        Governance Working Group              │    │    │   │
│  │  │  └─────────────────────────────────────────────┘    │    │   │
│  │  └─────────────────────────────────────────────────────┘    │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │                    Research Participants                     │   │
│  │  (IDD & AI Study - may overlap with Board Members)          │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │                    IEP Tool Testers                          │   │
│  │  (Separate consent for this testing context)                 │   │
│  └─────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

### Visibility Follows Membership

- You see activity in spheres you're in
- Nested spheres inherit visibility up (working group members see project team activity)
- But not necessarily down (project team doesn't automatically see working group internals)
- Overlapping membership means seeing both spheres' activity

### Consent is Per-Sphere

Different spheres may have different consent:
- "Share my work activity in Project 0" → Yes
- "Share my testing data from IEP tool pilot" → Not yet decided
- "Share my board participation metrics" → No

---

## Telemetry Philosophy

### What We Track

For research and improvement purposes, we may track:

| Category | Examples | Purpose |
|----------|----------|---------|
| Feature usage | Which tools used, in what order | Understand workflow |
| Friction points | Where users pause, retry, ask for help | Find confusing parts |
| Timing | How long tasks take | Identify bottlenecks |
| Accessibility | Which apertures used, mode switches | Serve diverse needs |
| Errors | What went wrong | Fix bugs |

### What We Never Track

- Content of private communications
- Process metadata user excluded from CCRM
- Anything after consent is revoked
- Behavioral patterns for manipulation purposes

### Transparency About Tracking

Even if user trusts and clicks "submit" quickly:
- The summary is still there
- The details are still available
- They can ask "what did you track?" anytime
- They can retroactively review and revoke

---

## The Consent Lifecycle

### Phase 1: Before Activity

For activities that will generate data:
- Explain what will happen
- Explain what will be tracked
- Get consent before starting (for research activities)
- Or proceed with local-only storage (for regular use)

### Phase 2: During Activity

- Data is collected locally
- User sees indicators of what's being tracked (subtle but visible)
- Can pause or stop anytime

### Phase 3: After Activity

The consent moment:
- Summary of what was collected
- Why it's valuable to share
- Clear Yes/No/Later options

### Phase 4: Living Consent

After initial decision:
- Can review what was shared anytime
- Can revoke anytime (and it actually deletes)
- Can re-opt-in later (including historical data)
- Get occasional "still okay?" check-ins (not nagging, respectful)

---

## Revocation: "No" Means No

When user revokes consent:

```
┌─────────────────────────────────────────────────────────────────────┐
│                     You want to revoke consent                      │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  We will delete:                                                    │
│  • Your testing data from the IEP tool pilot                       │
│  • Any analysis we did on that data                                │
│  • References to your data in aggregate reports                    │
│                                                                     │
│  This cannot be undone by us. The data will be gone.               │
│                                                                     │
│  Note: You'll keep a local backup if you want it.                  │
│                                                                     │
│  [Yes, delete it]    [Keep it after all]                           │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

### What Revocation Means

- Data is actually deleted from our systems
- Not "marked as deleted" - actually gone
- Aggregate statistics may be recomputed if feasible
- User is notified when deletion is complete
- This is irreversible from our side

### User's Local Copy

- User keeps a local backup of their own data
- They can review it, delete it, or keep it
- If they later want to share, they can re-share from their copy

---

## Re-Opt-In: Changing Your Mind Back

If user previously said no, they can later reconsider:

```
┌─────────────────────────────────────────────────────────────────────┐
│                     Share historical data?                          │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  You have local data from your IEP tool testing last month.        │
│                                                                     │
│  Would you like to share it with us now? This would help us        │
│  understand how the tool worked for you.                           │
│                                                                     │
│  You can:                                                           │
│  • Share all of it                                                  │
│  • Review and select what to share                                 │
│  • Keep it private                                                  │
│                                                                     │
│  [Share all]    [Let me choose]    [Keep private]                  │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

### Re-Opt-In Flow

1. User decides to share historical data
2. They can review what they have locally
3. They can select all, some, or none
4. What they share follows the same consent moment pattern
5. No penalty or judgment for previous "no"

---

## Distributed Personalized Backups

### The Vision

User data lives locally by default:
- On their device
- Under their control
- Backed up by their own means (iCloud, Dropbox, USB drive, whatever)

When they share:
- A copy goes to the shared system
- They keep the original
- They can delete the shared copy anytime

When they revoke:
- Shared copy is deleted
- Their local copy remains
- They can re-share later if they choose

### Implementation (Future)

```
┌─────────────────────────────────────────────────────────────────────┐
│                    User's Device (Primary)                          │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │  All their data: work, process, private, everything          │   │
│  │  Backed up to their own backup solution                      │   │
│  └─────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
                               │
                    Selective, consensual sharing
                               │
                               ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    Shared System (Secondary)                        │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │  Only what user chose to share                               │   │
│  │  Deletable by user at any time                               │   │
│  └─────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

### Purge Rights

User can purge their local backup:
- Completely delete everything
- System confirms what will be lost
- After purge, cannot re-share that data (it's gone everywhere)

---

## Transparency Mechanisms

### Always Available

- "What data do you have about me?" → Full list
- "Why do you want this?" → Explanation for each data type
- "Who can see this?" → Visibility breakdown by sphere
- "What have you done with it?" → Usage log

### Proactive Communication

- Periodic summary: "Here's what you've shared with us"
- Usage notifications: "Your data was included in this report"
- Research outcomes: "Here's what we learned (you contributed to this)"

### Audit Trail

- Every access to user data is logged
- User can see who accessed what, when
- Anomalies are flagged

---

## For Research Activities

Special handling for formal research (like Project 1):

### Before Participation

- Full informed consent document (accessible version)
- Clear explanation of what data, why, how long
- Explicit opt-in required
- Can withdraw anytime with no penalty

### During Participation

- Regular check-ins: "Still okay to continue?"
- Clear indicators of what's being collected
- Support available if uncomfortable

### After Participation

- Debrief: what we learned, how data was used
- Option to withdraw data even after study
- Option to be notified of research outcomes

---

## Open Questions

1. **How long do we keep shared data?** Need retention policies that balance utility and privacy.

2. **What about aggregate data?** If user's data influenced an aggregate statistic, what does revocation mean?

3. **How do we handle inherited data?** If user leaves, what happens to their contributions to shared understanding?

4. **Cross-sphere data sharing?** If user shares data in one sphere, can it be used in another?

5. **Consent fatigue?** How do we make this lightweight enough that it doesn't become annoying?

---

## Principles Summary

| Principle | Implementation |
|-----------|----------------|
| **Transparent** | Summary before submit, details on demand |
| **Revocable** | "No" means actual deletion |
| **Re-optable** | Can change mind back, share historical data |
| **Forgiving** | Neither choice is permanent or penalized |
| **Respectful** | We ask, we explain, we accept the answer |
| **Local-first** | User keeps primary copy |
| **Granular** | Per-sphere, per-data-type consent |
| **Auditable** | User can see who accessed what |
