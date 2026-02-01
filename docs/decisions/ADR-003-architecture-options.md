# ADR-003: Architecture Options

## Status
Proposed (choose one)

## Context

We need to build the MVP for:
1. **Collecting feedback** on concepts, designs, and prototypes
2. **Collaboration** on documents, decisions, and tasks
3. **Participation in discussions/meetings** (async and sync)
4. **Building this tool itself** (recursive dogfooding)
5. **Immediate Aristoi projects** (IDD & AI study, IEP Navigator design)

For users ranging from Clay Shirky to a smart young adult with Down syndrome.

---

## The CCRM Backend: Not a Database, a Living Knowledge Graph

Before the architectures: the CCRM is not just storage. It's an **extensible, composable knowledge graph** that gets **continually updated and validated through human-in-the-loop feedback**.

### What This Means

```
┌─────────────────────────────────────────────────────────────────────┐
│                    CCRM Knowledge Graph                             │
│                                                                     │
│   ┌─────────┐    references    ┌─────────┐                         │
│   │Decision │◄────────────────►│ Context │                         │
│   │  Node   │                  │  Node   │                         │
│   └────┬────┘                  └────┬────┘                         │
│        │                            │                               │
│        │ supports                   │ informs                       │
│        ▼                            ▼                               │
│   ┌─────────┐    contradicts   ┌─────────┐                         │
│   │Perspect.│◄────────────────►│Perspect.│                         │
│   │  Node   │                  │  Node   │                         │
│   └────┬────┘                  └─────────┘                         │
│        │                                                            │
│        │ implies                                                    │
│        ▼                                                            │
│   ┌─────────┐                                                       │
│   │  Task   │                                                       │
│   │  Node   │                                                       │
│   └─────────┘                                                       │
│                                                                     │
│   Edge types: references, supports, contradicts, implies,           │
│               supersedes, clarifies, extends, concerns...           │
│                                                                     │
│   NEW EDGE TYPES EMERGE FROM USE                                    │
└─────────────────────────────────────────────────────────────────────┘
```

### Core Properties

**1. Extensible Schema**
Node types and edge types aren't fixed. If users start saying "this reminds me of..." we get a `reminds_of` edge type. The graph grows its vocabulary from actual usage patterns.

**2. Composable Across Boundaries**
Sphere A's CCRM can reference Sphere B's. Project discussions can link to organizational decisions. Personal notes can connect to shared artifacts (with consent). The graph has boundaries but also bridges.

**3. Human-in-the-Loop Validation**
```
┌─────────────────────────────────────────────────────────────────┐
│                    Validation Feedback Loop                     │
│                                                                 │
│  ┌──────────┐    system suggests    ┌──────────────────────┐  │
│  │  Input   │ ───────────────────► │  "This seems related  │  │
│  │          │                       │   to Decision X.      │  │
│  └──────────┘                       │   Accurate?"          │  │
│                                     └──────────┬───────────┘  │
│                                                │              │
│                    ┌───────────────────────────┼──────────┐   │
│                    ▼                           ▼          ▼   │
│              ┌──────────┐              ┌──────────┐ ┌───────┐ │
│              │   Yes    │              │    No    │ │ Kinda │ │
│              │ (confirm)│              │ (reject) │ │(nuance│ │
│              └────┬─────┘              └────┬─────┘ └───┬───┘ │
│                   │                         │           │     │
│                   ▼                         ▼           ▼     │
│            Confidence ↑              Edge removed   New edge  │
│            on this edge              or weakened    type?     │
└─────────────────────────────────────────────────────────────────┘
```

Every connection can be:
- **Confirmed** (increases confidence)
- **Rejected** (removes or weakens)
- **Nuanced** ("not quite, more like...")
- **Extended** ("yes, and also...")

**4. Continuous Refinement**
The graph isn't append-only. It evolves:
- Nodes get richer as context accumulates
- Edges strengthen or weaken with validation
- Stale connections surface for review
- Contradictions become visible, not hidden

