# ADR-003: CCRM Backend Architecture Options

## Status
Proposed (choose one)

## Context

The backend must support these use cases (which constrain its capabilities):

| Use Case | Backend Capability Required |
|----------|----------------------------|
| Feedback collection | Accept structured input, create nodes, suggest edges, accept validation |
| Collaboration | Multi-author writes, concurrent operations, conflict handling |
| Discussions/meetings | Temporal subgraphs, multiple perspectives on same artifact |
| Building the tool itself | Self-referential graph, meta-nodes |
| IEP Navigator (future) | Document-centric nodes, regulatory edge types, role-scoped views |
| Ambient assistive (future) | Event streams, real-time subscriptions, low-latency |
| BYOAI | API surface for external AI read/write with consent gates |
| Diverse cognition | Aperture = query depth parameter, not data concern |

---

## Required Backend Properties

Derived from use cases and principles:

### 1. Channel-Agnostic Ingestion
Backend receives structured operations. It doesn't know or care if the source is web, SMS, voice, API, or conversation engine. Input is normalized before it reaches the graph.

```
Any Channel → Normalized Operation → Graph Mutation
```

### 2. Extensible Schema
Node types and edge types are not predefined. New types emerge from usage patterns and get validated into the schema through feedback.

```
Initial: { decision, context, perspective, task }
After usage: { decision, context, perspective, task, concern, retrospective, milestone, ... }
```

### 3. Validation as Graph Operations
Validation isn't a UI concern—it's a first-class mutation type:
- `ConfirmEdge(id)` → increase confidence
- `RejectEdge(id)` → decrease/remove
- `NuanceEdge(id, new_type)` → propose reclassification
- `ExtendEdge(id, additional_target)` → add connection

### 4. Consent-Gated Everything
Every query and mutation passes through consent evaluation:
- Can this user see this node?
- Can this node be included in this aggregation?
- Has this user consented to this data being used for X?

### 5. Composable Across Spheres
Cross-references with permission checking:
- Sphere A node can reference Sphere B node if permissions allow
- Query can span spheres user has access to
- Aggregations respect sphere boundaries

### 6. Temporal Awareness
- Query graph state at any point in time
- Understand how edges evolved (confidence over time)
- Reconstruct "what did we believe on date X?"

### 7. Multi-Perspective Native
Same artifact, multiple perspective nodes pointing to it. Neither overwrites the other.

```
Decision_123
    ├── Perspective (Alice): supports, confidence: high
    ├── Perspective (Bob): concerns, confidence: high
    └── Perspective (Carol): questions, confidence: medium

All three coexist. Contradiction is visible structure.
```

### 8. Audit Complete
Every mutation has provenance:
- Who
- When
- From what channel
- In what context
- What triggered it (if system-suggested)

---

## Architecture Options

Five approaches to implementing these backend properties:

---

## Architecture A: Single-Instance Graph with Event Log

### Core Idea
One graph database. All mutations logged as events. Current state is the graph; history is the log.

```
┌─────────────────────────────────────────────────────────────────┐
│                     CCRM Backend Service                        │
│                                                                 │
│  ┌───────────────────────────────────────────────────────────┐ │
│  │  Ingestion Layer                                          │ │
│  │  - Normalize input from any source                        │ │
│  │  - Validate against current schema                        │ │
│  │  - Check consent gates                                    │ │
│  └───────────────────────────────────────────────────────────┘ │
│                              │                                  │
│                              ▼                                  │
│  ┌───────────────────────────────────────────────────────────┐ │
│  │  Mutation Handler                                         │ │
│  │  - Apply graph mutation                                   │ │
│  │  - Append event to log                                    │ │
│  │  - Trigger suggestion engine (async)                      │ │
│  └───────────────────────────────────────────────────────────┘ │
│                              │                                  │
│                              ▼                                  │
│  ┌───────────────────────────────────────────────────────────┐ │
│  │  Query Engine                                             │ │
│  │  - Traverse with consent filtering                        │ │
│  │  - Depth limiting (aperture parameter)                    │ │
│  │  - Cross-sphere with permission check                     │ │
│  └───────────────────────────────────────────────────────────┘ │
│                              │                                  │
│                              ▼                                  │
│  ┌───────────────────────────────────────────────────────────┐ │
│  │  Suggestion Engine                                        │ │
│  │  - Propose edges based on content similarity              │ │
│  │  - Surface validation requests                            │ │
│  │  - Learn from validation patterns (user-specific)         │ │
│  └───────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────┘
                              │
              ┌───────────────┴───────────────┐
              ▼                               ▼
    ┌─────────────────┐             ┌─────────────────┐
    │   Graph DB      │             │   Event Log     │
    │ (current state) │             │   (PostgreSQL   │
    │ PostgreSQL+AGE  │             │    append-only) │
    │ or TypeDB       │             │                 │
    └─────────────────┘             └─────────────────┘
```

