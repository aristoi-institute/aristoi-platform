# MVP Specification: Aristoi Internal Platform

## Overview

The Minimum Viable Product (MVP) is an internal collaboration platform for the Aristoi Institute team. It must work for users ranging from Clay Shirky to a smart young adult with Down syndrome who has an associate's degree.

**Core purpose**: Enable the team to collaborate on projects, share status, request support/feedback, and contribute ideas.

**Not in MVP**: Full CCRM, voting/governance features, AI integration, multiple interface modalities.

---

## User Personas

### Persona 1: The Power User
- Example: Clay Shirky
- Characteristics: Highly literate, comfortable with complex interfaces, wants efficiency and information density
- Needs: Quick access to status, ability to drill into detail, keyboard shortcuts, markdown support
- Risk: System feels "dumbed down"

### Persona 2: The Self-Advocate
- Example: Young adult with Down syndrome, associate's degree
- Characteristics: Reads at functional level, may need more time, benefits from clear structure
- Needs: Clear language, visual cues, no time pressure, ability to ask for help
- Risk: System feels condescending or overwhelming

### Persona 3: The Support Person
- Example: Caregiver, job coach, family member
- Characteristics: Acting on behalf of/alongside Persona 2
- Needs: Delegated access, guidance on helping without substituting
- Risk: System enables substitution instead of support

### Persona 4: The Part-Time Contributor
- Example: Advisor, occasional volunteer
- Characteristics: Limited time, needs to quickly understand state and contribute
- Needs: Fast orientation, clear tasks, easy contribution
- Risk: System requires too much context to use

---

## Feature Requirements

### F1: Project Space

**What**: A page for each project showing its current state.

**Content per project:**
| Element | Required | Complexity Levels |
|---------|----------|-------------------|
| Name | Yes | N/A |
| Description | Yes | Full ↔ Summary (1-2 sentences) |
| Current phase/status | Yes | Detailed ↔ Simple indicator |
| Recent updates | Yes | Full list ↔ Latest only |
| People involved | Yes | Roles ↔ Names only |
| Key links/resources | Yes | Categorized ↔ Flat list |

**Complexity Apertures:**
- User can toggle between "Full" and "Simple" views
- Preference is saved
- Default: Simple for new users (can be changed)

