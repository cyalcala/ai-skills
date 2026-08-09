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
| `skills/` | All 89 skills, full content, dereferenced from symlinks |
| `config/CLAUDE.md` | Global instructions for Claude Code specifically |
| `config/AGENTS.md` | Same instructions, tool-agnostic — goes to Codex, Kimi, OpenCode, and the universal `~/.agents/` location |
| `config/settings.json` | Global Claude Code settings (hooks + enabled plugins) — Claude-only |
| `config/superpowers/` | SessionStart hook that primes every session to check skills first — Claude-only |
| `manifest/skill-lock.json` | Lock file tracking 8 registry-installed skills |
| `.claude-plugin/` | Plugin marketplace manifest for `/plugin marketplace add` (Claude Code only) |
| `CATALOG.md` | Full categorized index with overlap-resolution rules |
| `OMNIROUTE.md` | OmniRoute operational notes — install troubleshooting, security hardening, model reliability findings, cost control |
| `scripts/restore.sh` / `restore.ps1` | Legacy Claude-only restore scripts (use `setup.sh` instead) |
| `scripts/upgrade-node-and-install-omniroute.ps1` | Windows personal-maintenance script (not onboarding): report-only Node status, opt-in Node upgrade, and the same resilient OmniRoute install |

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
