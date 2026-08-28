# scrollcraft — install record

## What it is

`scrollcraft` builds a premium, scroll-driven interactive landing page end to
end: it interviews the user first (vibe, journey shape, assets on hand), picks
one of eight mutually exclusive page grammars plus a required one-off
"signature move" so no two builds share a skeleton, generates or ingests
photoreal assets, writes the page on a token-driven typography/spacing/color/
depth floor, and then verifies its own output with a headless-browser scroll
walk — dead-scroll detection, per-line composited contrast at the brightest
frame under it, and stuck-video-frame detection.

- **Source:** [`nateherkai/scroll-craft`](https://github.com/nateherkai/scroll-craft) (MIT, tag `nateherk-design--v0.2.0`)
- **Upstream form:** a Claude Code *plugin* (`plugins/nateherk-design/`, marketplace-installed via `/plugin marketplace add` + `/plugin install`)
- **Installed form here:** a plain `SKILL.md` skill at [`skills/scrollcraft/`](../skills/scrollcraft/), so it works the same way across Claude Code, Codex CLI, and OpenCode — this repo's whole model is portable `SKILL.md` bodies, not marketplace plugins tied to one tool.

## What was copied

Everything under upstream's `plugins/nateherk-design/skills/scrollcraft/`:

```
skills/scrollcraft/
├── SKILL.md              # the skill body (frontmatter: name, description, allowed-tools)
├── CHANGELOG.md
├── LICENSE                # MIT, from repo root
├── UPSTREAM-README.md     # upstream project README, kept for attribution/context
├── engine/                 # scrollcraft.js / scrollcraft.css runtime engine
├── references/            # feel.md, taste.md, verify.md, worlds.md, devices.md, template.html, etc.
├── scripts/                # doctor.mjs, workspace.mjs, shoot.mjs, serve.mjs, kie.mjs, encode.sh, worldflight-assert.mjs
└── templates/              # FINGERPRINTS.md (build-uniqueness ledger)
```

The `.claude-plugin/` marketplace/plugin wrapper was **not** carried over — this
repo's skills are invoked as `SKILL.md` bodies directly (auto-discovered by
`scripts/skill-router.py` and `scripts/generate-skill-registry.py`), not as a
plugin marketplace entry.

## Dependencies (per-project, not global)

Verified via `node skills/scrollcraft/scripts/doctor.mjs` on this machine:

| Requirement | Status | Notes |
|---|---|---|
| Node.js | ok (v22.13.1) | already present |
| ffmpeg (full build, libwebp) | ok | already present |
| Chrome | ok | found at default install path |
| `playwright-core` | **not installed** | only needed for the self-verification scroll pass; install with `npm i playwright-core` **inside the build folder** (project-local, not this repo) |
| `KIE_AI_API_KEY` | **not set** | only needed to *generate* imagery via kie.ai; building from the user's own photos/footage needs no key and no spend |

These two warnings are expected and intentionally left unaddressed at the
repo level — they're per-build-project concerns (each scrollcraft build gets
its own workspace and `.env`), not something to install globally here.

## Cross-editor integration

Copied into all three configured editors' skill directories on this machine,
matching what `install_skills_to()` in `setup.sh`/`setup.ps1` does for every
other skill in this bundle:

- `~/.claude/skills/scrollcraft/`
- `~/.codex/skills/scrollcraft/`
- `~/.config/opencode/skills/scrollcraft/`

Re-running `setup.sh` / `setup.ps1` in the future will also pick this skill up
automatically (it walks the whole `skills/` directory), so this manual copy
step won't be needed again after the next full install pass.

## Repo integration

- **`CATALOG.md`** — added to the "Web Design OS additions" table under
  *Design / Frontend / UI / Performance / SEO*, with an overlap-resolution note
  distinguishing it from `cinematic-storytelling` / `gsap-framer-scroll-animation`
  (technique references) — `scrollcraft` is the whole-page builder to reach for
  when the ask is "build me a full scroll-driven landing page."
- **`manifest/use-case-profiles.json`** — added to the `web-design` and
  `immersive-web` profiles.
- **`SKILL.md` / `skill-registry.json`** — regenerated via
  `python scripts/generate-skill-registry.py`; picked up automatically since
  the generator walks `skills/*/SKILL.md`.
- **Validated:** `python scripts/validate-design-os.py` (221 skills, passes)
  and `python scripts/ai-skills.py doctor` (PASS) both run clean after the
  addition.

## Using it

Trigger phrases from its own frontmatter: "scrollytelling", "scroll animation
site", "a site where scrolling plays a video", "Apple-style landing page", "3D
scroll world", "make my brand a scroll experience", "this looks like a
template", or any request for a site that should feel like an experience
rather than a document. It can also be invoked directly by name (`scrollcraft`)
in Claude Code, Codex CLI, or OpenCode.

First run for an actual build: `node skills/scrollcraft/scripts/doctor.mjs`
then `node skills/scrollcraft/scripts/workspace.mjs --ensure` inside the
target build folder (not this repo).
