# System Requirements

Derived from the CCRM conceptual model. These requirements translate philosophical principles into technical specifications.

---

## Data Model

### Core Entities

#### 1. User

```
User {
  id: UUID
  display_name: string
  created_at: timestamp

  // Authentication handled by Lucia Auth
  // Profile data stored locally by default

  preferences: UserPreferences (local)
  spheres: Sphere[] (membership)
}

UserPreferences {
  complexity_aperture: 'simple' | 'standard' | 'detailed'
  input_mode_preference: 'text' | 'guided' | 'voice' | 'template'
  scaffolding_enabled: boolean
  notification_preferences: NotificationConfig
}
```

#### 2. Sphere

A bounded context of shared activity. Users belong to spheres explicitly.

```
Sphere {
  id: UUID
  name: string
  description: string
  type: 'project' | 'committee' | 'working_group' | 'decision_process'
  parent_sphere_id: UUID? (for nesting)
  created_at: timestamp

  members: SphereMembership[]
  contributions: Contribution[]
}

SphereMembership {
  user_id: UUID
  sphere_id: UUID
  role: 'member' | 'facilitator' | 'observer'
  joined_at: timestamp
  visibility_level: 'full' | 'limited' (for nested spheres)
}
```

#### 3. Contribution (CCRM Input)

The atomic unit of shared understanding.

```
Contribution {
  id: UUID
  contributor_id: UUID
  sphere_id: UUID
  created_at: timestamp
  updated_at: timestamp

  // CCRM Layer identification
  layer: 'artifact' | 'context' | 'perspective' | 'implication'

  // Content
  content: string
  content_type: ContributionType

  // Relationships
  relates_to: UUID[]  // Other contributions this responds to
  mentions: UUID[]    // Users mentioned

  // Metadata
  status: 'draft' | 'submitted' | 'superseded'
  superseded_by: UUID?

  // Attribution
  attribution: Attribution
}

ContributionType {
  // Artifact layer
  'decision' | 'document' | 'task_completion' | 'commitment' |
  // Context layer
  'rationale' | 'alternative_considered' | 'constraint' |
  // Perspective layer
  'agreement' | 'concern' | 'question' | 'clarification_needed' |
  // Implication layer
  'enables' | 'constrains' | 'next_step'
}

Attribution {
  contributor_id: UUID
  timestamp: timestamp
  method: 'direct' | 'assisted' | 'on_behalf_of'
  assisted_by: UUID?  // If support person helped
}
```

#### 4. Consent Record

Tracks user consent decisions over time.

```
ConsentRecord {
  id: UUID
  user_id: UUID

  // What this consent applies to
  scope: ConsentScope
  sphere_id: UUID?  // If sphere-specific
  data_type: string  // e.g., 'testing_data', 'work_activity', 'participation_metrics'

  // Decision
  decision: 'granted' | 'denied' | 'deferred'
  decided_at: timestamp

  // Context shown to user
  summary_shown: string
  details_available: string

  // Lifecycle
  revoked_at: timestamp?
  revocation_completed_at: timestamp?
}

ConsentScope {
  'sphere_activity' |     // Activity within a sphere
  'research_participation' |  // Formal research
  'telemetry' |           // Usage patterns
  'process_metadata'      // How long, how many tries, etc.
}
```

#### 5. Local User Data (Client-Side)

Data that lives on user's device, not server.

```
LocalUserData {
  // Drafts in progress
  drafts: Draft[]

  // Process metadata (private by default)
  process_log: ProcessEntry[]

  // Items user chose not to share
  excluded_items: ExcludedItem[]

  // Preferences and learned patterns
  preferences: UserPreferences
  heuristic_corrections: HeuristicCorrection[]

  // Historical data that could be re-shared
  revoked_data: RevokedDataBackup[]
}

ProcessEntry {
  id: UUID
  timestamp: timestamp
  activity_type: string
  duration_ms: number?
  retry_count: number?

  // Review status
  reviewed: boolean
  share_decision: 'share' | 'exclude' | 'pending'
}
```

---

## API Contracts

### Contribution API

