---
name: award-critique
description: Critique web experiences against craft, originality, usability, motion, typography, content, accessibility, performance, and technical quality. Use before launch, after a visual implementation pass, or whenever someone asks whether a site feels premium, distinctive, or Awwwards-level.
---

# Award Critique

Evaluate the work as a senior designer and frontend engineer. "Award-level" is a quality target, not a license to trade away clarity, access, or robustness.

## Critique loop

1. Read the brief, audience, page job, `DESIGN.md`, and current implementation. State the design read before judging the result.
2. Review a fresh running build at representative desktop and mobile widths. Use screenshots and measurements when available.
3. Score craft, originality, usability, motion, typography, content, performance, accessibility, maintainability, and technical innovation from 1 to 5. Explain every score with evidence.
4. Identify the five highest-impact defects. Rank by user impact and leverage, not by personal taste.
5. Fix or propose the smallest set of changes that addresses those defects. Re-check the affected viewports and states.
6. Re-score and report what changed, what remains uncertain, and what is intentionally out of scope.

## Anti-slop gate

Flag generic defaults unless the brief explicitly justifies them: centered hero with no subject-specific visual idea, purple gradient, Inter as an unexamined default, three equal feature cards, repeated split rows, random glassmorphism, excessive pills, fake dashboards, fake metrics, decorative section numbers, invented logos, placeholder imagery presented as real, unmotivated scroll effects, custom cursors that replace controls, and long poetic filler copy.

Also check:

- one visual system per page;
- one clear primary action and no duplicate CTA intent;
- real hierarchy under motion;
- explicit mobile transformation;
- semantic structure and accessible names;
- reduced motion and media alternatives;
- loading, empty, error, and disabled states;
- plausible LCP, INP, CLS, bundle, and asset budgets;
- no unsupported provider or product claims;
- no copy or alt text with em dashes if the project follows the anti-slop style contract.

For the scoring sheet, read [references/rubric.md](references/rubric.md).