### Backend Properties Achieved

| Property | How |
|----------|-----|
| Channel-agnostic | Ingestion layer normalizes |
| Extensible schema | Schema stored in graph, new types added as nodes |
| Validation as operations | Mutation handler treats validation like any mutation |
| Consent-gated | Query engine filters at traversal time |
| Composable | Single instance, sphere = subgraph boundary |
| Temporal | Event log enables point-in-time reconstruction |
| Multi-perspective | Graph structure naturally supports |
| Audit complete | Event log captures all provenance |

### Trade-offs

| Aspect | Assessment |
|--------|------------|
| Schema evolution | ⭐⭐⭐⭐ New types easy, just graph nodes |
| Temporal queries | ⭐⭐⭐ Possible via event replay, not instant |
| Scale | ⭐⭐⭐ Single instance, vertical scaling |
| Complexity | ⭐⭐⭐⭐ Moderate, well-understood patterns |
| Time to implement | ⭐⭐⭐⭐ Fastest path to working backend |

---

## Architecture B: Event-Sourced Graph (Events as Source of Truth)

### Core Idea
No mutable graph state. Graph is a projection derived from event stream. Multiple projections for different query patterns.

```
┌─────────────────────────────────────────────────────────────────┐
│                     CCRM Backend Service                        │
│                                                                 │
│  ┌───────────────────────────────────────────────────────────┐ │
│  │  Command Handler                                          │ │
│  │  - Validate command against current projection            │ │
│  │  - Emit event(s) to event store                          │ │
│  └───────────────────────────────────────────────────────────┘ │
│                              │                                  │
│                              ▼                                  │
│  ┌───────────────────────────────────────────────────────────┐ │
│  │  Event Store (append-only, immutable)                     │ │
│  │                                                           │ │
│  │  NodeCreated { id, type, content, author, ts }           │ │
│  │  EdgeCreated { from, to, type, confidence, author, ts }  │ │
│  │  EdgeValidated { id, feedback, by, ts }                  │ │
│  │  SchemaTypeProposed { name, shape, proposer, ts }        │ │
│  │  SchemaTypeAccepted { name, validations, ts }            │ │
│  │  ConsentGranted { user, scope, ts }                      │ │
│  │  ConsentRevoked { user, scope, ts }                      │ │
│  └───────────────────────────────────────────────────────────┘ │
│                              │                                  │
│         ┌────────────────────┼────────────────────┐            │
│         ▼                    ▼                    ▼            │
│  ┌─────────────┐      ┌─────────────┐      ┌─────────────┐    │
│  │ Projection: │      │ Projection: │      │ Projection: │    │
│  │ CurrentGraph│      │ UserConsent │      │ SchemaTypes │    │
│  │ (Neo4j/PG)  │      │ (fast lookup│      │ (current    │    │
│  │             │      │  for gates) │      │  vocabulary)│    │
│  └─────────────┘      └─────────────┘      └─────────────┘    │
│                                                                 │
│  Additional projections buildable:                             │
│  - HistoricalGraph(timestamp)                                  │
│  - SphereGraph(sphere_id)                                      │
│  - ConfidentGraph(threshold)                                   │
│  - DisputedEdges (contradictory validations)                   │
└─────────────────────────────────────────────────────────────────┘
```

### Event Types for Schema Evolution

```
t1: SchemaTypeProposed {
      name: "retrospective",
      shape: { fields: [...] },
      proposer: "alice",
      emerged_from: ["node-123", "node-456"] // usage that suggested this
    }
t2: SchemaTypeValidated { name: "retrospective", feedback: "useful", by: "bob" }
t3: SchemaTypeValidated { name: "retrospective", feedback: "useful", by: "carol" }
t4: SchemaTypeAccepted { name: "retrospective", threshold_met: true }

// Now "retrospective" is in the SchemaTypes projection
// New nodes can use this type
```

### Backend Properties Achieved

| Property | How |
|----------|-----|
| Channel-agnostic | Command handler normalizes |
| Extensible schema | Schema evolution is just more events |
| Validation as operations | EdgeValidated events, confidence derived |
| Consent-gated | ConsentGranted/Revoked events, projection for fast lookup |
| Composable | Projections can be sphere-scoped |
| Temporal | Replay to any timestamp, trivial |
| Multi-perspective | Natural in event model |
| Audit complete | Events ARE the audit trail |

