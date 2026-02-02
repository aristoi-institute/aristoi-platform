# Meta Project Plan: Aristoi Platform MVP

**Status:** Planning
**Scope:** Phase 0 (Expert Feedback) + Phase 1 (Board Participation)

This document identifies separable concerns and component classes without prescribing specific tools. Technology choices are deferred to ADRs.

---

## Component Taxonomy

### Layer 1: Foundation

These components underpin everything else. They must exist before other components can function.

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                              FOUNDATION LAYER                                │
│                                                                             │
│  ┌───────────────┐  ┌───────────────┐  ┌───────────────┐  ┌─────────────┐ │
│  │  Event Store  │  │    Graph      │  │   API Layer   │  │  Identity   │ │
│  │               │  │  Projection   │  │               │  │   Service   │ │
│  │ Append-only   │  │               │  │ Request/      │  │             │ │
│  │ Immutable     │  │ Current state │  │ Response      │  │ Who is this │ │
│  │ Source of     │  │ derived from  │  │ Contract      │  │ person?     │ │
│  │ truth         │  │ events        │  │               │  │             │ │
│  └───────────────┘  └───────────────┘  └───────────────┘  └─────────────┘ │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

#### 1.1 Event Store

**Responsibility:** Persist all mutations as immutable, ordered events.

**Separable Concerns:**
- Event schema definition
- Event validation
- Append operation
- Read/replay operation
- Event versioning/migration

**Interfaces:**
- `append(event) → event_id`
- `read(from_position, filter?) → event_stream`
- `subscribe(filter?) → event_stream`

**Dependencies:** None (foundational)

**Open Decisions:**
- Event schema format (JSON, Protobuf, etc.)
- Storage backend
- Partitioning strategy (by sphere? by time?)

---

#### 1.2 Graph Projection

**Responsibility:** Maintain queryable current state derived from event stream.

**Separable Concerns:**
- Projection logic (event → graph mutation)
- Graph storage
- Graph query execution
- Projection rebuild/recovery
- Incremental update

**Interfaces:**
- `query(traversal_spec) → subgraph`
- `rebuild(from_event_position) → void`
- `get_position() → last_processed_event`

**Dependencies:** Event Store

**Open Decisions:**
- Graph storage backend
- Query language
- Caching strategy
- Rebuild performance targets

---

#### 1.3 API Layer

**Responsibility:** Expose system capabilities to clients via network protocol.

**Separable Concerns:**
- Request routing
- Request validation
- Response formatting
- Error handling
- Rate limiting
- Request logging

**Interfaces:**
- HTTP endpoints (REST or GraphQL - TBD)
- WebSocket/SSE for subscriptions

**Dependencies:** Identity Service (for auth), other services (for operations)

**Open Decisions:**
- REST vs GraphQL vs both
- Versioning strategy
- Pagination patterns

---

#### 1.4 Identity Service

**Responsibility:** Authenticate users and manage sessions.

**Separable Concerns:**
- Authentication (SSO/OAuth via identity provider)
- Multi-factor authentication (authenticator app required)
- Session management
- Token issuance/validation
- Account recovery
- Multi-device

**Constraint:** Users must always authenticate properly. No passwordless or magic link shortcuts—this is security-critical infrastructure. Support persons can assist with authentication; once authenticated, access is easier going forward.

**Interfaces:**
- `authenticate(credentials, mfa_token) → session`
- `validate_session(token) → user_id | error`
- `end_session(token) → void`

**Dependencies:** External identity provider (Okta, Auth0, or similar)

**Open Decisions:**
- Identity provider selection
- Session duration
- Token format
- MFA recovery process

---

### Layer 2: Domain Services

These implement the core business logic of the platform.

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                            DOMAIN SERVICES LAYER                             │
│                                                                             │
│  ┌───────────────┐  ┌───────────────┐  ┌───────────────┐  ┌─────────────┐ │
│  │ Contribution  │  │    Query      │  │   Consent     │  │   Sphere    │ │
│  │   Service     │  │   Service     │  │   Service     │  │   Service   │ │
│  │               │  │               │  │               │  │             │ │
│  │ Create, edit, │  │ Read, search, │  │ Grant, revoke │  │ Membership, │ │
│  │ relate        │  │ render        │  │ enforce       │  │ boundaries  │ │
│  └───────────────┘  └───────────────┘  └───────────────┘  └─────────────┘ │
│                                                                             │
│  ┌───────────────┐  ┌───────────────┐  ┌───────────────┐                   │
│  │  Attribution  │  │   Validation  │  │    Audit      │                   │
│  │   Service     │  │   Service     │  │   Service     │                   │
│  │               │  │               │  │               │                   │
│  │ Credit,       │  │ Confirm,      │  │ Log, query    │                   │
│  │ provenance    │  │ reject edges  │  │ access        │                   │
│  └───────────────┘  └───────────────┘  └───────────────┘                   │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

