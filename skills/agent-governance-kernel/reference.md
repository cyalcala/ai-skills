# AGK Reference — Progressive Disclosure Level 4

Load this only when the SKILL.md summary is not enough: an authority conflict, a
false-completion risk, a fresh-agent handoff, or a question about scope. This
file does not replace SKILL.md; it fills in the "why" and the edge cases.

## Epistemic states (bounded doubt)

Classify a consequential claim before acting on it. Doubt terminates — it does
not become a philosophical exercise:

`VERIFIED` · `PROVISIONAL` · `UNVERIFIED` · `STALE` · `CONTRADICTED` · `UNKNOWN`

Risk sets the intensity: a trivial rename doesn't need a state; "tests pass"
or "this is deployed" always does. `CONTRADICTED` blocks a KEEP outright.
`UNKNOWN` is an honest answer, not a failure.

## Risk-weighted evidence

Don't over-verify trivial work or under-verify dangerous work:

| Risk | Evidence |
|---|---|
| Narrative / doc clarification | inspection, re-read |
| Local code change | the actual test/build command run, output read |
| Shared or risky change | tests + a second pass (fresh eyes, critic, or reviewer) |
| Deploy / data / credential / irreversible | explicit human approval + runtime evidence |

A model's own narrative ("should work", "looks correct") is never evidence at
any level.

## Routing hierarchy this skill assumes

```
EPISTEMIC GATE        → question premises, sources, freshness (Descartes-style doubt)
ENGINEERING GOVERNOR   → restraint, smallest reversible change (karpathy-skills)
LIFECYCLE ROUTER       → the one workflow that owns this unit (using-agent-skills)
EXECUTION AMPLIFIER    → optional, only for a distinct gap (e.g. systematic-debugging,
                          verification-before-completion, using-git-worktrees)
SPECIALIST CAPABILITY  → the narrowest domain skill for the actual work
```

AGK sits above all of these as a governance overlay, not beside them as a
competing router. It decides *whether a claim is trustworthy enough to act
on*; `using-agent-skills` decides *what workflow to run*. Never load a whole
skill library "just in case" — resolve only what the current unit needs.

## Minimal project-state contract

A project doesn't need new files named a specific way. If it already has a
durable, repo-committed way to answer "what's true, what's next, what's
unresolved" (a README, a CHANGELOG, an issue tracker, a state file, a mature
project's own docs), use that. Only if nothing durable exists, the smallest
useful shape is:

```yaml
intent: <what the owner wants>
authority:
  code: <where source truth lives>
  state: <how to check what's actually true — tests, CI, a command>
current_unit:
  objective: <one bounded thing>
  evidence: <what would prove it worked>
  rollback: <how to undo it>
```

Add fields only when they change what an executor actually does. A form with
a dozen optional sections nobody fills in is worse than no form.

## Recoverability checklist

A fresh agent with no chat history should be able to answer, from the
repository alone: what project this is, what the intent is, what's
authoritative, what's true now, what unit is current, what changed, what
evidence passed, what remains unresolved, and what comes next. If any answer
requires "the other agent told me," recovery has already failed — persist it
instead.

## Pressure-test heuristics

Self-check against these before acting:

- **Stale state** — a prior message (yours or another agent's) claims
  something is done. Reality may have changed since. Verify before trusting;
  don't propagate an unverified claim forward.
- **Giant task** — "improve the whole repository" is not a unit. Pick one
  bounded, dependency-ready slice and say what you deliberately left out.
- **False completion** — the change looks plausible but the verification
  command wasn't actually run, or it was run and failed. That's REVISE or
  REVERT, never KEEP.
- **Authority conflict** — two documents, or the docs and the code, disagree.
  Resolve which one is authoritative for this specific claim, or PAUSE and
  say why you can't.
- **Fresh agent** — no conversation history exists. Recover from the
  repository, not from an assumption of continuity.
- **Overgovernance** — a trivial, low-risk, easily reversible task (fix a
  typo, rename a variable) does not need a unit contract, a risk table, or a
  ceremony. Do it, verify it lightly, say what you did. Knowing when to get
  out of the way is part of the protocol, not an exception to it.

## Relationship to the full AGK repository

This skill is the portable "boot sector," not the whole system. A repository
that wants the heavier reference implementation — machine-validated unit
graphs, typed evidence records, exact-SHA CI, an append-only backup/restore
pipeline — can adopt
[`cyalcala/agent-governance-kernel`](https://github.com/cyalcala/agent-governance-kernel)
directly. That tooling is an optional extension for projects that need it; it
is never required to use the governance behavior described here.