### Trade-offs

| Aspect | Assessment |
|--------|------------|
| Schema evolution | ⭐⭐⭐⭐⭐ First-class, auditable |
| Temporal queries | ⭐⭐⭐⭐⭐ Replay to any point |
| Scale | ⭐⭐⭐⭐ Events append-only, scale horizontally |
| Complexity | ⭐⭐ Event sourcing has learning curve |
| Time to implement | ⭐⭐⭐ More upfront design, pays off later |

---

## Architecture C: Federated Graph (Distributed Sovereignty)

### Core Idea
Each user/device has a local graph. Selective sync creates shared view. Shared graph is composition, not copy.

```
┌─────────────────────────────────────────────────────────────────┐
│                    User's Local Instance                        │
│                                                                 │
│  ┌───────────────────────────────────────────────────────────┐ │
│  │  Local Graph Store                                        │ │
│  │  - Personal nodes (may never sync)                        │ │
│  │  - Shared nodes (marked for sync)                         │ │
│  │  - Cached remote nodes (from spheres)                     │ │
│  └───────────────────────────────────────────────────────────┘ │
│  ┌───────────────────────────────────────────────────────────┐ │
│  │  Sync Engine                                              │ │
│  │  - CRDT-based merge                                       │ │
│  │  - Consent gates determine what syncs                     │ │
│  │  - Conflict = both versions kept, flagged                 │ │
│  └───────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────┘
         │
         │ (sync consented nodes/edges)
         ▼
┌─────────────────────────────────────────────────────────────────┐
│                    Shared Graph Server                          │
│                                                                 │
│  ┌───────────────────────────────────────────────────────────┐ │
│  │  Composed View                                            │ │
│  │  - Union of synced local graphs                          │ │
│  │  - Sphere boundaries enforced                            │ │
│  │  - Cross-sphere bridges where permitted                  │ │
│  └───────────────────────────────────────────────────────────┘ │
│  ┌───────────────────────────────────────────────────────────┐ │
│  │  Aggregate Operations                                     │ │
│  │  - "3 people validated this edge"                        │ │
│  │  - Contradiction surfacing                               │ │
│  │  - Schema proposal aggregation                           │ │
│  └───────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────┘
```

### Local-to-Shared Flow

```
1. Alice creates node locally: { type: "concern", content: "...", local: true }
2. Alice marks for sharing: { ..., local: false, sync: true }
3. Sync engine sends to shared server
4. Shared server adds to composed view
5. Bob's sync engine pulls Alice's node into his local cache
6. Bob creates edge: Alice's concern → Decision X
7. Edge syncs to shared
8. Alice sees edge on next sync
```

### Backend Properties Achieved

| Property | How |
|----------|-----|
| Channel-agnostic | Local instance handles any input |
| Extensible schema | Schema proposals sync and aggregate |
| Validation as operations | Validations sync like any mutation |
| Consent-gated | Consent determines what syncs at all |
| Composable | Composition IS the architecture |
| Temporal | Local history + shared history |
| Multi-perspective | Perspectives from different local graphs |
| Audit complete | Local + shared provenance |

### Trade-offs

| Aspect | Assessment |
|--------|------------|
| Schema evolution | ⭐⭐⭐⭐ Consensus across federated instances |
| Temporal queries | ⭐⭐⭐ Complex (distributed history) |
| Scale | ⭐⭐⭐⭐⭐ Naturally distributed |
| Data sovereignty | ⭐⭐⭐⭐⭐ Maximum |
| Complexity | ⭐ CRDT graphs are hard |
| Time to implement | ⭐ Significant engineering |
| Offline capability | ⭐⭐⭐⭐⭐ Full offline operation |

---

## Architecture D: Graph API Service (Headless Backend)

### Core Idea
Pure API backend. No opinions about clients. GraphQL or similar. Any frontend is just another API consumer.