#### 2.1 Contribution Service

**Responsibility:** Accept and process contributions to the CCRM.

**Separable Concerns:**
- Input normalization (multi-channel)
- Content validation
- Type classification
- Relationship suggestion
- Draft management
- Edit/supersede operations

**Interfaces:**
- `create_contribution(input) → contribution`
- `update_contribution(id, changes) → contribution`
- `supersede_contribution(id, successor_id) → void`
- `suggest_relationships(content) → suggested_edges[]`

**Dependencies:** Event Store, Identity Service, Sphere Service

**Open Decisions:**
- Input normalization rules
- Suggestion algorithm
- Edit window policy

---

#### 2.2 Query Service

**Responsibility:** Retrieve and render information from the CCRM.

**Separable Concerns:**
- Traversal execution
- Aperture transformation (simple/standard/detailed)
- Consent filtering
- Result pagination
- Caching

**Interfaces:**
- `query(spec, aperture, user_context) → rendered_results`
- `get_sphere_status(sphere_id, aperture) → status`
- `get_user_tasks(user_id) → tasks[]`
- `introspect(user_id, scope) → user_data`

**Dependencies:** Graph Projection, Consent Service, Rendering Service

**Open Decisions:**
- Aperture transformation rules
- Cache invalidation strategy
- Query complexity limits

---

#### 2.3 Consent Service

**Responsibility:** Manage consent decisions and enforce consent gates.

**Separable Concerns:**
- Consent capture (grant/deny/defer)
- Consent storage
- Consent enforcement (query filtering)
- Revocation handling
- Re-opt-in flow

**Interfaces:**
- `grant_consent(user_id, scope, data_type) → consent_record`
- `revoke_consent(consent_id) → revocation_job`
- `check_consent(user_id, scope, data_type) → allowed | denied`
- `get_consent_status(user_id) → consent_records[]`

**Dependencies:** Event Store, Audit Service

**Open Decisions:**
- Revocation cascade rules
- Aggregate recomputation on revocation
- Consent scope granularity

---

#### 2.4 Sphere Service

**Responsibility:** Manage spheres (bounded contexts) and membership.

**Separable Concerns:**
- Sphere creation/configuration
- Membership management
- Role assignment
- Cross-sphere reference permissions
- Sphere hierarchy (nesting)

**Interfaces:**
- `create_sphere(config) → sphere`
- `add_member(sphere_id, user_id, role) → membership`
- `remove_member(sphere_id, user_id) → void`
- `check_access(user_id, sphere_id, operation) → allowed | denied`

**Dependencies:** Event Store, Identity Service

**Open Decisions:**
- Role model (member/facilitator/observer or more?)
- Cross-sphere reference rules
- Sphere creation permissions

---

#### 2.5 Attribution Service

**Responsibility:** Track and display contribution provenance.

**Separable Concerns:**
- Attribution capture (who, when, how)
- Credit preferences (name, pseudonym, anonymous)
- Lineage tracking (this led to that)
- Display formatting

**Interfaces:**
- `record_attribution(contribution_id, attribution_info) → void`
- `get_attribution(contribution_id) → attribution`
- `get_lineage(contribution_id) → lineage_graph`
- `set_credit_preference(user_id, preference) → void`

**Dependencies:** Event Store

**Open Decisions:**
- Lineage depth limits
- Anonymous-but-tracked mechanics
- Credit display formats

---

#### 2.6 Validation Service

**Responsibility:** Process feedback that confirms/rejects/nuances graph edges.

**Separable Concerns:**
- Validation capture
- Confidence update calculation
- Validation prompting (when to ask)
- Contradiction detection

