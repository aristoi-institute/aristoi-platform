# ADR-002: Tool Composition Strategy

## Status
Proposed

## Context

We need collaboration functionality that spans what GitHub, Slack, Jira, and similar tools provide. But we also need:
- Complexity apertures (same content, different renderings)
- First-party primacy (designed for the person, not the institution)
- Local-first data sovereignty
- CCRM integration (contributions feed shared understanding)
- Dignity-preserving UX (no surveillance, no compliance monitoring)

Most existing tools fail at least one of these constraints. The question: **build, integrate, or fork?**

## Functional Requirements Mapped to Tool Categories

### 1. Real-Time Communication (Slack-like)

**What we need:**
- Asynchronous messaging within spheres
- Notifications (opt-in, controllable)
- @mentions that create CCRM references
- Searchable history

**Existing options:**

| Tool | Pros | Cons | CCRM Fit |
|------|------|------|----------|
| **Mattermost** | Self-hosted, mature, plugin system | Heavy, designed for orgs not individuals | Medium |
| **Rocket.Chat** | Self-hosted, good API | Complex, enterprise-focused | Low |
| **Matrix/Element** | Federated, privacy-focused, protocol not product | Needs UI layer, complex | High |
| **Zulip** | Topic-based threading, async-friendly | Less known, still org-focused | Medium |

**Assessment:** Matrix protocol is interesting because it's decentralized and privacy-respecting. But the UI (Element) isn't accessible or simple enough. We could:
- Use Matrix as the transport layer
- Build our own UI with complexity apertures
- Or: just build simple messaging into our SvelteKit app for MVP

**Recommendation:** Build simple in-sphere messaging for MVP. Evaluate Matrix integration for Phase 2.

---

### 2. Task/Project Management (Jira-like)

**What we need:**
- Tasks assigned to people
- Status tracking
- Due dates / "think about by" dates
- Relationship to spheres
- Task as CCRM artifact

**Existing options:**

| Tool | Pros | Cons | CCRM Fit |
|------|------|------|----------|
| **Plane** | Modern, open source, self-hosted | Still org/team focused | Medium |
| **Taiga** | Agile-focused, self-hosted | Complex UI, steep learning curve | Low |
| **Leantime** | Explicitly for "non-project-managers" | Less mature, limited features | High |
| **OpenProject** | Mature, comprehensive | Heavy, enterprise-focused | Low |
| **Vikunja** | Simple, self-hosted todo/kanban | Minimal, might be too simple | Medium |

**Assessment:** Leantime is intriguing—explicitly designed for people who don't think in project management terms. But it's PHP/Laravel, which doesn't fit our stack. Vikunja is Go-based and simple.

The deeper issue: existing task tools assume:
- Tasks have clear owners (vs. our collaborative ownership)
- Progress is measurable (vs. our "dignity over efficiency")
- Status is public (vs. our consent-gated visibility)

**Recommendation:** Build task management into CCRM directly. Tasks are artifacts in the model. UI renders them at appropriate aperture. Existing tools assume too much about workflow.

---

### 3. Document Collaboration (GitHub/Notion-like)

**What we need:**
- Shared documents within spheres
- Version history
- Comments/annotations
- CCRM integration (document edits are contributions)

**Existing options:**

| Tool | Pros | Cons | CCRM Fit |
|------|------|------|----------|
| **Outline** | Beautiful, self-hosted wiki | Complex, Slack-focused | Medium |
| **BookStack** | Simple wiki, self-hosted | No real-time collab | Low |
| **HedgeDoc** | Real-time markdown collab | Single doc focus | Low |
| **Etherpad** | Classic real-time editing | Basic, dated UI | Low |
| **CryptPad** | Privacy-focused, E2E encrypted | Limited integrations | High |

**Assessment:** CryptPad aligns well with our data sovereignty principles (E2E encrypted, privacy-first). But integration with CCRM would be challenging.

For MVP, we probably don't need full document collaboration. CCRM contributions can carry rich text. Complex documents can be external links.

**Recommendation:** MVP uses markdown contributions. Evaluate CryptPad or Outline integration for Phase 3.

---

### 4. Discussions/Governance (GitHub Discussions/Discourse-like)

**What we need:**
- Threaded discussions within spheres
- Multiple perspectives visible
- Decision capture
- Voting/polling (but not majority-rule—perspective surfacing)

**Existing options:**

| Tool | Pros | Cons | CCRM Fit |
|------|------|------|----------|
| **Discourse** | Mature, excellent UX, trust levels | Heavy, designed for public forums | Medium |
| **Flarum** | Modern, lightweight | Less mature, limited features | Low |
| **Loomio** | Explicitly for collaborative decision-making | Interesting model but dated UI | High |
| **Decidim** | Participatory democracy platform | Heavy, government-focused | Medium |

**Assessment:** Loomio is philosophically aligned—it's designed for groups making decisions together, not majority voting. But its UI is dated and it's Ruby on Rails.

Decidim is interesting (used by Barcelona for participatory budgeting) but way too heavy for our needs.