```
┌─────────────────────────────────────────────────────────────────┐
│                    Graph API Service                            │
│                                                                 │
│  ┌───────────────────────────────────────────────────────────┐ │
│  │  GraphQL Schema                                           │ │
│  │                                                           │ │
│  │  type Node { id, type, content, author, created, edges }  │ │
│  │  type Edge { id, from, to, type, confidence, validations }│ │
│  │  type Validation { by, feedback, timestamp }              │ │
│  │                                                           │ │
│  │  query node(id): Node                                     │ │
│  │  query traverse(start, depth, filter): [Node]             │ │
│  │  query sphere(id): Subgraph                               │ │
│  │  query atTime(timestamp): Subgraph                        │ │
│  │                                                           │ │
│  │  mutation createNode(input): Node                         │ │
│  │  mutation createEdge(from, to, type): Edge                │ │
│  │  mutation validateEdge(id, feedback): Edge                │ │
│  │  mutation proposeSchemaType(name, shape): SchemaProposal  │ │
│  └───────────────────────────────────────────────────────────┘ │
│                                                                 │
│  ┌───────────────────────────────────────────────────────────┐ │
│  │  Subscription Support                                     │ │
│  │                                                           │ │
│  │  subscription nodeChanged(sphereId): Node                 │ │
│  │  subscription validationRequested(userId): Edge           │ │
│  │  subscription schemaProposed: SchemaProposal              │ │
│  └───────────────────────────────────────────────────────────┘ │
│                                                                 │
│  ┌───────────────────────────────────────────────────────────┐ │
│  │  Auth & Consent Middleware                                │ │
│  │  - Every request authenticated                            │ │
│  │  - Every query/mutation consent-checked                   │ │
│  │  - Audit logged                                           │ │
│  └───────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────┘
                              │
                    ┌─────────────────┐
                    │   Neo4j/TypeDB  │
                    │   or Dgraph     │
                    └─────────────────┘
```

### API-First Properties

```
# Any client can do this:

mutation {
  createNode(input: {
    type: "concern"
    content: "Timeline seems aggressive"
    sphere: "project-alpha"
  }) {
    id
    suggestedEdges {  # Backend suggests connections
      to { id, content }
      type
      confidence
    }
  }
}

mutation {
  validateEdge(id: "edge-123", feedback: CONFIRM) {
    confidence  # Now higher
  }
}

query {
  traverse(
    start: "decision-456"
    depth: 2
    filter: { minConfidence: 0.7 }
  ) {
    nodes { id, type, content }
    edges { from, to, type, confidence }
  }
}
```

### Backend Properties Achieved

| Property | How |
|----------|-----|
| Channel-agnostic | API is the only interface |
| Extensible schema | proposeSchemaType mutation |
| Validation as operations | validateEdge mutation |
| Consent-gated | Middleware on every request |
| Composable | traverse/sphere queries |
| Temporal | atTime query parameter |
| Multi-perspective | Natural in graph queries |
| Audit complete | Middleware logs everything |

### Trade-offs

| Aspect | Assessment |
|--------|------------|
| Schema evolution | ⭐⭐⭐⭐ Via mutation |
| Temporal queries | ⭐⭐⭐ Depends on storage backend |
| Multi-client | ⭐⭐⭐⭐⭐ Any client, equal access |
| Real-time | ⭐⭐⭐⭐ Subscriptions |
| Complexity | ⭐⭐⭐ Clear API, more services |
| Time to implement | ⭐⭐⭐ API design upfront, then straightforward |

---

## Architecture E: Hybrid Event-Sourced API

### Core Idea
Combines B (event-sourced) with D (API-first). Events are internal truth; API is external interface.

```
┌─────────────────────────────────────────────────────────────────┐
│                    CCRM Backend                                 │
│                                                                 │
│  ┌───────────────────────────────────────────────────────────┐ │
│  │  GraphQL API Layer                                        │ │
│  │  (queries read projections, mutations emit events)        │ │
│  └───────────────────────────────────────────────────────────┘ │
│                              │                                  │
│              ┌───────────────┴───────────────┐                 │
│              ▼                               ▼                 │
│  ┌─────────────────┐               ┌─────────────────┐        │
│  │  Query Path     │               │  Mutation Path  │        │
│  │  Read from      │               │  Emit event     │        │
│  │  projections    │               │  to store       │        │
│  └─────────────────┘               └─────────────────┘        │
│              │                               │                 │
│              ▼                               ▼                 │
│  ┌─────────────────────────────────────────────────────────┐  │
│  │                   Event Store                            │  │
│  │  (append-only, immutable, source of truth)              │  │
│  └─────────────────────────────────────────────────────────┘  │
│                              │                                 │
│              ┌───────────────┼───────────────┐                │
│              ▼               ▼               ▼                │
│  ┌───────────────┐  ┌───────────────┐  ┌───────────────┐     │
│  │  CurrentGraph │  │  ConsentState │  │  SchemaState  │     │
│  │  Projection   │  │  Projection   │  │  Projection   │     │
│  └───────────────┘  └───────────────┘  └───────────────┘     │
│                                                                │
│  ┌───────────────────────────────────────────────────────────┐│
│  │  Temporal Query Handler                                   ││
│  │  - Replay events to timestamp                             ││
│  │  - Build ad-hoc projection                                ││
│  │  - Cache for repeated queries                             ││
│  └───────────────────────────────────────────────────────────┘│
└─────────────────────────────────────────────────────────────────┘
```

