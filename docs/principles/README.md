# Foundational Principles

This directory contains the articulated principles that guide all design and implementation decisions for the Aristoi Platform.

## Purpose

Principles are not rules to follow mechanically. They are values to embody, tensions to navigate, and commitments to keep.

When we face a design decision, we ask: "Which choice best honors these principles?"

When principles conflict (and they will), we document the tension and our reasoning.

---

## The Red Lines

Before the principles: the things we will not do, regardless of circumstance.

### 1. The Compliance Trap
We do not build tools designed to make disabled people "manageable" or "efficient" for employers or institutions.

### 2. The Data Grab
We do not store sensitive cognitive or behavioral data on centralized servers without explicit, affirmative, and revocable user control.

### 3. The "Cure" Narrative
We do not partner with organizations that view intellectual disability as a disease to be eradicated rather than a difference to be supported.

### 4. The Virtual Institution
We do not create technologies that turn a home into a facility. No surveillance, remote monitoring, or algorithmic control that replicates institutional dynamics.

**The Test**: If a feature would be creepy in a group home, it's creepy here.

---

## Core Principles

### 1. First-Party Primacy

Our primary obligation is to the individual with the disability, not the caregiver, the institution, or the state. We solve problems experienced by the user, not problems caused by the user for others.

**The User Definition**: Trusted support networks are vital, but the User is the person with the disability. The software serves their intent.

**Implications:**
- Auth model: person is account owner; support people get delegated, revocable access
- No features that report user behavior to third parties
- No "management" interfaces for institutions

### 2. Nothing About Us Without Us

People with IDD must be involved in every phase: requirements gathering, design review, testing, and iteration.

**Implications:**
- No feature ships without input from someone who will use it
- "Assumed needs" are hypotheses, not facts, until validated
- Representation includes people with a range of support needs

**Tensions:**
- Time pressure may tempt us to skip validation
- Not all users can articulate design preferences
- We must distinguish between "user didn't want this" and "user wasn't supported to understand this"

### 3. Disability is Expertise

We reject the charitable model of "helping the helpless." People living with disabilities must be the Aristoi who guide us forward.

**Implications:**
- Governance and design processes must prominently feature individuals with IDD
- Not as tokens, but as co-architects
- Their adaptive expertise is the most important expertise we need

### 4. Agency Over Efficiency

The goal is not to make things faster for the organization. The goal is to enable genuine participation by all members.

**Implications:**
- If a tool saves time but reduces someone's control, it fails
- Efficiency gains are welcome only if they don't trade away autonomy
- The person's voice—not their support person's—must be what's captured

**Tensions:**
- Some efficiency enables participation (less fumbling = more contributing)
- Perfect agency preservation might make process untenable
- We must find the balance, not pretend the tension doesn't exist

### 5. Scaffolding, Not Substitution

We build cognitive prosthetics that extend capability, not oracles that replace judgment.

> "We aren't building tools to make life easy; we are building tools to make independent life possible. We are building the harness so people can take the swing."

**Implications:**
- Tools provide structure, not answers
- Simplification should clarify, not decide
- The person must be able to disagree with recommendations

**Tensions:**
- Some people may want the tool to decide for them (and that's their choice)
- Simplification inherently involves editorial judgment
- We must be transparent about what we're summarizing away

### 6. The Discipline of Not Helping

> "A machine does not have the capability of impatience. It can not get overtired, however understandably. It will not accidentally sigh, however regretted."

The tool creates space for the person to step forward by allowing support people to take a half-step back with confidence.

**Implications:**
- The machine can absorb the friction of repeated questions
- Support people can focus on what only humans can do
- The person with disability gets to struggle productively, not be rescued prematurely

### 7. Tools That Grow Quieter

A cognitive prosthetic succeeds when it can be leaned on when needed and recedes when not. Tools should grow quieter over time as confidence and competence increase.

> "A cognitive prosthetic becomes a moral failure when it stops acting as an interface to shared reality and starts acting as a world of its own."

**Implications:**
- No engagement maximization
- No manufactured dependency
- Success is measured partly by how little the tool is needed

### 8. Multiple Pathways

Different people have different strengths. No single modality or format works for everyone.

**Implications:**
- Provide text, audio, and visual options where feasible
- Support synchronous and asynchronous participation
- Allow for different communication speeds and styles

**Tensions:**
- Maintaining multiple formats requires resources
- Formats may not be perfectly equivalent
- We must prioritize based on actual user needs, not theoretical coverage

### 9. Dignity in Process

How participation feels matters as much as whether it happens.

**Implications:**
- Avoid anything that feels infantilizing or condescending
- Respect is in the details (tone of language, design of prompts)
- The experience should feel like membership, not accommodation

**Tensions:**
- What feels dignified varies by person
- Some scaffolding might feel like "special treatment"
- We must ask, not assume, what dignity means to each person

### 10. Trusted Support Integration

Support people are part of the system, not external to it.

**Implications:**
- Design for the member-support person dyad, not just the individual
- Provide guidance for support people on how to help without substituting
- Create mechanisms for support people to flag concerns

**Tensions:**
- Support people may inadvertently substitute their views
- Some members may not have consistent support
- We must enable support without requiring it

### 11. Graceful Degradation

The system should work even when components fail.

**Implications:**
- Low-tech fallbacks for every high-tech solution
- Process continues even if tools are unavailable
- Don't create dependencies that become barriers

### 12. Learning by Doing

We will get things wrong. The response to failure is iteration, not abandonment.

**Implications:**
- Start with the simplest thing that might work
- Observe, reflect, adjust
- Document failures as learning, not just successes

---

## The Commons Approach

Cognitive infrastructure should be a public utility. The current wave of AI development is at least in part a theft of the public commons for private gain. We will not exacerbate the problem.

**Actionable:**
- Default to Open Source licenses
- Prioritize Local-First data architectures
- Oppose rent-seeking subscription models for essential cognitive aids

---

## Practical Utility Over Hype

We are immune to hype. We are not here to build "AGI" or chase benchmarks; we are here to remove specific friction from specific lives today.

**Actionable:**
- If a simple script works better than a complex tool, ship the script
- Measure success by friction removed, not by model parameter size
- No theater of intelligence

---

## Principle Application

When making a design decision, use this checklist:

1. **Red lines**: Does this violate any hard stops?
2. **First-party primacy**: Who does this serve?
3. **Who have we consulted?** (Nothing About Us Without Us)
4. **Does this increase or decrease the person's control?** (Agency Over Efficiency)
5. **Is this a scaffold or a substitute?** (Scaffolding, Not Substitution)
6. **Does this grow quieter over time?** (Tools That Grow Quieter)
7. **What alternatives exist for different modalities?** (Multiple Pathways)
8. **How will this feel to use?** (Dignity in Process)
9. **How does this work with support people?** (Trusted Support Integration)
10. **What happens if this component fails?** (Graceful Degradation)
11. **How will we know if this is working?** (Learning by Doing)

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