**5. Multi-Perspective by Design**
The same artifact can have multiple perspective nodes pointing to it. Disagreement is structure, not noise. "Alice supports this decision" and "Bob has concerns about this decision" both exist in the graph—neither overwrites the other.

### Storage Options for Knowledge Graphs

| Option | Pros | Cons | Fit |
|--------|------|------|-----|
| **Neo4j** | Native graph, mature, Cypher query language | Heavy, commercial licensing for features | High |
| **PostgreSQL + Apache AGE** | Graph extension on familiar base | Less mature, some limitations | Medium |
| **TypeDB** | Conceptual modeling, strong typing | Newer, smaller community | High |
| **Dgraph** | Distributed, GraphQL-native | Complexity, less flexible schema | Medium |
| **EdgeDB** | Graph-relational hybrid, good typing | Newer, smaller ecosystem | Medium |
| **Custom on PostgreSQL** | Full control, familiar tools | More to build, graph queries harder | Medium |

### The Feedback Loop Engine

Central to all architectures is a **Feedback Loop Engine**:

```
┌─────────────────────────────────────────────────────────────────┐
│                   Feedback Loop Engine                          │
│                                                                 │
│  ┌────────────────────────────────────────────────────────┐    │
│  │  Suggestion Generator                                   │    │
│  │  - "This might relate to X"                            │    │
│  │  - "Summary: [generated]. Accurate?"                   │    │
│  │  - "Similar to what Y said in [context]"               │    │
│  └────────────────────────────────────────────────────────┘    │
│                              │                                  │
│                              ▼                                  │
│  ┌────────────────────────────────────────────────────────┐    │
│  │  Validation Collector                                   │    │
│  │  - Inline: thumbs up/down on suggestions               │    │
│  │  - Periodic: "review your recent contributions"        │    │
│  │  - Social: "3 others confirmed this connection"        │    │
│  └────────────────────────────────────────────────────────┘    │
│                              │                                  │
│                              ▼                                  │
│  ┌────────────────────────────────────────────────────────┐    │
│  │  Graph Updater                                          │    │
│  │  - Adjust edge weights                                 │    │
│  │  - Add/remove edges                                    │    │
│  │  - Introduce new node/edge types                       │    │
│  │  - Surface contradictions                              │    │
│  └────────────────────────────────────────────────────────┘    │
│                              │                                  │
│                              ▼                                  │
│  ┌────────────────────────────────────────────────────────┐    │
│  │  Learning (Optional, Careful)                          │    │
│  │  - Improve suggestions based on validation patterns    │    │
│  │  - User-specific: learns YOUR patterns                 │    │
│  │  - NEVER: learns to manipulate or assume               │    │
│  └────────────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────────┘
```

---

Five architectures follow, each with different approaches to implementing this graph-based CCRM with feedback loops.

---

## Architecture A: Integrated Graph Monolith

### Description
Single SvelteKit application with embedded knowledge graph. Graph lives in PostgreSQL with Apache AGE extension (or TypeDB). Feedback loops run server-side. Simple to deploy, graph semantics from day one.

```
┌─────────────────────────────────────────────────────────────────┐
│                     SvelteKit Application                       │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  Experience Layer                                        │  │
│  │  Pages with inline validation prompts                    │  │
│  │  "Is this connection right?" → click → graph updates     │  │
│  └──────────────────────────────────────────────────────────┘  │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  Feedback Loop Engine                                    │  │
│  │  Suggestion generator, validation collector              │  │
│  │  Edge confidence updates                                 │  │
│  └──────────────────────────────────────────────────────────┘  │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  CCRM Graph Service                                      │  │
│  │  Node/edge CRUD, traversal queries, composition          │  │
│  │  Schema evolution (new types from usage)                 │  │
│  └──────────────────────────────────────────────────────────┘  │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  Graph Storage Layer                                     │  │
│  └──────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────┘
                              │
              ┌───────────────┴───────────────┐
              ▼                               ▼
    ┌─────────────────┐             ┌─────────────────┐
    │ PostgreSQL +    │     OR      │    TypeDB       │
    │ Apache AGE      │             │                 │
    └─────────────────┘             └─────────────────┘
```

