---
name: generative-interaction
description: Design restrained generative, physics, pointer, particle, and audio-reactive interactions with deterministic behavior and graceful degradation. Use when generative art or physical response is central to the brief, not as a default decoration layer.
---

# Generative Interaction

Generative effects are part of the experience only when they communicate identity, material, data, or feedback. Keep the base message usable without them.

## Design before code

Specify the source of variation, seed, input mapping, focal hierarchy, start and stop behavior, fallback, and budget. Decide whether visitors should see the same result or a reproducible variant. Never use randomness that makes testing or accessibility unreliable.

Use:

- CSS for simple ambient texture or transitions;
- SVG for authored vector motion;
- seeded Canvas or p5.js for 2D fields and particles;
- Motion values for pointer response in UI;
- a physics library only when collision, inertia, or drag is essential;
- Web Audio only after a user gesture, with mute and a visual alternative.

## Interaction rules

- Pointer and cursor effects are enhancements. Touch and keyboard users receive equivalent controls.
- Do not replace labels, focus, selection, or error feedback with proximity or sound.
- Cap particle count, listener count, allocations, and active animation loops. Pause when offscreen.
- Keep continuous values out of React state. Use a frame-local or motion-value boundary and clean it up on unmount.
- Respect `prefers-reduced-motion` and provide a static or low-motion mode.
- If an effect is decorative, it must never obscure text, lower contrast, create traps, or block scrolling.
