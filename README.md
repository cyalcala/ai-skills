# ai-skills

Personal backup of my full [Claude Code](https://claude.com/claude-code) skill setup — every skill installed globally (`~/.claude/skills`), the config that wires them together, external tools, and the tooling needed to reproduce the whole thing on a fresh machine.

This is a personal backup/reference repo, not a redistributable skill pack. Skills sourced from the [skills.sh](https://skills.sh/) registry keep their own licenses and upstream attribution — see [`manifest/skill-lock.json`](manifest/skill-lock.json) and the **Source** column in [`CATALOG.md`](CATALOG.md) for where each one actually comes from.

This repo is also a **Claude Code plugin marketplace** — you can install it directly with `/plugin marketplace add cyalcala/ai-skills` inside Claude Code.

## What's in here

| Path | What it is |
|---|---|
| `skills/` | All 88 installed skills, full content (registry-installed ones are dereferenced from symlinks so this repo is self-contained) |
| `config/CLAUDE.md` | Global user instructions loaded into every session |
| `config/settings.json` | Global Claude Code settings (hooks config + enabled plugins) |
| `config/superpowers/` | The Superpowers hook framework — the `SessionStart` hook that primes every session to check skills before acting, plus its `using-superpowers` skill |
| `manifest/skill-lock.json` | Lock file from the `npx skills` CLI — tracks the 8 skills installed from the skills.sh registry (source repo, exact commit hash, install date) |
| `.claude-plugin/` | Plugin marketplace manifest — makes this repo installable via `/plugin marketplace add` |
| `CATALOG.md` | Every skill, categorized, with a one-line description and overlap-resolution notes for skills whose triggers could otherwise collide |
| `scripts/restore.sh` / `scripts/restore.ps1` | One-shot restore onto a new machine (macOS/Linux/Git-Bash and native Windows) |

## Restore on a new machine

### Option A: Plugin marketplace (quickest)

Inside Claude Code:
```
/plugin marketplace add cyalcala/ai-skills
```

### Option B: Full restore script

```bash
git clone https://github.com/cyalcala/ai-skills.git
cd ai-skills
bash scripts/restore.sh
```

On native Windows PowerShell:

```powershell
git clone https://github.com/cyalcala/ai-skills.git
cd ai-skills
.\scripts\restore.ps1
```

This copies everything into `~/.claude/`. The script backs up any existing `CLAUDE.md`/`settings.json` before overwriting rather than silently clobbering them. After restoring, optionally re-run the `npx skills add ...` commands the script prints so the 8 registry-sourced skills stay update-able through the CLI instead of being static copies.

### Post-restore: external tools

These aren't part of the skill restore — install them separately:

```bash
# Codeburn — token/cost dashboard (local, no API keys)
npm install -g codeburn

# Claude-mem — background memory service
npx @anthropic/claude-mem install
# Then start the worker: npx claude-mem start

# Headroom — context-compression MCP server
pip install "headroom-ai[all]"
# Then register it (must be done OUTSIDE a Claude Code session):
headroom mcp install

# Claude Code Setup — official Anthropic project analyzer plugin
claude plugin marketplace add anthropics/claude-plugins-official
# Then inside Claude Code: /plugin install claude-code-setup
```

**Not included on purpose:** `.credentials.json` (Claude Code auth), session/telemetry/task history, and `stats-cache.json`. None of that is skill configuration — it's per-machine runtime state that shouldn't be shared or committed.

## How the skill set is organized

See [`CATALOG.md`](CATALOG.md) for the full categorized index. Rough shape:

- **Process / methodology** — the Superpowers family (`brainstorming`, `systematic-debugging`, `writing-plans`, `executing-plans`, `test-driven-development`, etc.) that governs *how* work gets approached before any domain skill kicks in, plus `ponytail` as a cross-cutting minimalism enforcer
- **Design / frontend / UI** — `frontend-design`, `brand-guidelines`, `shadcn`, `frontend-ui-engineering`, `impeccable`, `taste-skill`, `emil-design-eng`, `gsap-framer-scroll-animation`, plus performance/accessibility/SEO
- **Diagrams / visual modeling** — 13+ skills covering PlantUML-style diagrams (architecture, cloud, network, uml, bpmn, archimate, iot, security, data-analytics...) plus the newer `excalidraw-diagram-generator` for hand-drawn/sketch style
- **Quality / debugging / review** — code review, simplification, systematic debugging, triage, security hardening, docs/ADRs
- **Platform / infra** — Cloudflare (Workers, Durable Objects, wrangler, Agents SDK...), Supabase, git workflow, CI/CD, `find-docs` for live library documentation lookups
- **Specialty** — HeyGen video/avatar tools, `graphify`, `llm-council`, `darwin-skill`
- **External tools** — `codeburn` (token analytics), `claude-mem` (background memory), `headroom` (context compression), `claude-code-setup` (official Anthropic project analyzer plugin)

## Recently added (this backup cycle)

**Skills** — vetted against the live [skills.sh](https://skills.sh/) registry, install counts and sources checked directly:

| Skill | Source | Installs |
|---|---|---|
| `frontend-design` | `anthropics/skills` (official) | 738.9K |
| `brand-guidelines` | `anthropics/skills` (official) | 72.5K — applies **Anthropic's own** brand kit, not a generic bring-your-own-brand tool |
| `shadcn` | `shadcn/ui` (official) | 266.2K |
| `excalidraw-diagram-generator` | `github/awesome-copilot` (official GitHub org) | 27.3K |
| `find-docs` | `upstash/context7` (official) | live docs/API lookup, complements `source-driven-development` |
| `gsap-framer-scroll-animation` | `github/awesome-copilot` (official GitHub org) | lower-confidence pick (~2.8K), kept for scroll/animation coverage |
| `ponytail` | `dietrichgebert/ponytail` | "lazy senior dev" minimalism enforcer — YAGNI ladder, 3 intensity levels |

**External tools** — installed separately, not skill-based:

| Tool | Install | What it does |
|---|---|---|
| `codeburn` | `npm i -g codeburn` | Token/cost dashboard from local session data |
| `claude-mem` | `npx @anthropic/claude-mem install` | Background memory service, auto-injects project knowledge |
| `headroom` | `pip install "headroom-ai[all]"` | Context-compression MCP server (needs manual `headroom mcp install` from a fresh terminal) |
| `claude-code-setup` | `/plugin install claude-code-setup` | Official Anthropic plugin — analyzes your project and recommends MCP, skills, hooks, subagents |

Deliberately **not** installed: several skills/repos referenced in secondhand "must-have Claude skills" roundups didn't hold up against the real registry — either no reputable source, trivial install counts (<300), or redundant with something already in this set (e.g. dedicated `playwright`/react-nextjs skills, `theme-factory`, `image-to-code`, OmniRoute).