**Recommendation:** Build discussion/perspective functionality into CCRM. Contributions can be "perspectives" on other contributions. The model handles this naturally. Consider Loomio's decision models as UX inspiration.

---

### 5. Outbound Channels & Integrations

**What we need:**
- Meet people where they are (not force them into the app)
- SMS, Telegram, Signal, email, etc.
- Trust-based: "if you trust us not to spam you" (we would fucking never)
- Task-appropriate: simple questions can go through simple channels
- User controls which channels, for what

**Existing options:**

| Tool | Pros | Cons | CCRM Fit |
|------|------|------|----------|
| **Twilio** | SMS, voice, mature | Cost per message, vendor lock-in | Medium |
| **Telegram Bot API** | Free, good API, rich formatting | Requires Telegram account | High |
| **Signal** | Privacy-focused | Limited bot support | High |
| **ntfy.sh** | Simple push notifications, self-hostable | Limited to notifications | Medium |
| **Apprise** | Unified notification library (50+ services) | Just a library, no UI | High |

**Assessment:** Apprise is interesting—it's a Python library that abstracts 50+ notification services. We could use it as the outbound gateway and let users configure their preferred channels.

The key insight: **the channel is part of the aperture**. A complex update might need the full web UI. A simple "yes/no?" can be SMS. A status summary could be... a talking head of lettuce.

**Recommendation:**
- MVP: In-app + email only
- Phase 2: Add Telegram, SMS via abstraction layer
- Design: Channel selection is user-controlled, task-appropriate

---

### 6. Rendering Flexibility (The Lettuce Principle)

**What we need:**
- Same CCRM content, radically different presentations
- Text, audio, video, guided, ambient
- "Accurately but uselessly summarized" is a valid aperture
- Presentation is a choice, not a constraint

**The Lettuce Example:**
> "You have the document accurately but uselessly summarized in a short clip of a talking head of lettuce who keeps looking down at his notes on the podium through his reading glasses."

This is the aperture concept pushed to its absurd (correct) conclusion. The content is the same. The rendering serves different purposes:
- Detailed text for the person who needs to act on it
- Simple summary for someone checking in
- Playful video for someone who needs the information but in a lower-stakes format
- Audio for someone who can't look at a screen

**Implementation approach:**
```
┌─────────────────────────────────────────────────────────────────┐
│                     CCRM Content (Stable)                       │
│  "Project Alpha decision: approved with concerns noted"         │
└─────────────────────────────────────────────────────────────────┘
                              │
         ┌────────────────────┼────────────────────┐
         ▼                    ▼                    ▼
┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐
│  Detailed View  │  │  Simple View    │  │  Lettuce View   │
│  Full text,     │  │  "Approved!"    │  │  🥬📋👓         │
│  all context,   │  │  One sentence.  │  │  (video/audio   │
│  history, refs  │  │                 │  │   summary)      │
└─────────────────┘  └─────────────────┘  └─────────────────┘
```

**Renderers as plugins:**
- Text renderers (simple, standard, detailed)
- Audio renderers (TTS, with personality options)
- Video renderers (future: generated summaries)
- Ambient renderers (status lights, subtle notifications)

**Recommendation:** Design rendering as a pluggable layer from day one. MVP has text renderers only. But the architecture should allow a lettuce.

---

### 7. Notifications/Activity

**What we need:**
- Notify on relevant activity
- User controls what they get notified about
- Multiple channels (see Outbound Channels above)
- Respect for attention (no engagement hacking)

**Assessment:** This is almost always custom-built. No good standalone notification service that respects our principles.

**Recommendation:** Build into the app. Start with in-app only. Email in Phase 2. Integrate with channel abstraction layer.

---

### 8. Authentication

**What we need:**
- SSO via identity provider (Okta, Auth0, or similar)
- Multi-factor authentication (authenticator app required)
- Secure session management
- Support persons can assist with authentication—this is acceptable friction

**Constraint:** No passwordless shortcuts or magic links. Authentication is security-critical. Once authenticated, sessions persist for convenience.

**Existing options:**

| Tool | Pros | Cons | CCRM Fit |
|------|------|------|----------|
| **Okta** | Enterprise-grade, comprehensive MFA | Cost, external dependency | High |
| **Auth0** | Developer-friendly, good MFA | Cost, external dependency | High |
| **Keycloak** | Self-hosted, comprehensive | Complex to operate, Java-based | Medium |
| **Authentik** | Modern, Python-based, self-hosted | Less mature | Medium |

**Assessment:** Lucia Auth fits well with SvelteKit and our stack. It's lightweight and doesn't impose external dependencies.

**Recommendation:** Stick with Lucia Auth as planned.

---

### 9. Database/Storage

**What we need:**
- Relational data for CCRM model
- Full-text search for queries
- Local-first sync capability (future)

**Already decided:** PostgreSQL + Drizzle ORM

**Local-first consideration:** For true local-first, we'd eventually want something like:
- **PowerSync** - Postgres sync to SQLite
- **ElectricSQL** - Active sync for local-first
- **CRDT-based** - Yjs, Automerge

**Recommendation:** PostgreSQL for MVP. Evaluate local-first sync (PowerSync or Electric) for Phase 3.

