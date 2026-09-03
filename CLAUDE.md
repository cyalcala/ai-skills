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
- When unsure which skill(s) apply, run `python scripts/resolve_skills.py "<situation>"` first — a compiled keyword index over every skill plus CATALOG.md's hand-verified overlap-resolution notes, answering in sub-millisecond time (measured; see CATALOG.md's intro) instead of reading CATALOG.md in full. When the situation matches a known multi-skill pattern, it returns an assembled **formation** (one shape with explicit member roles — lead/parallel/sequential-step/compose-peer) instead of separate cards to cross-reference by hand; it's still a candidate-narrowing lookup either way, not a substitute for actually reading and applying the matched `SKILL.md`. It also surfaces reference-only candidates from `affaan-m/ECC` and `ComposioHQ/awesome-claude-skills` (labeled `REFERENCE ONLY`, not installed, not invocable) — use `--installed-only` to restrict to this repo's own directly-usable skills. Never treat a `REFERENCE ONLY` result as invocable, especially the aggregated Composio app-automations (live third-party credential/action surface) — it must go through individual promotion first, same as `ECC`'s security-scan checklist did. Regenerate after adding skills or editing `manifest/skill-relations.json` with `python scripts/build_resolution_index.py`. Full reference: `docs/SKILL-RESOLUTION-SYSTEM.md`.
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

## Coding Discipline & Efficiency

- For coding discipline guardrails (think before coding, simplicity first, surgical changes, goal-driven execution), use `/karpathy-skills`. Derived from Andrej Karpathy's observations.
- For token efficiency, use `/caveman`. Cuts output tokens 65%. Levels: lite, full, ultra, wenyan. Activate with "caveman mode" or `/caveman`.
- For persistent multi-step planning that survives /clear, use `/planning-with-files`. Creates task_plan.md, findings.md, progress.md on disk.
- For UI/UX design intelligence (79 styles, 192 palettes, 74 font pairings), use `/ui-pro-max`.
- For Claude Code config security scanning, use `/ecc-security-scan`. Runs AgentShield against .claude/ directory.
- For context/cost visibility, install the `claude-hud` plugin: `claude plugin install claude-hud`.
- CLI tools: `repomix` (pack repo for LLM), `codegraph` (index code into knowledge graph).
- Full audit of all 30 Charlie Hills items: `docs/CHARLIE-HILLS-30.md`.