### Feedback Loop Integration
```
User submits contribution
         │
         ▼
System: "This seems related to [Decision X]. Accurate?"
         │
    ┌────┴────┐
    ▼         ▼
  [Yes]     [No, it's about Y]
    │              │
    ▼              ▼
Edge created   Edge to Y created
with high      with high confidence
confidence     + "correction" learned
```

### For the Use Cases

| Use Case | How It Works |
|----------|--------------|
| Feedback | Input → graph node → suggested connections → validate → graph updates |
| Collaboration | Shared graph, edges represent relationships between contributions |
| Discussions | Thread = subgraph. Perspectives = nodes with edges to topic |
| Diverse users | Complexity aperture traverses different graph depths |
| Dogfooding | Tool's own evolution is a subgraph we can query |

### Trade-offs

| Aspect | Rating | Notes |
|--------|--------|-------|
| Time to MVP | ⭐⭐⭐⭐ | Slightly more than flat DB, but not much |
| Graph sophistication | ⭐⭐⭐ | Good enough. AGE/TypeDB handle core needs |
| Feedback loops | ⭐⭐⭐⭐ | Inline in UI, immediate graph updates |
| Composability | ⭐⭐⭐ | Cross-sphere references work, but single instance |
| Extensibility | ⭐⭐⭐⭐ | New node/edge types easy to add |
| Simplicity | ⭐⭐⭐⭐ | One deploy, one graph, one mental model |

### Verdict
**Best for: Getting graph semantics and feedback loops working quickly in a single deployable unit.**

---

## Architecture B: Graph API with Multi-Channel Frontends

### Description
Dedicated graph API service (GraphQL natural fit for graph backend). Multiple frontends consume the same graph. Feedback loops happen through API—any channel can validate.

```
┌───────────────┐  ┌───────────────┐  ┌───────────────┐  ┌───────────────┐
│  Web Client   │  │ Telegram Bot  │  │  SMS Gateway  │  │  Voice/Alexa  │
│  (SvelteKit)  │  │               │  │               │  │               │
└───────┬───────┘  └───────┬───────┘  └───────┬───────┘  └───────┬───────┘
        │                  │                  │                  │
        └──────────────────┴──────────────────┴──────────────────┘
                                    │
                              GraphQL API
                                    │
         ┌──────────────────────────┴──────────────────────────┐
         │                  Graph API Service                   │
         │  ┌────────────────────────────────────────────────┐ │
         │  │  Validation Endpoints                          │ │
         │  │  mutation confirmEdge(id, feedback)            │ │
         │  │  mutation suggestConnection(from, to, type)    │ │
         │  └────────────────────────────────────────────────┘ │
         │  ┌────────────────────────────────────────────────┐ │
         │  │  Graph Query Engine                            │ │
         │  │  Traversals, subgraph extraction, composition  │ │
         │  │  Aperture-based depth limiting                 │ │
         │  └────────────────────────────────────────────────┘ │
         │  ┌────────────────────────────────────────────────┐ │
         │  │  Feedback Loop Engine                          │ │
         │  │  Runs async, surfaces suggestions to clients   │ │
         │  └────────────────────────────────────────────────┘ │
         └─────────────────────────────────────────────────────┘
                                    │
                    ┌───────────────┴───────────────┐
                    ▼                               ▼
          ┌─────────────────┐             ┌─────────────────┐
          │     Neo4j       │     OR      │    Dgraph       │
          │  (native graph) │             │  (GraphQL-native│
          └─────────────────┘             └─────────────────┘
```

