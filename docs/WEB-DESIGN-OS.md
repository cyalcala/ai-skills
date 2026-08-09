# Web Design OS

This repository is a portable source of truth for the complete skill bundle. The nine focused skills added for ambitious, sensible web work are:

`web-design-os`, `experience-architect`, `visual-qa`, `creative-tech-selection`, `cinematic-storytelling`, `ai-asset-pipeline`, `3d-web-experience`, `generative-interaction`, and `award-critique`.

They are deliberately composable with the existing design, frontend, accessibility, performance, SEO, browser-testing, and implementation skills. They do not pretend to provide native image/video generation, Figma sync, multiplayer design, a visual timeline editor, or an FPS preview. They encode the durable workflows around those ideas: asset manifests, explicit provider boundaries, progressive fallbacks, performance budgets, and evidence-based critique.

## Invoke by use case

From the repository root:

```bash
python scripts/skill-router.py --list
python scripts/skill-router.py --use-case web-design
python scripts/skill-router.py --use-case immersive-web --json
python scripts/skill-router.py --all
python scripts/validate-design-os.py
python scripts/update-registry-skills.py --check
```

In Claude Code, invoke `/web-design-os` or `/award-critique`. In Codex and other `SKILL.md` tools, invoke `$web-design-os` or `$award-critique`. The local `AGENTS.md` and `CLAUDE.md` files route broad web requests into this pipeline while preserving the `/graphify` rule.

## Install everywhere

The existing setup scripts install every directory under `skills/` into Claude Code, Codex, Kimi Code, OpenCode, and the universal `~/.agents/skills/` fallback. Run:

```bash
bash setup.sh --skills-only --no-registry
```

On Windows PowerShell:

```powershell
.\setup.ps1 -SkillsOnly -NoRegistry
```

The setup is additive and backs up differing global configuration files before replacement. The GitHub workflow checks registry-backed skills weekly and opens a pull request when a source update is available.

## Design contract

For a target website, create or maintain `DESIGN.md` with tokens, type roles, layout grammar, motion rules, accessibility decisions, asset provenance, fallback paths, and rejected alternatives. This file is the durable handoff between design intent and generated code.