```
POST /api/contributions
  Create a new contribution
  Body: {
    sphere_id: UUID
    layer: string
    content: string
    content_type: string
    relates_to?: UUID[]
  }
  Response: Contribution

GET /api/contributions/:id
  Get a specific contribution
  Query: { aperture?: 'simple' | 'standard' | 'detailed' }
  Response: RenderedContribution

GET /api/spheres/:sphere_id/contributions
  Get contributions in a sphere
  Query: {
    aperture?: string
    layer?: string
    since?: timestamp
    contributor?: UUID
  }
  Response: RenderedContribution[]

PUT /api/contributions/:id
  Update own contribution (within edit window)
  Body: { content: string, content_type?: string }
  Response: Contribution

POST /api/contributions/:id/supersede
  Mark as superseded (doesn't delete, creates successor)
  Body: { successor_id: UUID }
  Response: Contribution
```

### Query API

```
GET /api/me/contributions
  Introspection: my contributions
  Query: { sphere_id?: UUID, since?: timestamp }
  Response: Contribution[]

GET /api/me/mentions
  Introspection: contributions that mention me
  Response: Contribution[]

GET /api/me/data
  Introspection: full data export
  Response: UserDataExport

GET /api/spheres/:id/status
  Orientation: what's happening in this sphere
  Query: { aperture?: string }
  Response: SphereStatus

GET /api/me/tasks
  Task query: what do I need to do
  Response: Task[]

GET /api/query
  Natural language query (future)
  Query: { q: string, aperture?: string }
  Response: QueryResult
```

### Consent API

```
GET /api/me/consent
  Get all consent records
  Response: ConsentRecord[]

POST /api/consent
  Record a consent decision
  Body: {
    scope: string
    sphere_id?: UUID
    data_type: string
    decision: 'granted' | 'denied' | 'deferred'
  }
  Response: ConsentRecord

POST /api/consent/:id/revoke
  Revoke previously granted consent
  Response: {
    revocation_started: boolean
    estimated_completion: timestamp
  }

POST /api/consent/share-historical
  Share previously withheld local data
  Body: {
    data_ids: UUID[]
    scope: string
  }
  Response: ConsentRecord
```

### Sphere API

```
GET /api/spheres
  Get spheres user is member of
  Response: Sphere[]

GET /api/spheres/:id
  Get sphere details
  Query: { aperture?: string }
  Response: SphereDetail

GET /api/spheres/:id/members
  Get sphere membership
  Response: SphereMembership[]
```

---

## Component Architecture

### Server Components

```
┌─────────────────────────────────────────────────────────────────────┐
│                         SvelteKit Server                            │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐    │
│  │  Auth Module    │  │  API Routes     │  │  SSR Renderer   │    │
│  │  (Lucia Auth)   │  │                 │  │                 │    │
│  └─────────────────┘  └─────────────────┘  └─────────────────┘    │
│           │                   │                    │                │
│           └───────────────────┼────────────────────┘                │
│                               │                                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │                    Service Layer                             │   │
│  │  ┌──────────────┐ ┌──────────────┐ ┌──────────────┐        │   │
│  │  │ Contribution │ │   Sphere     │ │   Consent    │        │   │
│  │  │   Service    │ │   Service    │ │   Service    │        │   │
│  │  └──────────────┘ └──────────────┘ └──────────────┘        │   │
│  │  ┌──────────────┐ ┌──────────────┐ ┌──────────────┐        │   │
│  │  │    Query     │ │    User      │ │  Rendering   │        │   │
│  │  │   Service    │ │   Service    │ │   Service    │        │   │
│  │  └──────────────┘ └──────────────┘ └──────────────┘        │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                               │                                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │                    Data Layer (Drizzle ORM)                  │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                               │                                     │
└───────────────────────────────┼─────────────────────────────────────┘
                                │
                    ┌───────────────────────┐
                    │      PostgreSQL       │
                    └───────────────────────┘
```

### Client Components