**Interfaces:**
- `validate_edge(edge_id, feedback, validator_id) → updated_edge`
- `get_pending_validations(user_id) → edges[]`
- `get_contradictions(sphere_id) → contradicted_edges[]`

**Dependencies:** Event Store, Graph Projection

**Open Decisions:**
- Confidence update formula
- Validation prompting strategy
- Contradiction resolution process

---

#### 2.7 Audit Service

**Responsibility:** Log and expose access/operation history.

**Separable Concerns:**
- Access logging
- Operation logging
- Audit query
- Anomaly detection (future)

**Interfaces:**
- `log_access(user_id, resource, operation) → void`
- `get_audit_log(user_id?, resource?, time_range?) → log_entries[]`

**Dependencies:** Event Store (audit events are just events)

**Open Decisions:**
- Log retention policy
- What constitutes anomaly
- Admin access visibility

---

### Layer 3: Rendering & Presentation

These transform data into user-consumable forms.

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                          RENDERING LAYER                                     │
│                                                                             │
│  ┌───────────────┐  ┌───────────────┐  ┌───────────────┐                   │
│  │   Aperture    │  │  Summarizer   │  │   Template    │                   │
│  │   Renderer    │  │               │  │    Engine     │                   │
│  │               │  │               │  │               │                   │
│  │ Apply depth   │  │ Compress for  │  │ Structured    │                   │
│  │ rules         │  │ simple view   │  │ output        │                   │
│  └───────────────┘  └───────────────┘  └───────────────┘                   │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

#### 3.1 Aperture Renderer

**Responsibility:** Apply complexity level to content.

**Separable Concerns:**
- Depth rule application
- Field filtering
- Metadata adjustment
- User preference handling

**Interfaces:**
- `render(content, aperture, user_preferences) → rendered_content`

**Dependencies:** Summarizer (for simple aperture)

**Open Decisions:**
- Aperture level definitions
- Per-content-type rules
- User override capabilities

---

#### 3.2 Summarizer

**Responsibility:** Create concise versions of content for simple aperture.

**Separable Concerns:**
- Content compression
- Key point extraction
- Plain language conversion
- Length constraints

**Interfaces:**
- `summarize(content, max_length, reading_level?) → summary`

**Dependencies:** None (or BYOAI for advanced summarization)

**Open Decisions:**
- Rule-based vs ML-based
- Reading level targets
- Fallback on failure

---

#### 3.3 Template Engine

**Responsibility:** Render structured data into presentation formats.

**Separable Concerns:**
- Template management
- Variable substitution
- Conditional rendering
- Multi-format output (HTML, text, etc.)

**Interfaces:**
- `render_template(template_id, data) → output`

**Dependencies:** None

**Open Decisions:**
- Template language
- Template storage
- User-customizable templates?

---

### Layer 4: Client Infrastructure

These run on the user's device.

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                          CLIENT LAYER                                        │
│                                                                             │
│  ┌───────────────┐  ┌───────────────┐  ┌───────────────┐  ┌─────────────┐ │
│  │  Local State  │  │  Draft Store  │  │ Personal Data │  │   BYOAI     │ │
│  │   Manager     │  │               │  │    Vault      │  │  Connector  │ │
│  │               │  │               │  │               │  │             │ │
│  │ Preferences,  │  │ Work in       │  │ Encrypted     │  │ User's AI   │ │
│  │ cached data   │  │ progress      │  │ telemetry     │  │ tools       │ │
│  └───────────────┘  └───────────────┘  └───────────────┘  └─────────────┘ │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

#### 4.1 Local State Manager

**Responsibility:** Manage client-side state and preferences.

**Separable Concerns:**
- Preference storage
- Cached data management
- Sync status tracking
- Offline queue

**Interfaces:**
- `get_preference(key) → value`
- `set_preference(key, value) → void`
- `cache_data(key, data, ttl) → void`
- `get_cached(key) → data | null`

**Dependencies:** None

**Open Decisions:**
- Storage mechanism (IndexedDB, localStorage)
- Cache eviction policy
- Sync conflict resolution

---

#### 4.2 Draft Store

**Responsibility:** Persist work-in-progress contributions locally.

**Separable Concerns:**
- Auto-save
- Draft recovery
- Draft listing
- Draft deletion

