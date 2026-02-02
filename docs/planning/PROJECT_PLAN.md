# Meta Project Plan: Aristoi Platform MVP

**Status:** Planning
**Scope:** Phase 0 (Expert Feedback) + Phase 1 (Board Participation)

This document specifies datastore types and standalone service boundaries without prescribing specific vendor tools.

> **Companion document:** This technical roadmap exists in productive tension with [VALUES_AND_IMPLEMENTATION.md](../VALUES_AND_IMPLEMENTATION.md), which maps the same work from a values-first perspective. The technical plan grounds values in implementation reality; the values document prevents technical drift from purpose. Both views are necessary—they keep each other honest.

---

## Datastore Architecture

The system requires these distinct storage types:

```
┌─────────────────────────────────────────────────────────────────────────────────────┐
│                              SERVER-SIDE DATASTORES                                  │
│                                                                                      │
│  ┌─────────────────────┐  ┌─────────────────────┐  ┌─────────────────────┐         │
│  │   EVENT LOG         │  │   GRAPH STORE       │  │   RELATIONAL        │         │
│  │   (append-only)     │  │   (CCRM projection) │  │   (entities)        │         │
│  │                     │  │                     │  │                     │         │
│  │ • Source of truth   │  │ • Nodes & edges     │  │ • Users             │         │
│  │ • Immutable events  │  │ • Traversal queries │  │ • Spheres           │         │
│  │ • Ordered stream    │  │ • Derived from      │  │ • Memberships       │         │
│  │ • Replayable        │  │   event log         │  │ • Consent records   │         │
│  └─────────────────────┘  └─────────────────────┘  └─────────────────────┘         │
│                                                                                      │
│  ┌─────────────────────┐  ┌─────────────────────┐  ┌─────────────────────┐         │
│  │   KEY-VALUE         │  │   DOCUMENT/BLOB     │  │   SEARCH INDEX      │         │
│  │   (fast lookup)     │  │   (unstructured)    │  │   (optional)        │         │
│  │                     │  │                     │  │                     │         │
│  │ • Session cache     │  │ • Audit log archive │  │ • Full-text search  │         │
│  │ • Consent cache     │  │ • Attachments       │  │ • Graph indexing    │         │
│  │ • Rate limiting     │  │ • Export bundles    │  │ • Can defer         │         │
│  └─────────────────────┘  └─────────────────────┘  └─────────────────────┘         │
│                                                                                      │
└─────────────────────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────────────┐
│                              CLIENT-SIDE DATASTORES                                  │
│                                                                                      │
│  ┌─────────────────────┐  ┌─────────────────────┐  ┌─────────────────────┐         │
│  │   ENCRYPTED VAULT   │  │   LOCAL STATE       │  │   OFFLINE CACHE     │         │
│  │   (user-controlled) │  │   (preferences)     │  │   (server mirror)   │         │
│  │                     │  │                     │  │                     │         │
│  │ • IndexedDB +       │  │ • localStorage or   │  │ • IndexedDB         │         │
│  │   libsodium         │  │   IndexedDB         │  │ • Read-only mirror  │         │
│  │ • Per-record keys   │  │ • Unencrypted       │  │ • Invalidation      │         │
│  │ • User holds master │  │ • Preferences       │  │   via events        │         │
│  │   key               │  │ • Drafts            │  │                     │         │
│  └─────────────────────┘  └─────────────────────┘  └─────────────────────┘         │
│                                                                                      │
└─────────────────────────────────────────────────────────────────────────────────────┘
```

### Datastore Specifications

#### DS-1: Event Log

**Type:** Append-only sequential log

**Stores:**
- All mutations as immutable events
- Event metadata (id, type, timestamp, actor, position)
- Event payload (JSON)

**Properties:**
- Append-only (no updates, no deletes)
- Strictly ordered (global sequence number)
- Durable (fsync on write)
- Replayable from any position

**Schema:**
```
events (
  id: uuid PRIMARY KEY,
  sequence: bigint UNIQUE NOT NULL,  -- global ordering
  type: text NOT NULL,                -- event type name
  version: int NOT NULL,              -- schema version
  timestamp: timestamptz NOT NULL,
  actor_id: uuid,                     -- who caused this
  sphere_id: uuid,                    -- which sphere (nullable)
  payload: jsonb NOT NULL,            -- event data
  metadata: jsonb                     -- tracing, source channel, etc.
)

-- Index for replay
CREATE INDEX events_sequence_idx ON events (sequence);
-- Index for filtering by type
CREATE INDEX events_type_idx ON events (type);
-- Index for filtering by sphere
CREATE INDEX events_sphere_idx ON events (sphere_id);
```

**Implementation options:** PostgreSQL table, EventStoreDB, Kafka (if scale demands)

---

#### DS-2: Graph Store

**Type:** Property graph with traversal queries

**Stores:**
- CCRM nodes (contributions, artifacts, perspectives)
- CCRM edges (relationships with confidence)
- Node/edge properties

**Properties:**
- Derived from event log (can be rebuilt)
- Supports traversal queries (neighbors, paths)
- Supports property queries (find by type, by author)
- Eventually consistent with event log

**Schema (conceptual):**
```
nodes (
  id: uuid PRIMARY KEY,
  type: text NOT NULL,              -- contribution_type
  sphere_id: uuid NOT NULL,
  author_id: uuid NOT NULL,
  content: jsonb NOT NULL,
  created_at: timestamptz,
  updated_at: timestamptz,
  properties: jsonb                 -- extensible properties
)

edges (
  id: uuid PRIMARY KEY,
  from_node: uuid REFERENCES nodes,
  to_node: uuid REFERENCES nodes,
  type: text NOT NULL,              -- relationship type
  confidence: float DEFAULT 0.5,    -- 0-1, derived from validations
  created_by: uuid,
  created_at: timestamptz,
  properties: jsonb
)

-- Indexes for traversal
CREATE INDEX edges_from_idx ON edges (from_node);
CREATE INDEX edges_to_idx ON edges (to_node);
CREATE INDEX nodes_sphere_idx ON nodes (sphere_id);
CREATE INDEX nodes_type_idx ON nodes (type);
```

**Implementation options:** PostgreSQL + AGE extension, Neo4j, TypeDB, Dgraph

---

#### DS-3: Relational Store

**Type:** Standard relational tables

**Stores:**
- Users (identity, profile)
- Spheres (configuration, hierarchy)
- Memberships (user ↔ sphere with role)
- Consent records (current state)
- Sessions (if not using external IdP entirely)

**Properties:**
- Referential integrity
- Transactional updates
- Can share instance with event log and graph (if using PostgreSQL)

**Schema:**
```
users (
  id: uuid PRIMARY KEY,
  external_id: text UNIQUE,         -- from IdP
  display_name: text,
  email: text,
  created_at: timestamptz,
  updated_at: timestamptz
)

spheres (
  id: uuid PRIMARY KEY,
  name: text NOT NULL,
  description: text,
  type: text NOT NULL,              -- project, committee, etc.
  parent_id: uuid REFERENCES spheres,
  created_at: timestamptz,
  config: jsonb
)

memberships (
  id: uuid PRIMARY KEY,
  user_id: uuid REFERENCES users,
  sphere_id: uuid REFERENCES spheres,
  role: text NOT NULL,              -- member, facilitator, observer
  joined_at: timestamptz,
  UNIQUE(user_id, sphere_id)
)

consent_records (
  id: uuid PRIMARY KEY,
  user_id: uuid REFERENCES users,
  scope: text NOT NULL,
  data_type: text NOT NULL,
  decision: text NOT NULL,          -- granted, denied, deferred
  decided_at: timestamptz,
  revoked_at: timestamptz,
  sphere_id: uuid REFERENCES spheres
)
```