```
┌─────────────────────────────────────────────────────────────────────┐
│                        Browser Client                               │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │                    UI Components                             │   │
│  │  ┌──────────────┐ ┌──────────────┐ ┌──────────────┐        │   │
│  │  │  Complexity  │ │    Input     │ │   Preview    │        │   │
│  │  │   Selector   │ │    Modes     │ │  Component   │        │   │
│  │  └──────────────┘ └──────────────┘ └──────────────┘        │   │
│  │  ┌──────────────┐ ┌──────────────┐ ┌──────────────┐        │   │
│  │  │   Consent    │ │ Introspection│ │    Task      │        │   │
│  │  │   Dialog     │ │    View      │ │    List      │        │   │
│  │  └──────────────┘ └──────────────┘ └──────────────┘        │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                               │                                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │                    Local State Manager                       │   │
│  │  ┌──────────────┐ ┌──────────────┐ ┌──────────────┐        │   │
│  │  │    Drafts    │ │   Process    │ │ Preferences  │        │   │
│  │  │    Store     │ │   Log Store  │ │    Store     │        │   │
│  │  └──────────────┘ └──────────────┘ └──────────────┘        │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                               │                                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │              Local Storage (IndexedDB / localStorage)        │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │              BYOAI Integration Point (Future)                │   │
│  │              User's AI tools connect here                    │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Contribution Flow Implementation

### Stage 1: Expression

**Components:**
- `TextInput` - Free text entry with adaptive pacing
- `PromptFlow` - Guided question sequence
- `VoiceInput` - Speech-to-text (future)
- `TemplateSelector` - Pre-defined patterns

**Requirements:**
- No session timeouts during input
- Auto-save drafts to local storage every 30 seconds
- Support mode switching mid-input
- Scaffolding prompts available but dismissible

### Stage 2: Interpretation

**Service: InterpretationEngine**

```typescript
interface InterpretationResult {
  suggested_type: ContributionType
  suggested_sphere: UUID
  suggested_layer: CCRMLayer
  mentioned_users: UUID[]
  confidence: number
  reasoning: string  // Brief explanation shown to user
}

function interpret(input: string, context: UserContext): InterpretationResult
```

**Requirements:**
- Heuristics run client-side where possible
- All suggestions are overridable
- Show reasoning for each suggestion
- Learn from user corrections (stored locally)

### Stage 3: Preview

**Component: ContributionPreview**

**Requirements:**
- Show contribution at user's chosen aperture level
- Display where it will appear (sphere)
- Show who will see it (visibility)
- Highlight any mentioned users
- Provide "expand details" option

### Stage 4: Correction

**Component: ContributionEditor**

**Requirements:**
- Inline editing of preview (not back-to-form)
- Change type, sphere, or related items easily
- "Mark as private" moves content to local-only
- "Help me rephrase" hook for BYOAI

### Stage 5: Confirmation

**Component: ConfirmationDialog**

**Requirements:**
- Clear final summary
- Explicit confirm button
- "Save as draft" option
- Clear indication this is the last step before submission
- Post-confirmation success feedback with link to view

---

## Query Flow Implementation

### Orientation Query ("What's happening?")

**Endpoint:** `GET /api/spheres/:id/status`

**Response at Simple aperture:**
```json
{
  "summary": "Project 1 is in the research design phase.",
  "recent_activity_count": 3,
  "last_updated": "2026-02-01T10:30:00Z"
}
```

**Response at Detailed aperture:**
```json
{
  "summary": "Project 1 (IDD & AI Usage Study) is in research design...",
  "status": "active",
  "phase": "research_design",
  "recent_contributions": [...],
  "open_concerns": [...],
  "participants": [...],
  "last_updated": "2026-02-01T10:30:00Z",
  "timeline": [...]
}
```

### Task Query ("What do I need to do?")

**Endpoint:** `GET /api/me/tasks`

**Requirements:**
- Response time < 500ms
- Cached per-user, invalidated on relevant changes
- Includes: assigned tasks, pending requests, deferred consent decisions

### Introspection Query ("What does the system know about me?")

**Endpoint:** `GET /api/me/data`

**Sections:**
1. My Contributions - filterable by sphere, type, date
2. My Public Profile - how I appear to others
3. Mentions of Me - others' contributions referencing me
4. My Consent Decisions - current state of all consent
5. Access Log - who has accessed my data (admin access tracked)

---

## Consent Flow Implementation

### Pre-Submit Consent Moment

**Component: ConsentDialog**

**Required elements:**
1. Plain language summary of what was collected
2. Specific list of tracked items
3. Why the data is valuable
4. "More details" expansion
5. Three options: Yes / No / Decide Later

**Requirements:**
- Always shown, even if user is fast
- Cannot be permanently dismissed
- Deferred items shown in introspection view

### Revocation Flow

**Endpoint:** `POST /api/consent/:id/revoke`

**Process:**
1. Show what will be deleted
2. Confirm this cannot be undone by system
3. Offer local backup option
4. Execute deletion
5. Notify user when complete
6. Recompute aggregates if feasible

### Re-Opt-In Flow

**Endpoint:** `POST /api/consent/share-historical`

**Process:**
1. Show available local historical data
2. Allow selection (all, some, none)
3. Same consent moment pattern for selected data
4. Upload selected data
5. No judgment about previous "no"

---

## Rendering Service

### Aperture Transformation

```typescript
interface ApertureRenderer {
  render(
    contribution: Contribution,
    aperture: 'simple' | 'standard' | 'detailed',
    context: UserContext
  ): RenderedContribution
}

