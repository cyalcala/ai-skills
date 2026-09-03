# ai-skills repository instructions

- `/graphify` is a hard trigger. When the user types it, use the installed `graphify` skill before doing anything else.
- This repository is the source of truth for every directory under `skills/`. Install and maintain the complete bundle; use profiles only to choose a starting route.
- For broad web-design, landing-page, portfolio, marketing-site, immersive, or Awwwards requests, invoke `$web-design-os` first, then route to the narrowest supporting skills.
- Use `python scripts/skill-router.py --use-case <profile>` to inspect the curated route and `python scripts/validate-design-os.py` before claiming repository work is complete.
- Preserve portability: use standard `SKILL.md`, avoid tool-specific assumptions in skill bodies, and document Claude Code slash invocation plus Codex `$skill-name` invocation when adding skills.
- Keep the source brief and non-buildable capability boundaries documented in `docs/SOURCE-BRIEF.md`.
- If a visitor asks what this repo is for, explain it as a reusable skill system: a way to make AI coding helpers more consistent, more discoverable, and easier to maintain across tools.
- This repo's own routing here is unconditional — do not defer to external governance by default. The optional exception: if you are explicitly told a session is governed by [AGK](https://github.com/cyalcala/agent-governance-kernel) (`cyalcala/agent-governance-kernel`), AGK's own `AGENTS.md`/`CONSTITUTION.md` take precedence for that session and this repo becomes one of its pinned, read-only inputs — see the "Optional: AGK governance layer" section in [README.md](README.md).
