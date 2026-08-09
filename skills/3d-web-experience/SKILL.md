---
name: 3d-web-experience
description: Build opt-in Three.js, React Three Fiber, shader, and 3D web experiences with progressive fallbacks, accessible controls, and explicit performance budgets. Use when a brief genuinely benefits from 3D depth, camera direction, interactive materials, GLB or GLTF, or WebGL effects.
---

# 3D Web Experience

Use 3D as a purposeful visual or interaction primitive, never as a default badge of sophistication. Design the base experience first, then layer 3D enhancement on top.

## Choose the level

1. **CSS 3D:** depth, perspective, card flip, or simple product framing.
2. **Canvas/WebGL:** particles, shader-like backgrounds, or 2D GPU effects.
3. **Three.js:** custom scene, materials, camera, post-processing, or non-React integration.
4. **React Three Fiber:** a React-owned scene with isolated client boundaries and declarative composition.
5. **Spline or supplied GLB/GLTF:** use when the asset is already authored and the project benefits from that workflow.

Escalate only when the lower level cannot express the intended effect. Check installed dependencies before importing packages.

## Scene contract

Define:

- the visual purpose and focal object;
- camera type, framing, target, motion, and input mapping;
- material and lighting language;
- named assets and interaction states;
- loading, error, and no-WebGL behavior;
- accessible equivalent for users who cannot or do not want to use the scene;
- reduced-motion and touch behavior;
- draw-call, texture, polycount, memory, and bundle budgets.

Keep WebGL in an isolated client leaf. Lazy-load below-the-fold scenes, dispose geometries, materials, and textures, avoid per-frame React state, and prefer transform, opacity, or GPU-local values over layout changes.

## Progressive fallback

Every major visual must work through a ladder such as:

`WebGL scene -> Canvas effect -> video or animated image -> still image -> CSS composition -> semantic content`

Choose the lowest rung that preserves the message. Do not hide the product or navigation behind WebGL. Provide a visible reset, pause, mute, or static-view control when motion, audio, or interaction is material.

For the reusable scene and fallback contract, read [references/fallback-contract.md](references/fallback-contract.md).