**Interfaces:**
- `save_draft(contribution_draft) → draft_id`
- `get_drafts() → drafts[]`
- `delete_draft(draft_id) → void`

**Dependencies:** Local State Manager

**Open Decisions:**
- Auto-save interval
- Draft expiration
- Cross-device sync (later)

---

#### 4.3 Personal Data Vault

**Responsibility:** Encrypted storage for user telemetry and activity data.

**Separable Concerns:**
- Key derivation (from user secret)
- Encryption/decryption
- Record management
- Share protocol
- Audit log (local)
- Integrity verification

**Interfaces:**
- `initialize(user_secret) → vault`
- `store(record) → record_id`
- `retrieve(record_id) → record`
- `share(record_ids, recipient_public_key) → share_envelope`
- `verify_integrity() → valid | errors[]`

**Dependencies:** None (standalone)

**Open Decisions:**
- Key loss recovery mechanism
- Multi-device sync approach
- Vault migration strategy

---

#### 4.4 BYOAI Connector

**Responsibility:** Interface for user's own AI tools.

**Separable Concerns:**
- Connector registration
- Data scoping (what AI can access)
- Request/response protocol
- Consent integration

**Interfaces:**
- `register_connector(config) → connector_id`
- `invoke(connector_id, operation, data) → result`
- `list_connectors() → connectors[]`

**Dependencies:** Consent Service (for access control)

**Open Decisions:**
- Connector protocol spec
- Supported operations
- Security sandboxing

---

### Layer 5: Experience Components

These are user-facing features built on the services.

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                        EXPERIENCE LAYER                                      │
│                                                                             │
│  Phase 0:                                                                   │
│  ┌───────────────┐  ┌───────────────┐  ┌───────────────┐  ┌─────────────┐ │
│  │ Expert Review │  │  Feedback     │  │   Triage      │  │  Coverage   │ │
│  │  Interface    │  │   Capture     │  │  Dashboard    │  │   Report    │ │
│  └───────────────┘  └───────────────┘  └───────────────┘  └─────────────┘ │
│                                                                             │
│  Phase 1:                                                                   │
│  ┌───────────────┐  ┌───────────────┐  ┌───────────────┐  ┌─────────────┐ │
│  │ Project Space │  │  Task List    │  │   Status      │  │  Support    │ │
│  │               │  │               │  │   Updates     │  │  Requests   │ │
│  └───────────────┘  └───────────────┘  └───────────────┘  └─────────────┘ │
│                                                                             │
│  ┌───────────────┐  ┌───────────────┐  ┌───────────────┐                   │
│  │ Introspection │  │   Consent     │  │   Settings    │                   │
│  │     View      │  │   Manager     │  │               │                   │
│  └───────────────┘  └───────────────┘  └───────────────┘                   │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

#### 5.1 Expert Review Interface (Phase 0)

**Responsibility:** Domain-specific entry points for expert reviewers.

**Depends On:** Query Service, Attribution Service

---

#### 5.2 Feedback Capture (Phase 0)

**Responsibility:** Structured input for expert feedback.

**Depends On:** Contribution Service, Attribution Service

---

#### 5.3 Triage Dashboard (Phase 0)

**Responsibility:** Team view of incoming feedback.

**Depends On:** Query Service, Validation Service

---

#### 5.4 Coverage Report (Phase 0)

**Responsibility:** What's been reviewed, gaps remaining.

**Depends On:** Query Service, Audit Service

---

#### 5.5 Project Space (Phase 1)

**Responsibility:** View of a project's current state.

**Depends On:** Query Service, Sphere Service

---

#### 5.6 Task List (Phase 1)

**Responsibility:** User's pending actions.

**Depends On:** Query Service

---

#### 5.7 Status Updates (Phase 1)

**Responsibility:** Contribution flow for progress sharing.

**Depends On:** Contribution Service

---

#### 5.8 Support Requests (Phase 1)

**Responsibility:** Asking for and offering help.

**Depends On:** Contribution Service, Query Service

---

#### 5.9 Introspection View (Both Phases)

**Responsibility:** "What does the system know about me?"

**Depends On:** Query Service, Consent Service, Audit Service

---

#### 5.10 Consent Manager (Both Phases)

**Responsibility:** User's consent decisions.

**Depends On:** Consent Service

---

#### 5.11 Settings (Both Phases)

