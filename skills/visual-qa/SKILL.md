---
name: visual-qa
description: Run screenshot, DOM, functional, responsive, accessibility, and performance review loops for web interfaces. Use after implementing or redesigning a page, when a visual reference exists, or when the result feels almost right but not production-ready.
---

# Visual QA

Close the gap between "the code works" and "the experience is right" with evidence. Inspect the running page, collect measurements, identify the highest-impact defects, fix them, and re-check.

## Evidence loop

1. Build and run the target project using its documented command. Confirm the actual URL and route.
2. Capture the page at 375, 768, 1024, 1440, and 1920 CSS pixels when the page supports those widths. Capture both light and dark modes when the project supports them.
3. Compare composition, type wrapping, spacing rhythm, alignment, image crops, overflow, focus visibility, and state transitions. Use a supplied reference only to infer design intent, never to copy protected assets or code.
4. Inspect DOM rectangles, computed styles, font loading, layout shifts, overflow, and client/server boundaries for the elements that look wrong.
5. Exercise navigation, primary CTA, forms, menus, hover and active states, keyboard traversal, reduced motion, and touch-sized controls.
6. Record the top five defects by user impact. Fix the highest-leverage defect first, then repeat the narrowest useful check.

## Defect categories

- **Visual:** hierarchy, typography, color, composition, rhythm, crop, alignment, and density.
- **Responsive:** wrapping, reflow, mobile order, container behavior, touch targets, and overflow.
- **Functional:** actions, states, navigation, forms, loading, error recovery, and URL behavior.
- **Accessible:** semantics, accessible names, headings, focus, contrast, keyboard, reduced motion, and zoom.
- **Performance:** LCP candidate, font/image weight, JS cost, long tasks, animation cost, and CLS.
- **Content:** clarity, factuality, copy register, duplicate intent, missing context, and fake precision.

## Reporting format

For each defect record:

- severity and affected viewport/state;
- evidence: screenshot, measurement, console output, or reproduction steps;
- likely cause, without pretending certainty;
- minimal fix;
- re-check performed and result.

Do not report a pass because a page renders. A pass requires fresh evidence for the claim being made. If browser automation or screenshot tooling is unavailable, say exactly what could not be checked and continue with static, DOM, and command-based checks.

For a reusable checklist, read [references/evidence-template.md](references/evidence-template.md).