**Implementation options:** PostgreSQL (same instance as event log)

---

#### DS-4: Key-Value Cache

**Type:** Fast key-value lookup with TTL

**Stores:**
- Session tokens (if not in IdP)
- Consent check cache (avoid repeated DB queries)
- Rate limiting counters
- Temporary computation results

**Properties:**
- Fast reads/writes
- TTL expiration
- Can lose data (not durable)
- Optional (can start without, add for performance)

**Implementation options:** Redis, Valkey, in-memory (for MVP)

---

#### DS-5: Document/Blob Store

**Type:** Unstructured document storage

**Stores:**
- Archived audit logs (after rotation)
- File attachments (if any)
- Export bundles (user data exports)
- Backup snapshots

**Properties:**
- Large objects
- Infrequent access
- Can be local filesystem for MVP

**Implementation options:** Local filesystem, S3-compatible object storage

---

#### DS-6: Vault Encrypted Blob Store

**Type:** Sequestered encrypted blob storage (server-side, separate deployment)

**Stores:**
- User telemetry (encrypted, user-keyed)
- Activity metadata (encrypted)
- Personal audit log (encrypted)
- Anything user wants to keep private (encrypted)

**Properties:**
- **Separately deployed** from main application
- **Zero-knowledge**: Server stores only encrypted blobs, never has keys
- **User-controlled**: Only user holds decryption keys (on their devices)
- **Aristoi-maintained**: We orchestrate, update, fix the service
- **Aristoi-inaccessible**: We cryptographically cannot read the data

**Architecture (Signal model):**
```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         VAULT SERVICE (Sequestered)                          │
│                                                                             │
│  Separately deployed environment - no shared resources with main app        │
│                                                                             │
│  ┌───────────────────────────────────────────────────────────────────────┐ │
│  │                        Vault API                                       │ │
│  │                                                                        │ │
│  │  • Accepts: user_id + encrypted_blob + metadata                       │ │
│  │  • Returns: encrypted_blob                                            │ │
│  │  • Never: plaintext, keys, decryption operations                      │ │
│  └───────────────────────────────────────────────────────────────────────┘ │
│                                    │                                        │
│  ┌───────────────────────────────────────────────────────────────────────┐ │
│  │                     Encrypted Blob Store                               │ │
│  │                                                                        │ │
│  │  vault_records (                                                       │ │
│  │    id: uuid PRIMARY KEY,                                               │ │
│  │    user_id: uuid NOT NULL,              -- owner                       │ │
│  │    encrypted_data: bytea NOT NULL,      -- XChaCha20-Poly1305          │ │
│  │    nonce: bytea NOT NULL,               -- unique per record           │ │
│  │    epoch: int NOT NULL,                 -- key rotation epoch          │ │
│  │    record_type: text,                   -- unencrypted, for filtering  │ │
│  │    created_at: timestamptz,                                            │ │
│  │    expires_at: timestamptz              -- optional TTL                │ │
│  │  )                                                                     │ │
│  │                                                                        │ │
│  │  -- Index by user for retrieval                                        │ │
│  │  CREATE INDEX vault_user_idx ON vault_records (user_id);               │ │
│  │  -- Index by type for filtered retrieval                               │ │
│  │  CREATE INDEX vault_type_idx ON vault_records (user_id, record_type);  │ │
│  └───────────────────────────────────────────────────────────────────────┘ │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────┐
│                              CLIENT SIDE                                     │
│                                                                             │
│  Key material lives here - never leaves user's device(s)                    │
│                                                                             │
│  ┌───────────────────────────────────────────────────────────────────────┐ │
│  │                     Vault Client Library                               │ │
│  │                                                                        │ │
│  │  • Derives keys from user secret (Argon2id)                           │ │
│  │  • Encrypts before send (XChaCha20-Poly1305)                          │ │
│  │  • Decrypts after receive                                              │ │
│  │  • Manages key rotation epochs                                         │ │
│  │  • Handles share protocol (X25519 ephemeral keys)                     │ │
│  └───────────────────────────────────────────────────────────────────────┘ │
│                                                                             │
│  ┌───────────────────────────────────────────────────────────────────────┐ │
│  │                     Local Key Cache (IndexedDB)                        │ │
│  │                                                                        │ │
│  │  • Encrypted with device-specific key                                  │ │
│  │  • Enables offline access to previously-fetched records               │ │
│  │  • Cleared on logout                                                   │ │
│  └───────────────────────────────────────────────────────────────────────┘ │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

**What Aristoi can do:**
- Deploy, update, patch the vault service
- Monitor health, performance, capacity
- Back up encrypted blobs (still encrypted)
- Respond to user deletion requests (delete blobs)

**What Aristoi cannot do:**
- Read any vault content
- Decrypt any blob
- Access key material
- Correlate activity across users (beyond metadata)

**Separation requirements:**
- Separate deployment environment (different container/VM/account)
- No shared database with main application
- No shared secrets/credentials with main application
- Minimal API surface (store, retrieve, delete, list)
- Audit log of all access (including by Aristoi operators)

**Implementation:** Separate Docker service, own PostgreSQL instance, own network segment

---

#### DS-7: Client Local State

**Type:** Simple key-value (unencrypted)

**Stores:**
- User preferences (aperture level, theme)
- UI state (collapsed panels, last viewed)
- Drafts (work in progress)
- Cached server data

**Properties:**
- Not sensitive (no personal data)
- Can be cleared without loss
- Fast synchronous access for preferences

**Implementation:** localStorage for preferences, IndexedDB for larger data

---

## Service Architecture

Each service is a standalone module with clear boundaries.

**Two deployment environments:**
1. **Main Application** - All domain and infrastructure services
2. **Vault Service** - Sequestered, separately deployed, zero-knowledge

```
┌─────────────────────────────────────────────────────────────────────────────────────┐
│                           MAIN APPLICATION ENVIRONMENT                               │
│                                                                                      │
│  ┌─────────────────────────────────────────────────────────────────────────────────┐│
│  │                              GATEWAY LAYER                                       ││
│  │  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐                 ││
│  │  │   API Gateway   │  │  Auth Middleware│  │  Rate Limiter   │                 ││
│  │  └─────────────────┘  └─────────────────┘  └─────────────────┘                 ││
│  └─────────────────────────────────────────────────────────────────────────────────┘│
│                                         │                                            │
│  ┌─────────────────────────────────────────────────────────────────────────────────┐│
│  │                              DOMAIN SERVICES                                     ││
│  │                                                                                  ││
│  │  ┌───────────────┐  ┌───────────────┐  ┌───────────────┐  ┌───────────────┐   ││
│  │  │ Contribution  │  │    Query      │  │   Consent     │  │    Sphere     │   ││
│  │  │   Service     │  │   Service     │  │   Service     │  │   Service     │   ││
│  │  │               │  │               │  │               │  │               │   ││
│  │  │ Owns:         │  │ Owns:         │  │ Owns:         │  │ Owns:         │   ││
│  │  │ • Writes to   │  │ • Graph reads │  │ • consent_    │  │ • spheres     │   ││
│  │  │   event log   │  │ • Aperture    │  │   records     │  │ • memberships │   ││
│  │  │ • Input       │  │   rendering   │  │ • Consent     │  │ • Role checks │   ││
│  │  │   validation  │  │ • Caching     │  │   enforcement │  │               │   ││
│  │  └───────────────┘  └───────────────┘  └───────────────┘  └───────────────┘   ││
│  │                                                                                  ││
│  │  ┌───────────────┐  ┌───────────────┐  ┌───────────────┐  ┌───────────────┐   ││
│  │  │ Attribution   │  │  Validation   │  │    Audit      │  │   Dispute     │   ││
│  │  │   Service     │  │   Service     │  │   Service     │  │   Service     │   ││
│  │  │               │  │               │  │               │  │               │   ││
│  │  │ Owns:         │  │ Owns:         │  │ Owns:         │  │ Owns:         │   ││
│  │  │ • Credit      │  │ • Edge        │  │ • Access logs │  │ • Dispute     │   ││
│  │  │   prefs       │  │   confidence  │  │ • Audit       │  │   lifecycle   │   ││
│  │  │ • Lineage     │  │ • Prompting   │  │   queries     │  │ • Escalation  │   ││
│  │  │   tracking    │  │   logic       │  │               │  │               │   ││
│  │  └───────────────┘  └───────────────┘  └───────────────┘  └───────────────┘   ││
│  └─────────────────────────────────────────────────────────────────────────────────┘│
│                                         │                                            │
│  ┌─────────────────────────────────────────────────────────────────────────────────┐│
│  │                           INFRASTRUCTURE SERVICES                                ││
│  │  ┌───────────────┐  ┌───────────────┐  ┌───────────────┐  ┌───────────────┐   ││
│  │  │  Event Store  │  │    Graph      │  │   Projector   │  │    Notifier   │   ││
│  │  │   Service     │  │   Service     │  │   Service     │  │   Service     │   ││
│  │  │               │  │               │  │               │  │               │   ││
│  │  │ Owns:         │  │ Owns:         │  │ Owns:         │  │ Owns:         │   ││
│  │  │ • Event log   │  │ • Graph store │  │ • Event →     │  │ • Email       │   ││
│  │  │   (DS-1)      │  │   (DS-2)      │  │   Graph       │  │ • Webhooks    │   ││
│  │  │ • Append/     │  │ • Query       │  │   sync        │  │ • Future:     │   ││
│  │  │   replay      │  │   execution   │  │ • Rebuild     │  │   SMS, etc.   │   ││
│  │  └───────────────┘  └───────────────┘  └───────────────┘  └───────────────┘   ││
│  └─────────────────────────────────────────────────────────────────────────────────┘│
│                                                                                      │
└─────────────────────────────────────────────────────────────────────────────────────┘

                              ║ Network boundary ║