### Multi-Channel Validation Example
```
Web UI shows: "This relates to Decision X. [✓] [✗] [It's complicated]"

Same validation via SMS:
  System: "Your note about timeline - related to Project Alpha decision? Reply Y/N/?"
  User: "Y"
  System: "Got it. Connection confirmed."

Same validation via Telegram:
  Bot: "🔗 Connection suggested: [Your note] ↔ [Project Alpha decision]"
       [Confirm] [Reject] [Tell me more]
  User taps: [Confirm]
  Bot: "✓ Linked!"
```

### For the Use Cases

| Use Case | How It Works |
|----------|--------------|
| Feedback | Any channel → graph node → suggestions pushed to preferred channel |
| Collaboration | Graph is the collaboration. Clients are views into it |
| Discussions | Query subgraph, render per channel (full thread on web, summary on SMS) |
| Diverse users | Pick your channel. Graph is the same, interface adapts |
| Dogfooding | CLI for devs, Telegram for quick feedback, web for deep work |

### Trade-offs

| Aspect | Rating | Notes |
|--------|--------|-------|
| Time to MVP | ⭐⭐⭐ | More infrastructure, but clear contracts |
| Graph sophistication | ⭐⭐⭐⭐⭐ | Native graph DB, full power |
| Feedback loops | ⭐⭐⭐⭐⭐ | Any channel can validate |
| Composability | ⭐⭐⭐⭐ | API naturally supports cross-sphere queries |
| Multi-channel | ⭐⭐⭐⭐⭐ | This is what it's designed for |
| Complexity | ⭐⭐ | More services to operate |

### Verdict
**Best for: Multi-channel from day one. Graph API is the source of truth, channels are equal citizens.**

---

## Architecture C: Federated Personal Graphs

### Description
Each user has their own graph. Graphs sync selectively based on consent. The shared CCRM emerges from the composition of personal graphs. True data sovereignty: your graph is yours.

```
┌─────────────────────────────────────────────────────────────────┐
│                      Alice's Device                             │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  Local Graph (personal nodes, private edges)             │  │
│  │  + Cached shared subgraphs from spheres she's in         │  │
│  └──────────────────────────────────────────────────────────┘  │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  Local Feedback Engine                                   │  │
│  │  Validates connections in her graph                      │  │
│  │  Queues validations of shared graph for sync             │  │
│  └──────────────────────────────────────────────────────────┘  │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  Graph Sync Engine                                       │  │
│  │  CRDTs for conflict-free merging                         │  │
│  │  Consent gates what syncs                                │  │
│  └──────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────┘
         │                                           │
         │ (syncs consented                          │
         │  nodes/edges)                             │
         ▼                                           ▼
┌─────────────────────────────────────────────────────────────────┐
│                    Shared Graph Server                          │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  Composed Graph (union of consented personal graphs)     │  │
│  │  Sphere boundaries maintained                            │  │
│  │  Cross-sphere bridges where permitted                    │  │
│  └──────────────────────────────────────────────────────────┘  │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  Aggregate Feedback Engine                               │  │
│  │  "3 people confirmed this connection"                    │  │
│  │  Surfaces contradictions for resolution                  │  │
│  └──────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────┘
         │
         ▼
┌─────────────────┐
│   Neo4j/TypeDB  │
│  (shared graph) │
└─────────────────┘
```

### The Composition Model
```
Alice's graph:                    Bob's graph:
┌─────────────────┐               ┌─────────────────┐
│ [My concern] ───┼── relates ───►│ [Decision X]    │
│                 │   (shared)    │        │        │
│ [Private note]  │               │        │        │
│ (not synced)    │               │        ▼        │
└─────────────────┘               │ [Bob's support] │
                                  └─────────────────┘

Shared graph sees:
┌───────────────────────────────────────────────────┐
│  [Decision X]                                     │
│       │                                           │
│       ├── concern ── [Alice's concern]           │
│       │                                           │
│       └── support ── [Bob's support]             │
│                                                   │
│  (Alice's private note is NOT in shared graph)   │
└───────────────────────────────────────────────────┘
```

