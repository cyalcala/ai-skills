---
name: cinematic-storytelling
description: Design purposeful scroll narratives, motion hierarchy, and cinematic pacing for web experiences. Use for story-led landing pages, portfolios, interactive campaigns, media-rich pages, scroll choreography, kinetic type, or page transitions.
---

# Cinematic Storytelling

Treat scroll as a timeline only when the story benefits from time. Motion must clarify sequence, material change, hierarchy, feedback, or state.

## Storyboard first

Map the experience as:

`open -> hook -> orient -> reveal -> tension -> transformation -> payoff -> action`

For each beat, specify the focal point, user input, visual change, duration or scroll range, copy, and what remains still. The sequence must remain understandable if all motion is removed.

## Motion hierarchy

- Primary focal point: strongest, shortest, most legible motion.
- Secondary content: supports the focal point and settles quickly.
- Background: ambient only, never competes with reading or controls.
- Interactive feedback: immediate and local, never delayed behind a cinematic flourish.

Use one choreographed system instead of scattered effects. Prefer CSS or Motion for simple reveals. Use GSAP ScrollTrigger for real pinning, scrubbing, or cross-section choreography. Isolate GSAP, WebGL, and other frame-owning systems in dedicated client leaves and clean them up.

## Scroll contract

Before implementation, define:

- the section that owns the scroll timeline;
- the start and end positions in plain language;
- what happens on short screens and touch devices;
- the native-scroll fallback;
- the reduced-motion behavior;
- the maximum number of simultaneous moving elements;
- the performance budget and how it will be checked.

Never attach unbatched `window` scroll listeners or put continuous pointer or scroll values in React state. Do not hijack navigation or hide essential content inside a scroll-only path.

## Accessibility and restraint

- Respect `prefers-reduced-motion`; collapse pinning, parallax, looping, and magnetic effects to a readable static flow.
- Keep keyboard focus order independent from visual transforms.
- Keep captions, transcripts, controls, and pause or mute affordances available for media.
- If the concept cannot explain what motion communicates, reduce the motion dial or remove the effect.
- Re-check at narrow widths, slow devices, touch input, zoom, and keyboard-only operation.
