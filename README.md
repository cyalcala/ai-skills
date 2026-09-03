# ai-skills

A personal, portable skill library for AI coding and creative tools — built so that what you've taught your AI assistant once, it knows everywhere, from now on.

## What this is

This repository is the single source of truth for a library of 200+ [`SKILL.md`](https://agentskills.io/specification) skills — structured playbooks that tell an AI assistant *how* to approach a class of work, not just what to output. It spans real engineering discipline (spec-first development, TDD, systematic debugging, code review, git workflow), a full web-design pipeline (experience architecture, visual QA, motion and 3D, accessibility, performance, SEO), a 13+ skill diagram-generation set (UML, BPMN, ArchiMate, cloud/network topology, mind maps, infographics), a 112-skill direct-response and marketing-copy suite pulled from five separate copywriting repositories, and a run of specialty tools — HeyGen video generation, a 5-persona LLM council for pressure-testing decisions, a knowledge-graph builder for exploring unfamiliar codebases.

None of that is useful scattered. A skill that only lives in one tool, or only in one person's memory of "I think I have something for that," might as well not exist the next time it's needed. That's the actual problem this repo solves: it turns a pile of individually useful prompts into one maintained system.

## Why it exists

This collection didn't arrive as a clean package — it accreted, session by session, out of real work: the Superpowers methodology framework, later replaced by addyosmani/agent-skills as the primary coding router; official Anthropic skills; a curated 30-item tool list triaged one by one into installed, reference-only, already-present, or skipped, with nothing added on reputation alone; a three-brief synthesis for the Web Design OS; five independent marketing-skill repositories merged into a single bundle. Left alone, growth like that turns into a junk drawer — skills with colliding trigger phrases that both fire on the same request, no record of which repo something came from or whether it's still trustworthy, duplicated copies that quietly drift apart, and knowledge that survives only in one person's head until the machine gets wiped.

So the repo runs on a few explicit rules instead:

- **Every skill earns its place in writing.** [`CATALOG.md`](CATALOG.md) records what each skill *actually* does — verified by reading the full body, not just the one-line frontmatter — and for every pair that could plausibly both fire on the same request, which one wins and why.
- **Nothing gets fabricated.** Where source material described a capability this bundle can't actually deliver — native multimodal generation, live Figma sync, and the like — [`docs/SOURCE-BRIEF.md`](docs/SOURCE-BRIEF.md) says so directly instead of quietly overpromising.
- **New candidates are triaged, not just added.** Registry scan results, install counts, and redundancy against what's already installed all get checked before anything joins the bundle — see [`docs/CHARLIE-HILLS-30.md`](docs/CHARLIE-HILLS-30.md) for the record of one such pass.
- **The bundle stays tool-agnostic.** Skill bodies avoid tool-specific assumptions, so the same file works no matter which supported tool loads it.

## How it's organized

At the top level the library sorts into families — process/methodology, design/frontend/UI, diagrams and visual modeling, quality/review, and platform/infra, plus a set of specialty tools — cataloged in [`CATALOG.md`](CATALOG.md), with the 112-skill marketing and copywriting suite mapped separately in [`docs/COPYWRITING-SKILLS.md`](docs/COPYWRITING-SKILLS.md). Two more pieces exist purely to keep a library this size navigable day to day: [`manifest/use-case-profiles.json`](manifest/use-case-profiles.json) groups skills into nine curated starting routes — `web-design`, `product-ui`, `quality-hardening`, `agent-and-automation`, and more — for when you know the job but not which skill covers it, and [`scripts/skill-router.py`](scripts/skill-router.py) prints those routes, or the full inventory, from the command line. Full breakdown in [How the skill set is organized](#how-the-skill-set-is-organized) below.

## Invoke it anytime, anywhere, in any setup

The point of all that structure is that you shouldn't have to think about it in the moment. A skill written once activates itself — every supported tool reads skill descriptions at startup and pulls in the matching one automatically when a request fits its trigger. When you want to be explicit instead, call it directly: a slash command in Claude Code (`/web-design-os`, `/spec`, `/copychief`), a `$skill-name` token in Codex, or the same plain-language trigger phrase in any of them.

That behavior isn't tied to one tool or one machine:

- **Any tool** — `SKILL.md` is an open format, and the identical skill folder runs unmodified in Claude Code, Codex CLI, Kimi Code, OpenCode, and Gemini CLI, plus a universal `~/.agents/skills/` fallback for whatever comes next. One setup pass installs the complete bundle into all of them at once — mechanism explained in [Why this works across tools](#why-this-works-across-tools).
- **Any machine** — the whole environment is one clone and one script away. `bash setup.sh` (or `.\setup.ps1` on Windows) rebuilds it from scratch and pre-stages skills for tools you haven't installed yet, so the moment you add Codex or Kimi later, the skills are already sitting there waiting.
- **Any existing setup** — installs are additive and idempotent. Pre-existing custom skills are never overwritten, existing configs are backed up before being touched, and re-running after every pull is the expected way to stay in sync.

Short version, if you're just passing through: this is a reusable, cross-tool skill system for shipping better work faster, with less guesswork and less drift between tools — built to be picked up cold, on any machine, by future-me or anyone else who clones it.

```bash
git clone https://github.com/cyalcala/ai-skills.git && cd ai-skills && bash setup.sh
```

On Windows (PowerShell):
```powershell
git clone https://github.com/cyalcala/ai-skills.git; cd ai-skills; .\setup.ps1
```

Or double-click `setup.cmd`.

That's it. One command detects your platform, detects which AI tools you have, installs the complete bundled skill set into **all of them**, and prints a status report. Skills for tools you haven't installed yet are pre-staged, so the moment you install Codex, Kimi, or OpenCode, the skills are already there waiting.

## Why this works across tools

`SKILL.md` is an open format ([agentskills.io](https://agentskills.io/specification)) — the same skill folder works unmodified in Claude Code, Codex CLI, Kimi Code, OpenCode, Gemini CLI, and more. No conversion needed. Each tool loads skill descriptions at startup and decides on its own when a skill applies — that part is universal. What's *not* universal is Claude Code's Superpowers hook (the mechanism that force-checks skills before every response) — that's a Claude Code-specific `settings.json` feature with no equivalent in the other three tools yet, so it stays Claude-only.

## What setup.sh does

1. **Detects installed tools** — checks for `codex`/`kimi`/`opencode` on PATH *and* for each tool's own config directory (catches tools installed but not on the current shell's PATH)
2. **Installs every bundled skill to every tool**:
   | Tool | Target directory |
   |---|---|
   | Claude Code | `~/.claude/skills/` |
   | Codex CLI | `~/.codex/skills/` (or `$CODEX_HOME/skills/`) |
   | Kimi Code | `~/.kimi-code/skills/` (or `$KIMI_CODE_HOME/skills/`) |
   | OpenCode | `~/.config/opencode/skills/` |
   | Universal fallback | `~/.agents/skills/` — the emerging cross-tool standard location |
3. **Installs global instructions everywhere** — `CLAUDE.md` for Claude Code, the tool-agnostic `AGENTS.md` for the other three + the universal location
4. **Sets up Claude Code hooks** — Superpowers `SessionStart` hook, `settings.json` (hook paths auto-patched for your username) — Claude-only, no cross-tool equivalent exists
5. **Syncs 8 registry skills** via `npx skills add --agent claude-code codex kimi-code-cli opencode` so they stay update-able through the CLI on all four tools at once
6. **Installs external tools** — codeburn (token analytics), claude-mem (background memory), headroom (context compression)
7. **Verifies** every tool's skill count and prints a ready/needs-attention/failed report

Never deletes what's already there — if a tool's directory already has other skills (e.g. your own custom ones), setup.sh copies alongside them and reports how many pre-existing skills were preserved. Backs up any existing `CLAUDE.md`/`AGENTS.md`/`settings.json` before overwriting (skipped if content is identical). Safe to run multiple times — re-run anytime to resync after pulling updates.

**Optional** — pass `--with-omniroute` to also install the [OmniRoute AI gateway](#optional-omniroute-ai-gateway---with-omniroute) and wire it into OpenCode. Off by default (heavy, needs provider keys).

### Flags

| Flag | Effect |
|---|---|
| `--skills-only` | Skip external tools (codeburn, claude-mem, headroom) |
| `--no-registry` | Skip `npx skills add` — skills work as static copies |
| `--force` | Overwrite config without backup |
| `--with-omniroute` | **Opt-in:** also install the OmniRoute AI gateway (~1GB) + wire it into OpenCode as an additive, localhost-only provider ([details](#optional-omniroute-ai-gateway---with-omniroute)) |
| `--quiet` | Minimal output |

PowerShell equivalents: `-SkillsOnly`, `-NoRegistry`, `-Force`, `-WithOmniroute`, `-Quiet`.

## Alternative: Claude Code plugin marketplace

Inside Claude Code only:
```
/plugin marketplace add cyalcala/ai-skills
```
Installs skills to Claude Code only — no other tools, no external tools, no config patching. Use `setup.sh` for the full cross-tool install.

## What's in here

| Path | What it is |
|---|---|
| `setup.sh` / `setup.ps1` / `setup.cmd` | Universal auto-setup (the main entry point) — installs to all 4 tools |
| `skills/` | The complete skill library, full content, dereferenced from symlinks |
| `config/CLAUDE.md` | Global instructions for Claude Code specifically |
| `config/AGENTS.md` | Same instructions, tool-agnostic — goes to Codex, Kimi, OpenCode, and the universal `~/.agents/` location |
| `config/settings.json` | Global Claude Code settings (hooks + enabled plugins) — Claude-only |
| `config/superpowers/` | SessionStart hook that primes every session to check skills first — Claude-only |
| `manifest/skill-lock.json` | Lock file tracking 9 registry-installed skills |
| `manifest/use-case-profiles.json` | Curated starting routes over the complete skill library; setup still installs everything |
| `.claude-plugin/` | Plugin marketplace manifest for `/plugin marketplace add` (Claude Code only) |
| `CATALOG.md` | Full categorized index with overlap-resolution rules |
| `docs/WEB-DESIGN-OS.md` | Web Design OS invocation, use-case routing, and source-boundary notes |
| `docs/SKILL-RESOLUTION-SYSTEM.md` | Compiled sub-millisecond skill lookup: two-tier trust model, all 19 assembled formations, usage, measured performance, limitations |
| `scripts/resolve_skills.py` | Queries the compiled index directly (`python scripts/resolve_skills.py "<situation>"`) instead of reading `CATALOG.md` |
| `scripts/skill-router.py` | Lists profiles or prints every matching skill and invocation token |
| `scripts/validate-design-os.py` | Validates skill frontmatter, profiles, manifests, and stale counts |
| `scripts/update-registry-skills.py` | Checks/applies registry-backed updates with dirty-worktree protection and local backups |
| `.github/workflows/skill-maintenance.yml` | Weekly registry refresh plus a validation PR |
| `OMNIROUTE.md` | OmniRoute operational notes — install troubleshooting, security hardening, model reliability findings, cost control |
| `scripts/restore.sh` / `restore.ps1` | Legacy Claude-only restore scripts (use `setup.sh` instead) |
| `scripts/upgrade-node-and-install-omniroute.ps1` | Windows personal-maintenance script (not onboarding): report-only Node status, opt-in Node upgrade, and the same resilient OmniRoute install |

## How the skill set is organized

See [`CATALOG.md`](CATALOG.md) for the full categorized index with overlap-resolution rules for every pair of skills whose triggers could collide, or [`docs/SKILL-RESOLUTION-SYSTEM.md`](docs/SKILL-RESOLUTION-SYSTEM.md) to query it directly: `python scripts/resolve_skills.py "<situation>"` resolves in ~200 microseconds against 531 skills (this repo's 217 plus 314 reference-only entries from `affaan-m/ECC` and `ComposioHQ/awesome-claude-skills`) and returns assembled multi-skill "formations" where several skills are meant to work together.

- **Process / methodology** — Superpowers family (brainstorming, systematic-debugging, writing-plans, executing-plans, TDD, etc.) + ponytail minimalism enforcer
- **Design / frontend / UI** — Web Design OS bundle plus frontend-design, brand-guidelines, shadcn, frontend-ui-engineering, impeccable, taste-skill, emil-design-eng, gsap-framer-scroll-animation, performance, accessibility, SEO
- **Diagrams / visual modeling** — 13+ skills: PlantUML (UML, architecture, cloud, network, bpmn, archimate, iot, security, data-analytics), excalidraw, graphviz, mindmap, canvas, vega, infographic, infocard
- **Quality / debugging / review** — code review, simplification, systematic debugging, triage, security hardening, docs/ADRs, task-observer
- **Platform / infra** — Cloudflare (Workers, Durable Objects, wrangler, Agents SDK), Supabase, git workflow, CI/CD, find-docs
- **Specialty** — HeyGen video/avatar, graphify, llm-council, darwin-skill, claude-code-setup, humanizer (de-AI-ify writing)
- **External tools** — codeburn, claude-mem, headroom

## Skills list

<details>
<summary>Click to expand full list</summary>

3d-web-experience, accessibility, agents-sdk, ai-asset-pipeline, analyze-github-action-logs, api-and-interface-design, archimate, architecture, astro-developer, astro-pr-writer, award-critique, best-practices, bpmn, brainstorming, brand-guidelines, browser-testing-with-devtools, canvas, cinematic-storytelling, ci-cd-and-automation, claude-code-setup, cloud, cloudflare, cloudflare-email-service, code-review-and-quality, code-simplification, context-engineering, core-web-vitals, creative-tech-selection, darwin-skill, data-analytics, debugging-and-error-recovery, deprecation-and-migration, design-taste-frontend, dispatching-parallel-agents, documentation-and-adrs, durable-objects, emil-design-eng, experience-architect, excalidraw-diagram-generator, executing-plans, find-docs, find-skills, finishing-a-development-branch, frontend-design, frontend-ui-engineering, generative-interaction, git-workflow-and-versioning, graphify, graphviz, gsap-framer-scroll-animation, heygen-avatar, heygen-translate, heygen-video, humanizer, idea-refine, impeccable, incremental-implementation, infocard, infographic, iot, llm-council, mindmap, mviz, network, performance, performance-optimization, planning-and-task-breakdown, ponytail, receiving-code-review, requesting-code-review, sandbox-sdk, security, security-and-hardening, seo, shadcn, shipping-and-launch, source-driven-development, spec-driven-development, subagent-driven-development, supabase, supabase-postgres-best-practices, systematic-debugging, task-observer, test-driven-development, triage, uml, using-agent-skills, using-git-worktrees, using-superpowers, vega, verification-before-completion, visual-qa, web-design-os, web-perf, web-quality-audit, workers-best-practices, wrangler, writing-plans, writing-skills

</details>

## Web Design OS

For ambitious but sensible websites, use the portable orchestrator and route by need:

```bash
python scripts/skill-router.py --list
python scripts/skill-router.py --use-case web-design
python scripts/validate-design-os.py
```

Invoke `/web-design-os` in Claude Code or `$web-design-os` in Codex. It coordinates the existing design, frontend, accessibility, performance, SEO, and browser-testing skills with the focused experience bundle. Read [`docs/WEB-DESIGN-OS.md`](docs/WEB-DESIGN-OS.md) for the workflow and honest integration boundaries.

## External tools

| Tool | What it does | Installed by setup.sh |
|---|---|---|
| `codeburn` | Token/cost dashboard from local session data | `npm i -g codeburn` |
| `claude-mem` | Background memory — auto-injects project knowledge on second session | `npx @anthropic/claude-mem install` |
| `headroom` | Context-compression MCP server | `pip install "headroom-ai[all]"` |
| `claude-code-setup` | Official Anthropic plugin — analyzes project, recommends automations | Included in `skills/` |

External tools (codeburn, claude-mem, headroom) are Claude Code-specific — they don't have Codex/Kimi/OpenCode equivalents.

## Optional: AGK governance layer

[AGK (Agent Governance Kernel)](https://github.com/cyalcala/agent-governance-kernel) is a separate repository-contract project that some sessions may operate under. It pins this repository as a read-only **companion capability provider** — see its [`providers/ai-skills.lock.json`](https://github.com/cyalcala/agent-governance-kernel/blob/main/providers/ai-skills.lock.json) and [`docs/SKILLS_INTEGRATION.md`](https://github.com/cyalcala/agent-governance-kernel/blob/main/docs/SKILLS_INTEGRATION.md) for the exact contract, hashed file list, and boundaries.

That relationship is one-directional and inert from this side: AGK reads specific, individually-hashed files from a pinned commit here; nothing in this repository runs AGK's scripts, reads its state, or changes behavior based on AGK's presence. This repo's own default routing stays exactly what [CLAUDE.md](CLAUDE.md) and [AGENTS.md](AGENTS.md) say (addyosmani/agent-skills as the focal lifecycle system). AGK is only relevant if you are explicitly working inside an AGK-governed session, in which case AGK's own `AGENTS.md`/`CONSTITUTION.md` take precedence for that session and this repo is one of several pinned, narrowly-scoped inputs it may read — never the other way around.

AGK also independently pins one file from `affaan-m/ECC` (`skills/security-scan/SKILL.md`, the AgentShield configuration-security checklist) as its first "specialist capability" source. That's the same upstream file `skills/ecc-security-scan/SKILL.md` below was adapted from — see that skill for the ai-skills-side integration.

As of AGK's ADR-0008, it also pins [`ComposioHQ/awesome-claude-skills`](https://github.com/ComposioHQ/awesome-claude-skills)'s `README.md` as a second discovery catalog, complementary to this repo's own `CATALOG.md`/`skill-registry.json`. That repository is bigger and riskier than a first glance at its root suggests: **864 skills total**, of which 832 live under `composio-skills/` — auto-generated, one per third-party app (Slack, Adobe, Ahrefs, and hundreds more), each wiring into the **Composio MCP Gateway** with live account authentication to take real actions (send emails, post messages, create issues). That's credential/action-granting surface, not passive reference content, and neither AGK's pin nor this repo's own reference catalog (below) treats any of them as usable without individual review first. AGK's `docs/SKILLS_INTEGRATION.md` now also states a general composability rule that applies just as well here: overlapping skills should compose (the narrower one wins for the task at hand, without silently discarding the others) rather than cancel each other out. That's exactly what `CATALOG.md`'s per-cluster "Overlap resolutions" notes already do for this repo's own ~250 skills — AGK's rule is the same principle applied one layer up, across pinned *sources* instead of across skills within one source.

This repo goes one step further than AGK's single-file pin: `manifest/reference-skills.json` + `scripts/resolve_skills.py` index the *names and one-line descriptions* of ECC's other 285 skills and ComposioHQ's ~28 hand-curated skills (the 832 Composio app-automations are aggregated into one entry, not indexed individually — see `CATALOG.md`'s "Compiled fast path" section) so they're discoverable at the same sub-millisecond query speed as this repo's own 217, each one clearly labeled `REFERENCE ONLY -- NOT installed, NOT invocable` until it goes through the same individual promotion `ECC`'s security-scan checklist already did.

## Optional: OmniRoute AI gateway (`--with-omniroute`)

> Real-world install notes, troubleshooting, and model-reliability findings from actually running this: [OMNIROUTE.md](OMNIROUTE.md).

[OmniRoute](https://github.com/diegosouzapw/OmniRoute) is a self-hosted AI gateway — one OpenAI-compatible endpoint that routes across many LLM providers (including free tiers) with combo/fallback routing, response caching, token compression, and an optional MCP server. It is **not a `SKILL.md` skill**; it's a standalone server (~1GB installed) that listens on a local port. Because it's heavy and needs provider credentials to be useful, it's **off by default** — opt in:

```bash
bash setup.sh --with-omniroute      # macOS / Linux / Git Bash
```
```powershell
.\setup.ps1 -WithOmniroute          # Windows
```

The opt-in step is deliberately conservative:

1. **Checks free disk first** — aborts with a clear message if under ~6GB (a full disk is the #1 cause of failed installs).
2. **Installs resiliently** — serializes npm to a single connection (`--maxsockets=1`), which sidesteps the `ECONNRESET` resets that break parallel fetches, and verifies the linked binary rather than trusting npm's exit code. Re-run to resume from cache if the network drops.
3. **Binds to localhost only** — writes `OMNIROUTE_SERVER_HOST=127.0.0.1` to `~/.omniroute/.env`. OmniRoute's default is `0.0.0.0` (an unauthenticated gateway exposed to your whole LAN); loopback-only is the safe default for a same-machine setup.
4. **Wires OpenCode additively** — adds an `omniroute` provider to `~/.config/opencode/opencode.jsonc` (backing up any existing file first). It writes the block directly because OmniRoute's own `setup-opencode` command is broken in 3.8.x (an `@/shared` import error).

**After install — the parts that are yours to do:**

- **Start it:** `omniroute serve --daemon` (dashboard at `http://localhost:20128`).
- **Add provider keys** to route to paid providers: `omniroute setup --add-provider --provider openai --api-key <KEY>` (or via the dashboard). The setup script never enters keys for you. Until you add any, the free `ddgw/*` models work with no key.
- **Auth is off by default** (fine for a loopback-only server). Set an admin password via the dashboard if you want it locked down.
- **Node:** OmniRoute wants Node ≥22.22.2 or ≥24; it runs on older with a security warning. `scripts/upgrade-node-and-install-omniroute.ps1` (Windows, personal-maintenance — not part of onboarding) can upgrade Node and run the same resilient install.

**Manual OpenCode wiring** (if you skip the flag or want to do it by hand) — add to `~/.config/opencode/opencode.jsonc`:

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "provider": {
    "omniroute": {
      "npm": "@ai-sdk/openai-compatible",
      "name": "OmniRoute (local)",
      "options": { "baseURL": "http://localhost:20128/v1", "apiKey": "omniroute-local" },
      "models": {
        "auto/best-coding": { "name": "OmniRoute · Best Coding" },
        "auto/best-reasoning": { "name": "OmniRoute · Best Reasoning" },
        "ddgw/gpt-4o-mini": { "name": "OmniRoute · GPT-4o-mini (free)" }
      }
    }
  }
}
```

The `apiKey` is a placeholder — a localhost-only OmniRoute ignores it. The `auto/*` models pick the best available provider automatically; `ddgw/*` are free via DuckDuckGo and need no key.

## Not included (on purpose)

- `.credentials.json`, session history, telemetry, `stats-cache.json` — per-machine runtime state
- theme-factory, image-to-code, dedicated playwright/react-nextjs skills — didn't hold up against the real skills.sh registry