**Responsibility:** User preferences.

**Depends On:** Local State Manager

---

## Dependency Graph

```
                                    ┌─────────────────┐
                                    │  Experience     │
                                    │  Components     │
                                    │  (Layer 5)      │
                                    └────────┬────────┘
                                             │
              ┌──────────────────────────────┼──────────────────────────────┐
              │                              │                              │
              ▼                              ▼                              ▼
    ┌─────────────────┐            ┌─────────────────┐            ┌─────────────────┐
    │  Query Service  │            │  Contribution   │            │ Consent Service │
    │                 │            │    Service      │            │                 │
    └────────┬────────┘            └────────┬────────┘            └────────┬────────┘
             │                              │                              │
             │         ┌────────────────────┼────────────────────┐         │
             │         │                    │                    │         │
             ▼         ▼                    ▼                    ▼         ▼
    ┌─────────────────────────────────────────────────────────────────────────────┐
    │                                                                             │
    │  ┌───────────────┐  ┌───────────────┐  ┌───────────────┐  ┌─────────────┐ │
    │  │    Graph      │  │    Sphere     │  │  Attribution  │  │   Audit     │ │
    │  │  Projection   │  │   Service     │  │   Service     │  │   Service   │ │
    │  └───────────────┘  └───────────────┘  └───────────────┘  └─────────────┘ │
    │                                                                             │
    └─────────────────────────────────────────────────────────────────────────────┘
                                             │
                                             ▼
                                    ┌─────────────────┐
                                    │   Event Store   │
                                    │                 │
                                    └─────────────────┘
                                             │
                                             ▼
                                    ┌─────────────────┐
                                    │ Identity Service│
                                    │   (parallel)    │
                                    └─────────────────┘


    CLIENT SIDE (parallel development):

    ┌─────────────────┐     ┌─────────────────┐     ┌─────────────────┐
    │  Local State    │     │   Draft Store   │     │ Personal Data   │
    │   Manager       │◄────┤                 │     │     Vault       │
    └─────────────────┘     └─────────────────┘     └─────────────────┘
```

---

## Phase Mapping

### Phase 0: Expert Feedback Collection

**Goal:** Prove the system works by collecting expert reviews of itself.

#### Required Components

| Layer | Component | Scope for Phase 0 |
|-------|-----------|-------------------|
| Foundation | Event Store | Full (minimal events) |
| Foundation | Graph Projection | Basic (contributions + feedback) |
| Foundation | API Layer | Subset (feedback endpoints) |
| Foundation | Identity Service | Full (SSO + MFA required) |
| Domain | Contribution Service | Feedback creation only |
| Domain | Attribution Service | Full |
| Domain | Sphere Service | Single sphere (the platform itself) |
| Domain | Audit Service | Basic logging |
| Rendering | Aperture Renderer | Domain-specific views |
| Client | Local State Manager | Preferences only |
| Experience | Expert Review Interface | Full |
| Experience | Feedback Capture | Full |
| Experience | Triage Dashboard | Full |
| Experience | Coverage Report | Full |

#### Not Required for Phase 0

- Full Contribution Service (edit, supersede, multi-type)
- Query Service (complex traversal, introspection)
- Consent Service (feedback is explicitly shared)
- Validation Service (no edge validation yet)
- Draft Store (feedback is immediate)
- Personal Data Vault (no personal telemetry yet)
- BYOAI Connector (not needed)
- Project Space, Task List, Status Updates, Support Requests

---

### Phase 1: Board Participation

**Goal:** Enable full team collaboration.

#### Additional Components (on top of Phase 0)

| Layer | Component | Scope for Phase 1 |
|-------|-----------|-------------------|
| Foundation | Graph Projection | Full (all node/edge types) |
| Foundation | API Layer | Full |
| Foundation | Identity Service | Full (multiple auth methods) |
| Domain | Contribution Service | Full |
| Domain | Query Service | Full |
| Domain | Consent Service | Full |
| Domain | Sphere Service | Multiple spheres |
| Domain | Validation Service | Basic |
| Rendering | Aperture Renderer | All aperture levels |
| Rendering | Summarizer | Basic (template-based) |
| Client | Draft Store | Full |
| Client | Local State Manager | Full |
| Experience | Project Space | Full |
| Experience | Task List | Full |
| Experience | Status Updates | Full |
| Experience | Support Requests | Full |
| Experience | Introspection View | Full |
| Experience | Consent Manager | Full |

