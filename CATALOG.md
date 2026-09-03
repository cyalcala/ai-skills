# Skill Catalog

Every skill in this backup, grouped by category, with what each one *actually* does (verified by reading the full `SKILL.md`, not just the frontmatter one-liner) and - where two or more skills could both plausibly fire on the same request - a resolution rule for which one wins or how they combine.

This file is the bridge between the repo's ambition and its day-to-day usability. It helps a new visitor understand what the bundle is for, which skills belong together, and how to avoid duplicate or conflicting invocations.

This file exists because a personal skill set this size inevitably grows overlapping triggers. The notes below were produced by reading every `SKILL.md` in full and cross-checking trigger language across each category cluster. Run `python scripts/skill-router.py --list` for the current count and `manifest/use-case-profiles.json` for curated starting points.

The rule behind every "Overlap resolutions" note below: skills sharing a request should **compose** — one clear owner plus any others contributing their own distinct slice — never silently fight for the same trigger. See [README.md's "Optional: AGK governance layer"](README.md#optional-agk-governance-layer) for the same principle applied one layer up, across pinned external *sources* (AGK's `docs/SKILLS_INTEGRATION.md` "Discoverability and composability"), and for [`ComposioHQ/awesome-claude-skills`](https://github.com/ComposioHQ/awesome-claude-skills) as a second discovery pool to check when nothing here fits yet.

**Compiled fast path:** every rule below is also compiled into `manifest/skill-resolution-index.json` — a keyword-indexed lookup (`scripts/build_resolution_index.py` generates it from `skill-registry.json` + the hand-transcribed `manifest/skill-relations.json`). Query it directly instead of reading this whole file:

```bash
python scripts/resolve_skills.py "audit my site for accessibility and performance issues"
python scripts/resolve_skills.py --benchmark 500 "diagram our AWS architecture"   # timing proof
```

Measured on this machine (`--benchmark 1000`, median of 1000 runs, one-time index load excluded): **~200–250 microseconds per query across 531 entries and 19 formations** — genuinely sub-millisecond, by roughly 4–5x headroom, not just "fast." That's the lookup only: matching free text against every entry's name/description and returning the cataloged composability notes for whatever matches. It is not, and can't be, how long it takes to actually *read and apply* the matched skill — that step still needs a model reading natural language, which doesn't run in microseconds. Compression and speed apply to *discovery*; judgment still applies to *use*. Regenerate the compiled index after adding a skill or editing `manifest/skill-relations.json`.

**Formations — an assembled shape, not a list of picks.** `scripts/build_resolution_index.py` derives 19 formations directly from `skill-relations.json`'s `orchestrator`/`compose`/`sequential`/`run_all_applicable` edges (not a separate hand-written file — one source of truth, zero drift risk). Those relation types genuinely mean "use several of these together"; the other relation types (`disambiguate_by_*`, `default_over`, `authoritative_over`, `opt_in_only`) mean "pick one," and stay attached to individual skill results instead of becoming a formation. A query resolves to a single object with explicit member roles (`lead`/`routed_pool` for an orchestrator, `parallel` for a run-all group, `step_N` for a sequence, `compose_peer` for a peer split) instead of N separate cards you have to cross-reference by hand:

```
FORMATION [run_all_applicable] run_all_applicable-1  (score 4)
  Not conflicting for a broad 'audit my site' ask -- each owns a disjoint Lighthouse category.
    - best-practices  [parallel]
    - performance  [parallel]
    - core-web-vitals  [parallel]
    - accessibility  [parallel]
    - seo  [parallel]
  cross-cutting modifiers available: ponytail
```

`--no-formations` skips this and shows only individual candidates (the pre-formation behavior); `--top-formations N` controls how many formation matches are shown (default 2).

**Two trust tiers, mixed in every search result and labeled apart:**

- **Tier 1 — reference (314 entries, wide, safe, read-only):** `manifest/reference-skills.json` holds name + one-line description (never full skill bodies) for `affaan-m/ECC`'s other 285 skills and `ComposioHQ/awesome-claude-skills`'s ~28 hand-curated skills, extracted from local clones by `scripts/fetch_reference_catalog.py`. **832 of ComposioHQ's skills are auto-generated per-third-party-app "connect via Composio MCP Gateway" automations** (one each for Slack, Adobe, Ahrefs, and hundreds more) — these are aggregated into a *single* reference entry (`acs-composio-app-automations`) instead of indexed individually, both because 832 near-identical entries would drown out real search relevance and because each one is a live credential/action-granting integration, not passive reference content, and none are eligible for use until reviewed one at a time. Every Tier 1 result prints `REFERENCE ONLY -- NOT installed, NOT invocable`.
- **Tier 2 — installed (217 entries, narrow, formation-eligible):** this repo's own skills, everything above. Directly usable now. `python scripts/resolve_skills.py --installed-only "<situation>"` restricts a search to just this tier.

A Tier 1 candidate becomes Tier 2 the same way `ECC`'s security-scan checklist already did — individually inspected, hash-pinned, license-checked, blocked-surfaces declared (see AGK's `ADR-0007`/`ADR-0008`) — never by bulk promotion.

