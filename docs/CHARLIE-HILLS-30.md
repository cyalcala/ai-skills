# Charlie Hills' 30 Things to Install into Claude

Audit and installation record. Each item triaged, categorized, and either installed, documented as reference, or skipped with reason.

## Summary

| Category | Installed | Reference Only | Already Present | Skipped |
|----------|-----------|----------------|-----------------|---------|
| Harness | 1 | 2 | 1 | 2 |
| Skills | 2 | 2 | 2 | 0 |
| Memory | 1 | 0 | 1 | 1 (graphfly=graphify) |
| Tools | 2 | 4 | 0 | 2 |
| Cost | 2 | 1 | 1 | 1 |
| **Total** | **8** | **9** | **5** | **6** + 2 not found |

---

## Harness — what it does before it tunes

### 1. superpowers
- **Status:** ALREADY INSTALLED
- **What:** Plans and debugs before it writes
- **Location:** `~/.claude/superpowers/` (hooks + skills)

### 2. ECC (Enhanced Claude Code)
- **Status:** INSTALLED (security-scan extract)
- **What:** Harness tuning + AgentShield security scanner
- **Repo:** https://github.com/affaan-m/ECC
- **Installed as:** `skills/ecc-security-scan/SKILL.md` — the security scanner portion
- **Why extract only:** Full ECC is an opinionated harness config; security scanning is the unique value-add not covered by existing skills

### 3. karpathy-skills
- **Status:** INSTALLED
- **What:** Four coding discipline principles from Andrej Karpathy (202.6k stars)
- **Repo:** https://github.com/multica-ai/andrej-karpathy-skills
- **Installed as:** `skills/karpathy-skills/SKILL.md`
- **Principles:** Think Before Coding, Simplicity First, Surgical Changes, Goal-Driven Execution

### 4. gstack
- **Status:** REFERENCE ONLY
- **What:** 23 opinionated tools in one setup by Garry Tan
- **Repo:** https://github.com/garrytan/gstack
- **Why reference:** Most of its 23 skills overlap with our existing 211. Notable unique features: `/codex` for independent OpenAI cross-review, `/careful` and `/freeze` safety guards
- **Install if wanted:** `git clone https://github.com/garrytan/gstack && cd gstack && ./setup`

### 5. pamelai
- **Status:** NOT FOUND
- **What:** "Saves nothing, writes one line"
- **Notes:** No GitHub repo found matching this name. May be fabricated or too obscure to locate.

### 6. learn-claude-code
- **Status:** REFERENCE ONLY
- **What:** Nano agent harness built from scratch in Bash for learning
- **Repo:** https://github.com/shareAI-lab/learn-claude-code
- **Why reference:** Educational tool for understanding Claude Code internals, not production tooling

---

## Skills — the jobs it repeats

### 7. anthropic-skills (Anthropic's own skill library)
- **Status:** ALREADY INSTALLED
- **What:** Anthropic's official skill library
- **Installed as:** 11 skills via claude.ai (ai-ad-agency-generate, morning, skill-creator, canvas-design, xlsx, pptx, pdf, docx, no-ai-slop, i-have-adhd, explain-usage)

### 8. ui-pro-max
- **Status:** INSTALLED
- **What:** Searchable design intelligence — 79 styles, 192 product palettes, 74 font pairings, 119 UX guidelines
- **Repo:** https://github.com/nextlevelbuilder/ui-ux-pro-max-skill
- **Installed as:** `skills/ui-pro-max/SKILL.md`
- **Note:** Full search database (Python scripts + CSV data) requires plugin install from source repo

### 9. taste-skill
- **Status:** ALREADY INSTALLED
- **What:** Makes a page look expensive
- **Location:** `skills/taste-skill/SKILL.md`

### 10. awesome-claude-skills
- **Status:** REFERENCE ONLY
- **What:** Curated list of SKILL.md skills
- **Repo:** https://github.com/travisvn/awesome-claude-skills
- **Why reference:** Discovery index, not installable code

### 11. embosion/agents
- **Status:** NOT FOUND
- **What:** "A marketplace of ready-made agents"
- **Notes:** No repo at `github.com/embosion/agents`. May be misspelled. Closest match: `wshobson/agents` (200+ agents/skills marketplace)

