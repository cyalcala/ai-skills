# ai-skills

89 skills, one install, **every AI coding tool**: Claude Code, Codex CLI, Kimi Code, OpenCode — plus a universal fallback location any future SKILL.md-compatible tool picks up automatically.

```bash
git clone https://github.com/cyalcala/ai-skills.git && cd ai-skills && bash setup.sh
```

On Windows (PowerShell):
```powershell
git clone https://github.com/cyalcala/ai-skills.git; cd ai-skills; .\setup.ps1
```

Or double-click `setup.cmd`.

That's it. One command detects your platform, detects which AI tools you have, installs all 89 skills into **all of them**, and prints a status report. Skills for tools you haven't installed yet are pre-staged — the moment you install Codex, Kimi, or OpenCode, the skills are already there waiting.

## Why this works across tools

`SKILL.md` is an open format ([agentskills.io](https://agentskills.io/specification)) — the same skill folder works unmodified in Claude Code, Codex CLI, Kimi Code, OpenCode, Gemini CLI, and more. No conversion needed. Each tool loads skill descriptions at startup and decides on its own when a skill applies — that part is universal. What's *not* universal is Claude Code's Superpowers hook (the mechanism that force-checks skills before every response) — that's a Claude Code-specific `settings.json` feature with no equivalent in the other three tools yet, so it stays Claude-only.

## What setup.sh does

1. **Detects installed tools** — checks for `codex`/`kimi`/`opencode` on PATH *and* for each tool's own config directory (catches tools installed but not on the current shell's PATH)
2. **Installs 89 skills to every tool**:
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

### Flags

| Flag | Effect |
|---|---|
| `--skills-only` | Skip external tools (codeburn, claude-mem, headroom) |
| `--no-registry` | Skip `npx skills add` — skills work as static copies |
| `--force` | Overwrite config without backup |
| `--quiet` | Minimal output |

PowerShell equivalents: `-SkillsOnly`, `-NoRegistry`, `-Force`, `-Quiet`.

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
| `skills/` | All 89 skills, full content, dereferenced from symlinks |
| `config/CLAUDE.md` | Global instructions for Claude Code specifically |
| `config/AGENTS.md` | Same instructions, tool-agnostic — goes to Codex, Kimi, OpenCode, and the universal `~/.agents/` location |
| `config/settings.json` | Global Claude Code settings (hooks + enabled plugins) — Claude-only |
| `config/superpowers/` | SessionStart hook that primes every session to check skills first — Claude-only |
| `manifest/skill-lock.json` | Lock file tracking 8 registry-installed skills |
| `.claude-plugin/` | Plugin marketplace manifest for `/plugin marketplace add` (Claude Code only) |
| `CATALOG.md` | Full categorized index with overlap-resolution rules |
| `scripts/restore.sh` / `restore.ps1` | Legacy Claude-only restore scripts (use `setup.sh` instead) |

## How the skill set is organized

See [`CATALOG.md`](CATALOG.md) for the full categorized index with overlap-resolution rules for every pair of skills whose triggers could collide.

- **Process / methodology** — Superpowers family (brainstorming, systematic-debugging, writing-plans, executing-plans, TDD, etc.) + ponytail minimalism enforcer
- **Design / frontend / UI** — frontend-design, brand-guidelines, shadcn, frontend-ui-engineering, impeccable, taste-skill, emil-design-eng, gsap-framer-scroll-animation, performance, accessibility, SEO
- **Diagrams / visual modeling** — 13+ skills: PlantUML (UML, architecture, cloud, network, bpmn, archimate, iot, security, data-analytics), excalidraw, graphviz, mindmap, canvas, vega, infographic, infocard
- **Quality / debugging / review** — code review, simplification, systematic debugging, triage, security hardening, docs/ADRs, task-observer
- **Platform / infra** — Cloudflare (Workers, Durable Objects, wrangler, Agents SDK), Supabase, git workflow, CI/CD, find-docs
- **Specialty** — HeyGen video/avatar, graphify, llm-council, darwin-skill, claude-code-setup
- **External tools** — codeburn, claude-mem, headroom

## Skills list (89)

<details>
<summary>Click to expand full list</summary>

accessibility, agents-sdk, analyze-github-action-logs, api-and-interface-design, archimate, architecture, astro-developer, astro-pr-writer, best-practices, bpmn, brainstorming, brand-guidelines, browser-testing-with-devtools, canvas, ci-cd-and-automation, claude-code-setup, cloud, cloudflare, cloudflare-email-service, code-review-and-quality, code-simplification, context-engineering, core-web-vitals, darwin-skill, data-analytics, debugging-and-error-recovery, deprecation-and-migration, dispatching-parallel-agents, documentation-and-adrs, durable-objects, emil-design-eng, excalidraw-diagram-generator, executing-plans, find-docs, find-skills, finishing-a-development-branch, frontend-design, frontend-ui-engineering, git-workflow-and-versioning, graphify, graphviz, gsap-framer-scroll-animation, heygen-avatar, heygen-translate, heygen-video, idea-refine, impeccable, incremental-implementation, infocard, infographic, iot, llm-council, mindmap, mviz, network, performance, performance-optimization, planning-and-task-breakdown, ponytail, receiving-code-review, requesting-code-review, sandbox-sdk, security, security-and-hardening, seo, shadcn, shipping-and-launch, source-driven-development, spec-driven-development, subagent-driven-development, supabase, supabase-postgres-best-practices, systematic-debugging, task-observer, taste-skill, test-driven-development, triage, uml, using-agent-skills, using-git-worktrees, using-superpowers, vega, verification-before-completion, web-perf, web-quality-audit, workers-best-practices, wrangler, writing-plans, writing-skills

</details>

## External tools

| Tool | What it does | Installed by setup.sh |
|---|---|---|
| `codeburn` | Token/cost dashboard from local session data | `npm i -g codeburn` |
| `claude-mem` | Background memory — auto-injects project knowledge on second session | `npx @anthropic/claude-mem install` |
| `headroom` | Context-compression MCP server | `pip install "headroom-ai[all]"` |
| `claude-code-setup` | Official Anthropic plugin — analyzes project, recommends automations | Included in `skills/` |

External tools (codeburn, claude-mem, headroom) are Claude Code-specific — they don't have Codex/Kimi/OpenCode equivalents.

### Reference only — not installed by setup.sh

| Tool | What it does | Source |
|---|---|---|
| [OmniRoute](https://github.com/diegosouzapw/OmniRoute) | Self-hosted AI gateway — one OpenAI-compatible endpoint that routes across 290+ LLM providers (90+ free tiers), with combo/fallback routing, response caching, token compression, and an optional MCP server. Point any CLI's base URL at it once configured. | `npm install -g omniroute` |

OmniRoute is **not a `SKILL.md` skill** — it's a standalone gateway server that listens on a local port and can optionally do transparent MITM/TPROXY traffic interception for tools that ignore proxy env vars. It needs its own setup (`omniroute setup`, provider credentials) to be useful, so it's documented here as a pointer rather than auto-installed. Install and configure it yourself if you want it: `npm install -g omniroute`, then `omniroute` to start the dashboard at `http://localhost:20128`.

## Not included (on purpose)

- `.credentials.json`, session history, telemetry, `stats-cache.json` — per-machine runtime state
- theme-factory, image-to-code, dedicated playwright/react-nextjs skills — didn't hold up against the real skills.sh registry