interface RenderedContribution {
  id: UUID
  content: string  // May be summarized for simple
  metadata: object  // Varies by aperture
  actions: Action[]  // Available user actions
}
```

### Simple Aperture Rules

- Max 2 sentences for content
- No technical terms
- Current state only (no history)
- Essential metadata only (who, when)

### Standard Aperture Rules

- Full content
- Related items linked
- Recent history included
- All relevant metadata

### Detailed Aperture Rules

- Everything
- Full history
- All perspectives
- Audit trail
- Technical details available

---

## Security Requirements

### Authentication

- Lucia Auth with session-based authentication
- Session timeout: 7 days inactive
- Re-authentication required for sensitive operations (consent revocation, data export)

### Authorization

- Sphere membership determines visibility
- Users can only edit own contributions
- Facilitators can manage sphere membership
- No global admin access to private data

### Data Protection

- Encrypted at rest (PostgreSQL encryption)
- Encrypted in transit (HTTPS only)
- Local data encrypted with user-derived key (future)
- Deletion means deletion (not soft-delete for revoked data)

### Audit Trail

- All data access logged
- Logs visible to data subject
- Admin access highlighted
- Anomaly detection (future)

---

## Performance Requirements

| Operation | Target | Measurement |
|-----------|--------|-------------|
| Task list load | < 500ms | P95 |
| Status query | < 500ms | P95 |
| Contribution submit | < 1s | P95 |
| Full history query | < 3s | P95 |
| Data export | Async | Background job |
| Page navigation | < 200ms | P95 |

### Caching Strategy

- User task list: Redis cache, invalidate on relevant contribution
- Sphere status: Cache 60s, invalidate on new contribution
- Introspection data: Compute on demand (privacy-sensitive)
- Static content: CDN with long TTL

---

## MVP Scope

### Must Have (Phase 1)

1. **User authentication** - Login, session management
2. **Sphere membership** - Users belong to spheres
3. **Basic contribution flow** - Text input → preview → confirm
4. **Simple introspection** - "My contributions" view
5. **Complexity aperture toggle** - Simple/Standard/Detailed
6. **Local draft storage** - Auto-save, resume later

### Should Have (Phase 2)

7. **Consent dialog** - Pre-submit summary
8. **Process metadata review** - Select what to share
9. **Revocation flow** - Actually delete on request
10. **Guided input mode** - Scaffolding prompts
11. **Mentions and references** - Link contributions

### Could Have (Phase 3)

12. **BYOAI integration points** - Hooks for user's AI tools
13. **Re-opt-in flow** - Share historical data
14. **Voice input** - Speech-to-text
15. **Natural language query** - Ask questions of the model
16. **Notification system** - Opt-in push/watch

---

## Open Implementation Questions

1. **Heuristic implementation**: Rule-based initially? ML later? Keep simple for MVP?

2. **Local storage strategy**: IndexedDB vs localStorage? Encryption?

3. **Offline support**: How much offline capability for MVP?

4. **Sync conflict resolution**: When local and server diverge?

5. **BYOAI protocol**: What's the interface for user AI tools?

6. **Aggregate recomputation**: On revocation, how do we handle aggregates that included the data?

7. **Sphere creation rights**: Admin-only or user-creatable?