### 12. claude-plugins
- **Status:** REFERENCE ONLY
- **What:** Anthropic's official plugin directory
- **Repo:** https://github.com/anthropics/claude-plugins-official
- **Install individual plugins:** `/plugin install {name}@claude-plugins-official` within Claude Code

---

## Memory — what survives the session

### 13. graphfly
- **Status:** SKIPPED (graphify already installed)
- **What:** Turns a codebase into a map
- **Notes:** "Graphfly" name not found; the actual tool is **Graphify** at https://github.com/Graphify-Labs/graphify. Already installed as `skills/graphify/SKILL.md`

### 14. claude-mem
- **Status:** ALREADY INSTALLED
- **What:** Keeps context across every session
- **Installed as:** Plugin (`claude-mem@thedotmack` in settings.json)

### 15. codegraph
- **Status:** INSTALLED (CLI + MCP server)
- **What:** Indexes your code into SQLite knowledge graph with FTS5, auto-syncs on file changes
- **Repo:** https://github.com/colbymchenry/codegraph
- **Installed as:** `npm install -g codegraph` (v1.0.0)
- **MCP setup:** See MCP Configuration Reference below
- **Impact:** Benchmarked at 88% fewer tool calls and 62% fewer tokens

### 16. repomix
- **Status:** INSTALLED (CLI)
- **What:** Packs a whole repo into one AI-friendly text file with token counts
- **Repo:** https://github.com/yamadashy/repomix
- **Installed as:** `npm install -g repomix` (v1.18.0)
- **Usage:** `repomix` in project root, or `repomix --include "src/**/*.ts"`

### 17. planning-with-files
- **Status:** INSTALLED
- **What:** Persistent file-based planning that survives context loss and /clear
- **Repo:** https://github.com/OthmanAdi/planning-with-files
- **Installed as:** `skills/planning-with-files/SKILL.md` (v3.10.0 methodology)
- **Note:** Full hook automation requires plugin install: `npx skills add OthmanAdi/planning-with-files`

---

## Tools — what reaches past the terminal

### 18. firesearch
- **Status:** REFERENCE ONLY
- **What:** Web scraping/search via Firecrawl MCP server
- **Repo:** https://github.com/firecrawl/firecrawl-mcp-server
- **Why reference:** Requires Firecrawl API key (free tier available). See MCP config below.

### 19. cc-switch
- **Status:** REFERENCE ONLY
- **What:** Switch between Claude Code, Codex, Gemini CLI, and more
- **Repo:** https://github.com/SaladDay/cc-switch-cli (CLI) / https://github.com/farion1231/cc-switch (desktop)
- **Why reference:** Useful only when actively switching between multiple AI coding CLIs
- **Install if wanted:** `npm install -g cc-switch-cli`

### 20. awesome-mcp-servers
- **Status:** REFERENCE ONLY
- **What:** Every MCP server, listed (400+ across 34 categories)
- **Repo:** https://github.com/punkpeye/awesome-mcp-servers
- **Why reference:** Discovery resource, not installable code

### 21. muttics (Multica)
- **Status:** REFERENCE ONLY
- **What:** Kanban that assigns issues to 20+ agent CLIs
- **Repo:** https://github.com/multica-ai/multica
- **Why reference:** Standalone desktop/web app, requires separate setup at multica.ai

### 22. claude-code-router
- **Status:** SKIPPED
- **What:** Route each task to the right model via local proxy
- **Repo:** https://github.com/musistudio/claude-code-router
- **Why skip:** Niche proxy setup; model routing handled natively by Claude Code's `/model` command

### 23. playwright-mcp
- **Status:** INSTALLED (reference config)
- **What:** Real browser automation via accessibility tree (Microsoft official)
- **Repo:** https://github.com/microsoft/playwright-mcp
- **Install:** `npx @playwright/mcp@latest` — see MCP config below

### 24. github-mcp
- **Status:** INSTALLED (reference config)
- **What:** Full GitHub API access through MCP (GitHub official)
- **Repo:** https://github.com/github/github-mcp-server
- **Install:** Remote at `https://api.githubcopilot.com/mcp/` — see MCP config below