#### Deferred Beyond Phase 1

- Personal Data Vault (Phase 2)
- BYOAI Connector (Phase 2+)
- Validation Service advanced features (Phase 2)
- Summarizer ML-based (Phase 2+)
- Multi-channel input (Phase 2+)

---

## Interface Contracts

These are the critical boundaries between components. Each must be specified before implementation.

### Contract 1: Event Schema

**Between:** All services ↔ Event Store

**Must Define:**
- Event envelope format
- Event type registry
- Versioning scheme
- Validation rules

---

### Contract 2: Graph Query Protocol

**Between:** Query Service ↔ Graph Projection

**Must Define:**
- Query language/DSL
- Result format
- Pagination protocol
- Error types

---

### Contract 3: API Request/Response

**Between:** Clients ↔ API Layer

**Must Define:**
- Endpoint structure
- Authentication header format
- Request validation
- Response envelope
- Error format

---

### Contract 4: Consent Check Protocol

**Between:** All services ↔ Consent Service

**Must Define:**
- Check request format
- Response format (allowed/denied + reason)
- Caching rules
- Bulk check support

---

### Contract 5: Attribution Record Format

**Between:** Contribution Service ↔ Attribution Service

**Must Define:**
- Attribution fields
- Credit preference options
- Lineage reference format

---

### Contract 6: Aperture Transformation Rules

**Between:** Query Service ↔ Aperture Renderer

**Must Define:**
- Aperture levels
- Per-content-type rules
- Field inclusion/exclusion
- Summarization triggers

---

## Build Order

Based on dependencies, the logical build order is:

### Stage 1: Foundation (Parallel)

```
┌─────────────────────────────────────────────────────────────────────────────┐
│  Can build in parallel:                                                     │
│                                                                             │
│  • Event Store                                                              │
│  • Identity Service                                                         │
│  • API Layer scaffolding                                                    │
│  • Client Local State Manager                                               │
│                                                                             │
│  These have no dependencies on each other.                                  │
└─────────────────────────────────────────────────────────────────────────────┘
```

### Stage 2: Core Services (Depends on Stage 1)

```
┌─────────────────────────────────────────────────────────────────────────────┐
│  Requires Event Store:                                                      │
│                                                                             │
│  • Graph Projection                                                         │
│  • Sphere Service                                                           │
│  • Attribution Service                                                      │
│  • Audit Service                                                            │
│                                                                             │
│  These can be built in parallel once Event Store exists.                    │
└─────────────────────────────────────────────────────────────────────────────┘
```

### Stage 3: Domain Services (Depends on Stage 2)

```
┌─────────────────────────────────────────────────────────────────────────────┐
│  Requires Graph Projection + Sphere Service:                                │
│                                                                             │
│  • Contribution Service                                                     │
│  • Query Service                                                            │
│  • Consent Service                                                          │
│                                                                             │
│  These can be built in parallel once their dependencies exist.              │
└─────────────────────────────────────────────────────────────────────────────┘
```

### Stage 4: Rendering (Depends on Stage 3)

```
┌─────────────────────────────────────────────────────────────────────────────┐
│  Requires Query Service:                                                    │
│                                                                             │
│  • Aperture Renderer                                                        │
│  • Summarizer (basic)                                                       │
│  • Template Engine                                                          │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

### Stage 5: Experience (Depends on Stage 4)

```
┌─────────────────────────────────────────────────────────────────────────────┐
│  Phase 0 Experiences:                                                       │
│  • Expert Review Interface                                                  │
│  • Feedback Capture                                                         │
│  • Triage Dashboard                                                         │
│  • Coverage Report                                                          │
│                                                                             │
│  Phase 1 Experiences (after Phase 0 gate):                                  │
│  • Project Space                                                            │
│  • Task List                                                                │
│  • Status Updates                                                           │
│  • Support Requests                                                         │
│  • Introspection View                                                       │
│  • Consent Manager                                                          │
└─────────────────────────────────────────────────────────────────────────────┘
```

### Client-Side (Parallel Track)

```
┌─────────────────────────────────────────────────────────────────────────────┐
│  Can develop alongside server:                                              │
│                                                                             │
│  • Local State Manager (Stage 1)                                            │
│  • Draft Store (Stage 2)                                                    │
│  • Personal Data Vault (Phase 2, can start design earlier)                 │
│  • BYOAI Connector (Phase 2+)                                               │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## Open Decisions by Component

