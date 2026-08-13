# Skills Setup Audit — August 13, 2026

Audit of the ai-skills repository against the official Claude Code skills
documentation at `code.claude.com/docs/en/skills` (v2.1.218+).

## Compliance Status

**Overall: Passing** — 99 skills, 9 use-case profiles, zero validation errors.

## What Was Fixed

### 1. Invalid frontmatter field: `tools` → `allowed-tools`

`skills/claude-code-setup/skills/claude-automation-recommender/SKILL.md` used
`tools: Read, Glob, Grep, Bash` — not a recognized field. Changed to
`allowed-tools:`, the official field name that pre-approves tools for the turn.

### 2. Non-standard frontmatter fields moved to `metadata:`

Per the official spec, only these top-level fields are recognized:
`name`, `description`, `when_to_use`, `argument-hint`, `arguments`,
`disable-model-invocation`, `user-invocable`, `allowed-tools`,
`disallowed-tools`, `model`, `effort`, `context`, `agent`, `background`,
`hooks`, `paths`, `shell`, `metadata`, `license`, `compatibility`.

Moved to `metadata:` (free-form map Claude Code ignores):
- `cloudflare`: `references` → `metadata.references`
- `heygen-avatar`: `version` → `metadata.version`
- `heygen-translate`: `version` + `homepage` → `metadata.version`, `metadata.homepage`
- `heygen-video`: `version` + `homepage` → `metadata.version`, `metadata.homepage`
- `impeccable`: `version` → `metadata.version`

### 3. Deprecated settings removed from `config/settings.json`

- Removed `enableWorkflows` (not a valid field; the inverse `disableWorkflows` is current)
- Removed `skipWorkflowUsageWarning` (not documented in the current settings schema)
- Made the hook path portable with `~/.claude/` placeholder (setup script patches it)

### 4. Setup scripts: `synced/` reserved folder protection

Claude Code reserves `~/.claude/skills/synced/` for skills synced from
claude.ai accounts. Updated both `setup.sh` and `setup.ps1` to:
- Skip the `synced` directory when copying skills
- Preserve existing `synced/` symlinks instead of removing them

### 5. Validation script enhanced

`scripts/validate-design-os.py` now checks:
- Reserved folder names (`synced`)
- Unknown frontmatter fields against the official spec (as warnings)
- All existing checks (name format, folder match, profiles, manifest JSON)

### 6. Project-level `.claude/settings.json` added

Added permissions for common repo operations (running validation scripts,
reading SKILL.md files, git commands).

### 7. Global `~/.claude/settings.json` re-populated

Was empty; now populated from the corrected `config/settings.json` with
machine-specific hook paths patched.

## Architecture Alignment

### What matches official best practices

| Practice | Status |
| --- | --- |
| Skills in `~/.claude/skills/<name>/SKILL.md` | Yes — 99 skills installed |
| Every SKILL.md has `name` + `description` frontmatter | Yes |
| Folder name matches `name` field | Yes (1 documented exception: taste-skill) |
| Names are lowercase-hyphenated | Yes |
| No duplicate names | Yes |
| Cross-tool portability (Codex, Kimi, OpenCode) | Yes — setup deploys everywhere |
| Registry-backed skills tracked in lock file | Yes — 9 skills in `skill-lock.json` |
| Use-case profiles for routing | Yes — 9 profiles |
| Validation script runs pre-commit | Yes |
| Supporting files in skill subdirectories | Yes (impeccable, cloudflare, etc.) |

### Frontmatter fields used across the bundle

| Field | Count | Notes |
| --- | --- | --- |
| `name` | 99 | Required — all skills have it |
| `description` | 99 | Recommended — all skills have it |
| `allowed-tools` | 5 | impeccable, shadcn, heygen-video, heygen-avatar, claude-automation-recommender |
| `argument-hint` | 4 | impeccable, heygen-avatar, heygen-translate, heygen-video |
| `user-invocable` | 2 | impeccable, shadcn |
| `license` | 4+ | impeccable, humanizer, accessibility, etc. |
| `metadata` | 6 | humanizer, cloudflare, heygen-*, impeccable |

### Fields available but not yet used

These are valid per the Aug 2026 spec and could enhance specific skills:

| Field | Potential use |
| --- | --- |
| `when_to_use` | Add secondary triggers beyond `description` (1,536-char combined cap) |
| `disable-model-invocation` | Deploy, commit, or destructive workflow skills |
| `disallowed-tools` | Background/loop skills that shouldn't prompt the user |
| `context: fork` | Research-heavy skills that benefit from isolated context |
| `agent` | Pair with `context: fork` to use Explore/Plan agents |
| `effort` | High-reasoning skills like architecture or security review |
| `paths` | File-type-specific skills (e.g., activate only for `.tsx` files) |
| `shell: powershell` | Cross-platform skills with injected commands |
| `background: false` | Forked skills that should block until complete |

### Agent Skills spec compatibility

For skills uploaded to claude.ai or packaged via the Skills API, only six
fields are allowed: `name`, `description`, `license`, `compatibility`,
`metadata`, `allowed-tools`. All other fields cause a hard error.

Current bundle status: most skills use only `name` + `description`, so they
are spec-compatible. Skills with `argument-hint`, `user-invocable`, or `hooks`
would need those fields removed before upload.

## Directory Structure Reference

```
~/.claude/
├── CLAUDE.md                          ← from config/CLAUDE.md
├── settings.json                      ← from config/settings.json (patched)
├── superpowers/                       ← from config/superpowers/
│   ├── session-start-hook.mjs
│   ├── hooks/
│   └── skills/using-superpowers/
├── skills/                            ← from skills/ (99 dirs)
│   ├── web-design-os/SKILL.md
│   ├── graphify/SKILL.md
│   ├── ...
│   └── synced/                        ← RESERVED (Claude Code managed)

~/.agents/skills/                      ← universal fallback (same 99)
~/.codex/skills/                       ← Codex CLI (same 99)
~/.kimi-code/skills/                   ← Kimi Code (same 99)
~/.config/opencode/skills/             ← OpenCode (same 99)
```

## Key Version Requirements

- Claude Code v2.1.196+: `${CLAUDE_PROJECT_DIR}`, `/verify`, `/run`
- Claude Code v2.1.199+: skill stacking, `skillOverrides`
- Claude Code v2.1.202+: re-invocation dedup
- Claude Code v2.1.203+: nested skill qualified names
- Claude Code v2.1.218+: `background: false`, boolean field flexibility
- Claude Code v2.1.227+: `synced/` reserved folder name
