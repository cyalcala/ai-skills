# Web Design OS

This repository is a portable source of truth for the complete skill bundle.

Web Design OS exists because design work gets worse when the bundle is either too vague to steer decisions or too tied to one tool to travel. The point here is to keep the core craft portable while adding a clear routing layer for the kinds of requests that show up again and again: product pages, landing pages, immersive sections, quality passes, and critique loops.

The nine focused skills added for ambitious, sensible web work are:

`web-design-os`, `experience-architect`, `visual-qa`, `creative-tech-selection`, `cinematic-storytelling`, `ai-asset-pipeline`, `3d-web-experience`, `generative-interaction`, and `award-critique`.

They are deliberately composable with the existing design, frontend, accessibility, performance, SEO, browser-testing, and implementation skills. They do not pretend to provide native image/video generation, Figma sync, multiplayer design, a visual timeline editor, or an FPS preview. They encode the durable workflows around those ideas: asset manifests, explicit provider boundaries, progressive fallbacks, performance budgets, and evidence-based critique.

In practice, that means the repo gives you a repeatable path:

1. understand the page job and experience shape
2. choose the least risky implementation that can still achieve the effect
3. build with accessibility and performance constraints up front
4. verify with screenshots, measurements, and behavior checks
5. critique what is actually shipped instead of what was intended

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