┌─────────────────────────────────────────────────────────────────────────────────────┐
│                       VAULT SERVICE (Sequestered Environment)                        │
│                                                                                      │
│  Separately deployed. No shared resources. Zero-knowledge.                          │
│  Aristoi maintains but cannot access data.                                          │
│                                                                                      │
│  ┌───────────────┐     ┌───────────────────────────────────────────────────────┐   │
│  │  Vault API    │     │              Encrypted Blob Store (DS-6)              │   │
│  │               │────►│                                                        │   │
│  │ • store()     │     │  Only stores encrypted blobs. Never has keys.         │   │
│  │ • retrieve()  │     │  Cannot decrypt. Cannot read content.                 │   │
│  │ • delete()    │     │                                                        │   │
│  │ • list()      │     │  Own PostgreSQL instance. Own backups.                │   │
│  └───────────────┘     └───────────────────────────────────────────────────────┘   │
│                                                                                      │
│  Audit: Every access logged, including by Aristoi operators                         │
│                                                                                      │
└─────────────────────────────────────────────────────────────────────────────────────┘

                              ║ User's device ║

┌─────────────────────────────────────────────────────────────────────────────────────┐
│                              CLIENT (User Device)                                    │
│                                                                                      │
│  ┌───────────────────────────────────────────────────────────────────────────────┐ │
│  │                         Vault Client Library                                   │ │
│  │                                                                                │ │
│  │  Key material lives HERE - never leaves.                                      │ │
│  │  • Derives keys from user secret (Argon2id, 1GB)                              │ │
│  │  • Encrypts BEFORE sending to vault service                                   │ │
│  │  • Decrypts AFTER receiving from vault service                                │ │
│  │  • Vault service only ever sees encrypted blobs                               │ │
│  └───────────────────────────────────────────────────────────────────────────────┘ │
│                                                                                      │
│  ┌───────────────┐  ┌───────────────┐                                              │
│  │ Local Key     │  │ Local State   │                                              │
│  │ Cache (DS-7a) │  │ (DS-7b)       │                                              │
│  │               │  │               │                                              │
│  │ Encrypted     │  │ Preferences   │                                              │
│  │ with device   │  │ Drafts        │                                              │
│  │ key           │  │ UI state      │                                              │
│  └───────────────┘  └───────────────┘                                              │
│                                                                                      │
└─────────────────────────────────────────────────────────────────────────────────────┘
```

---

## Service Specifications

### SVC-1: Event Store Service

**Responsibility:** Append and replay events. Single source of truth.

**Owns Datastore:** DS-1 (Event Log)

**Provides:**
```
append(event) → {id, sequence}
read(from_sequence, limit?, type_filter?) → event[]
subscribe(from_sequence, type_filter?) → event_stream
get_current_sequence() → sequence
```

**Consumes:** Nothing (foundational)

**Internal Components:**
- Event validator (schema check)
- Sequence generator
- Subscriber manager (for real-time)

**Standalone:** Yes - can run and test independently

---

### SVC-2: Graph Service

**Responsibility:** Store and query the CCRM graph projection.

**Owns Datastore:** DS-2 (Graph Store)

**Provides:**
```
upsert_node(node) → node_id
upsert_edge(edge) → edge_id
delete_node(node_id) → void
delete_edge(edge_id) → void
query(traversal_spec) → subgraph
get_node(node_id) → node
get_neighbors(node_id, direction?, edge_type?) → node[]
```

**Consumes:** Nothing directly (receives updates from Projector)

**Internal Components:**
- Query executor
- Index manager

**Standalone:** Yes - can run and test with mock data

---

### SVC-3: Projector Service

**Responsibility:** Consume events and update graph. Keep graph in sync with event log.

**Owns Datastore:** None (reads DS-1, writes DS-2 via SVC-2)

**Provides:**
```
get_position() → last_processed_sequence
rebuild(from_sequence?) → void
status() → {position, lag, health}
```

**Consumes:**
- Event Store Service (subscribe to events)
- Graph Service (write updates)

**Internal Components:**
- Event handlers (per event type)
- Position tracker
- Rebuild coordinator

**Standalone:** No - requires Event Store and Graph Service

**Logic:**
```
on ContributionCreated:
  graph.upsert_node({
    id: event.contribution_id,
    type: event.contribution_type,
    sphere_id: event.sphere_id,
    author_id: event.author_id,
    content: event.content
  })

on EdgeCreated:
  graph.upsert_edge({
    id: event.edge_id,
    from: event.from_node,
    to: event.to_node,
    type: event.edge_type,
    confidence: 0.5  // initial
  })

on EdgeValidated:
  edge = graph.get_edge(event.edge_id)
  new_confidence = calculate_confidence(edge, event.feedback)
  graph.upsert_edge({...edge, confidence: new_confidence})
