---
name: ecc-security-scan
description: "Scan Claude Code configuration (.claude/ directory) for security vulnerabilities using AgentShield. Checks CLAUDE.md, settings.json, MCP servers, hooks, and agent definitions for hardcoded secrets, permission issues, and injection risks."
version: 1.0.0
triggers:
  - /security-scan
  - /ecc-scan
  - scan security
  - audit config
  - agentshield
source: https://github.com/affaan-m/ECC
---

# ECC Security Scan

Audit your Claude Code configuration for security issues using AgentShield.

## When to Activate

- Setting up a new Claude Code project
- After modifying `.claude/settings.json`, `CLAUDE.md`, or MCP configs
- Before committing configuration changes
- When onboarding to a new repository with existing Claude Code configs
- Periodic security hygiene checks

## What It Scans

| File | Checks |
|------|--------|
| `CLAUDE.md` | Hardcoded secrets, auto-run instructions, prompt injection patterns |
| `settings.json` | Overly permissive allow lists, missing deny lists, dangerous bypass flags |
| `mcp.json` | Risky MCP servers, hardcoded env secrets, npx supply chain risks |
| `hooks/` | Command injection via interpolation, data exfiltration, silent error suppression |
| `agents/*.md` | Unrestricted tool access, prompt injection surface, missing model specs |

## Prerequisites

```bash
npm install -g ecc-agentshield
```

## Usage

### Basic Scan

```bash
npx ecc-agentshield scan
npx ecc-agentshield scan --path /path/to/.claude
npx ecc-agentshield scan --min-severity medium
```

### Output Formats

```bash
npx ecc-agentshield scan                          # Terminal (default)
npx ecc-agentshield scan --format json             # JSON for CI/CD
npx ecc-agentshield scan --format markdown         # Documentation
npx ecc-agentshield scan --format html > report.html  # HTML report
```

### Auto-Fix

```bash
npx ecc-agentshield scan --fix
```

Applies safe fixes only: replaces hardcoded secrets with env var references, tightens wildcard permissions. Never modifies manual-only suggestions.

### Deep Analysis (Opus)

```bash
export ANTHROPIC_API_KEY=your-key
npx ecc-agentshield scan --opus --stream
```

Runs three-agent adversarial pipeline:
1. **Attacker (Red Team)** — finds attack vectors
2. **Defender (Blue Team)** — recommends hardening
3. **Auditor (Final Verdict)** — synthesizes both perspectives

### Initialize Secure Config

```bash
npx ecc-agentshield init
```

Creates secure `settings.json`, `CLAUDE.md`, and `mcp.json` scaffold.

## Severity Grades

| Grade | Score | Meaning |
|-------|-------|---------|
| A | 90-100 | Secure configuration |
| B | 75-89 | Minor issues |
| C | 60-74 | Needs attention |
| D | 40-59 | Significant risks |
| F | 0-39 | Critical vulnerabilities |

## What to Fix First

### Critical (fix immediately)
- Hardcoded API keys or tokens in config files
- `Bash(*)` in the allow list (unrestricted shell access)
- Command injection in hooks via `${file}` interpolation
- Shell-running MCP servers

### High (fix before production)
- Auto-run instructions in CLAUDE.md (prompt injection vector)
- Missing deny lists in permissions
- Agents with unnecessary Bash access

### Medium (recommended)
- Silent error suppression in hooks (`2>/dev/null`, `|| true`)
- Missing PreToolUse security hooks
- `npx -y` auto-install in MCP server configs

## GitHub Actions Integration

```yaml
- uses: affaan-m/agentshield@v1
  with:
    path: '.'
    min-severity: 'medium'
    fail-on-findings: true
```

## Provenance

Adapted from ECC's `skills/security-scan/SKILL.md` (source: `affaan-m/ECC`). [AGK](https://github.com/cyalcala/agent-governance-kernel) independently pins that same upstream file, by raw-byte hash at release `v2.2.0`, as its first "specialist capability" guidance source — see [`providers/guidance-sources.lock.json`](https://github.com/cyalcala/agent-governance-kernel/blob/main/providers/guidance-sources.lock.json) and [ADR-0007](https://github.com/cyalcala/agent-governance-kernel/blob/main/decisions/ADR-0007-first-pinned-specialist-capability.md) there. This skill is a paraphrased adaptation, not the pinned bytes; treat AGK's lock as the provenance record of record if the two ever diverge.
