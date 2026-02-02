# ADR-001: Technology Stack Selection

**Status**: Proposed

**Date**: 2026-02-01

## Context

We need to select technologies for the MVP that:
- Serve users ranging from power users to people with IDD
- Support local-first patterns (even if full CRDT sync comes later)
- Are accessible by default
- Are simple enough to iterate quickly
- Scale reasonably without over-engineering
- Use proven OSS in appropriate roles

## Component Analysis

### 1. Web Framework

| Option | Pros | Cons | Fit |
|--------|------|------|-----|
| **SvelteKit** | Simple mental model, small bundles, good SSR, less boilerplate | Smaller ecosystem, fewer developers know it | Good |
| Next.js | Large ecosystem, mature, lots of resources | Complex (RSC, App Router), React overhead | Medium |
| Remix | Great data loading, progressive enhancement, accessibility focus | Smaller ecosystem than Next | Good |

**Recommendation**: **SvelteKit**

Rationale:
- Simplicity aligns with "simple script > complex tool"
- Smaller bundles help performance on varied connections
- Progressive enhancement is natural
- Good accessibility primitives
- We can move fast and stay simple

### 2. Styling

| Option | Pros | Cons | Fit |
|--------|------|------|-----|
| **Tailwind CSS** | Utility-first, consistent, accessible defaults | Learning curve, verbose HTML | Good |
| Plain CSS | Full control, no dependencies | More code to maintain | Medium |
| CSS-in-JS | Co-located styles | Runtime overhead, complexity | Poor |

**Recommendation**: **Tailwind CSS**

Rationale:
- Enforces consistency
- Responsive design built-in
- Accessibility utilities (sr-only, focus states)
- Fast to iterate

### 3. UI Components

| Option | Pros | Cons | Fit |
|--------|------|------|-----|
| **Bits UI** (Svelte) | Headless, accessible, Svelte-native | Newer | Good |
| Custom components | Full control | More work | Medium |
| Skeleton UI | Full component library | Opinionated styling | Medium |

**Recommendation**: **Bits UI + custom**

Rationale:
- Headless components give us accessibility for free
- We control the styling/presentation layer
- Can build custom when needed

### 4. Database

| Option | Pros | Cons | Fit |
|--------|------|------|-----|
| **PostgreSQL** | Proven, powerful, good tooling | Needs server | Good |
| SQLite | Simple, embeddable | Limited for multi-user | Medium |
| MongoDB | Flexible schema | Less suited for relational data | Poor |

**Recommendation**: **PostgreSQL**

Rationale:
- Proven at scale
- Great tooling (migrations, backups)
- Works with local-first sync solutions later
- We already have it in docker-compose

### 5. ORM / Database Access

| Option | Pros | Cons | Fit |
|--------|------|------|-----|
| **Drizzle** | Type-safe, lightweight, SQL-like | Newer | Good |
| Prisma | Popular, great DX, migrations | Heavier runtime, less SQL control | Medium |
| Raw SQL | Full control | More code, less type safety | Poor |

**Recommendation**: **Drizzle**

Rationale:
- Lightweight (no runtime engine)
- Type-safe queries
- SQL-like syntax (predictable)
- Good migration story
- Works great with SvelteKit

### 6. Authentication

| Option | Pros | Cons | Fit |
|--------|------|------|-----|
| **Lucia Auth** | Lightweight, framework-agnostic, flexible | DIY session management | Good |
| Auth.js | Lots of providers | Complex, React-focused | Medium |
| Custom | Full control | Security risk if done wrong | Poor |

**Recommendation**: **Lucia Auth**

Rationale:
- Lightweight fits our simplicity principle
- We need custom auth patterns (delegated access)
- Session-based (works without JS)
- Good with SvelteKit

### 7. API Layer

| Option | Pros | Cons | Fit |
|--------|------|------|-----|
| **SvelteKit endpoints** | Built-in, simple, type-safe with zod | Svelte-specific | Good |
| tRPC | Type-safe, great DX | Additional complexity | Medium |
| REST | Standard, simple | More boilerplate | Medium |

