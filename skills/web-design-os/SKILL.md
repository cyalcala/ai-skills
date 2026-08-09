---
name: web-design-os
description: Orchestrate an accessible, distinctive web-design pipeline from brief through strategy, implementation, performance, visual QA, and critique. Use when building or redesigning a landing page, portfolio, marketing site, interactive experience, or polished web app and the work needs a coherent design direction rather than isolated UI code.
---

# Web Design OS

Use this as the entry point for ambitious web work. It coordinates the repository's existing design skills with the focused experience skills in this bundle. It does not replace `frontend-design`, `frontend-ui-engineering`, `accessibility`, `performance`, `web-quality-audit`, `impeccable`, or `gsap-framer-scroll-animation`; it routes to them when their coverage is stronger.

## Operating contract

1. Read the project, brief, audience, brand assets, existing routes, package manifest, and current UI before proposing changes.
2. State a one-line design read and select `DESIGN_VARIANCE`, `MOTION_INTENSITY`, and `VISUAL_DENSITY`. Do not silently use a generic baseline.
3. Create or update a durable `DESIGN.md` in the target project when the project does not already have an equivalent design contract. Record tokens, type roles, layout rules, motion rules, accessibility decisions, asset sources, and rejected alternatives.
4. Choose the experience shape before choosing libraries. Use `creative-tech-selection`; use `cinematic-storytelling` only when motion carries narrative; use `3d-web-experience` or `generative-interaction` only when the brief benefits from them.
5. Build semantic, responsive, accessible foundations first. Make mobile composition, keyboard paths, reduced motion, loading, empty, error, and no-JavaScript behavior explicit.
6. Run a measured QA loop with `visual-qa`, then run `award-critique`. Fix the top five defects and re-check. Use `web-quality-audit`, `performance`, `core-web-vitals`, `seo`, and browser testing as appropriate.

## Routing map

| Need | Route to |
| --- | --- |
| Design direction, typography, palette, composition | `frontend-design`, `design-taste-frontend`, `impeccable` |
| Design tokens, components, primitives | `frontend-ui-engineering`, `shadcn`, project design-system patterns |
| UX flows, content, states, conversion | `experience-architect`, `impeccable`, `frontend-ui-engineering` |
| Responsive and accessible behavior | `accessibility`, `frontend-ui-engineering`, `visual-qa` |
| Motion or scroll | `cinematic-storytelling`, `gsap-framer-scroll-animation`, `emil-design-eng` |
| Technology choice or fallback | `creative-tech-selection` |
| Generated image, video, audio, or 3D assets | `ai-asset-pipeline` |
| 3D, WebGL, shaders, progressive enhancement | `3d-web-experience` |
| Canvas, particles, physics, pointer, audio-reactive effects | `generative-interaction` |
| Screenshots, DOM measurements, browser checks | `visual-qa`, `web-quality-audit`, `browser-testing-with-devtools` |
| Final anti-slop and quality gate | `award-critique` |

## Required outputs

Before implementation, produce a compact experience brief containing:

- audience, page job, user promise, and primary action;
- design read and three dials;
- visual concept, type roles, palette, layout grammar, and signature moment;
- information architecture and responsive transformations;
- state and accessibility plan;
- chosen technologies, explicit non-choices, performance budget, and fallback ladder;
- asset plan with provenance and licensing notes;
- QA checkpoints and acceptance criteria.

## Quality gates

- Do not treat "Awwwards-level" as permission to sacrifice clarity, keyboard access, contrast, reduced motion, mobile behavior, or performance.
- Do not invent native integrations, model capabilities, screenshots, metrics, client logos, product facts, or asset provenance.
- Do not add 3D, smooth scrolling, custom cursors, audio, shaders, or perpetual animation just because they are available.
- Prefer one strong visual idea over a collection of unmotivated effects. Keep one design system, one accent strategy, and one shape language per page.
- Verify claims with fresh commands and browser evidence before calling work complete.

## Invocation examples

- Claude Code: `/web-design-os` or ask for a "web design OS pass."
- Codex and other `SKILL.md` tools: `$web-design-os` or ask for a “full web design pipeline.”
- Repository-local automation: run `python scripts/validate-design-os.py` from the repository root.

For the detailed routing table, read [references/stack-routing.md](references/stack-routing.md).
