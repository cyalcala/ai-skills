---
name: ai-asset-pipeline
description: Plan and integrate generated image, video, audio, and 3D assets without fabricating provider access or capabilities. Use when a site needs cinematic media, generated visuals, consistent characters or products, video-to-web integration, or a documented asset workflow.
---

# AI Asset Pipeline

Treat generation as a production pipeline, not a magic noun. The skill can design prompts, metadata, storage, optimization, and web integration; it must not claim to have generated an asset or connected a provider unless the tool actually exists and was used.

## Pipeline

1. Define the visual job, audience, placement, aspect ratio, crop behavior, duration, loop behavior, and fallback.
2. Record the source of truth: supplied asset, local file, licensed stock, provider workflow, or placeholder. Keep provider names and capabilities factual.
3. Write a compact asset brief: subject, composition, camera, lighting, material, palette, motion, negative constraints, continuity references, and accessibility description.
4. Generate or obtain source assets using the tools available in the current environment. If no tool is available, create an explicit placeholder contract rather than a fake result.
5. Produce web derivatives: responsive image sizes, modern image formats, poster frames, compressed video, captions or transcript, metadata, and cache strategy.
6. Integrate with the least expensive path: `<img>` or `<video>` first; scroll-scrubbing or WebGL texture only when the interaction requires it.
7. Verify licensing, provenance, dimensions, file size, loading behavior, reduced-motion behavior, and mobile fallback.

## Video and audio rules

- Use `muted`, `playsinline`, a poster, and a no-autoplay or pause path where appropriate.
- Do not make sound start unexpectedly. Provide mute controls, visible state, and a user-gesture path.
- Add captions for spoken content and a transcript or equivalent alternative for meaningful audio.
- For scroll-controlled video, define seek behavior, buffering failure behavior, and a static poster fallback.
- Treat generated output as provisional until a human checks continuity, legal suitability, brand fit, and compression quality.

## Identity and consistency

Use a small asset manifest that records stable names for products, characters, palettes, camera language, and reference files. This provides practical continuity without pretending that an unavailable identity system exists. Keep source files out of git when they are large or sensitive; commit metadata and reproducible instructions instead.

For the reusable manifest and delivery checklist, read [references/asset-checklist.md](references/asset-checklist.md).