**Constraints applied:**
- Content stored semantically (not as rendered HTML)
- Multiple renderings derivable from same source
- No hidden information (Simple view summarizes, doesn't omit)

### F2: My Tasks / Asks

**What**: Personal view of what the user needs to do and what they're waiting on.

**Components:**
| Component | Description |
|-----------|-------------|
| Tasks assigned to me | Things I need to do |
| Requests for me | Things someone has asked of me (can accept/decline) |
| My asks of others | Things I'm waiting for from other people |
| Support requests | Requests I've made for help |

**Task properties:**
| Property | Description |
|----------|-------------|
| Title | What is this task? |
| Context | Why does this matter? Which project? |
| Status | Not started / In progress / Done / Blocked |
| Requester | Who asked for this? |
| Due consideration | Not a hard deadline—a "think about by" date |

**Constraints applied:**
- No surveillance of task duration (private process metadata)
- User can mark tasks done at their own pace
- Declining a request is easy and stigma-free
- When all tasks are done, section shows "Nothing to do" (quiescence)

### F3: Status Updates

**What**: A way to share progress on work.

**Update properties:**
| Property | Description |
|----------|-------------|
| Related to | Which project/task |
| Content | What happened / where things stand |
| Visibility | Who can see this (default: team) |

**Input modes (MVP):**
| Mode | Description |
|------|-------------|
| Free text | Write whatever you want |
| Structured prompts | Optional: "What did you do?" "What's next?" "What do you need?" |

**Constraints applied:**
- Can edit own updates
- Can choose not to contribute to CCRM (checkbox, default: contribute)
- Simple input, not a chore

### F4: Support Requests

**What**: A way to ask for help.

**Request properties:**
| Property | Description |
|----------|-------------|
| What I need help with | Description |
| How urgent | Not urgent / Somewhat urgent / Urgent |
| Who might help | Specific person or "anyone" |
| Related to | Project/task context |

**Workflow:**
1. User creates request
2. Request visible to potential helpers
3. Someone claims it ("I'll help")
4. Conversation happens (however—email, chat, call)
5. Requester marks resolved

**Constraints applied:**
- Easy to ask (no stigma)
- No tracking of how often someone asks for help (private)
- Resolved requests disappear from active view

### F5: Idea Submission

**What**: A way to contribute thoughts without fitting them into task/status structure.

**Idea properties:**
| Property | Description |
|----------|-------------|
| Title | What is this about? |
| Content | The idea |
| Related to | Project (optional) |
| Feedback wanted | Yes/No, and what kind |

**Workflow:**
1. User submits idea
2. Idea visible in project space or general pool
3. Others can respond (see F6)
4. Idea can evolve based on feedback

**Constraints applied:**
- Ideas are attributed to author
- Author can edit their own idea
- No ranking/voting in MVP (avoid popularity contest dynamics)

### F6: Context / Response Layer

**What**: A way to respond to content without overwriting it.

**Properties:**
| Property | Description |
|----------|-------------|
| Attached to | What content this responds to |
| Author | Who wrote this response |
| Content | The response |
| Type | Comment / Question / Concern / Support |

**Constraints applied:**
- Original author cannot delete others' responses
- Others cannot edit original
- Multiple perspectives preserved
- Responses are collapsible (don't clutter main view)

### F7: Proof of Concept Gallery

**What**: A place to share prototypes for feedback.

**Item properties:**
| Property | Description |
|----------|-------------|
| Title | What is this? |
| Description | Context, what to look for |
| Link/embed | URL or embedded content |
| Feedback requested | What kind of feedback is wanted |
| Related to | Which project |

**Constraints applied:**
- Clear framing of what feedback is wanted
- Structured feedback options (not just open text)
- Feedback is attributed

### F8: User Preferences

**What**: User-controlled settings.

**Preferences:**
| Preference | Options |
|------------|---------|
| Complexity default | Full / Simple |
| Notifications | On / Off / Digest |
| Theme | Light / Dark / System |

**Constraints applied:**
- Preferences stored locally first
- User controls their own experience
- Preferences don't affect data, only presentation

---

## Non-Functional Requirements

### NF1: Accessibility

| Requirement | Standard |
|-------------|----------|
| WCAG compliance | 2.1 AA minimum |
| Screen reader support | Required |
| Keyboard navigation | Full support |
| Color contrast | Sufficient for low vision |
| Text scaling | Respects browser settings |
| No time limits | No auto-logout, no timeouts |

### NF2: Performance

| Requirement | Target |
|-------------|--------|
| Initial load | < 3s on reasonable connection |
| Interaction response | < 200ms |
| Offline capability | Read-only minimum; write with sync |

### NF3: Security

| Requirement | Implementation |
|-------------|----------------|
| Authentication | TBD (evaluate options) |
| Authorization | Role-based; delegated access |
| Data in transit | TLS required |
| Data at rest | Encrypted on server |
| Audit logging | Who accessed what, when |

### NF4: Data

| Requirement | Implementation |
|-------------|----------------|
| Local-first | User data stored locally; synced when connected |
| Export | User can export their own data |
| Deletion | User can delete their own content |
| Retention | Configurable; default to minimal |

---

## Out of Scope for MVP

The following are explicitly not in MVP:

| Feature | Reason | When |
|---------|--------|------|
| BYOAI integration | Complex; not needed for basic function | Phase 2+ |
| Full CCRM | Research needed | Phase 3 |
| Voting/governance | Layer on after collab works | Phase 2 |
| Audio/video modalities | Progressive enhancement | Phase 2+ |
| Mobile app | Web-first; responsive design for now | Phase 2+ |
| Advanced search | Simple navigation first | Phase 2 |
| Notifications (push) | Email digest sufficient for MVP | Phase 2 |
| Integrations | Build standalone first | Phase 2+ |

---

## User Stories

### Epic: Project Visibility

**As a team member, I want to see all projects and their current status so I know what's happening.**

- US-001: I can see a list of all projects
- US-002: I can click into a project to see details
- US-003: I can toggle between simple and detailed views
- US-004: I can see who's involved in each project
- US-005: I can see recent updates on a project

### Epic: Task Management

**As a team member, I want to see what I need to do so I can contribute effectively.**

- US-010: I can see tasks assigned to me
- US-011: I can mark tasks as done
- US-012: I can see requests others have made of me
- US-013: I can accept or decline requests
- US-014: I can see what I'm waiting on from others

### Epic: Support

**As a team member, I want to ask for help when I need it without feeling bad about it.**

- US-020: I can create a support request
- US-021: I can see support requests from others
- US-022: I can claim a support request to help
- US-023: I can mark my support request as resolved
- US-024: My support history is private (others don't see how often I ask)

### Epic: Contribution

**As a team member, I want to share my progress and ideas so we build shared understanding.**

- US-030: I can post a status update
- US-031: I can submit an idea
- US-032: I can respond to others' updates/ideas
- US-033: I can edit my own contributions
- US-034: I can choose what contributes to shared model

### Epic: Proof of Concept

**As a builder, I want to share prototypes for feedback so we can improve together.**

- US-040: I can add a prototype to the gallery
- US-041: I can specify what feedback I want
- US-042: I can see feedback on my prototype
- US-043: I can provide feedback on others' prototypes

### Epic: Support Person

**As a support person, I want to help someone use the system without taking over.**

- US-050: I can have delegated access to someone's account
- US-051: I can see guidance on how to help without substituting
- US-052: Actions I take are logged as "on behalf of"
- US-053: The person I support can revoke my access

---

## Success Criteria

### Must Have (MVP is not done without these)

- [ ] All projects visible with basic info
- [ ] Task list functional for at least one project
- [ ] Support request flow works end-to-end
- [ ] Status updates can be posted and viewed
- [ ] At least one person with IDD has tested and provided feedback
- [ ] At least one power user has tested and not found it limiting
- [ ] System is self-hostable

### Should Have (MVP is weak without these)

- [ ] Complexity apertures work (simple/full toggle)
- [ ] Idea submission works
- [ ] Proof of concept gallery works
- [ ] Delegated access functional
- [ ] Responsive design (works on tablet)

### Nice to Have (Can ship without)

- [ ] Structured prompts for updates
- [ ] Offline mode
- [ ] Dark mode

---

## Open Design Questions

1. **Project structure**: Are 4 projects the right granularity, or do we need sub-projects?
2. **Task source**: Where do tasks come from? Manual creation? Integration?
3. **Notification approach**: How do we alert people without overwhelming?
4. **Simple view content**: What exactly shows in "simple" vs "full"?
5. **Support person guidance**: What does the "how to help" content actually say?
6. **Feedback structure**: What are the specific structured feedback options?

---

## Next Steps

1. Answer open design questions with stakeholders
2. Validate user stories with potential users
3. Choose technology stack (see PROJECT_PLAN.md)
4. Build first vertical slice (one project, basic task list, one update)
5. Test with users across persona spectrum
6. Iterate based on observations