### For the Use Cases

| Use Case | How It Works |
|----------|--------------|
| Feedback | Create in your graph → choose to share → syncs → others see |
| Collaboration | Graphs compose. You see your view + shared view |
| Discussions | Discussion = subgraph spanning multiple personal graphs |
| Diverse users | Your device, your pace. Sync when ready |
| Dogfooding | We each have our own graphs about the tool |

### Trade-offs

| Aspect | Rating | Notes |
|--------|--------|-------|
| Time to MVP | ⭐⭐ | Graph sync is hard. CRDT graphs are harder |
| Graph sophistication | ⭐⭐⭐⭐⭐ | True distributed knowledge graph |
| Feedback loops | ⭐⭐⭐⭐ | Local + aggregate validation |
| Composability | ⭐⭐⭐⭐⭐ | This IS composition |
| Data sovereignty | ⭐⭐⭐⭐⭐ | Your graph never leaves without consent |
| Offline | ⭐⭐⭐⭐⭐ | Full graph operations offline |
| Complexity | ⭐ | Significant engineering challenge |

### Verdict
**Best for: Maximum data sovereignty and true graph composition. Hardest to build.**

---

## Architecture D: Event-Sourced Knowledge Graph

### Description
The graph is derived from an event log. Every node creation, edge creation, validation, and update is an event. Current graph state = replay of all events. Can reconstruct graph at any point in time. Feedback events are first-class.

```
┌─────────────────────────────────────────────────────────────────┐
│                     Experience Layer                            │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                     Event Store                                 │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  Event Log (append-only, immutable)                      │  │
│  │                                                          │  │
│  │  NodeCreated { id, type, content, author, timestamp }    │  │
│  │  EdgeCreated { from, to, type, confidence, author }      │  │
│  │  EdgeValidated { id, feedback: confirm|reject|nuance }   │  │
│  │  EdgeConfidenceUpdated { id, delta, reason }             │  │
│  │  NodeTypeProposed { name, schema, proposer }             │  │
│  │  NodeTypeAccepted { name, validations: [...] }           │  │
│  │  EdgeTypeEmergent { name, from_usage: [...] }            │  │
│  │  ConsentChanged { user, scope, decision }                │  │
│  │  ...                                                     │  │
│  └──────────────────────────────────────────────────────────┘  │
│                              │                                  │
│                              ▼                                  │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  Graph Projections (derived, rebuildable)                │  │
│  │                                                          │  │
│  │  CurrentGraph: replay all events → current state         │  │
│  │  HistoricalGraph(t): replay until timestamp t            │  │
│  │  UserGraph(id): filter to user's consented data          │  │
│  │  SphereGraph(id): filter to sphere boundary              │  │
│  │  ConfidentGraph(threshold): edges above confidence       │  │
│  │  DisputedGraph: edges with contradictory validations     │  │
│  └──────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────┘
                              │
              ┌───────────────┴───────────────┐
              ▼                               ▼
    ┌─────────────────┐             ┌─────────────────┐
    │ Graph DB        │             │ EventStoreDB    │
    │ (projections)   │             │ (event log)     │
    └─────────────────┘             └─────────────────┘
```

### Feedback as Events
```
Timeline:
  t1: EdgeCreated { from: "concern-123", to: "decision-456", type: "relates_to", confidence: 0.5 }
  t2: EdgeValidated { id: "edge-789", feedback: "confirm", by: "alice" }
  t3: EdgeConfidenceUpdated { id: "edge-789", confidence: 0.7, reason: "user_confirmation" }
  t4: EdgeValidated { id: "edge-789", feedback: "confirm", by: "bob" }
  t5: EdgeConfidenceUpdated { id: "edge-789", confidence: 0.85, reason: "multiple_confirmations" }
  t6: EdgeValidated { id: "edge-789", feedback: "nuance", by: "carol", note: "more 'caused_by' than 'relates_to'" }
  t7: EdgeTypeProposed { from: "edge-789", new_type: "caused_by" }

Query at t3: edge has confidence 0.7
Query at t6: edge has confidence 0.85 but also a nuance suggestion
Full history: visible, auditable, replayable
```

