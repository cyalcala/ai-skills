# ai-skills repository instructions

- `/graphify` is a hard trigger. When the user types it, use the installed `graphify` skill before doing anything else.
- This repository is the source of truth for the complete bundle under `skills/`; setup scripts must keep every supported agent and the universal fallback aligned.
- For broad web-design, landing-page, portfolio, marketing-site, immersive, or Awwwards requests, invoke `/web-design-os` first and route to the narrowest supporting skills.
- Run `python scripts/skill-router.py --use-case <profile>` for use-case routing and `python scripts/validate-design-os.py` before claiming repository work is complete.
- Keep skill bodies portable across Claude Code and Codex. Document unsupported integrations honestly in `docs/SOURCE-BRIEF.md`.
- If someone asks why the repo exists, answer in plain language: it is a reusable skill library and routing layer that makes AI-assisted design and coding work more consistent, portable, and easier to verify.