```

---

### SVC-4: Contribution Service

**Responsibility:** Accept and validate contributions. Emit events.

**Owns Datastore:** None (writes to Event Store)

**Provides:**
```
create_contribution(input, author_id) → contribution_id
update_contribution(id, changes, author_id) → void
supersede_contribution(id, successor_id, author_id) → void
create_edge(from, to, type, author_id) → edge_id
suggest_edges(content) → suggested_edge[]
```

**Consumes:**
- Event Store Service (append events)
- Sphere Service (check membership)
- Graph Service (for suggestions, read-only)

**Internal Components:**
- Input normalizer
- Content validator
- Type classifier
- Suggestion engine (simple heuristics)

**Emits Events:**
- `ContributionCreated`
- `ContributionUpdated`
- `ContributionSuperseded`
- `EdgeCreated`

**Standalone:** No - requires Event Store, Sphere Service

---

### SVC-5: Query Service

**Responsibility:** Read and render CCRM content at appropriate aperture.

**Owns Datastore:** DS-4 (Cache) - optional

**Provides:**
```
query(spec, aperture, user_context) → rendered_result[]
get_sphere_status(sphere_id, aperture, user_id) → status
get_user_tasks(user_id) → task[]
get_user_contributions(user_id, filters?) → contribution[]
introspect(user_id) → user_data
```

**Consumes:**
- Graph Service (read nodes/edges)
- Consent Service (filter by consent)
- Sphere Service (check access)
- Aperture Renderer (transform output)

**Internal Components:**
- Query planner
- Consent filter
- Cache manager
- Aggregation logic

**Standalone:** No - requires Graph Service, Consent Service

---

### SVC-6: Consent Service

**Responsibility:** Manage consent decisions. Enforce consent gates on all data access.

**Owns Datastore:** DS-3 (consent_records table), DS-4 (consent cache)

**Provides:**
```
grant_consent(user_id, scope, data_type, sphere_id?) → consent_record
revoke_consent(consent_id) → revocation_job_id
defer_consent(user_id, scope, data_type) → consent_record
check_consent(user_id, scope, data_type) → {allowed: bool, reason?: string}
bulk_check_consent(user_id, checks[]) → result[]
get_user_consents(user_id) → consent_record[]
get_deferred_consents(user_id) → consent_record[]
```

**Consumes:**
- Event Store Service (emit consent events)
- Audit Service (log consent checks)

**Emits Events:**
- `ConsentGranted`
- `ConsentRevoked`
- `ConsentDeferred`

**Internal Components:**
- Consent evaluator
- Cache manager
- Revocation job queue

**Standalone:** Yes - can run with mock Event Store

---

### SVC-7: Sphere Service

**Responsibility:** Manage spheres and membership. Check access permissions.

**Owns Datastore:** DS-3 (spheres, memberships tables)

**Provides:**
```
create_sphere(config, creator_id) → sphere
update_sphere(sphere_id, changes, actor_id) → sphere
add_member(sphere_id, user_id, role, actor_id) → membership
remove_member(sphere_id, user_id, actor_id) → void
change_role(sphere_id, user_id, new_role, actor_id) → membership
check_access(user_id, sphere_id, operation) → {allowed: bool, role?: string}
get_user_spheres(user_id) → sphere[]
get_sphere_members(sphere_id) → membership[]
```

**Consumes:**
- Event Store Service (emit membership events)

**Emits Events:**
- `SphereCreated`
- `MemberAdded`
- `MemberRemoved`
- `RoleChanged`

**Internal Components:**
- Permission evaluator
- Hierarchy resolver (for nested spheres)

**Standalone:** Yes - can run with mock Event Store

---

### SVC-8: Attribution Service

**Responsibility:** Track contribution provenance and credit preferences.

**Owns Datastore:** DS-3 (credit_preferences table), reads from Event Log

**Provides:**
```
get_attribution(contribution_id) → attribution
get_lineage(contribution_id, depth?) → lineage_graph
set_credit_preference(user_id, preference) → void
get_credit_preference(user_id) → preference
format_credit(user_id, context) → formatted_credit
```

**Consumes:**
- Event Store Service (read events for lineage)
- Graph Service (traverse lineage)

**Internal Components:**
- Lineage builder
- Credit formatter

**Standalone:** Yes - can run with mock data

---

### SVC-9: Validation Service

**Responsibility:** Process edge validations. Update confidence. Prompt for validations.

**Owns Datastore:** None (writes events, reads graph)

**Provides:**
```
validate_edge(edge_id, feedback, validator_id) → updated_edge
get_pending_validations(user_id, limit?) → edge[]
get_edge_validations(edge_id) → validation[]
get_contradictions(sphere_id) → contradicted_edge[]
calculate_confidence(edge_id) → confidence_score
```

**Consumes:**
- Event Store Service (emit validation events)
- Graph Service (read edges, get pending)

**Emits Events:**
- `EdgeValidated`
- `EdgeConfidenceUpdated`

**Internal Components:**
- Confidence calculator (Beta distribution)
- Prompting logic
- Contradiction detector

**Standalone:** No - requires Event Store, Graph Service

---

### SVC-10: Audit Service

**Responsibility:** Log and query all access and operations.

**Owns Datastore:** DS-1 (audit events in event log), DS-5 (archived logs)

**Provides:**
```
log_access(user_id, resource_type, resource_id, operation) → void
log_operation(user_id, operation, details) → void
query_audit_log(filters) → audit_entry[]
get_access_log_for_resource(resource_id) → audit_entry[]
get_access_log_for_user(user_id) → audit_entry[]
archive_old_logs(before_date) → archive_job_id
```

**Consumes:**
- Event Store Service (append audit events)

**Emits Events:**
- `AccessLogged`
- `OperationLogged`

**Internal Components:**
- Log formatter
- Archive manager
- Query executor

**Standalone:** Yes - can run with mock Event Store

---

### SVC-11: Dispute Service

**Responsibility:** Manage dispute lifecycle and escalation.

**Owns Datastore:** DS-1 (dispute events)

**Provides:**
```
raise_dispute(contribution_id, type, description, raiser_id) → dispute
escalate_dispute(dispute_id, to_level, actor_id) → dispute
resolve_dispute(dispute_id, resolution, actor_id) → dispute
get_active_disputes(sphere_id?) → dispute[]
get_dispute(dispute_id) → dispute_with_history
add_dispute_contribution(dispute_id, contribution_id, actor_id) → void
```

**Consumes:**
- Event Store Service (emit dispute events)
- Contribution Service (link contributions)

**Emits Events:**
- `DisputeRaised`
- `DisputeEscalated`
- `DisputeResolved`
- `DisputeContributionAdded`

**Standalone:** No - requires Event Store

---

### SVC-12: Notifier Service

**Responsibility:** Send notifications via various channels.

**Owns Datastore:** DS-3 (notification_preferences), DS-4 (send queue)

**Provides:**
```
send_notification(user_id, type, content) → void
set_notification_preference(user_id, channel, enabled) → void
get_notification_preferences(user_id) → preferences
queue_notification(notification) → void
process_queue() → void
```

**Consumes:**
- External: Email provider, future SMS/push

**Internal Components:**
- Channel adapters (email, webhook, future: SMS)
- Queue processor
- Template renderer

**Standalone:** Yes - can run with mock email

---

### SVC-13: Aperture Renderer

**Responsibility:** Transform content for different complexity levels.

**Owns Datastore:** None (stateless)

**Provides:**
```
render(content, aperture, user_preferences) → rendered_content
get_aperture_rules(content_type) → rules
summarize(content, max_length) → summary
```

**Consumes:** Nothing (pure transformation)

**Internal Components:**
- Rule engine
- Summarizer (template-based initially)
- Field filter

**Standalone:** Yes - pure function, easy to test

---

### SVC-14: Vault Service (Sequestered)

**Responsibility:** Store and retrieve encrypted user data. Zero-knowledge architecture.

**Deployment:** Separately deployed environment. No shared resources with main application.

**Owns Datastore:** DS-6 (Vault Encrypted Blob Store) - own PostgreSQL instance

**Provides:**
```
store(user_id, encrypted_blob, metadata) → record_id
retrieve(user_id, record_id) → encrypted_blob
retrieve_all(user_id, filters?) → encrypted_blob[]
delete(user_id, record_id) → void
delete_all(user_id) → void  // for account deletion
list(user_id, filters?) → record_metadata[]
```

**Consumes:**
- Identity provider (for user authentication)
- Nothing else - intentionally isolated

**Does NOT have access to:**
- Main application database
- Event log
- Graph store
- Any decryption keys
- Plaintext content

**Internal Components:**
- Blob storage manager
- Access control (user can only access own blobs)
- Audit logger (all access logged, including operator access)
- Quota manager (storage limits per user)

**Standalone:** Yes - must be standalone. That's the point.

**API Constraints:**
- No query by content (content is encrypted)
- No aggregation across users
- No bulk export of multiple users' data
- Minimal metadata exposed (type, timestamp, size)

**Operator Access:**
- Can view metadata (not content)
- Can run maintenance operations
- Can delete on user request
- Cannot decrypt
- All access logged

**Separation Checklist:**
- [ ] Separate Docker Compose file
- [ ] Separate PostgreSQL instance
- [ ] Separate network segment
- [ ] No shared secrets with main app
- [ ] Separate deployment pipeline
- [ ] Separate backup process (still encrypted)
- [ ] Audit log of all operations

---

### SVC-15: Vault Client Library (Client-Side)

**Responsibility:** Encrypt before sending, decrypt after receiving. Key management.

**Deployment:** Runs in user's browser/device

**Owns Datastore:** DS-7a (Local Key Cache)

**Provides:**
```
// Core vault operations
initialize(user_secret) → vault_client
store(record) → record_id
retrieve(record_id) → plaintext_record
retrieve_all(filters?) → plaintext_record[]

