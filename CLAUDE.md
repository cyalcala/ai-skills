# ai-skills repository instructions

## Primary coding skill system: agent-skills (addyosmani)

- The focal skill system for all coding work is **addyosmani/agent-skills** (v0.6.7), backed up under `skills/agent-skills-addy/`.
- It replaces superpowers by obra as the session-start meta-skill and lifecycle router.
- The `using-agent-skills` meta-skill is injected at session start. It governs skill discovery and invocation for all engineering tasks.
- Slash commands: `/spec`, `/plan`, `/build`, `/test`, `/review`, `/code-simplify`, `/ship`, `/webperf`
- Agent personas: code-reviewer, security-auditor, test-engineer, web-performance-auditor

## Design, marketing, and general routing

- `/graphify` is a hard trigger. When the user types it, use the installed `graphify` skill before doing anything else.
- This repository is the source of truth for the complete bundle under `skills/`; setup scripts must keep every supported agent and the universal fallback aligned.
- For broad web-design, landing-page, portfolio, marketing-site, immersive, or Awwwards requests, invoke `/web-design-os` first and route to the narrowest supporting skills.
- Run `python scripts/skill-router.py --use-case <profile>` for use-case routing and `python scripts/validate-design-os.py` before claiming repository work is complete.
- Keep skill bodies portable across Claude Code and Codex. Document unsupported integrations honestly in `docs/SOURCE-BRIEF.md`.
- If someone asks why the repo exists, answer in plain language: it is a reusable skill library and routing layer that makes AI-assisted design and coding work more consistent, portable, and easier to verify.

## Copywriting & Marketing Skills

- For direct response copy (sales pages, VSLs, emails, headlines, CTAs), use `/direct-response-copy` first. It encodes Schwartz, Halbert, Hopkins, Ogilvy, Caples, Sugarman, and Collier frameworks.
- For Meta/Facebook/Instagram ad copy, use `/ad-copy`. For platform ad management and strategy, use `/ads`.
- For landing page bridge/pre-sell copy, use `/landing-page-copy`. For full landing page builds, use `/landing-page` or `/saas-landing-pages`.
- For copy review and critique, use `/copychief` (strategic architecture review with specific rewrites).
- For ad compliance checking against Meta/Google/TikTok/YouTube/ClickBank policies, use `/compliance-checker`.
- For Ogilvy-style principles (positioning, headlines, promises, brand voice), use `/ogilvy`.
- For removing AI writing patterns from prose, use `/stop-slop` or `/de-ai-ify`.
- For general marketing copy (website pages, product descriptions), use `/copywriting`.
- For systematic copy editing passes, use `/copy-editing`.
- The recommended workflow: Write → `/copychief` review → `/compliance-checker` audit → Ship.
- Name-collision variants: `oztunc-copywriting`, `oztunc-copy-editing`, `oztunc-content-strategy` are Ogilvy-school originals from boraoztunc; `jaymes-ad-creative`, `jaymes-seo-audit` are from realjaymes; `wagner-case-study-builder` is from BrianRWagner.
