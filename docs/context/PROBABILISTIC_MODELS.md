# Probabilistic Graphical Models

## Core Capability

Composable and combinable probability distributions are a core capability across Aristoi projects, not an add-on feature. The CCRM knowledge graph is also a probabilistic graph.

---

## Why This Matters

### Beyond Binary Truth

The CCRM doesn't just store "this edge exists" - it stores:
- How confident are we in this edge?
- What's the distribution of beliefs about this relationship?
- How do multiple perspectives combine?
- How should new evidence update our beliefs?

### Composable Across Projects

| Project | Probabilistic Use |
|---------|-------------------|
| **Board Collaboration** | Aggregating perspectives, decision confidence |
| **IEP Navigator** | Predicting student needs, intervention effectiveness |
| **Ambient Assistive** | Activity recognition, context inference, uncertainty in sensors |
| **CCRM Core** | Edge confidence, perspective aggregation, schema emergence |

---

## Graphical Model Primitives

### What We Need

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                    PROBABILISTIC GRAPHICAL MODEL LAYER                      │
│                                                                             │
│  Factor Graphs / Bayesian Networks                                         │
│  ├── Nodes: Random variables (observations, latent states, parameters)    │
│  ├── Edges: Probabilistic dependencies                                     │
│  └── Factors: Local probability functions                                  │
│                                                                             │
│  Operations:                                                                │
│  ├── Inference: Given evidence, compute posterior beliefs                  │
│  ├── Learning: Given data, update model parameters                         │
│  ├── Composition: Combine sub-models into larger models                    │
│  └── Marginalization: Integrate out variables to get simpler view         │
│                                                                             │
│  Representations:                                                           │
│  ├── Discrete distributions (categorical, multinomial)                     │
│  ├── Continuous distributions (Gaussian, mixtures)                         │
│  ├── Structured distributions (Dirichlet, Beta for proportions)           │
│  └── Neural density estimators (normalizing flows, VAEs) - future         │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

### CCRM as Probabilistic Graph

```
Standard Knowledge Graph:
  [Decision A] ──relates_to──► [Context B]

Probabilistic Knowledge Graph:
  [Decision A] ──relates_to──► [Context B]
                    │
                    ├── confidence: 0.85 (point estimate)
                    ├── distribution: Beta(17, 3) (full belief)
                    ├── sources: [alice: 0.9, bob: 0.8, carol: 0.7]
                    └── updated: 2026-01-15

Queries become:
  - "How confident are we?" → point estimate or credible interval
  - "What would change our mind?" → information value computation
  - "Who disagrees?" → examine source-level distributions
```

### Perspective Aggregation

When multiple people have beliefs about the same thing:

```
Alice: P(edge exists) = 0.9
Bob: P(edge exists) = 0.7
Carol: P(edge exists) = 0.8

Naive aggregation: mean = 0.8

Better aggregation (if we model expertise):
  Alice expertise on this topic: high
  Bob expertise: medium
  Carol expertise: medium

  Weighted: 0.9 * 0.5 + 0.7 * 0.25 + 0.8 * 0.25 = 0.825

Even better (Bayesian combination):
  Prior: Beta(1, 1) (uninformative)
  Alice's belief as evidence → posterior
  Bob's belief → updated posterior
  Carol's belief → final posterior

  This naturally handles:
  - Correlated sources (if alice and bob always agree, don't double-count)
  - Uncertainty in each source's reliability
  - Prior knowledge
```

---

## Composable Distributions

### The Composition Problem

Many Aristoi systems need to combine information from different sources:

```
Example: IEP Navigator predicting student needs

Source 1: Historical performance data → P(needs_support | history)
Source 2: Teacher observations → P(needs_support | teacher)
Source 3: Self-report → P(needs_support | self_report)
Source 4: Environmental factors → P(needs_support | environment)

How do we combine these into P(needs_support | all_evidence)?
```

### Composable Solutions

**1. Factor Graphs**
```
       Teacher ─────┐
                    │
    History ────────┼───► Needs Support ────► Intervention
                    │
  Self-Report ──────┼
                    │
 Environment ───────┘

Factor: P(needs | teacher, history, self_report, env)
Factorizes into: P(needs | teacher) × P(needs | history) × ...
                 with appropriate normalization
```

**2. Hierarchical Models**
```
Population-level: P(θ) - typical student needs distribution
Student-level: P(needs | θ, individual_factors)
Observation: P(data | needs)

Inference: Given data, update beliefs about this student
           while learning about population patterns
```

**3. Modular Probabilistic Programs**
```python
# Composable modules
def teacher_model(observations):
    # Returns distribution over student state

def history_model(records):
    # Returns distribution over student state

def combined_model(teacher_obs, history):
    # Composes the above
    teacher_belief = teacher_model(teacher_obs)
    history_belief = history_model(history)
    return combine(teacher_belief, history_belief)
```

---

## Architecture Integration

