---
name: creative-tech-selection
description: Choose the simplest reliable technology for visual effects, motion, interaction, 3D, video, audio, and generative graphics. Use before adding a creative library or when deciding between CSS, Motion, GSAP, Canvas, SVG, WebGL, Three.js, R3F, video, or audio.
---

# Creative Tech Selection

Make technology a consequence of the visual requirement. Start with the effect and its constraints, not the library that is most exciting.

## Decision sequence

1. Describe the intended effect in one sentence and name what it communicates: hierarchy, storytelling, feedback, or state.
2. Identify the input: time, scroll, pointer, gesture, audio, data, or none.
3. Set constraints: target devices, reduced motion, accessibility, offline behavior, asset weight, bundle budget, and whether the effect is essential.
4. Pick the lowest-complexity implementation that meets the brief.
5. Define a fallback and a kill switch before writing the enhanced version.
6. Check `package.json`, lockfiles, browser support, and current project conventions before importing anything.

## Selection ladder

| Effect | Start with | Escalate only when |
| --- | --- | --- |
| hover, focus, reveal, simple transition | CSS | state choreography needs a library |
| component and layout motion | Motion | shared timelines or complex sequencing are required |
| pinned, scrubbed, or horizontal scroll | GSAP ScrollTrigger or CSS scroll-driven animation | the project already has a compatible convention |
| vector path or icon motion | SVG/CSS | the artwork is too complex for maintainable SVG |
| 2D particles or procedural background | Canvas | the scene needs 3D depth or shader materials |
| video playback or loop | native `<video>` | pixels need interactive distortion or masking |
| complex 3D scene | Three.js or R3F | a designer-authored Spline scene is the right source |
| custom pixel effect | WebGL shader | the effect cannot be expressed in CSS, Canvas, or video |
| generative art | seeded Canvas or p5.js | physics or GPU scale is actually required |
| audio response | Web Audio API | the project has a justified maintained audio abstraction |

## Hard rules

- Do not add a creative dependency without checking whether the project already has one.
- Do not mix animation engines over the same properties or component tree without a documented boundary.
- Do not use smooth-scroll hijacking, custom cursors, audio, WebGL, or physics as essential navigation or feedback.
- Do not use a 3D scene where a strong image, CSS composition, or real component preview communicates better.
- Every enhanced path must have a base path, a reduced-motion path, and a device-appropriate budget.
- Keep a short decision record: chosen technology, rejected alternatives, reason, fallback, and cleanup strategy.

For the compact matrix and budget prompts, read [references/decision-table.md](references/decision-table.md).