### Schema Evolution as Events
```
t100: NodeTypeProposed { name: "retrospective", schema: {...}, proposer: "alice" }
t101: NodeTypeValidated { name: "retrospective", feedback: "useful", by: "bob" }
t102: NodeTypeValidated { name: "retrospective", feedback: "useful", by: "carol" }
t103: NodeTypeAccepted { name: "retrospective", threshold_met: true }

Now "retrospective" is a valid node type in the schema.
The schema grew from usage.
```

### For the Use Cases

| Use Case | How It Works |
|----------|--------------|
| Feedback | Every validation is an event. Graph evolves from feedback history |
| Collaboration | Event stream IS the collaboration record |
| Discussions | Replay discussion evolution. See how understanding grew |
| Diverse users | Same events, different projections (ConfidentGraph for simple view) |
| Dogfooding | Full archaeology of how the tool's own graph evolved |

### Trade-offs

| Aspect | Rating | Notes |
|--------|--------|-------|
| Time to MVP | ⭐⭐⭐ | Event sourcing is well-understood pattern |
| Graph sophistication | ⭐⭐⭐⭐⭐ | Full history + current state |
| Feedback loops | ⭐⭐⭐⭐⭐ | Feedback events are first-class citizens |
| Composability | ⭐⭐⭐⭐ | Compose event streams across spheres |
| Schema evolution | ⭐⭐⭐⭐⭐ | New types emerge from events |
| Audit trail | ⭐⭐⭐⭐⭐ | Complete by design |
| Time travel | ⭐⭐⭐⭐⭐ | Reconstruct any point in time |
| Complexity | ⭐⭐ | Event sourcing has learning curve |

### Verdict
**Best for: Full auditability, schema evolution from usage, and understanding how consensus emerged over time.**

---

## Architecture E: Conversational Graph Builder

### Description
Conversation IS the interface to the knowledge graph. Every exchange builds, queries, or validates the graph. The graph grows through dialogue. Validation is natural: "Did I get that right?" is how humans already work.

```
┌───────────────┐ ┌───────────────┐ ┌───────────────┐ ┌───────────────┐
│     Web       │ │   Telegram    │ │     SMS       │ │    Voice      │
│   (chat UI)   │ │               │ │               │ │   (future)    │
└───────┬───────┘ └───────┬───────┘ └───────┬───────┘ └───────┬───────┘
        │                 │                 │                 │
        └─────────────────┴─────────────────┴─────────────────┘
                                  │
                                  ▼
         ┌────────────────────────────────────────────────────┐
         │              Conversation Engine                   │
         │  ┌──────────────────────────────────────────────┐ │
         │  │  Intent Parser                               │ │
         │  │  "I'm worried about X" → concern node        │ │
         │  │  "That's related to Y" → edge suggestion     │ │
         │  │  "What's happening with Z?" → graph query    │ │
         │  │  "Yes/No/Kinda" → validation feedback        │ │
         │  └──────────────────────────────────────────────┘ │
         │  ┌──────────────────────────────────────────────┐ │
         │  │  Graph Dialogue Manager                      │ │
         │  │  Tracks: what we're building/querying        │ │
         │  │  Suggests: "Should this connect to X?"       │ │
         │  │  Confirms: "So you're saying [summary]?"     │ │
         │  └──────────────────────────────────────────────┘ │
         │  ┌──────────────────────────────────────────────┐ │
         │  │  Natural Validation Loop                     │ │
         │  │  Conversation naturally validates:           │ │
         │  │  "Did I understand correctly?" = validation  │ │
         │  │  "Not quite, more like..." = correction      │ │
         │  │  "Yes, and also..." = extension              │ │
         │  └──────────────────────────────────────────────┘ │
         └────────────────────────────────────────────────────┘
                                  │
                                  ▼
         ┌────────────────────────────────────────────────────┐
         │              Knowledge Graph                       │
         │  Nodes and edges created through conversation      │
         │  Validated through conversation                    │
         │  Queried through conversation                      │
         └────────────────────────────────────────────────────┘
                                  │
                        ┌─────────────────┐
                        │   Neo4j/TypeDB  │
                        └─────────────────┘
```