### 25. vibe-kanban
- **Status:** REFERENCE ONLY
- **What:** Kanban board with integrated agent workspaces
- **Repo:** https://github.com/BloopAI/vibe-kanban
- **Why reference:** Standalone web app, requires separate clone and setup

---

## Cost — what it costs to run

### 26. system-prompts-ai
- **Status:** REFERENCE ONLY
- **What:** Real system prompts from 30+ AI tools, collected
- **Repo:** https://github.com/x1xhlol/system-prompts-and-models-of-ai-tools
- **Why reference:** Research/study material, not functional tooling

### 27. caveman
- **Status:** INSTALLED
- **What:** Ultra-compressed communication mode, 65% output token reduction
- **Repo:** https://github.com/JuliusBrussee/caveman
- **Installed as:** `skills/caveman/SKILL.md` (6 intensity levels: lite/full/ultra/wenyan-lite/wenyan-full/wenyan-ultra)
- **Usage:** Say "caveman mode" or `/caveman`. Stop with "stop caveman" or "normal mode"

### 28. best-practice
- **Status:** ALREADY INSTALLED
- **What:** Vibe coding to agentic engineering practices
- **Location:** `skills/best-practices/SKILL.md`

### 29. codex-plugin-cc
- **Status:** SKIPPED
- **What:** Runs Codex review/delegation inside Claude Code
- **Repo:** https://github.com/openai/codex-plugin-cc
- **Why skip:** Requires ChatGPT subscription or OpenAI API key
- **Install if wanted:** Install as Claude Code plugin

### 30. claude-hud
- **Status:** INSTALLED (reference)
- **What:** Real-time HUD showing context usage, tool activity, and cost
- **Repo:** https://github.com/jarrodwatts/claude-hud
- **Installed as:** `skills/claude-hud/SKILL.md` (reference) + plugin install recommended
- **Install plugin:** `claude plugin install claude-hud`

---

## MCP Configuration Reference

Add to `~/.claude/.mcp.json` or project `.mcp.json`:

### Playwright MCP (Microsoft official)

```json
{
  "mcpServers": {
    "playwright": {
      "command": "npx",
      "args": ["@playwright/mcp@latest"]
    }
  }
}
```

### GitHub MCP (GitHub official)

```json
{
  "mcpServers": {
    "github": {
      "url": "https://api.githubcopilot.com/mcp/",
      "headers": {
        "Authorization": "Bearer ${GITHUB_TOKEN}"
      }
    }
  }
}
```

### Codegraph MCP

```json
{
  "mcpServers": {
    "codegraph": {
      "command": "codegraph",
      "args": ["mcp"]
    }
  }
}
```

### Firecrawl MCP (requires API key)

```json
{
  "mcpServers": {
    "firecrawl": {
      "command": "npx",
      "args": ["-y", "firecrawl-mcp"],
      "env": {
        "FIRECRAWL_API_KEY": "${FIRECRAWL_API_KEY}"
      }
    }
  }
}
```

---

## CLI Tools Installed Globally

| Tool | Version | Command | Purpose |
|------|---------|---------|---------|
| repomix | 1.18.0 | `repomix` | Pack repo into one AI-friendly file |
| codegraph | 1.0.0 | `codegraph` | Index code into queryable knowledge graph |

## New Skills Added to Repository

| Skill | Directory | Source | Lines |
|-------|-----------|--------|-------|
| karpathy-skills | `skills/karpathy-skills/` | multica-ai/andrej-karpathy-skills | ~80 |
| ui-pro-max | `skills/ui-pro-max/` | nextlevelbuilder/ui-ux-pro-max-skill | ~120 |
| planning-with-files | `skills/planning-with-files/` | OthmanAdi/planning-with-files | ~160 |
| caveman | `skills/caveman/` | JuliusBrussee/caveman | ~100 |
| ecc-security-scan | `skills/ecc-security-scan/` | affaan-m/ECC | ~90 |
| claude-hud | `skills/claude-hud/` | jarrodwatts/claude-hud | ~40 |

Total: 6 new skills, bringing repository count from 211 to 217.
