# Cost Estimate: Aristoi Platform

**Status:** Draft (Continually Updated)
**Last Updated:** 2026-02-02

This document provides a narrative estimate of what the Aristoi Platform would currently cost to run and why.

For what we believe, see [VALUES.md](VALUES.md).
For what we've built, see [IMPLEMENTATION.md](IMPLEMENTATION.md).
For what's next, see [PROJECT_PLAN.md](planning/PROJECT_PLAN.md).

---

## Cost Philosophy

### Why Narrative, Not Spreadsheet

A spreadsheet gives false precision. Costs depend on usage patterns we haven't observed yet, vendor pricing that changes, and architectural decisions still being made. A narrative estimate explains *why* things cost what they do, which helps make better decisions.

### The Constraint: Sustainability Over Scale

This is internal tooling for a small team. We optimize for:
- **Low baseline cost** (affordable when idle)
- **Predictable scaling** (no surprise bills)
- **Operational simplicity** (one person can maintain it)

We explicitly do NOT optimize for massive scale. If we need to handle 10,000 concurrent users someday, we'll re-architect then.

---

## Current Estimate: MVP (Phase 0 + Phase 1)

### Expected Usage Profile

- **Users:** 5-20 (board, advisors, contractors, volunteers)
- **Sessions:** Bounded, task-focused (not always-on)
- **Data volume:** Low (governance documents, feedback, meeting artifacts)
- **Traffic pattern:** Bursty around meetings, quiet otherwise

### Infrastructure Costs

| Component | Estimated Monthly Cost | Notes |
|-----------|------------------------|-------|
| **Application Server** | $5-20 | Single VPS or container (Fly.io, Railway, or similar). Low traffic = small instance. |
| **Database (PostgreSQL)** | $0-15 | Managed DB at smallest tier, or self-hosted on same VPS. |
| **Object Storage** | $1-5 | For document attachments, exports. S3-compatible (Backblaze B2, Cloudflare R2). |
| **Domain + DNS** | $1-2 | Already have domain; DNS routing. |
| **Email (transactional)** | $0-5 | Low volume; free tier of Postmark/Resend likely sufficient. |
| **Monitoring/Logging** | $0 | Free tiers of Sentry, Logtail, or self-hosted. |

**Estimated Infrastructure Total: $7-47/month**

→ [Datastore architecture](planning/PROJECT_PLAN.md#datastore-architecture) | [Technology stack](strategic/decisions/ADR-001-technology-stack.md)

### AI/LLM Costs (If Used)

The platform may use LLMs for:
- Contribution parsing (understanding user input)
- Adaptive summarization (complexity apertures)
- Query assistance (helping users find information)

| Usage Pattern | Estimated Monthly Cost | Notes |
|---------------|------------------------|-------|
| **Light usage** (parsing, short summaries) | $5-20 | Claude Haiku or GPT-4-mini for most tasks |
| **Moderate usage** (longer documents, more users) | $20-50 | Mix of small and large models |
| **Heavy usage** (extensive summarization, all features) | $50-150 | More Sonnet/GPT-4 calls |

**BYOAI principle:** Users can connect their own AI keys for personal features, shifting cost to them if they prefer.

**Estimated AI Total: $5-150/month** (highly variable)

→ [Aperture renderer service](planning/PROJECT_PLAN.md#svc-13-aperture-renderer) | [Tool composition strategy](strategic/decisions/ADR-002-tool-composition.md)

### Third-Party Services

| Service | Estimated Monthly Cost | Notes |
|---------|------------------------|-------|
| **Auth provider** | $0-25 | Clerk/Auth0 free tier may suffice; paid if we need more features |
| **Error tracking** | $0 | Sentry free tier |
| **Uptime monitoring** | $0 | Free tier of Betterstack/UptimeRobot |

**Estimated Third-Party Total: $0-25/month**

### Development/Tooling Costs

| Tool | Estimated Monthly Cost | Notes |
|------|------------------------|-------|
| **GitHub** | $0 | Public repo or free private |
| **CI/CD** | $0 | GitHub Actions free tier |
| **Staging environment** | $5-10 | Smaller instance of production |

**Estimated Dev Tooling Total: $5-10/month**

---

## Total Estimated Monthly Cost

| Scenario | Monthly Cost |
|----------|--------------|
| **Minimal (MVP, light AI)** | $17-82 |
| **Moderate (full features, moderate AI)** | $35-130 |
| **Upper bound (all features, heavy AI)** | $60-230 |

**Realistic expectation for Phase 0 + Phase 1: $30-80/month**

---

## Cost Drivers to Watch

### Things That Could Increase Costs

1. **More users than expected** - Unlikely for internal tool, but would increase compute/DB needs
2. **Heavy AI usage** - If we rely heavily on LLMs for core features, this becomes the biggest cost
3. **Large file storage** - Video, large documents could increase storage costs
4. **Compliance requirements** - If we need specific certifications, managed services become necessary

### Things That Keep Costs Down

1. **Bounded sessions** - Users aren't always connected; resources can scale to zero
2. **Task-complete quiescence** - No engagement loops means no artificial activity
3. **BYOAI** - Users who want AI features can bring their own API keys
4. **Open source stack** - No per-seat licensing fees
5. **Simple architecture** - One person can operate it; no SRE team needed

---

## Cost per User

At 10 active users and $50/month total:

**$5/user/month**

This is sustainable. If the platform grows to serve more people, costs scale sub-linearly (infrastructure is shared).

---

## What We're NOT Paying For

Explicit choices that avoid costs:

| Avoided Cost | Why |
|--------------|-----|
| **Per-seat SaaS licensing** | Open source stack |
| **Enterprise auth tier** | Small user base, simple auth needs |
| **Dedicated DevOps** | Simple enough for maintainer to operate |
| **Data warehousing** | Not doing analytics at scale |
| **CDN** | Low traffic, mostly authenticated users |
| **Kubernetes** | Overkill; simple container deployment |

→ [Technology stack choices](strategic/decisions/ADR-001-technology-stack.md) | [Tool composition](strategic/decisions/ADR-002-tool-composition.md)

---

## When to Revisit This Estimate

- [ ] After technology stack is finalized ([ADR-001](strategic/decisions/ADR-001-technology-stack.md))
- [ ] After Phase 0 pilot with real usage data
- [ ] After any decision that changes AI integration scope
- [ ] Quarterly, to update with actual observed costs

---

## Assumptions and Uncertainties

**High confidence:**
- User count will stay small (5-20) for Phase 0 + Phase 1
- Traffic will be bursty, not constant
- Storage needs will be modest

**Medium confidence:**
- AI costs are the biggest variable; depends on how central LLMs become
- Free tiers will cover monitoring/logging needs

**Low confidence:**
- Exact hosting provider (affects specific pricing)
- Whether we need managed DB vs self-hosted
- Long-term AI pricing (volatile market)

---

## Decision Log

| Date | Decision | Cost Impact |
|------|----------|-------------|
| 2026-02-02 | Created initial estimate | Baseline established |

---

> **Core Planning Documents:**
> - [VALUES.md](VALUES.md) — Why we build
> - [IMPLEMENTATION.md](IMPLEMENTATION.md) — What we've built
> - [PROJECT_PLAN.md](planning/PROJECT_PLAN.md) — What's next
> - [COST.md](COST.md) — What it costs (this document)