**Recommendation**: **SvelteKit form actions + API routes**

Rationale:
- Progressive enhancement (forms work without JS)
- Built-in to SvelteKit
- Simple mental model
- Add API routes for async needs

### 8. Local-First / Sync (Future)

| Option | Pros | Cons | Fit |
|--------|------|------|-----|
| **PowerSync** | Postgres-backed, handles sync | Newer, external service option | Good |
| Replicache | Proven, flexible | Complex setup | Medium |
| Y.js + Hocuspocus | Good for real-time collab | Different paradigm | Medium |

**Recommendation**: **Design for local-first, implement later**

For MVP:
- Use optimistic updates
- Cache in localStorage/IndexedDB
- Full sync in Phase 2

### 9. Hosting

| Option | Pros | Cons | Fit |
|--------|------|------|-----|
| **Self-hosted (Docker)** | Data sovereignty, control | Ops burden | Required |
| Fly.io | Easy deploys, global | External service | Good secondary |
| Vercel | Great DX | Lock-in concerns | Poor |

**Recommendation**: **Self-hosted primary, Fly.io optional**

Rationale:
- Data sovereignty requirement
- Docker Compose already set up
- Fly.io as easy deploy option for testing

## Proposed Stack

```
┌─────────────────────────────────────────────────────────────┐
│                      Frontend                               │
│  SvelteKit + Tailwind CSS + Bits UI                        │
│  Progressive enhancement, accessible by default            │
└─────────────────────────────────────────────────────────────┘
                              │
                    SvelteKit API Routes
                    Form Actions (progressive)
                              │
┌─────────────────────────────────────────────────────────────┐
│                      Backend                                │
│  SvelteKit server + Lucia Auth + Drizzle ORM               │
└─────────────────────────────────────────────────────────────┘
                              │
┌─────────────────────────────────────────────────────────────┐
│                      Database                               │
│  PostgreSQL (via Docker)                                   │
└─────────────────────────────────────────────────────────────┘
```

## The "Tiny Shiny Things"

For immediate delight:

1. **Project Cards**: Visual status of each project with charming placeholder art
2. **My Tasks Today**: Simple, clear view of what you need to do
3. **Complexity Toggle**: Same content, different detail levels
4. **Support Request Button**: One click to ask for help

## Alternatives Considered

### Why not Next.js?
- React's complexity doesn't serve our simplicity principle
- RSC adds cognitive overhead
- We don't need the ecosystem size for this team size

### Why not full CRDT sync now?
- Over-engineering for MVP
- We can design for it without building it
- Add when we have real sync requirements

### Why not a no-code tool (Notion, etc.)?
- Can't meet our accessibility/customization needs
- Can't implement complexity apertures
- Lock-in concerns
- Data sovereignty requirements

## Consequences

### Positive
- Simple, fast-moving stack
- Accessible by default
- Progressive enhancement natural
- Can self-host easily
- Path to local-first exists

### Negative
- Smaller SvelteKit ecosystem (fewer libraries)
- Team needs to learn Svelte (if unfamiliar)
- No off-the-shelf solutions for some features

### Risks
- SvelteKit is less "battle-tested" than Next.js (mitigated: it's mature enough)
- Lucia Auth is smaller project (mitigated: we control auth, can migrate)

## Decision

Pending team review. Proposed stack:

- **Framework**: SvelteKit
- **Styling**: Tailwind CSS
- **Components**: Bits UI + custom
- **Database**: PostgreSQL
- **ORM**: Drizzle
- **Auth**: Lucia Auth
- **Hosting**: Docker (self-hosted primary)

---

> **Core Planning Documents:** [Values](../../VALUES.md) ← [Implementation](../../IMPLEMENTATION.md) ← [Plan](../../planning/PROJECT_PLAN.md) ← [Cost](../../COST.md)
