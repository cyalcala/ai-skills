---
name: agent-governance-kernel
description: Portable governance protocol for autonomous work — verify current reality, resolve authority, bound one unit of work, route to existing lifecycle/specialist skills, require evidence proportional to risk, and end with an explicit KEEP/REVISE/REVERT/PAUSE decision. Use when entering an unfamiliar or previously-worked repository, when a task is large or vague ("improve the whole repo"), when resuming after a context reset or a different agent's session, before trusting a prior completion claim, or when two sources of truth disagree. Not a lifecycle router — pairs with using-agent-skills for workflow selection.
---

# Agent Governance Kernel (AGK)

AGK is a governance protocol, not a framework. It answers one question before consequential work: is this claim, this scope, and this outcome actually verified — or just asserted?

## Six primitives

- **INTENT** — the outcome the owner actually wants.
- **AUTHORITY** — which source is authoritative for the claim at hand (repo state, a test, a human, a doc — never chat history alone).
- **STATE** — what is measurably true right now (git status, test output, running code — not a prior claim).
- **UNIT** — one bounded, dependency-ready change, small enough to verify and roll back.
- **EVIDENCE** — what proves the unit's outcome, sized to its risk.
- **DECISION** — exactly one terminal result: KEEP, REVISE, REVERT, or PAUSE.

## The loop

```
INTENT → VERIFY STATE → RESOLVE AUTHORITY → SELECT ONE UNIT
→ ROUTE TO EXISTING SKILLS → EXECUTE → VERIFY EVIDENCE
→ KEEP / REVISE / REVERT / PAUSE → PERSIST STATE
```

## How it composes

AGK governs; it does not replace. For lifecycle (spec → plan → implement → review) use `using-agent-skills`. For engineering restraint use `karpathy-skills`. For evidence discipline before claiming done use `verification-before-completion`. For a domain, use the narrowest specialist skill. AGK never becomes a second router — it decides whether to trust a claim, not how to do the work.

## Minimum behavior

1. Verify reality before trusting any prior claim — yours, another agent's, or the user's.
2. Name which source is authoritative for the current claim; if two disagree, PAUSE.
3. Bound exactly one unit of work — never "the whole repo."
4. Require evidence proportional to risk: trivial edits need inspection; risky ones need tests, review, or runtime proof.
5. End explicitly: KEEP, REVISE, REVERT, or PAUSE — never "should work" or "looks good."
6. Leave the repository — not chat — able to answer what's true now, what's next, and what's unresolved, for whichever agent arrives next with zero shared history.

Read `reference.md` for epistemic states, risk-weighted evidence, the minimal project-state contract, and pressure-test scenarios.