### Conversation as Graph Building
```
User: "I'm concerned about the timeline for Project Alpha"

System thinking:
  - New node: { type: "concern", content: "timeline concern", author: user }
  - Possible edge: concern → Project Alpha
  - Possible edge type: "concerns" or "about"

System: "Got it - you have a timeline concern about Project Alpha.
        Should I link this to the delivery milestone discussion
        that happened last week?"

User: "Yes, exactly"

System:
  - Creates edge: concern → "delivery milestone discussion" (type: relates_to)
  - Confidence: high (explicit confirmation)

System: "Connected. Anyone else looking at Project Alpha will see
        your timeline concern. Want to add more detail, or is that good?"

User: "That's good for now"

System: "Done! I'll let you know if others respond to your concern."
```

### Validation Through Natural Dialogue
```
System: "Quick check - last week you said the budget was approved.
        Maria just noted it's still pending review.
        Want to clarify?"

User: "Oh, I meant the initial budget. The revised one is pending."

System: "Ah - so there are two budget nodes here:
        - Initial budget: approved ✓
        - Revised budget: pending review
        I'll update the graph. Sound right?"

User: "Yes"

System: "Updated. Thanks for clarifying!"

Graph now has:
  - budget_initial → status: approved
  - budget_revised → status: pending_review
  - budget_revised → supersedes → budget_initial
```

### For the Use Cases

| Use Case | How It Works |
|----------|--------------|
| Feedback | Conversation IS feedback. "What do you think?" → node created |
| Collaboration | Multi-party conversation builds shared subgraph |
| Discussions | Discussion IS the graph being built in real-time |
| Diverse users | Conversation is the most accessible interface |
| Dogfooding | "Hey, I found something weird" → issue node, linked to context |

### Trade-offs

| Aspect | Rating | Notes |
|--------|--------|-------|
| Time to MVP | ⭐⭐⭐ | NLU is hard but can start simple |
| Graph sophistication | ⭐⭐⭐⭐ | Graph grows organically from conversation |
| Feedback loops | ⭐⭐⭐⭐⭐ | Validation IS conversation |
| Composability | ⭐⭐⭐ | Conversations can span spheres |
| Accessibility | ⭐⭐⭐⭐⭐ | Most natural interface possible |
| BYOAI | ⭐⭐⭐⭐⭐ | Users can bring their own conversation AI |
| Risk | ⭐⭐ | Conversation design is its own discipline |

### Verdict
**Best for: Lowest barrier to participation. Graph emerges from natural dialogue. Risk: NLU quality determines everything.**

---

## Comparison Matrix

| Aspect | A: Integrated | B: Graph API | C: Federated | D: Event-Sourced | E: Conversational |
|--------|---------------|--------------|--------------|------------------|-------------------|
| Time to MVP | ⭐⭐⭐⭐ | ⭐⭐⭐ | ⭐⭐ | ⭐⭐⭐ | ⭐⭐⭐ |
| Graph sophistication | ⭐⭐⭐ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐ |
| Feedback loops | ⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ |
| Multi-channel | ⭐⭐ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐ | ⭐⭐⭐ | ⭐⭐⭐⭐⭐ |
| Data sovereignty | ⭐⭐ | ⭐⭐ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐ |
| Schema evolution | ⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐ |
| Composability | ⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐ |
| Audit trail | ⭐⭐⭐ | ⭐⭐⭐ | ⭐⭐⭐ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐ |
| Accessibility | ⭐⭐⭐ | ⭐⭐⭐ | ⭐⭐⭐ | ⭐⭐⭐ | ⭐⭐⭐⭐⭐ |
| Complexity to build | ⭐⭐⭐⭐ | ⭐⭐⭐ | ⭐ | ⭐⭐ | ⭐⭐⭐ |