### How This Fits the Backend

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         CCRM Backend                                        │
│                                                                             │
│  ┌─────────────────────────────────────────────────────────────────────┐   │
│  │  Knowledge Graph Layer                                               │   │
│  │  (Nodes, Edges, Structure)                                          │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
│                              │                                              │
│                              ▼                                              │
│  ┌─────────────────────────────────────────────────────────────────────┐   │
│  │  Probabilistic Layer                                                 │   │
│  │                                                                      │   │
│  │  ├── Edge confidence distributions                                  │   │
│  │  ├── Perspective aggregation models                                 │   │
│  │  ├── Schema emergence detectors                                     │   │
│  │  └── Inference engine (message passing, variational, MCMC)         │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
│                              │                                              │
│                              ▼                                              │
│  ┌─────────────────────────────────────────────────────────────────────┐   │
│  │  Query Layer                                                         │   │
│  │                                                                      │   │
│  │  ├── Point estimates (for simple queries)                           │   │
│  │  ├── Full posteriors (for decisions)                                │   │
│  │  ├── Credible intervals (for uncertainty communication)            │   │
│  │  └── Counterfactuals (what if X were true?)                        │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

### Storage Representation

Distributions need to be stored efficiently:

```
Edge Record:
{
  from: node_id,
  to: node_id,
  type: "relates_to",

  // Point estimate for quick queries
  confidence: 0.85,

  // Full distribution (sufficient statistics)
  distribution: {
    family: "beta",
    alpha: 17,
    beta: 3
  },

  // Or mixture for complex beliefs
  distribution: {
    family: "mixture",
    components: [
      { weight: 0.7, family: "beta", alpha: 20, beta: 2 },
      { weight: 0.3, family: "beta", alpha: 2, beta: 8 }
    ]
  },

  // Source-level beliefs (for aggregation transparency)
  source_beliefs: [
    { source: "alice", distribution: {...}, timestamp: ... },
    { source: "bob", distribution: {...}, timestamp: ... }
  ]
}
```

---

## Inference Patterns

### Common Operations

**1. Belief Update (Bayesian)**
```
Prior: P(edge) from existing evidence
New evidence: User confirms edge
Posterior: P(edge | confirmation)

Implementation:
  If Beta prior: Beta(α, β) → Beta(α + 1, β) on confirm
  If more complex: Use variational inference or MCMC
```

**2. Aggregation**
```
Multiple sources with beliefs about same edge:
  Source 1: Beta(10, 2)
  Source 2: Beta(5, 3)

Options:
  - Pool: Beta(10+5, 2+3) = Beta(15, 5) [assumes independence]
  - Weighted: Account for source reliability
  - Hierarchical: Model source biases
```

**3. Propagation**
```
If A strongly implies B, and we learn about A:
  P(B | evidence about A) changes

Message passing in factor graph:
  Evidence at A → message to B → updated belief at B
```

**4. Marginalization**
```
Complex query: P(decision_good | many_factors)
Simplified query: P(decision_good) integrating out factors

Useful for:
  - Aperture-based simplification
  - Removing irrelevant details
  - Summary views
```

---

## Technology Options

### Probabilistic Programming

| Library | Language | Strengths | Fit |
|---------|----------|-----------|-----|
| **PyMC** | Python | Mature, good MCMC | Backend inference |
| **NumPyro** | Python | Fast (JAX), flexible | High-performance |
| **Pyro** | Python | Deep learning integration | Neural + probabilistic |
| **Stan** | Stan/R/Python | Gold standard MCMC | Complex models |
| **Edward2** | Python/TF | Variational inference | Scalable |
| **webppl** | JavaScript | Runs in browser | Client-side |
| **Turing.jl** | Julia | Fast, composable | If Julia backend |

### For CCRM Specifically

```
Recommendation:

Backend (complex inference):
  - NumPyro or PyMC for model specification
  - Precompute posteriors, store sufficient statistics
  - Incremental updates when possible

Client (simple queries):
  - Conjugate distributions (Beta, Dirichlet) for exact updates
  - JavaScript implementation for local computation
  - Full posterior stored, point estimates for display

API:
  - Return both point estimates and uncertainty
  - Support queries like "how confident?" and "what would change this?"
```

---

## Privacy Considerations

Probabilistic models and privacy:

```
Risk: Aggregate statistics can leak individual data
  "Average belief about X" might reveal who contributed

Mitigations:
  1. Differential privacy on aggregates
  2. Don't release full posteriors if sample size small
  3. Source-level beliefs only visible to source
  4. Aggregation only shown when N > threshold

For Personal Data Vault:
  - User's probabilistic models are part of their vault
  - Beliefs about user are encrypted like other data
  - User controls what distributions are shared
```

---

## Open Questions

1. **Inference at scale** - How do we do message passing on million-node graphs?
2. **Real-time updates** - Can we do incremental Bayesian updates efficiently?
3. **Model specification** - How do users specify their beliefs? (Not everyone thinks in distributions)
4. **Uncertainty communication** - How do we show probabilistic information accessibly?
5. **Causal vs correlational** - When do we need causal models vs associative?