// Historical opt-in sharing (retroactive consent)
share(share_request) → share_receipt
  share_request: {
    scope: {
      time_range: { start: date, end: date },  // "Jan 1 to Mar 15"
      record_types: string[],                   // "usage", "errors"
      purpose: string                           // "research", "improvement"
    },
    recipient_public_key: bytes,
    expiry?: date                              // optional auto-expire
  }
revoke_sharing() → void                        // stops future sharing only

// Key management
rotate_keys() → void
export_backup() → encrypted_backup_bundle
import_backup(backup_bundle, user_secret) → void

// Audit
get_share_history() → share_receipt[]          // what was shared, when, to whom
verify_vault_integrity() → integrity_report
```

**Consumes:**
- Vault Service (SVC-14) - for storage
- libsodium.js - for cryptography

**Key Material (never leaves client):**
- Master key (derived from user secret via Argon2id)
- Epoch keys (derived from master key via HKDF)
- Per-record keys (derived from epoch key)

**Internal Components:**
- Key derivation (Argon2id, HKDF-BLAKE3)
- Encryption (XChaCha20-Poly1305)
- Share protocol (X25519 ephemeral keys)
- Local cache manager
- Epoch rotation handler

**Standalone:** Yes - can test with mock vault service

---

### SVC-16: Data Intake Service (Aristoi Side)

**Responsibility:** Receive shared vault data, decrypt with Aristoi key, integrate into knowledge graph.

**Deployment:** Main application environment (not sequestered)

**Owns Datastore:** DS-3 (intake_jobs table), DS-4 (processing queue)

**Provides:**
```
// Receive shared data from vault client
receive_share(share_bundle) → intake_job_id
  share_bundle: {
    user_id: uuid,
    share_receipt_id: uuid,           // reference to vault-side receipt
    encrypted_data: bytes,             // encrypted to Aristoi public key
    scope: {
      time_range: { start, end },
      record_types: string[],
      purpose: string
    },
    signature: bytes                   // user's signature on share
  }

// Processing
get_intake_status(job_id) → intake_status
retry_intake(job_id) → void
cancel_intake(job_id) → void

// Audit
get_intake_history(user_id) → intake_job[]
get_intake_summary(sphere_id?) → summary
```

**Consumes:**
- Contribution Service (to create contributions from shared data)
- Graph Service (to integrate into CCRM)
- Event Store Service (to emit intake events)
- Consent Service (to verify share is still valid)
- Aristoi Key Store (private key for decryption)

**Internal Components:**
- Decryption handler (uses Aristoi private key)
- Data parser (transforms vault records to contributions)
- Integration pipeline (routes to appropriate services)
- Deduplication (don't re-import already-processed data)
- Quota manager (prevent abuse)

**Flow:**
```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         DATA INTAKE FLOW                                     │
│                                                                             │
│  1. User shares vault data                                                  │
│     └─► Vault Client encrypts to Aristoi public key                        │
│         └─► Sends share_bundle to Data Intake Service                      │
│                                                                             │
│  2. Data Intake Service receives bundle                                     │
│     ├─► Verify user identity                                                │
│     ├─► Verify share receipt exists in vault                               │
│     ├─► Verify consent still active                                         │
│     └─► Queue for processing                                                │
│                                                                             │
│  3. Processing pipeline                                                     │
│     ├─► Decrypt with Aristoi private key                                   │
│     ├─► Parse vault records                                                 │
│     ├─► Transform to contributions                                          │
│     ├─► Deduplicate against existing data                                   │
│     └─► Route to Contribution Service                                       │
│                                                                             │
│  4. Integration                                                              │
│     ├─► Contribution Service creates nodes                                  │
│     ├─► Projector updates graph                                             │
│     ├─► Attribution links to user (per their preference)                   │
│     └─► Intake job marked complete                                          │
│                                                                             │
│  5. Notification                                                             │
│     └─► User notified: "Your shared data has been integrated"              │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

**Aristoi Key Management:**
```
Aristoi maintains a keypair for receiving shared data:
├── Public key: Published, clients encrypt shares to this
├── Private key: Secured, only Data Intake Service has access
├── Key rotation: Periodic rotation with overlap window
└── HSM option: Private key in hardware security module (future)

The private key is NOT the same as any user's vault key.
This is Aristoi's "mailbox" key for receiving shared data.
```

**Emits Events:**
- `IntakeReceived`
- `IntakeProcessed`
- `IntakeFailed`
- `IntakeRetried`

**Standalone:** No - requires Contribution Service, Graph Service, Event Store

**Security Constraints:**
- Private key access is audited
- All decrypted data is processed in memory (not persisted in plaintext)
- Processing happens in isolated context
- Failed/rejected shares are logged but content is not retained

---

## Data Sovereignty Policies

These policies govern how user data flows between vault, main application, and CCRM.

### Bounded Sessions (V1 Design Principle)

Sessions have endings. This is intentional.

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         SESSION DESIGN                                       │
│                                                                             │
│  V1 sessions are bounded:                                                   │
│  • Requests have defined durations (review this agenda item)                │
│  • Access is time-scoped (board meeting prep, feedback period)             │
│  • Some can be open-ended, but most are not                                │
│                                                                             │
│  This is a V1 limitation of our use cases, not a platform constraint.       │
│  Board participation, expert feedback - these have natural boundaries.      │
│  Future uses may have different session models.                             │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

**What we allow:**

| Allowed | Not Allowed |
|---------|-------------|
| Bounded work sessions | Forever scrolling |
| Play (if we build something fun) | Mindless engagement |
| Return to complete unfinished tasks | Manufactured urgency |
| Deep focus when needed | Notification harassment |

**Task-Complete Quiescence:**

When you're done, the tool is done with you.

- No "while you're here..." suggestions
- No engagement loops
- No feeds to scroll
- No metrics optimizing for time-on-platform

There are plenty of other tools for that. We're not competing with social media.

**Session types in V1:**

| Session Type | Duration | Example |
|--------------|----------|---------|
| Review request | Hours to days | "Review this agenda item before the meeting" |
| Feedback period | Days to weeks | "Give feedback on this proposal" |
| Meeting participation | Bounded by meeting | "The board meeting is in progress" |
| Ongoing project | Open-ended | "You're a member of this project" (rare in V1) |

