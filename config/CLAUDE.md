# ai-skills global routing

- `/graphify` is a hard trigger. When the user types it, use the installed `graphify` skill or instructions before doing anything else.
- The complete skill library is installed under `~/.claude/skills/` and mirrored at `~/.agents/skills/`. When this repository is present, use `python scripts/skill-router.py --use-case <profile>` for routing.
- For broad web-design, landing-page, portfolio, marketing-site, immersive, or Awwwards requests, invoke `/web-design-os` first. It coordinates the existing frontend, accessibility, performance, SEO, browser-testing, and design skills with the focused experience bundle.
- Use the narrowest supporting skill for the immediate task: `/experience-architect`, `/visual-qa`, `/creative-tech-selection`, `/cinematic-storytelling`, `/ai-asset-pipeline`, `/3d-web-experience`, `/generative-interaction`, or `/award-critique`.
- Preserve portability. Prefer standard `SKILL.md` behavior, check installed dependencies before importing, document fallbacks, and never claim unavailable integrations or unverified provider capabilities.
