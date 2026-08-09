# Web Design OS routing

Use the smallest useful set. The repository already contains broad skills, so the OS is a router rather than a replacement library.

| Use case | Start here | Add when needed | Avoid by default |
| --- | --- | --- | --- |
| Landing page or portfolio | `web-design-os`, `experience-architect`, `frontend-design`, `design-taste-frontend` | `conversion`, `cinematic-storytelling`, `visual-qa`, `award-critique` | 3D, audio, custom cursor |
| Product UI or SaaS app | `web-design-os`, `frontend-ui-engineering`, `accessibility`, `shadcn` | `seo`, `performance`, `visual-qa`, `state` guidance | `design-taste-frontend` rules that are scoped to marketing pages |
| Immersive campaign or award-site | `web-design-os`, `experience-architect`, `cinematic-storytelling`, `creative-tech-selection` | `3d-web-experience`, `generative-interaction`, `ai-asset-pipeline`, `award-critique` | technology stacking without a fallback |
| Redesign | `web-design-os`, `design-taste-frontend`, `impeccable`, `visual-qa` | `seo`, `accessibility`, `performance` | silent route, brand, analytics, or legal-copy changes |
| Browser quality pass | `visual-qa`, `web-quality-audit` | `web-perf`, `core-web-vitals`, `accessibility`, `seo`, browser testing | declaring success from static inspection only |

## Full library routing

Use `python scripts/skill-router.py --list` to see the curated use-case profiles. The default install copies every directory under `skills/` to every detected tool and to `~/.agents/skills/`; profiles only help choose what to invoke first.

When triggers overlap, use the narrowest skill for the immediate task and keep `web-design-os` as the coordinating context. For a broad website request, the normal order is:

`experience-architect -> frontend/design system -> responsive/accessibility -> motion/assets if justified -> implementation -> visual-qa -> award-critique`