### Foundation Layer

| Component | Decision | Impact | When Needed |
|-----------|----------|--------|-------------|
| Event Store | Storage backend | Architecture | Stage 1 |
| Event Store | Event schema format | All services | Stage 1 |
| Event Store | Partitioning strategy | Scale | Phase 2 |
| Graph Projection | Storage backend | Query performance | Stage 2 |
| Graph Projection | Query language | Developer experience | Stage 2 |
| API Layer | REST vs GraphQL | All clients | Stage 1 |
| API Layer | Versioning strategy | Long-term compat | Phase 1 |
| Identity Service | Auth methods | User experience | Stage 1 |
| Identity Service | Session duration | Security/UX | Stage 1 |

### Domain Layer

| Component | Decision | Impact | When Needed |
|-----------|----------|--------|-------------|
| Contribution Service | Type registry | Schema | Stage 3 |
| Contribution Service | Edit window policy | User experience | Phase 1 |
| Query Service | Cache strategy | Performance | Phase 1 |
| Consent Service | Revocation cascade | Data integrity | Phase 1 |
| Consent Service | Scope granularity | Privacy | Phase 1 |
| Sphere Service | Role model | Permissions | Stage 2 |
| Sphere Service | Cross-sphere rules | Data flow | Phase 1 |
| Attribution Service | Credit formats | Display | Stage 2 |
| Validation Service | Confidence formula | CCRM semantics | Phase 1 |
| Audit Service | Retention policy | Compliance | Phase 1 |

### Rendering Layer

| Component | Decision | Impact | When Needed |
|-----------|----------|--------|-------------|
| Aperture Renderer | Level definitions | User experience | Stage 4 |
| Summarizer | Rule vs ML | Quality/complexity | Stage 4 |

### Client Layer

| Component | Decision | Impact | When Needed |
|-----------|----------|--------|-------------|
| Local State | Storage mechanism | Browser compat | Stage 1 |
| Draft Store | Auto-save interval | User experience | Stage 2 |
| Personal Data Vault | Recovery mechanism | User safety | Phase 2 |
| BYOAI Connector | Protocol spec | Extensibility | Phase 2+ |

---

## Risk by Component

| Component | Risk | Likelihood | Impact | Mitigation |
|-----------|------|------------|--------|------------|
| Event Store | Schema design wrong | Medium | High | Prototype early, version events |
| Graph Projection | Performance at scale | Low (MVP) | Medium | Design for it, defer optimization |
| Identity Service | Auth UX for target users | Medium | High | Test with real users early |
| Consent Service | Revocation complexity | Medium | Medium | Start simple, iterate |
| Aperture Renderer | Summarization quality | Medium | Medium | Template-based first |
| Personal Data Vault | Crypto implementation bugs | Medium | Critical | Use well-tested libraries |
| All | Integration complexity | High | High | Define contracts first |

---

## Success Metrics by Phase

### Phase 0 Success

- [ ] Event Store accepts and replays events correctly
- [ ] Graph Projection builds from events
- [ ] Expert can access domain-specific view without account
- [ ] Feedback captured with full attribution
- [ ] Triage dashboard shows all feedback
- [ ] Coverage report identifies gaps
- [ ] At least one expert in each domain has reviewed

### Phase 1 Success

- [ ] Full contribution flow works
- [ ] Query service returns correct, filtered results
- [ ] Consent decisions respected
- [ ] Spheres isolate content correctly
- [ ] Aperture rendering works at all levels
- [ ] Users across cognitive spectrum can participate
- [ ] System is self-hostable

---

## Next: Implementation Decisions

Before coding begins, the following ADRs should be completed:

1. **ADR-004: Event Schema** - Concrete event types and format
2. **ADR-005: Graph Storage** - Backend for graph projection
3. **ADR-006: API Protocol** - REST vs GraphQL, versioning
4. **ADR-007: Authentication** - Methods, session handling
5. **ADR-008: Deployment** - Docker Compose configuration

These decisions will lock in the technology choices referenced abstractly in this plan.