---

## Video Game UX Inspiration

You mentioned video games for onboarding and collaborative action. Relevant patterns:

### From Slay the Spire / Balatro (already in our principles)
- Playtest aesthetic: functional before polished
- Charming placeholders
- Discoverable combinations

### From MMOs / Cooperative Games
- **Guild systems** → Spheres with membership
- **Quest logs** → Task lists with narrative framing
- **Achievement systems** → Progress recognition (careful: not gamification for behavior mod)
- **Party finder** → Matching people who need support with those offering it

### From Accessibility-Forward Games
- **Celeste** - Assist mode that doesn't judge, just helps
- **The Last of Us Part II** - Granular accessibility options
- **Hades** - God Mode that makes it easier without removing challenge

### For Our UX
- **Onboarding as tutorial, not form-filling**
- **Progress feels like leveling up, not compliance**
- **Help is always available, never mandatory**
- **Complexity aperture is like difficulty selection**

---

## Composition Decision

### Build Custom (CCRM Core)
- Contribution system (five-stage flow)
- CCRM model and storage
- Query/retrieval with apertures
- Consent management
- Introspection views
- Task management (as CCRM artifacts)
- Basic messaging (in-sphere)
- Pluggable rendering layer (text renderers for MVP)
- Channel abstraction (email for MVP)

### Integrate Later (Phase 2-3)
- Matrix for richer real-time communication
- CryptPad or similar for document collaboration
- Outbound channels: SMS (Twilio), Telegram, Signal
- Channel abstraction via Apprise or similar
- Audio/video renderers (TTS, the lettuce)
- Local-first sync (PowerSync/Electric)

### Fork If Needed
- **Loomio decision patterns** - Port the decision-making UX concepts
- **Accessibility libraries** - Extend as needed for our use cases

### Don't Build (Use External)
- Video conferencing (just link to Jitsi/Zoom/Meet)
- File storage (user's own: Dropbox, iCloud, etc.)
- Calendar (link to user's calendar)

---

## Architecture Implication

```
┌─────────────────────────────────────────────────────────────────────┐
│                    Aristoi Platform (Custom)                        │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │  Experience Layer (SvelteKit)                                │   │
│  │  - Complexity apertures                                      │   │
│  │  - Contribution flow UI                                      │   │
│  │  - Game-inspired onboarding                                  │   │
│  └─────────────────────────────────────────────────────────────┘   │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │  Rendering Layer (Pluggable)                                 │   │
│  │  - Text renderers (simple/standard/detailed)                 │   │
│  │  - Audio renderers (TTS, personality)                        │   │
│  │  - Video renderers (future: the lettuce)                     │   │
│  │  - Ambient renderers (status lights, subtle)                 │   │
│  └─────────────────────────────────────────────────────────────┘   │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │  CCRM Core (Custom)                                          │   │
│  │  - Contribution storage & processing                         │   │
│  │  - Query & retrieval                                         │   │
│  │  - Consent management                                        │   │
│  │  - Sphere membership                                         │   │
│  └─────────────────────────────────────────────────────────────┘   │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │  Data Layer (PostgreSQL + Drizzle)                           │   │
│  └─────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
       │              │                    │                    │
       ▼              ▼                    ▼                    ▼
┌────────────┐ ┌──────────────┐    ┌──────────────┐    ┌──────────────┐
│  Outbound  │ │   Matrix     │    │   CryptPad   │    │  PowerSync   │
│  Channels  │ │ (Phase 2)    │    │  (Phase 3)   │    │  (Phase 3)   │
│  (Phase 2) │ │  Real-time   │    │   Docs       │    │  Local-first │
│ SMS/TG/etc │ └──────────────┘    └──────────────┘    └──────────────┘
└────────────┘
```

---

## Decision

**For MVP:**
1. Build CCRM core custom (no existing tool fits our model)
2. Build simple in-sphere messaging custom
3. Build task management as CCRM artifacts
4. Use Lucia Auth for authentication
5. PostgreSQL + Drizzle for data
6. External links for video calls, files, calendar

**For Later Phases:**
1. Evaluate Matrix for richer messaging
2. Evaluate CryptPad for document collaboration
3. Evaluate PowerSync/Electric for local-first
4. Port Loomio decision patterns if useful

**Principles Applied:**
- Don't reinvent the wheel → Using existing OSS where it fits
- Don't use just because it exists → Building custom where principles require
- Fork and contribute → Will PR back any improvements to tools we use

## Consequences

**Positive:**
- Full control over CCRM implementation
- Principles baked in from the start
- Simpler initial deployment (fewer services)
- Clear integration points for future tools

**Negative:**
- More custom code to maintain
- Features will come slower than using existing tools
- Risk of reinventing some wheels anyway

**Mitigations:**
- Keep MVP scope tight
- Document integration points clearly
- Design for future tool integration from the start

---

> **Core Planning Documents:** [Values](../../VALUES.md) ← [Implementation](../../IMPLEMENTATION.md) ← [Plan](../../planning/PROJECT_PLAN.md) ← [Cost](../../COST.md)