---

## Hybrid Possibilities

These architectures compose. Realistic combinations:

### A + D: Integrated Graph with Event-Sourced Storage
Single app, but graph state derived from event log. Best of both: simple deployment, full history.

```
SvelteKit App
     │
     ▼
Event Log (append-only)
     │
     ▼
Graph Projection (current state, rebuildable)
```

### B + E: Graph API with Conversational Gateway
Graph API is the truth. Conversation engine is one client (the most accessible one).

```
Telegram ─┐                    ┌─ Web UI
SMS ──────┼─► Conversation ────┼─► Graph API ──► Neo4j
Voice ────┘      Engine        └─ CLI
```

### D + C: Event-Sourced Federated Graphs
Each user has local event log. Logs sync (with consent) to build shared graph. Full history locally and shared.

### A → B → C: Evolution Path
1. Start with A (integrated, simple)
2. Extract API when multi-channel needed (B)
3. Add local-first when we understand sync needs (C)

---

## Recommendation

**No single answer. Depends on priorities.**

### If "ship fast and iterate" is priority:
**A (Integrated) + event-sourced storage pattern from D**

- Single SvelteKit app
- PostgreSQL + Apache AGE for graph
- Store all changes as events (even if projection is simple)
- Inline validation in UI
- Can evolve to B or C later

### If "multi-channel from day one" is priority:
**B (Graph API) with Telegram as second channel**

- Graph API service (GraphQL)
- Neo4j or Dgraph for native graph
- Web + Telegram bot from start
- Validation works across channels

### If "conversation is the interface" is priority:
**E (Conversational) backed by D (Event-Sourced)**

- Conversation engine as primary
- Every exchange is an event
- Graph emerges from dialogue
- Web UI is just a view into the conversation graph

### If "data sovereignty is non-negotiable" is priority:
**C (Federated) with longer timeline**

- Accept longer build time
- Local graphs with selective sync
- Build the hard thing right

---

## Open Questions for Decision

1. **What's the first non-web channel?** Telegram? SMS? This determines B vs A.

2. **How important is "graph at any point in time"?** Critical = D. Nice-to-have = can add later.

3. **Will users actually validate connections?** If friction is enemy, E's natural validation may be essential.

4. **Is offline real?** If users have poor connectivity, C is required, not optional.

5. **What's the team's graph experience?** Neo4j familiar = B or E. Learning curve acceptable = try TypeDB.

6. **How fast does schema need to evolve?** Rapid emergence = D (events). Stable-ish = A or B.

---

## Appendix: Technology Options by Architecture

### Graph Databases
| DB | Best For | Notes |
|----|----------|-------|
| Neo4j | B, E | Mature, Cypher, good tooling |
| TypeDB | A, D | Conceptual modeling, strong typing |
| Dgraph | B | GraphQL-native, distributed |
| PostgreSQL + AGE | A | Familiar base, good enough for MVP |
| EdgeDB | A, B | Hybrid, good DX |

### Event Stores
| Store | Best For | Notes |
|-------|----------|-------|
| EventStoreDB | D | Purpose-built, projections |
| PostgreSQL | A, D | Append-only table, simple |
| Kafka | B | If scale matters |

### Sync Engines (for C)
| Engine | Notes |
|--------|-------|
| PowerSync | Postgres ↔ SQLite |
| ElectricSQL | Active development |
| Automerge | CRDT-based, flexible |
| Yjs | CRDT, good for docs |

### Conversation Engines (for E)
| Approach | Notes |
|----------|-------|
| Rasa | Open source NLU |
| Custom + LLM | More flexible, BYOAI-ready |
| Botpress | Visual builder |
