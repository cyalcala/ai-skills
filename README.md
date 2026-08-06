# ai-skills

89 Claude Code skills + external tools, automated setup, any machine.

```bash
git clone https://github.com/cyalcala/ai-skills.git && cd ai-skills && bash setup.sh
```

On Windows (PowerShell):
```powershell
git clone https://github.com/cyalcala/ai-skills.git; cd ai-skills; .\setup.ps1
```

Or double-click `setup.cmd`.

That's it. The setup script detects your platform, installs everything, patches config paths for your machine, and prints a status report when done.

## What setup.sh does

1. **Copies 89 skills** to `~/.claude/skills/` (process, design, diagrams, quality, platform, specialty)
2. **Installs config** — `CLAUDE.md`, `settings.json` (hook paths auto-patched for your username), Superpowers `SessionStart` hook
3. **Syncs 8 registry skills** via `npx skills add` so they stay update-able through the CLI
4. **Installs external tools** — codeburn (token analytics), claude-mem (background memory), headroom (context compression)
5. **Verifies** everything landed and prints a ready/needs-attention/failed report

Backs up any existing `CLAUDE.md`/`settings.json` before overwriting. Safe to run multiple times.

### Flags

| Flag | Effect |
|---|---|
| `--skills-only` | Skip external tools (codeburn, claude-mem, headroom) |
| `--no-registry` | Skip `npx skills add` — skills work as static copies |
| `--force` | Overwrite config without backup |
| `--quiet` | Minimal output |

PowerShell equivalents: `-SkillsOnly`, `-NoRegistry`, `-Force`, `-Quiet`.

## Alternative: plugin marketplace

Inside Claude Code:
```
/plugin marketplace add cyalcala/ai-skills
```
Installs skills only (no external tools, no config patching).

## What's in here

| Path | What it is |
|---|---|
| `setup.sh` / `setup.ps1` / `setup.cmd` | Universal auto-setup (the main entry point) |
| `skills/` | All 89 skills, full content, dereferenced from symlinks |
| `config/CLAUDE.md` | Global user instructions loaded into every session |
| `config/settings.json` | Global Claude Code settings (hooks + enabled plugins) |
| `config/superpowers/` | SessionStart hook that primes every session to check skills first |
| `manifest/skill-lock.json` | Lock file tracking 8 registry-installed skills |
| `.claude-plugin/` | Plugin marketplace manifest for `/plugin marketplace add` |
| `CATALOG.md` | Full categorized index with overlap-resolution rules |
| `scripts/restore.sh` / `restore.ps1` | Legacy restore scripts (use `setup.sh` instead) |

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

## Not included (on purpose)

- `.credentials.json`, session history, telemetry, `stats-cache.json` — per-machine runtime state
- OmniRoute, theme-factory, image-to-code, dedicated playwright/react-nextjs skills — didn't hold up against the real registry
