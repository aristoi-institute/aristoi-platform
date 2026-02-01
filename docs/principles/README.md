# Foundational Principles

This directory contains the articulated principles that guide all design and implementation decisions for the board participation tooling.

## Purpose

Principles are not rules to follow mechanically. They are values to embody, tensions to navigate, and commitments to keep.

When we face a design decision, we ask: "Which choice best honors these principles?"

When principles conflict (and they will), we document the tension and our reasoning.

---

## Core Principles

### 1. Nothing About Us Without Us

People with IDD must be involved in every phase: requirements gathering, design review, testing, and iteration.

**Implications:**
- No feature ships without input from someone who will use it
- "Assumed needs" are hypotheses, not facts, until validated
- Representation includes people with a range of support needs

**Tensions:**
- Time pressure may tempt us to skip validation
- Not all users can articulate design preferences
- We must distinguish between "user didn't want this" and "user wasn't supported to understand this"

### 2. Agency Over Efficiency

The goal is not to make governance faster or easier for the organization. The goal is to enable genuine participation by all members.

**Implications:**
- If a tool saves time but reduces someone's control, it fails
- Efficiency gains are welcome only if they don't trade away autonomy
- The person's voice—not their support person's—must be what's captured

**Tensions:**
- Some efficiency enables participation (less time fumbling = more time contributing)
- Perfect agency preservation might make process untenable
- We must find the balance, not pretend the tension doesn't exist

### 3. Scaffolding, Not Substitution

We build prosthetics that extend capability, not oracles that replace judgment.

**Implications:**
- Tools provide structure, not answers
- Simplification should clarify, not decide
- The person must be able to disagree with recommendations

**Tensions:**
- Some people may want the tool to decide for them (and that's their choice)
- Simplification inherently involves editorial judgment
- We must be transparent about what we're summarizing away

### 4. Multiple Pathways

Different people have different strengths. No single modality or format works for everyone.

**Implications:**
- Provide text, audio, and visual options where feasible
- Support synchronous and asynchronous participation
- Allow for different communication speeds and styles

**Tensions:**
- Maintaining multiple formats requires resources
- Formats may not be perfectly equivalent
- We must prioritize based on actual user needs, not theoretical coverage

### 5. Dignity in Process

How participation feels matters as much as whether it happens.

**Implications:**
- Avoid anything that feels infantilizing or condescending
- Respect is in the details (tone of language, design of prompts)
- The experience should feel like membership, not accommodation

**Tensions:**
- What feels dignified varies by person
- Some scaffolding might feel like "special treatment"
- We must ask, not assume, what dignity means to each person

### 6. Trusted Support Integration

Support people are part of the system, not external to it.

**Implications:**
- Design for the member-support person dyad, not just the individual
- Provide guidance for support people on how to help without substituting
- Create mechanisms for support people to flag concerns

**Tensions:**
- Support people may inadvertently substitute their views
- Some members may not have consistent support
- We must enable support without requiring it

### 7. Graceful Degradation

The system should work even when components fail.

**Implications:**
- Low-tech fallbacks for every high-tech solution
- Process continues even if tools are unavailable
- Don't create dependencies that become barriers

**Tensions:**
- Having fallbacks means maintaining multiple systems
- Some degraded modes may be insufficient for some users
- We must decide which failures are acceptable

### 8. Learning by Doing

We will get things wrong. The response to failure is iteration, not abandonment.

**Implications:**
- Start with the simplest thing that might work
- Observe, reflect, adjust
- Document failures as learning, not just successes

**Tensions:**
- Iteration requires patience from participants
- Repeated failure can erode trust
- We must learn fast enough that people don't give up

---

## Principle Application

When making a design decision, use this checklist:

1. **Who have we consulted?** (Principle 1)
2. **Does this increase or decrease the person's control?** (Principle 2)
3. **Is this a scaffold or a substitute?** (Principle 3)
4. **What alternatives exist for different modalities?** (Principle 4)
5. **How will this feel to use?** (Principle 5)
6. **How does this work with support people?** (Principle 6)
7. **What happens if this component fails?** (Principle 7)
8. **How will we know if this is working?** (Principle 8)

---

## Recording Principle Tensions

When principles conflict, record the decision in `/docs/decisions/` using the ADR format:

- What was the decision?
- What principles were in tension?
- What did we choose and why?
- What are we accepting as a tradeoff?
- Under what conditions would we revisit?

---

## Evolving These Principles

These principles are living commitments, not fixed rules. They may evolve as we learn.

Changes to principles should be:
- Discussed with the full team
- Validated with people with IDD
- Documented with rationale