**Session endings trigger:**
- End-of-session consent prompt (see below)
- Summary of what was accomplished
- Clear indication: "You're done for now"
- Option to schedule return if needed

### Historical Opt-In Sharing

Users can share data retroactively. Trust builds over time.

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         RETROACTIVE CONSENT                                 │
│                                                                             │
│  User accumulates data in vault (encrypted, private)                       │
│                    ↓                                                        │
│  User decides to share (any time, any scope)                               │
│                    ↓                                                        │
│  Share scoped by: time range, record types, purpose                        │
│                    ↓                                                        │
│  Client decrypts → re-encrypts to Aristoi key → sends                      │
│                    ↓                                                        │
│  Share receipt logged to vault (tamper-evident)                            │
│                                                                             │
│  Key properties:                                                            │
│  • No pressure at onboarding (decide later)                                │
│  • History preserved (cautious users don't lose data)                      │
│  • Trust earned (Aristoi must demonstrate before users share)              │
│  • Granular (share month 2, not month 1 or 3)                              │
│  • Reversible (stop sharing anytime, keep your data)                       │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

### End-of-Session Consent Prompt (V1 UX)

Every session ends with a transparent, no-pressure sharing prompt:

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                     END OF SESSION                                           │
│                                                                             │
│  "Do you agree to share the data from this session with us?"                │
│                                                                             │
│  ┌───────────────────────────────────────────────────────────────────────┐ │
│  │  WHAT WE COLLECTED                                                     │ │
│  │  • 3 feedback contributions on the board agenda                       │ │
│  │  • 2 questions about the voting process                               │ │
│  │  • Session duration: 23 minutes                                        │ │
│  │  • Pages viewed: Agenda, Discussion, Your Profile                      │ │
│  │                                                                        │ │
│  │  [View full details]                                                   │ │
│  └───────────────────────────────────────────────────────────────────────┘ │
│                                                                             │
│  ┌───────────────────────────────────────────────────────────────────────┐ │
│  │  WHY WE'RE ASKING                                                      │ │
│  │  This data helps us understand how the board participation tools      │ │
│  │  are working (or not working) for people with different needs.        │ │
│  │                                                                        │ │
│  │  WHAT WE HOPE TO LEARN                                                 │ │
│  │  • Are the complexity apertures working for different cognitive styles?│ │
│  │  • Where do people get stuck or confused?                             │ │
│  │  • How can we make participation easier?                              │ │
│  └───────────────────────────────────────────────────────────────────────┘ │
│                                                                             │
│  ┌───────────────────────────────────────────────────────────────────────┐ │
│  │  YOU DON'T HAVE TO DECIDE NOW                                          │ │
│  │                                                                        │ │
│  │  Your data is stored securely in your personal vault, encrypted       │ │
│  │  with keys only you control. It's not going anywhere.                 │ │
│  │                                                                        │ │
│  │  📖 How your data is protected (link)                                 │ │
│  │  🔍 Access your personal data (link)                                  │ │
│  │                                                                        │ │
│  │  Feel free to sleep on it. You can say no now and yes later.          │ │
│  │  Or never. It's your data.                                            │ │
│  └───────────────────────────────────────────────────────────────────────┘ │
│                                                                             │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────────────────┐    │
│  │  Share Now  │  │  Not Now    │  │  Don't ask again for this type  │    │
│  └─────────────┘  └─────────────┘  └─────────────────────────────────┘    │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

**Design principles:**

| Principle | Implementation |
|-----------|---------------|
| No pressure | "You don't have to decide now" is prominent |
| Full transparency | Shows exactly what was collected, not just categories |
| Explains purpose | Why we want it, what we hope to learn |
| Preserves optionality | Data stays in vault regardless of choice |
| Respects time | "Sleep on it" acknowledges cognitive load |
| Self-service | Links to view own data, understand protections |
| Not manipulative | No dark patterns, equal visual weight on all options |

**"Not Now" behavior:**
- Data stays in vault (encrypted, user-controlled)
- No nagging on next session
- User can share historical sessions anytime via personal data tool
- We track that we asked (for our records) but not how they answered (that's theirs)

**"Don't ask again" behavior:**
- Applies to this data type only (e.g., session telemetry)
- Can be reversed in settings
- Other data types still prompt
- Respected indefinitely

### Revocation vs. Deletion

**Revocation** = stop future sharing. Your data stays in vault.

**Deletion** = remove you from the system. Different scope.

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         DELETION MODEL                                      │
│                                                                             │
│  What we DELETE on request:                                                │
│  ├── Vault data (all encrypted blobs)                                      │
│  ├── Account and profile                                                   │
│  ├── Raw contributions (attribution removed)                               │
│  ├── Personal identifiers                                                  │
│  └── Direct records of activity                                            │
│                                                                             │
│  What REMAINS (cannot delete):                                             │
│  ├── Knowledge the system learned from you                                 │
│  ├── Aggregate patterns your data contributed to                           │
│  ├── Decisions influenced by your input                                    │
│  ├── CCRM nodes synthesized from your contributions                        │
│  └── Downstream effects of your participation                              │
│                                                                             │
│  The line: We remove YOU. We don't give back what we LEARNED.              │
│                                                                             │
│  There will still be a you-shaped hole in the knowledge graph.             │
│  Can't be helped. We live in a society.                                    │
│  You don't own what other people learn from you.                           │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

### Data Flow Summary

```
User Activity
     │
     ▼
┌─────────────────┐
│  Vault Client   │  ← Encrypts with user key (client-side)
│  Library        │
└─────────────────┘
     │ encrypted blob
     ▼
┌─────────────────┐
│  Vault Service  │  ← Stores ciphertext (zero-knowledge)
│  (Sequestered)  │
└─────────────────┘
     │
     │ User chooses to share (explicit action)
     │ Client decrypts → re-encrypts to Aristoi public key
     │
     ▼
┌─────────────────┐
│  Data Intake    │  ← Receives share bundle
│  Service        │  ← Decrypts with Aristoi private key
│  (SVC-16)       │  ← Parses and validates
└─────────────────┘
     │
     │ Transforms to contributions
     │
     ▼
┌─────────────────┐
│  Contribution   │  ← Creates nodes from shared data
│  Service        │  ← Links to user (per their credit preference)
└─────────────────┘
     │
     │ Events flow through projector
     │
     ▼
┌─────────────────┐
│  CCRM Graph     │  ← Synthesizes with others' contributions
│                 │     Identity can be removed; influence persists
└─────────────────┘

Historical data from 3 years ago?
Same flow - vault has it all, user shares the time range they want.
Data Intake Service processes it like any other share.
```

---

## Event Types

All mutations flow through these events:

### Core Events

```
ContributionCreated {
  contribution_id: uuid
  sphere_id: uuid
  author_id: uuid
  contribution_type: string
  layer: artifact | context | perspective | implication
  content: string
  content_type: string
  relates_to: uuid[]
  created_at: timestamp
}

ContributionUpdated {
  contribution_id: uuid
  author_id: uuid
  changes: {field: value}
  updated_at: timestamp
}

ContributionSuperseded {
  contribution_id: uuid
  successor_id: uuid
  superseded_by: uuid  // user
  superseded_at: timestamp
}

EdgeCreated {
  edge_id: uuid
  from_node: uuid
  to_node: uuid
  edge_type: string
  created_by: uuid
  created_at: timestamp
}

EdgeValidated {
  edge_id: uuid
  validator_id: uuid
  feedback: confirm | reject | nuance
  nuance_type?: string  // if feedback is nuance
  validated_at: timestamp
}
```

### Sphere Events

```
SphereCreated {
  sphere_id: uuid
  name: string
  type: string
  parent_id?: uuid
  created_by: uuid
  created_at: timestamp
}

MemberAdded {
  sphere_id: uuid
  user_id: uuid
  role: string
  added_by: uuid
  added_at: timestamp
}

MemberRemoved {
  sphere_id: uuid
  user_id: uuid
  removed_by: uuid
  removed_at: timestamp
}
```

### Consent Events

```
ConsentGranted {
  consent_id: uuid
  user_id: uuid
  scope: string
  data_type: string
  sphere_id?: uuid
  granted_at: timestamp
}

ConsentRevoked {
  consent_id: uuid
  user_id: uuid
  revoked_at: timestamp
}
```

### Dispute Events

```
DisputeRaised {
  dispute_id: uuid
  contribution_id: uuid
  type: factual | interpretive | preference | technical | process
  description: string
  raised_by: uuid
  raised_at: timestamp
}

DisputeEscalated {
  dispute_id: uuid
  from_level: int
  to_level: int
  escalated_by: uuid
  escalated_at: timestamp
}

DisputeResolved {
  dispute_id: uuid
  resolution: string
  resolved_by: uuid
  resolved_at: timestamp
  dissent_recorded: uuid[]  // contribution IDs of dissent
}
```

### Audit Events

```
AccessLogged {
  user_id: uuid
  resource_type: string
  resource_id: uuid
  operation: read | write | delete
  timestamp: timestamp
  context: jsonb
}
```

---

## Phase Mapping

### Phase 0: Expert Feedback

**Required Services:**
| Service | Scope |
|---------|-------|
| Event Store Service | Full |
| Graph Service | Basic (contributions only) |
| Projector Service | ContributionCreated, EdgeCreated |
| Contribution Service | Create only (no edit/supersede) |
| Query Service | Basic (no caching) |
| Sphere Service | Single sphere |
| Attribution Service | Full |
| Audit Service | Basic logging |
| Aperture Renderer | Domain-specific views |

**Required Datastores:**
| Datastore | Scope |
|-----------|-------|
| DS-1 Event Log | Full |
| DS-2 Graph Store | Basic schema |
| DS-3 Relational | users, spheres, memberships |
| DS-7 Client State | Preferences only |

**Not Required:**
- Consent Service (feedback explicitly shared)
- Validation Service
- Dispute Service
- Notifier Service
- Vault Service (no personal telemetry in Phase 0)
- DS-4 Cache
- DS-5 Blob
- DS-6 Vault

### Phase 1: Board Participation

**Additional Services:**
| Service | Scope |
|---------|-------|
| Consent Service | Full |
| Validation Service | Basic |
| Dispute Service | Full |
| Notifier Service | Email only |

**Additional Datastores:**
| Datastore | Scope |
|-----------|-------|
| DS-4 Cache | Sessions, consent checks |
| DS-7 Client State | Full (drafts) |

**Still Not Required:**
- Vault Service (Phase 2)
- DS-6 Vault (Phase 2)

### Phase 2: Personal Data Vault

**Additional Services:**
| Service | Scope |
|---------|-------|
| Vault Service (SVC-14) | Full - separately deployed |
| Vault Client Library (SVC-15) | Full |

**Additional Datastores:**
| Datastore | Scope |
|-----------|-------|
| DS-6 Vault Store | Full - separate PostgreSQL |
| DS-7a Local Key Cache | Full |

---

## Deployment Units

**Two separate deployment environments:**

### Main Application (docker-compose.yml)

```yaml
services:
  # Single database (PostgreSQL with extensions)
  postgres:
    # Contains: DS-1 (events), DS-2 (graph via AGE), DS-3 (relational)

  # Optional cache
  redis:
    # Contains: DS-4 (cache)

  # Application (monolith for MVP)
  app:
    # Contains: All SVC-1 through SVC-13 services as modules
    # Can be split later if needed

  # Identity provider (external)
  # Configured via environment variables
```

### Vault Service (docker-compose.vault.yml) - SEPARATE DEPLOYMENT

```yaml
# This runs in a separate environment
# No shared networks, secrets, or resources with main app

services:
  # Vault's own database
  vault-postgres:
    # Contains: DS-6 (encrypted blobs only)
    # Separate instance, separate credentials
    # Separate backup process

  # Vault API service
  vault:
    # Contains: SVC-14 only
    # Minimal API: store, retrieve, delete, list
    # All access logged
    # Cannot decrypt anything
    # No connection to main app database
```

**Separation enforced by:**
- Separate Docker Compose files
- Separate deployment pipelines
- Separate secrets management
- Network isolation (vault only reachable via API)
- Separate monitoring/alerting
- Separate on-call rotation (if applicable)

**MVP Approach:** All services run in single process, share database. Split later if needed.

**Service boundaries remain clean** even if deployed together—each service owns its tables/data and exposes clean interfaces.

---

## Interface Contracts

### Contract 1: Event Envelope

```typescript
interface Event {
  id: string;           // uuid
  sequence: number;     // global ordering
  type: string;         // event type name
  version: number;      // schema version for this type
  timestamp: string;    // ISO 8601
  actor_id: string;     // who caused this
  sphere_id?: string;   // scope
  payload: object;      // type-specific data
  metadata?: object;    // tracing, source, etc.
}
```

### Contract 2: API Response Envelope

```typescript
interface ApiResponse<T> {
  data?: T;
  error?: {
    code: string;
    message: string;
    details?: object;
  };
  meta?: {
    request_id: string;
    timestamp: string;
  };
}
```

### Contract 3: Graph Query Spec

```typescript
interface TraversalSpec {
  start: string;        // node ID
  direction: 'out' | 'in' | 'both';
  edge_types?: string[];
  max_depth: number;
  filters?: {
    node_types?: string[];
    min_confidence?: number;
    sphere_id?: string;
  };
  limit?: number;
  offset?: number;
}
```

### Contract 4: Rendered Content

```typescript
interface RenderedContent {
  id: string;
  type: string;
  aperture: 'simple' | 'standard' | 'detailed';
  content: {
    summary?: string;     // always present for simple
    body: string;         // full content for standard+
    metadata?: object;    // detailed only
  };
  attribution: {
    author: string;       // formatted per preference
    timestamp: string;
    method?: string;      // detailed only
  };
  actions: string[];      // available user actions
}
```

---

## Client Application Architecture

> See **ADR-004** for full analysis and decision rationale.

The core user experience is a **native application** wrapping an embedded browser (Chromium via Electron). This provides battle-tested auth patterns, consistent accessibility, and secure vault operations.

### Decision: Electron

**Why Electron:**
- Browser auth is the most battle-tested pattern in existence (billions of users, OAuth/OIDC)
- Chromium provides best-in-class accessibility across all platforms (consistent screen reader support)
- Powers security-critical apps: 1Password, Bitwarden, VS Code, Slack
- Full Node.js API for vault operations (libsodium, keychain access)
- Auth "just works" - it's a real browser

**Why Not Tauri (for now):**
- Accessibility varies by platform WebView (deal-breaker for Aristoi)
- Different browser engines per platform (WebKit/Chromium/WebKit2GTK)
- Testing matrix more complex

### Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                        Electron Main Process                                 │
│                                                                             │
│  ┌───────────────────────────────────────────────────────────────────────┐ │
│  │                     Vault Client Library                               │ │
│  │  • Key derivation (Argon2id via libsodium)                            │ │
│  │  • Encryption/Decryption (XChaCha20-Poly1305)                         │ │
│  │  • System keychain integration (node-keytar)                          │ │
│  │  • Secure memory handling                                              │ │
│  └───────────────────────────────────────────────────────────────────────┘ │
│  ┌───────────────────────────────────────────────────────────────────────┐ │
│  │                     Auth Bridge                                        │ │
│  │  • Session management (Lucia Auth cookies)                            │ │
│  │  • OAuth flow coordination                                             │ │
│  │  • Push notification handling                                          │ │
│  └───────────────────────────────────────────────────────────────────────┘ │
│  ┌───────────────────────────────────────────────────────────────────────┐ │
│  │                     Native Integration                                 │ │
│  │  • File system access (offline storage)                               │ │
│  │  • Hardware key support (future)                                       │ │
│  │  • Auto-updates (electron-updater)                                     │ │
│  └───────────────────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────────────────┘
                                    │
                         IPC (contextBridge)
                                    │
┌─────────────────────────────────────────────────────────────────────────────┐
│                      Electron Renderer Process                               │
│                                                                             │
│  ┌───────────────────────────────────────────────────────────────────────┐ │
│  │                     Primary WebView: Aristoi Web App                   │ │
│  │  • SvelteKit application (from ADR-001)                               │ │
│  │  • Tailwind CSS + Bits UI                                             │ │
│  │  • Lucia Auth sessions                                                 │ │
│  └───────────────────────────────────────────────────────────────────────┘ │
│  ┌───────────────────────────────────────────────────────────────────────┐ │
│  │                     Secondary WebViews (Sandboxed)                     │ │
│  │  • External prototypes for review                                      │ │
│  │  • GitHub repos                                                        │ │
│  │  • Third-party tools                                                   │ │
│  │  • No access to Aristoi credentials                                    │ │
│  └───────────────────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────────────────┘
```

### Security Configuration

```javascript
// Electron security settings (main process)
const mainWindow = new BrowserWindow({
  webPreferences: {
    nodeIntegration: false,        // No Node.js in renderer
    contextIsolation: true,        // Isolate preload scripts
    sandbox: true,                 // Sandbox renderer process
    webviewTag: false,             // Disable <webview> (use BrowserView)
    enableRemoteModule: false,     // Disable remote module
  }
});
```

### Key Dependencies

| Purpose | Package |
|---------|---------|
| Framework | electron (v28+) |
| Build | electron-forge |
| Keychain | keytar |
| Crypto | libsodium-wrappers |
| Updates | electron-updater |
| A11y testing | @axe-core/playwright |

### Development Workflow

```
Development Mode:
  Electron shell → loads http://localhost:5173 (SvelteKit dev)
  • Hot reload on web changes
  • Can test web app in browser too

Production Build:
  Electron shell → bundles built SvelteKit static files
  • macOS: .dmg (signed, notarized)
  • Windows: .exe installer (signed)
  • Linux: .AppImage, .deb, .rpm
```

### Ad-Hoc Web Content

The app can embed arbitrary web content for feedback/review:

```
User flow:
1. "Can you review this prototype we built?"
2. App loads URL in sandboxed BrowserView
3. User interacts with prototype
4. User creates feedback contribution (captured by Aristoi app)
5. Feedback links to specific URL/version reviewed

Properties:
- Sandboxed (can't access Aristoi credentials)
- Recorded (we know what was being reviewed)
- Contextual (feedback attached to artifact)
```

### Mobile & Tablet

> See **ADR-004** for full platform matrix.

Same web app, different shells. Web browsers run on phones and tablets - this is a solved problem.

```
Platform Strategy:
├── SHARED: SvelteKit web app (responsive design)
│   ├── Phone: Bottom tabs, large touch targets, simpler default aperture
│   ├── Tablet: Collapsible sidebar, split-view option, touch-friendly
│   └── Desktop: Full sidebar, keyboard shortcuts, dense tables
│
├── DESKTOP: Electron (Chromium + Node.js)
│   └── Vault client in Node.js (libsodium, keytar)
│
├── iOS: Native Swift shell + WKWebView
│   └── Vault client in Swift (CryptoKit, iOS Keychain, Secure Enclave)
│
└── ANDROID: Native Kotlin shell + WebView
    └── Vault client in Kotlin (Tink, Android Keystore, StrongBox)
```

**Why not just PWA?** No Keychain access, unreliable offline, Argon2id slow in JS.

**Tablets are the sweet spot** for many Aristoi users - large enough for complex content, touch-friendly, portable for support contexts.

---

## Build Order

```
Stage 0 (Parallel Foundation - No Dependencies):
├── CLIENT TRACK:
│   ├── Electron shell scaffolding (electron-forge)
│   ├── Security configuration (sandbox, context isolation)
│   ├── Build pipeline (macOS, Windows, Linux)
│   └── Dev mode: load localhost:5173
│
└── SERVER TRACK:
    ├── Event Store Service + DS-1
    ├── Graph Service + DS-2
    ├── Relational schema (DS-3)
    └── Client Local State (DS-7)

Stage 1 (Requires Stage 0):
├── CLIENT:
│   ├── Auth bridge (Lucia session handling)
│   ├── Keychain integration (node-keytar)
│   └── Secondary WebView for external content
│
└── SERVER:
    ├── Projector Service
    ├── Sphere Service
    ├── Attribution Service
    └── Audit Service

Stage 2 (Requires Stage 1):
├── CLIENT:
│   └── IPC API for web app ↔ native bridge
│
└── SERVER:
    ├── Contribution Service
    ├── Query Service
    └── Aperture Renderer

Stage 3 (Phase 1):
├── Consent Service + DS-4
├── Validation Service
├── Dispute Service
└── Notifier Service

Stage 4 (Phase 2 - Three Parallel Tracks):
├── CLIENT:
│   └── Vault Client Library (SVC-15) + DS-7a
│       ├── Key derivation (Argon2id)
│       ├── Encryption/decryption (XChaCha20-Poly1305)
│       └── Share protocol (X25519)
│
├── MAIN APP:
│   └── Data Intake Service (SVC-16)
│       ├── Aristoi keypair management
│       ├── Share bundle receiver
│       ├── Decryption pipeline
│       ├── Data parser/transformer
│       └── Integration with Contribution Service
│
└── SEQUESTERED VAULT: [SEPARATE ENVIRONMENT]
    ├── Vault Service (SVC-14) + DS-6
    │   ├── Vault API
    │   ├── Vault PostgreSQL (separate instance)
    │   ├── Vault deployment pipeline
    │   └── Vault monitoring
    └── BYOAI Connector (can use vault for data)

Notes:
- Client and Server tracks proceed in parallel
- Stage 4 vault is a SEPARATE deployment from Stages 0-3
- The vault must be built, deployed, and operated as an isolated system
- Data Intake Service lives in MAIN APP but only activates when vault is ready
```

---

## Documentation Evolution

These planning documents are implementation-first. The goal is to evolve toward **value-first documentation**.

### Current State (Planning Docs)

```
HOW (technical)
├── Datastores
├── Services
├── Architecture
└── Build order
```

### Target State (Product Docs)

```
WHY (values - readable by anyone)
├── What we believe
├── What we won't build (red lines)
├── How we treat your data
├── What "done" looks like for you
│
└── [How we achieve this →] links to...

HOW (technical - for those who want depth)
├── Architecture decisions (ADRs)
├── Service specifications
├── Security implementation
│
└── [← Why we made this choice] links back to values
```

### The Aperture Principle Applied to Docs

Just as the product has complexity apertures, documentation should too:

| Audience | Entry Point | Depth Available |
|----------|-------------|-----------------|
| User | "What this does for you" | Can drill into how |
| Contributor | "What we believe" | Can drill into specs |
| Operator | "How to run this" | Can drill into why |

**Values establish the test:** When someone asks "should we add X?", the values doc answers it. The technical docs show how to implement what passes the test.

### Migration Path

1. Extract values from CLAUDE.md into standalone values doc
2. Restructure planning docs to link back to values
3. Each technical decision references the value it serves
4. ADRs become "here's how we achieve [value]"

This is a future effort - current planning docs serve their purpose for now.