### Backend Properties Achieved

All properties from B and D combined:
- Full audit trail (events)
- Schema evolution as events
- Temporal queries (replay)
- Clean API for any client
- Subscriptions from event stream
- Consent as projection for fast checks

### Trade-offs

| Aspect | Assessment |
|--------|------------|
| Schema evolution | ⭐⭐⭐⭐⭐ Events + API |
| Temporal queries | ⭐⭐⭐⭐⭐ Replay |
| Multi-client | ⭐⭐⭐⭐⭐ API |
| Audit | ⭐⭐⭐⭐⭐ Events |
| Complexity | ⭐⭐ Event sourcing + API design |
| Time to implement | ⭐⭐⭐ More upfront, clean result |

---

## Comparison Matrix

| Property | A: Single+Log | B: Event-Sourced | C: Federated | D: API Service | E: Hybrid |
|----------|---------------|------------------|--------------|----------------|-----------|
| Channel-agnostic | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ |
| Schema evolution | ⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ |
| Validation ops | ⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ |
| Consent-gated | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ |
| Composable | ⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ |
| Temporal | ⭐⭐⭐ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐ | ⭐⭐⭐ | ⭐⭐⭐⭐⭐ |
| Multi-perspective | ⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ |
| Audit complete | ⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐ | ⭐⭐⭐⭐⭐ |
| Data sovereignty | ⭐⭐ | ⭐⭐⭐ | ⭐⭐⭐⭐⭐ | ⭐⭐ | ⭐⭐⭐ |
| Offline capable | ⭐ | ⭐⭐ | ⭐⭐⭐⭐⭐ | ⭐ | ⭐⭐ |
| Time to build | ⭐⭐⭐⭐ | ⭐⭐⭐ | ⭐ | ⭐⭐⭐ | ⭐⭐⭐ |

---

## Technology Options

### Graph Storage
| Tech | Best For | Notes |
|------|----------|-------|
| Neo4j | D, E | Mature, Cypher, native graph |
| TypeDB | A, B, E | Conceptual modeling, strong types |
| PostgreSQL + AGE | A | Familiar, graph extension |
| Dgraph | D | GraphQL-native |
| EdgeDB | A, D | Graph-relational hybrid |

### Event Store
| Tech | Best For | Notes |
|------|----------|-------|
| EventStoreDB | B, E | Purpose-built, projections |
| PostgreSQL | A, B, E | Append-only table, simple |
| Kafka | E (at scale) | If event throughput matters |

### Sync (for C)
| Tech | Notes |
|------|-------|
| Automerge | CRDT, good for structured data |
| Yjs | CRDT, good for documents |
| PowerSync | Postgres ↔ SQLite |
| ElectricSQL | Active development |

---

## Recommendation

**For MVP: E (Hybrid Event-Sourced API)**

Rationale:
1. **Events give us audit + temporal for free** - Critical for CCRM introspection
2. **API-first means any channel works** - Web, SMS, Telegram, conversation, BYOAI
3. **Schema evolution is events** - New types emerge naturally
4. **Can evolve toward C later** - Event streams can feed federated sync

**Concrete implementation:**
- PostgreSQL for event store (append-only table)
- PostgreSQL + AGE or TypeDB for graph projection
- GraphQL API layer (Pothos or similar)
- Subscription support via event stream

**What we defer:**
- Federated/local-first (Phase 3+)
- Complex sync (understand usage first)
- Multiple projections (build as needed)

---

## Open Questions

1. **TypeDB vs PostgreSQL+AGE?** TypeDB has better conceptual modeling; AGE is simpler ops.

2. **GraphQL vs REST?** GraphQL natural for graphs; REST simpler.

3. **How aggressive on temporal queries?** Build replay from start, or add when needed?

4. **Event schema versioning?** How do we evolve event shapes over time?

---

> **Core Planning Documents:** [Values](../../VALUES.md) ← [Implementation](../../IMPLEMENTATION.md) ← [Plan](../../planning/PROJECT_PLAN.md) ← [Cost](../../COST.md)