**Every skill below works unmodified in Claude Code, Codex CLI, Kimi Code, and OpenCode** — `SKILL.md` is an open format ([agentskills.io](https://agentskills.io/specification)) that all four tools load the same way: skill metadata (name + description) is read at startup, and the tool decides on its own when to pull in the full skill body. `setup.sh`/`setup.ps1` installs every skill below into all four tools' skill directories in one pass. The overlap-resolution rules in this file describe trigger behavior generically — they apply regardless of which of the four tools is running the skill. The exception is the Superpowers `SessionStart` hook noted in the Process/Methodology section below, which is Claude Code-specific tooling with no cross-tool equivalent yet.

---

## Process / Methodology

The single most important finding in this whole audit: **this "category" is actually two separate, uncoordinated methodology systems**, plus a few standalone skills.

- **System A — Superpowers** (`using-superpowers` → `brainstorming` → `writing-plans` → `executing-plans`/`subagent-driven-development` → `finishing-a-development-branch`, backed by `verification-before-completion`, `test-driven-development`, `dispatching-parallel-agents`, `writing-skills`). This is the **active default**: `using-superpowers` is the skill injected by the `SessionStart` hook (`config/superpowers/hooks/hooks.json` → `session-start-hook.mjs`), so it fires automatically at the start of every session.
- **System B — plain-named pipeline** (`using-agent-skills` → `idea-refine` → `spec-driven-development` → `planning-and-task-breakdown` → `incremental-implementation` → ... → `shipping-and-launch`, backed by `source-driven-development`, `context-engineering`). Fully installed, but **not wired into the SessionStart hook** — it only activates if explicitly invoked, and its own trigger language never mentions System A's skills.

Both systems have their own "check skills first" meta-rule and neither references the other. Since only System A is hooked in, **treat System A as the governing default**; System B's skills remain available as manual alternatives (e.g. `idea-refine` for a quick one-pager, `spec-driven-development` if you want its specific 4-phase gated template) but won't fire on their own.

`find-skills` is unrelated to either system — it's the `npx skills` package-manager workflow for installing *new* third-party skills, not for routing between skills already installed.

| Skill | What it actually does |
|---|---|
| `using-superpowers` | Meta-rule forcing a skill check before any response; declares process skills (esp. `brainstorming`) take priority. **Injected via SessionStart hook — always active.** |
| `brainstorming` | Mandatory pre-implementation dialogue with a hard gate blocking any code until the user approves a written design doc. Includes a browser-based "visual companion" mockup subsystem. Mandates `writing-plans` as the only allowed next step. |
| `writing-plans` | Produces the actual implementation-plan document with literal TDD steps and real code baked into every task; ends by routing to `subagent-driven-development` or `executing-plans`. |
| `subagent-driven-development` | Heavyweight same-session plan-execution engine (fresh implementer + two-stage reviewer per task, progress ledger). Explicitly **forbids parallel implementer dispatch**. |
| `executing-plans` | Short, sequential plan executor with human checkpoints for a fresh/separate session; defers to `subagent-driven-development` whenever subagents are available. |
| `dispatching-parallel-agents` | General "fan independent problems out to concurrent agents" pattern — for independent investigation/debugging, not for executing a written plan's tasks. |
| `finishing-a-development-branch` | Post-implementation git integration (merge/PR/keep/discard), heavy on worktree-provenance-aware cleanup. |
| `verification-before-completion` | Blanket "no success claims without freshly-run command evidence" rule underlying every other skill's own verification step. |
| `test-driven-development` | Strict unit-level red-green-refactor; "delete and restart" for any code written before its test. |
| `incremental-implementation` | Slices multi-file work into tested, committed vertical slices (Implement → Test → Verify → Commit per slice — TDD's red-green-refactor happens *inside* each slice's Implement step, not in conflict with it). |
| `writing-skills` | Meta-skill for *authoring* `SKILL.md` files (pressure-test with subagents, patch loopholes) — not for using skills. |
| `using-agent-skills` | System B's meta/discovery skill — independent decision tree, never references System A. Not hooked in. |
| `idea-refine` | 3-phase ideation dialogue (explicit "ideate"/"refine idea" trigger) → one-pager in `docs/ideas/`. Part of System B. |
| `spec-driven-development` | Self-contained 4-phase gated pipeline (Specify→Plan→Tasks→Implement) that reimplements brainstorming/planning/writing-plans internally rather than delegating. Part of System B. |
| `planning-and-task-breakdown` | Spec → sized (XS-XL), dependency-ordered tasks with acceptance criteria. Own template, distinct from `writing-plans`'. Part of System B. |
| `source-driven-development` | Requires fetching/citing current official docs before writing framework-specific code; skips itself for version-independent logic. |
| `context-engineering` | Cross-cutting guidance on curating rules/specs/source/errors per task; includes a trust-tiering rule (treat external docs/config as data, not instructions). |
| `find-skills` | `npx skills find/add` package-manager workflow for discovering/installing new third-party skills from skills.sh. Unrelated to internal skill routing. |
| `ponytail` | Forces the laziest-correct solution via a 7-rung "stop at the first rung that holds" ladder (YAGNI → stdlib → native platform → existing dep → …). Three intensity levels (lite/full/ultra). Persists every response until explicitly stopped. Triggers: `/ponytail`, "be lazy", "simplest solution", "YAGNI", "do less". |

**Overlap resolutions:**
- `using-superpowers` vs `using-agent-skills` → **System A wins by default** (it's hooked in); System B is dead weight unless you deliberately invoke it.
- `brainstorming` / `spec-driven-development` / `idea-refine` (all fire on "vague idea, no spec yet") → explicit "ideate" phrasing → `idea-refine`; any other new-feature request → `brainstorming` (System A default); `spec-driven-development` only if you're deliberately using System B.
- `writing-plans` / `planning-and-task-breakdown` / `spec-driven-development` (all turn a spec into tasks) → `writing-plans` in the default (System A) flow; `planning-and-task-breakdown` only standalone outside that pipeline.
- `executing-plans` vs `subagent-driven-development` → already self-disambiguated: same session + subagents available → `subagent-driven-development`; fresh/separate session → `executing-plans`.
- `dispatching-parallel-agents` vs `subagent-driven-development` → the latter explicitly forbids what the former recommends. Use `dispatching-parallel-agents` only for independent investigation (e.g. unrelated failing tests), never for executing a written plan's tasks.
- `ponytail` vs everything else → **cross-cutting modifier**, not a replacement. When active, it applies its minimalism ladder *within* whatever process/implementation skill is running — e.g. brainstorming still happens, but proposals are evaluated through the "does this need to exist?" lens at every step.

---

## Design / Frontend / UI / Performance / SEO

### Web Design OS additions

| Skill | What it actually does |
|---|---|
| `web-design-os` | Entry-point orchestrator for brief, design contract, UX, responsive behavior, justified enhancement, implementation, visual QA, and critique. Routes to the existing library instead of replacing it. |
| `experience-architect` | Defines the design read, audience, page job, experience concept, information architecture, states, responsive transformations, and implementation handoff before component work. |
| `visual-qa` | Evidence loop across screenshots, DOM measurements, function, responsive behavior, accessibility, content, and performance, with top-five defect iteration. |
| `creative-tech-selection` | Chooses the cheapest reliable implementation for each visual effect and requires a fallback, reduced-motion path, budget, and dependency check. |
| `cinematic-storytelling` | Turns scroll into a purposeful narrative timeline with motion hierarchy, native-scroll fallback, and accessible degradation. |
| `ai-asset-pipeline` | Plans provider-neutral image, video, audio, and 3D asset workflows, provenance, web derivatives, media accessibility, and fallback behavior without inventing integrations. |
| `3d-web-experience` | Guides opt-in CSS 3D, Canvas, Three.js, R3F, GLB/GLTF, and shader work with device adaptation, scene budgets, and semantic fallbacks. |
| `generative-interaction` | Designs seeded Canvas, particles, pointer, physics, and audio-reactive effects with deterministic testing, equivalent controls, and reduced-motion support. |
| `award-critique` | Scores craft, originality, usability, motion, typography, content, performance, accessibility, maintainability, and technical innovation, then drives a fix-and-rescore loop. |

**Web Design OS overlap resolution:** use `web-design-os` for a broad site request; use the narrowest focused skill for a specific phase. Keep existing `frontend-design`, `frontend-ui-engineering`, `accessibility`, `performance`, `seo`, `web-quality-audit`, `impeccable`, `taste-skill`, `gsap-framer-scroll-animation`, and browser testing as the foundation. Use 3D, generative, audio, smooth scrolling, and AI media only when the design brief and budget justify them.

| Skill | Source | What it actually does |
|---|---|---|
| `frontend-design` | `anthropics/skills` (official, 738.9K installs) | Prose-driven creative-direction guide: two-pass brainstorm-then-critique producing a color/type/layout token plan, names 3 AI-design clichés to avoid, covers UX-copy voice/tone too. |
| `brand-guidelines` | `anthropics/skills` (official, 72.5K installs) | Applies **Anthropic's own** brand kit (5 hex colors, Poppins/Lora) — despite the "any artifact" framing, the body is scoped to python-pptx slide generation, not general web CSS. Not a bring-your-own-brand tool. |
| `shadcn` | `shadcn/ui` (official, 266.2K installs) | CLI-driven component management (`npx shadcn@latest`) for adding/searching/updating components and presets; reads live project context; auto-triggers, not user-invoked. |
| `frontend-ui-engineering` | native | Production React/TS engineering playbook: file colocation, composition-over-config, state-management decision table, "AI-look tell → production fix" table, WCAG 2.1 AA code patterns. |
| `impeccable` | native | Versioned (v4.0) command-router **framework** with ~20 subcommands (shape/critique/audit/polish/bolder/animate/...), its own project state files, an auto-run detector hook — effectively self-contained, not a normal reference skill. |
| `taste-skill` | native | Mechanical anti-AI-slop rulebook, scoped to landing pages/portfolios/redesigns only (excludes dashboards/forms): numeric variance/motion/density dials, zero-tolerance bans (em-dash, specific serifs). |
| `emil-design-eng` | native | Narrow micro-interaction/animation-polish skill (Emil Kowalski's philosophy): should-it-animate/easing/duration decision framework. |
| `gsap-framer-scroll-animation` | `github/awesome-copilot` (official GitHub org, ~2.8K — lower-confidence pick) | Scroll-position-tied animation implementation: GSAP ScrollTrigger vs Framer Motion, 5 canonical recipes. References a "premium-frontend-ui" skill that isn't actually installed here — a dangling pointer, harmless but worth knowing if its output seems to assume a skill you don't have. |
| `best-practices` | native | Lighthouse "Best Practices" checklist — mostly security (CSP, HSTS, cookie flags) and browser-compat, thin on visual/UX. |
| `core-web-vitals` | native | Deep single-purpose reference on LCP/INP/CLS with debugging snippets and Next/React/Vue fixes. |
| `performance` | native | Broader Lighthouse "Performance" category: resource loading, image/font/JS optimization, caching, budget table. |
| `performance-optimization` | native | Generalized measure→identify→fix→verify→guard workflow spanning **frontend and backend** (N+1 queries, backend caching) — the only one of the four perf skills that isn't web-only. |
| `web-perf` | native | Live-execution audit wired to Chrome DevTools MCP tools — not a checklist, an actual tool-driven audit. |
| `accessibility` | native | WCAG 2.2 reference by POUR principles, covers newer 2.2 criteria (24×24 target size, accessible authentication). |
| `seo` | native | Technical + on-page SEO (robots.txt, sitemaps, JSON-LD templates); attributes only ~10% ranking weight to on-page factors. |

**Overlap resolutions:**
- `frontend-design` / `taste-skill` / `frontend-ui-engineering` (landing page/portfolio build) → for `taste-skill`'s explicit scope (landing pages/portfolios/redesigns): `taste-skill`'s hard bans are the constraint floor, `frontend-design` supplies creative direction within them, `frontend-ui-engineering` governs component architecture/accessibility. For dashboards/product UI (outside `taste-skill`'s scope): just `frontend-design` + `frontend-ui-engineering`.
- `impeccable` vs everything else in this cluster → its trigger list is a near-superset of the others. Treat it as **opt-in only** (explicit `/impeccable` or its command vocabulary); otherwise use the narrower skills directly.
- `emil-design-eng` / `gsap-framer-scroll-animation` / `taste-skill` (animation requests) → complementary in sequence: `emil-design-eng` decides whether/why/how-fast (wins on conflict), `gsap-framer-scroll-animation` supplies the scroll-linked implementation, `taste-skill`'s motion dial only sets intensity within a landing-page build.
- `performance` / `performance-optimization` / `core-web-vitals` / `web-perf` (any "optimize performance" ask) → `web-perf` when a live page + DevTools MCP is available and the ask is to *execute* an audit; `performance-optimization` for the cross-stack process when backend is involved or tooling is unclear; `core-web-vitals`/`performance` are reference material pulled into that process's fix step, not independent entry points.
- `accessibility` / `frontend-ui-engineering` / `impeccable` (a11y asks) → `accessibility` is authoritative for any real audit (only it covers WCAG 2.2's newer criteria); `frontend-ui-engineering`'s checklist is just the inline baseline while building; `impeccable`'s `audit` command should still draw from `accessibility`.
- `taste-skill` vs `shadcn` → not a real conflict, sequential: `taste-skill`/`frontend-design` decides *whether* shadcn/ui is the right system, then `shadcn` governs implementation once chosen.
- `brand-guidelines` vs `frontend-design`/`taste-skill` → `brand-guidelines` should only fire when the deliverable is meant to carry **Anthropic's own** identity (an Anthropic-authored deck); for client/product work, `frontend-design`'s brief-driven palette process wins.
- `best-practices` / `performance` / `core-web-vitals` / `accessibility` / `seo` (broad "audit my site") → not conflicting, each owns a disjoint Lighthouse category — run all applicable ones for a broad audit rather than picking one.

---

## Diagrams / Visual Modeling

Almost the whole PlantUML sub-cluster (`cloud`, `network`, `security`, `iot`, `data-analytics`, `bpmn`, `archimate`) shares the same underlying mxgraph 9500-icon stencil registry, with `uml` acting as the master reference for that shared registry.

| Skill | What it actually does |
|---|---|
| `excalidraw-diagram-generator` | Standalone `.excalidraw` JSON files (not Markdown-embedded), 9 diagram types — the broadest single scope in the cluster. Newest addition (official GitHub org, 27.3K installs). |
| `uml` | Standard PlantUML UML generator (13 types) **and** the shared mxgraph-stencil master reference every other stencil skill cites. |
| `archimate` | PlantUML macros for formal ArchiMate/TOGAF notation — enterprise architecture, not general software diagrams. |
| `architecture` | *Not* PlantUML — hand-styled HTML/CSS layered-box diagrams embedded in Markdown, 12 color themes. |
| `bpmn` | PlantUML mxgraph spanning BPMN + Enterprise Integration Patterns + Lean/Value-Stream-Mapping at once. |
| `canvas` | Raw JSON Canvas (Obsidian-compatible), manual pixel x/y placement — no auto-layout. |
| `cloud` | PlantUML mxgraph stencils for AWS/Azure/GCP/Alibaba/IBM/Kubernetes/OpenStack. |
| `data-analytics` | Despite the generic name, **AWS-icon-only** (Athena/Glue/Kinesis/Redshift/DynamoDB) pipeline diagrams. |
| `graphviz` | Pure DOT syntax, auto-layout, no icon stencils — the only shape/attribute-based skill in the cluster. |
| `infocard` | HTML/CSS single-topic editorial card generator, 29+ style templates — closer to content design than diagramming. |
| `infographic` | Custom space-separated (NOT YAML) DSL, 40+ named templates (timelines, funnels, SWOT, charts). |
| `iot` | AWS-IoT-specific stencils only (Greengrass, IoT Core, digital twin) — another AWS-only skill despite its generic name. |
| `mindmap` | PlantUML `@startmindmap` radial layout, curated palette sets. |
| `network` | PlantUML mxgraph vendor-device diagrams (Cisco, Citrix) — deliberately reaches into cloud/security territory too. |
| `security` | AWS-only security-service icons (IAM, KMS, GuardDuty) — AWS-specific despite the generic name. |
| `vega` | Vega-Lite/Vega JSON for statistical charts; full Vega reserved for radar/word-cloud/force-directed. |
| `mviz` | claude.ai-specific chart/dashboard spec with two divergent renderers (inline widget vs standalone CLI). |

**Overlap resolutions:**
- "System/cloud architecture diagram" (`cloud` / `architecture` / `excalidraw-diagram-generator`) → `cloud` when specific provider services are named; `architecture` for a generic layered overview embedded in Markdown; `excalidraw` only if an editable standalone file is wanted.
- `cloud` vs `network` → `network` when routers/switches/firewalls dominate; `cloud` when managed services dominate.
- `cloud` vs `iot` → `iot` when devices/sensors/edge gateways are the focal subject.
- `cloud` vs `data-analytics` → `data-analytics` when framed as a data pipeline (source→ingest→transform→store).
- `cloud` vs `security` → `security` when identity/encryption/compliance is the subject.
- `network` vs `security` → `network` for on-prem/Cisco appliances; `security` for cloud-native AWS security services.
- `archimate` vs `bpmn` → `bpmn` for standalone workflow diagrams; `archimate` when tied to application/technology layers.
- `archimate` vs `architecture` → `archimate` for formal TOGAF notation; `architecture` for an informal visual overview.
- `bpmn` vs `uml` (Activity diagrams) → `bpmn` when swimlanes/gateways/cross-system messaging are needed; `uml` for simple control-flow.
- `mindmap` / `excalidraw-diagram-generator` / `canvas` (mind maps) → `mindmap` by default (PlantUML, embedded); `excalidraw` for an editable standalone file; `canvas` for Obsidian Canvas with manual placement.
- `vega` / `infographic` / `mviz` (plain chart requests) → `mviz` in claude.ai chat context; `vega` for a precise data-bound statistical chart in a Markdown doc; `infographic` for a decorated/templated visual.
- `graphviz` vs `uml` → `graphviz` for freeform dependency graphs; `uml` when formal UML semantics are wanted.
- `canvas` vs `excalidraw-diagram-generator` → pick by destination tool (Obsidian vs Excalidraw app), not content.
- `infocard` vs `infographic` → `infocard` for a narrative/editorial card; `infographic` for structured data through its template DSL.
- `uml` vs `excalidraw-diagram-generator` (sequence/class diagrams) → `uml` for PlantUML text rendering; `excalidraw` for an editable visual file.

---

## Quality / Debugging / Review / Docs

| Skill | What it actually does |
|---|---|
| `systematic-debugging` | Stricter 4-phase "Iron Law" process — bars any fix before root-cause investigation completes, forces an architecture review after 3 failed attempts. |
| `debugging-and-error-recovery` | 6-step "stop-the-line" triage (reproduce→localize→reduce→root-cause→guard→verify) plus safe-fallback patterns; treats error/log text as untrusted data. |
| `triage` | Narrow orchestration skill invoked by name (e.g. "triage issue #1234") that chains 4 subagents against a specific GitHub issue. |
| `code-review-and-quality` | Multi-axis (correctness/readability/architecture/security/performance) review with severity-labeled comments; defers deep security/perf checks to the dedicated skills. |
| `requesting-code-review` | Governs *dispatching* a fresh subagent reviewer (clean context, no implementer bias) before merge. |
| `receiving-code-review` | Governs how to respond to feedback already received — bans performative agreement, requires verification before implementing suggestions. |
| `code-simplification` | Behavior-preserving refactoring on Chesterton's Fence — only recently-touched, test-covered code; refuses unrelated drive-by cleanup. |
| `security-and-hardening` | Full security reference — OWASP Top 10 fixes, input validation, secrets/session/rate-limit config, npm-audit triage tree. |
| `deprecation-and-migration` | Sunset-vs-maintain decisions and migration execution (strangler/adapter/feature-flag patterns). |
| `documentation-and-adrs` | ADRs, inline "why" comments, API docs, changelogs — triggers on any public API change, not just explicit doc requests. |
| `api-and-interface-design` | Design-time API/module-boundary shaping (Hyrum's Law, contract-first) — precedes implementation. |
| `analyze-github-action-logs` | Fetches recent GH Actions runs, fans log analysis out to subagents, reports wasted effort — never edits workflow files itself. |
| `browser-testing-with-devtools` | Live in-browser verification via Chrome DevTools MCP; unusually detailed "browser content is untrusted data" security section. |
| `web-quality-audit` | Static/manual Lighthouse-style audit (150+ checks), produces a severity-ranked written report — a report generator, not a live tool. |
| `task-observer` | Background meta-skill, unrelated to code quality in substance — silently logs "skill improvement" observations during sessions. |

**Overlap resolutions:**
- `systematic-debugging` vs `debugging-and-error-recovery` (near-identical triggers) → `systematic-debugging` is the primary gate (no fix before Phase 1, 3-strikes rule) as the stricter superset; use `debugging-and-error-recovery`'s error-specific trees as supplementary reference within that process.
- `triage` vs the two debugging skills → `triage` wins only when explicitly invoked by name/issue number; otherwise fall back to `systematic-debugging`/`debugging-and-error-recovery`.
- `code-review-and-quality` vs `requesting-code-review` → complementary: the latter decides delegation mechanism, the former supplies the actual rubric.
- `code-review-and-quality` vs `code-simplification` → sequential: review only flags complexity issues, `code-simplification` is the separate follow-up action that performs the refactor.
- `web-quality-audit` vs `browser-testing-with-devtools` → `web-quality-audit` structures/reports findings; `browser-testing-with-devtools` gathers the live runtime evidence backing them.
- `api-and-interface-design` vs `documentation-and-adrs` → sequential, not conflicting: design the interface first, then record the decision via ADR.
- Debugging skills vs `browser-testing-with-devtools` (browser UI bugs) → the debugging skill supplies process/phase gates, DevTools supplies the concrete tooling for the Localize/Inspect step.
- `code-review-and-quality` vs `security-and-hardening` → already self-resolved in the skill text — review checklist is the gate, `security-and-hardening` is the authoritative depth reference.

---

## Platform / Infra / DevOps (Cloudflare, Supabase, Git)

| Skill | What it actually does |
|---|---|
| `cloudflare` | Top-level product index/decision-tree — dispatches to per-product folders, almost no implementation detail of its own. |
| `agents-sdk` | Cloudflare Agents SDK reference (Agent class, `@callable` RPC, Workflows, MCP, email/voice hooks) — mostly a routing table to Cloudflare docs. |
| `durable-objects` | DO-specific authoring guide — one-DO-per-coordination-atom sharding, SQLite vs KV storage, alarms, RPC-not-fetch. Defers Workflows/CLI syntax elsewhere. |
| `sandbox-sdk` | Running untrusted/LLM-generated code in Docker-backed containers on Workers — `exec()`/`runCode()`, file ops, preview URLs. |
| `cloudflare-email-service` | Cloudflare Email Sending + Routing — binding vs REST API field-name gotchas, deliverability/SPF-DKIM-DMARC. |
| `workers-best-practices` | Code-review checklist for Worker source/wrangler.jsonc — floating promises, module-level state bugs, timing-safe secret comparison. |
| `wrangler` | 922-line exhaustive CLI reference — nearly every subcommand, implicitly relied on by every other Cloudflare skill here. |
| `supabase` | Whole-product skill — real weight is a security checklist (RLS traps, service_role exposure) plus a strict migration workflow. |
| `supabase-postgres-best-practices` | Pure Postgres performance/best-practices catalog, not Supabase-product-specific. |
| `ci-cd-and-automation` | Generic platform-agnostic CI/CD — GH Actions quality-gate pipeline, feature flags, staged rollout; examples assume Vercel/Netlify. |
| `shipping-and-launch` | Pre-production launch checklist, rollout thresholds, rollback plan template — content overlaps `ci-cd-and-automation` substantially. |
| `astro-developer` | Context map for contributing to the Astro **framework's own monorepo** (not for building a site with Astro). |
| `astro-pr-writer` | Astro-monorepo PR title/body formatter — bans conventional-commit-style titles, mandates changeset files. |
| `git-workflow-and-versioning` | Generic git discipline (trunk-based, atomic commits, conventional commit messages, ~100-line sizing). |
| `using-git-worktrees` | Procedural SOP for entering an isolated workspace — mandatory native-tool detection before raw `git worktree` commands. |
| `find-docs` | `upstash/context7` (official). Generic library/API doc lookup via Context7 CLI — claims to cover any library, but doesn't account for products with their own dedicated skill in this cluster. |

**Overlap resolutions:**
- `cloudflare` vs every product-specific Cloudflare skill → `cloudflare` is the front door only; once it names a product, hand off to that product's dedicated skill.
- `agents-sdk` vs `durable-objects` → the Agent class *is* a DO under the hood. Use `agents-sdk` when Agents SDK/MCP/chat agents are named; `durable-objects` for raw DO coordination with no Agents SDK involved.
- `agents-sdk` vs `cloudflare-email-service` → complementary — email service owns send/receive mechanics, `agents-sdk` owns only the Agent-class hook points.
- `agents-sdk` vs `sandbox-sdk` → complementary, use together — one governs orchestration, the other the sandboxed execution it calls into.
- `workers-best-practices` / `wrangler` / `durable-objects` → split by concern: product skill owns binding/migration shape, `wrangler` owns cross-cutting CLI mechanics.
- `supabase` vs `supabase-postgres-best-practices` → apply in sequence: `supabase` for workflow/product-wide traps, then `supabase-postgres-best-practices` for deep SQL/schema detail.
- `ci-cd-and-automation` vs `shipping-and-launch` → apply both in sequence for a real launch: the former owns pipeline mechanics, the latter owns launch-readiness process.
- `ci-cd-and-automation` vs `wrangler` → use `wrangler` for the exact deploy commands inside pipeline steps defined by `ci-cd-and-automation`.
- `git-workflow-and-versioning` vs `using-git-worktrees` → **`using-git-worktrees`'s protocol always wins** for actually creating a worktree; the raw `git worktree add` snippet in the other skill is illustrative only, don't execute it directly.
- `git-workflow-and-versioning` vs `astro-pr-writer` → not a real conflict — commit-message convention and PR-title convention govern different artifacts, both hold simultaneously.
- `find-docs` vs the Cloudflare/Supabase skills → for products with a dedicated skill in this cluster, that skill's own retrieval source wins; use `find-docs`/Context7 only for libraries with no dedicated skill here.

---

## Specialty / Misc

| Skill | What it actually does |
|---|---|
| `darwin-skill` | Autonomous `SKILL.md` quality optimizer — scores skills on a 9-dimension rubric, spawns blind-judge subagents, hill-climbs edits on a git branch. Narrowly scoped to improving *other skill files*, not general code. |
| `graphify` | Turns any folder into a persistent, queryable knowledge graph (AST + LLM extraction, community detection); self-appoints as mandatory first responder for codebase questions once `graphify-out/` already exists. |
| `humanizer` | Rewrites AI-sounding prose to read naturally, using Wikipedia's "Signs of AI writing" guide (em-dash overuse, rule-of-three, inflated symbolism, promotional language, vague attribution, filler phrases). Explicitly forbids inventing facts/citations — style-only edits. Source: [`blader/humanizer`](https://github.com/blader/humanizer), MIT, 34.6K stars. Reviewed before install: no network calls, no elevated tool permissions, full instruction body read in full. **Note:** the skills.sh registry's automated scan shows Gen: Safe and Socket: 0 alerts, but Snyk flags it High Risk with no detail surfaced on the specifics; direct review of the instruction content found nothing to substantiate that flag, but it's recorded here rather than silently dropped. |
| `heygen-avatar` | Creates/updates a reusable HeyGen face+voice identity, persisted to `AVATAR-<NAME>.md` that `heygen-video` consumes. |
| `heygen-video` | Full video-producer pipeline for brand-new HeyGen presenter videos; auto-invokes `heygen-avatar` on first use if no identity exists. |
| `heygen-translate` | Dubs/localizes an **existing** video via voice cloning + lip-sync; hard-requires a source video, refuses new-video generation. |
| `llm-council` | Spawns 5 fixed-persona subagents to independently analyze a real decision, peer-reviews anonymously, synthesizes a verdict. Gated off trivial/factual requests. |

**Overlap resolutions:**
- `heygen-avatar` vs `heygen-video` → complementary by design: `heygen-video` auto-invokes `heygen-avatar` when no identity file exists yet, so both apply in sequence.
- `heygen-video` vs `heygen-translate` → deciding signal is whether a source video already exists: existing video to localize → `heygen-translate`; no video yet → `heygen-video` with a script in the target language.

---

## External Tools (non-skill)

These are standalone CLI tools or plugin-marketplace services that complement the skill set but aren't `SKILL.md`-based skills. All four are Claude Code-specific — none have a Codex CLI / Kimi Code / OpenCode equivalent yet.

| Tool | Type | Version | What it does |
|---|---|---|---|
| `codeburn` | npm global CLI (`npx codeburn`) | 0.9.19 | Reads local Claude Code session data and shows token usage, cost breakdown, and session analytics in the terminal. No API keys needed — entirely local. |
| `claude-mem` | Plugin marketplace (`thedotmack`) | 13.13.1 | Background memory service that passively observes Claude Code sessions and builds a per-project knowledge base in `~/.claude-mem/`. Memory injection starts on the second session in a project. Requires manual worker start: `npx claude-mem start` (dashboard at `http://127.0.0.1:37777`). |
| `headroom` | Python pip (`headroom-ai[all]`) | 0.34.0 | Context-compression MCP server — summarizes and prioritizes context to maximize what fits in the context window. **MCP registration must be done manually** from a fresh terminal (not inside Claude Code): run `headroom mcp install` or `headroom wrap claude`. |
| `claude-code-setup` | Official Anthropic plugin (195K installs), installed as skills-directory plugin | 1.0.0 | Analyzes your codebase (package.json, language files, directory structure) and recommends MCP servers, skills, hooks, subagents, and slash commands tailored to your tech stack. Read-only. Contains one skill: `claude-automation-recommender` with 5 reference files covering hooks, MCP servers, plugins, skills, and subagent templates. Invoke via `/claude-code-setup:claude-automation-recommender` or triggered automatically by prompts like "recommend automations" or "help me set up Claude Code". |

### Optional — installed with `--with-omniroute`

| Tool | Type | What it does |
|---|---|---|
| [OmniRoute](https://github.com/diegosouzapw/OmniRoute) | npm global CLI (`omniroute`), MIT license | Self-hosted AI gateway — a local server (default port 20128) that exposes one OpenAI-compatible endpoint and routes across many LLM providers (including free tiers) with combo/fallback routing, token compression, and its own MCP server. |

OmniRoute is not Claude Code-specific and is not a `SKILL.md` skill — it's a full standalone gateway application (~1GB installed) with its own CLI, dashboard, database, and optional transparent MITM/TPROXY traffic interception. Given that scope and its need for provider credentials, it's **off by default**. Opt in with `setup.sh --with-omniroute` (or `setup.ps1 -WithOmniroute`): the step checks disk space, installs resiliently (single-connection fetch to beat network resets), binds the server to **localhost only** (its default `0.0.0.0` would expose an unauthenticated gateway to the LAN), and wires it into OpenCode as an additive provider — writing the block directly since OmniRoute's own `setup-opencode` is broken in 3.8.x. Adding provider API keys and optional auth stay yours to do. See the [README](README.md#optional-omniroute-ai-gateway---with-omniroute) for the full flow. Manual install: `npm install -g omniroute`.

---

## Recently added (this backup cycle)

**Skills** — installed via the [skills.sh](https://skills.sh/) registry, vetted directly against live install counts and source reputation:

| Skill | Source | Installs | Note |
|---|---|---|---|
| `frontend-design` | `anthropics/skills` | 738.9K | Official, high-confidence |
| `brand-guidelines` | `anthropics/skills` | 72.5K | Official, but applies **Anthropic's own** brand — see Design section above |
| `shadcn` | `shadcn/ui` | 266.2K | Official |
| `excalidraw-diagram-generator` | `github/awesome-copilot` | 27.3K | Official GitHub org |
| `find-docs` | `upstash/context7` | — | Official; actual skill name in that repo is `find-docs`, not `documentation-lookup` |
| `gsap-framer-scroll-animation` | `github/awesome-copilot` | ~2.8K | Lower-confidence pick, kept for animation coverage |
| `ponytail` | `dietrichgebert/ponytail` | — | "Lazy senior dev" minimalism enforcer — YAGNI ladder, 3 intensity levels |

**External tools** — installed separately, not skill-based:

| Tool | Install command | Note |
|---|---|---|
| `codeburn` | `npm install -g codeburn` | Token/cost dashboard, local-only |
| `claude-mem` | `npx @anthropic/claude-mem install` | Background memory, plugin marketplace |
| `headroom` | `pip install "headroom-ai[all]"` | Context compression MCP — needs manual `headroom mcp install` from a fresh terminal |
| `claude-code-setup` | Skills-directory plugin (from `anthropics/claude-plugins-official`) | Codebase analyzer that recommends MCP servers, skills, hooks, subagents |

Deliberately **not** installed: dedicated `playwright`/react-nextjs skills, `theme-factory`, `image-to-code` — none had a reputable source or install count on the real registry, and/or duplicated skills already in this set. (OmniRoute is available opt-in via `--with-omniroute` — see above.)
