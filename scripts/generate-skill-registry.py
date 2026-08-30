#!/usr/bin/env python3
"""Generate the root SKILL.md registry from every skill in skills/.

Run:  python scripts/generate-skill-registry.py
      python scripts/generate-skill-registry.py --json   # machine-readable

Reads every skills/*/SKILL.md, extracts frontmatter (name, description,
version), and writes SKILL.md at the repo root. Merges use-case profiles
from manifest/use-case-profiles.json and categories from CATALOG.md headers.

Safe to re-run: always overwrites SKILL.md with the current state.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SKILLS_DIR = ROOT / "skills"
PROFILES_PATH = ROOT / "manifest" / "use-case-profiles.json"
CATALOG_PATH = ROOT / "CATALOG.md"
OUTPUT_PATH = ROOT / "SKILL.md"

CATEGORIES = {
    "process": {
        "label": "Process / Methodology",
        "skills": [
            "using-agent-skills", "using-superpowers", "brainstorming",
            "writing-plans", "executing-plans", "subagent-driven-development",
            "dispatching-parallel-agents", "finishing-a-development-branch",
            "verification-before-completion", "incremental-implementation",
            "spec-driven-development", "idea-refine", "planning-and-task-breakdown",
            "planning-with-files", "context-engineering", "source-driven-development",
            "find-skills", "ponytail", "karpathy-skills", "caveman", "go-mode",
            "vibe-coding", "writing-skills", "interview-me",
            "agent-governance-kernel",
        ],
    },
    "design": {
        "label": "Design / Frontend / UI",
        "skills": [
            "web-design-os", "experience-architect", "frontend-design",
            "frontend-ui-engineering", "taste-skill", "impeccable",
            "emil-design-eng", "shadcn", "brand-guidelines",
            "visual-qa", "creative-tech-selection", "cinematic-storytelling",
            "ai-asset-pipeline", "3d-web-experience", "generative-interaction",
            "gsap-framer-scroll-animation", "award-critique", "ui-pro-max",
            "remotion", "image", "video", "ai-content-generation",
            "social-card-gen",
        ],
    },
    "quality": {
        "label": "Quality / Performance / SEO / Accessibility",
        "skills": [
            "accessibility", "performance", "performance-optimization",
            "core-web-vitals", "web-perf", "seo", "seo-audit",
            "best-practices", "web-quality-audit", "browser-testing-with-devtools",
            "ai-seo", "ai-discoverability-audit", "schema",
        ],
    },
    "coding": {
        "label": "Coding / Review / Debugging",
        "skills": [
            "test-driven-development", "code-review-and-quality",
            "code-simplification", "security-and-hardening",
            "requesting-code-review", "receiving-code-review",
            "debugging-and-error-recovery", "systematic-debugging",
            "triage", "documentation-and-adrs", "api-and-interface-design",
            "analyze-github-action-logs", "doubt-driven-development",
            "ecc-security-scan", "task-observer",
        ],
    },
    "platform": {
        "label": "Platform / Infra / DevOps",
        "skills": [
            "cloudflare", "wrangler", "workers-best-practices",
            "durable-objects", "agents-sdk", "sandbox-sdk",
            "cloudflare-email-service", "supabase",
            "supabase-postgres-best-practices", "ci-cd-and-automation",
            "shipping-and-launch", "git-workflow-and-versioning",
            "using-git-worktrees", "astro-developer", "astro-pr-writer",
            "find-docs", "deprecation-and-migration",
            "observability-and-instrumentation", "n8n-automation",
        ],
    },
    "diagrams": {
        "label": "Diagrams / Visual Modeling",
        "skills": [
            "excalidraw-diagram-generator", "uml", "archimate",
            "architecture", "bpmn", "canvas", "cloud", "data-analytics",
            "graphviz", "infocard", "infographic", "iot", "mindmap",
            "network", "security", "vega", "mviz", "graphify",
        ],
    },
    "copywriting": {
        "label": "Copywriting / Direct Response",
        "skills": [
            "copywriting", "direct-response-copy", "ad-copy",
            "landing-page-copy", "copychief", "compliance-checker",
            "ogilvy", "copy-anatomy", "copy-editing", "stop-slop",
            "de-ai-ify", "ai-humanizer", "humanizer", "landing-page",
            "saas-landing-pages", "homepage-audit",
            "oztunc-copywriting", "oztunc-copy-editing",
            "oztunc-content-strategy", "voice-extractor",
        ],
    },
    "marketing": {
        "label": "Marketing / Growth / GTM",
        "skills": [
            "marketing-plan", "marketing-ideas", "marketing-principles",
            "marketing-psychology", "marketing-advantages",
            "marketing-product-ideas", "marketing-loops", "marketing-council",
            "product-marketing", "product-marketing-metrics",
            "product-messaging", "product-positioning",
            "product-onboarding-activation", "product-launch-gtm",
            "positioning-basics", "portfolio-positioning", "icp-persona",
            "customer-research", "customer-segments", "competitor-profiling",
            "competitor-alternatives", "competitors", "content-strategy",
            "content-idea-generator", "launch", "pricing", "offers",
            "referrals", "lead-magnets", "free-tools",
            "ab-testing", "experimentation", "cro", "analytics",
            "attribution", "performance-marketing", "ads", "ad-creative",
            "jaymes-ad-creative", "jaymes-seo-audit",
        ],
    },
    "outreach": {
        "label": "Outreach / Sales / Community",
        "skills": [
            "cold-email", "cold-outreach-sequence", "prospecting",
            "clay-gtm-outbound", "emails", "sms", "social",
            "linkedin-authority-builder", "linkedin-profile-optimizer",
            "newsletter-creation-curation", "community-marketing",
            "influencer-marketing", "public-relations", "press-release",
            "co-marketing", "sales-enablement", "revops",
            "case-study-builder", "wagner-case-study-builder",
            "testimonial-collector", "tweet-draft-reviewer",
            "reddit-insights", "last30days",
        ],
    },
    "lifecycle": {
        "label": "Lifecycle / Retention / Monetization",
        "skills": [
            "onboarding", "signup", "churn-prevention", "paywalls",
            "popups", "lifecycle-marketing-campaigns",
            "directory-submissions", "aso", "programmatic-seo",
            "site-architecture",
        ],
    },
    "specialty": {
        "label": "Specialty / Meta / Productivity",
        "skills": [
            "darwin-skill", "llm-council", "heygen-avatar",
            "heygen-video", "heygen-translate", "agent-skill-builder",
            "skill-to-prompt", "claude-code-setup", "claude-hud",
            "openclaw", "vault-cleanup-auditor", "daily-briefing-builder",
            "plan-my-day", "meeting-prep", "youtube-summarizer",
        ],
    },
}


def parse_frontmatter(path: Path) -> dict:
    text = path.read_text(encoding="utf-8", errors="replace")
    result = {"name": "", "description": "", "version": ""}

    fm_match = re.match(r"^---\s*\n(.*?)\n---", text, re.DOTALL)
    if not fm_match:
        return result

    fm = fm_match.group(1)
    for key in ("name", "description", "version"):
        m = re.search(rf"^{key}:\s*(.+)$", fm, re.MULTILINE)
        if m:
            val = m.group(1).strip().strip("\"'|>-").strip()
            result[key] = val

    return result


def collect_skills() -> dict[str, dict]:
    skills = {}
    for d in sorted(SKILLS_DIR.iterdir()):
        sm = d / "SKILL.md"
        if d.is_dir() and sm.is_file():
            meta = parse_frontmatter(sm)
            name = meta["name"] or d.name
            skills[d.name] = {
                "dir": d.name,
                "name": name,
                "description": meta["description"],
                "version": meta["version"],
            }
    return skills


def categorize(skills: dict[str, dict]) -> dict[str, list[dict]]:
    assigned = set()
    result = {}

    for cat_id, cat in CATEGORIES.items():
        entries = []
        for slug in cat["skills"]:
            if slug in skills:
                entries.append(skills[slug])
                assigned.add(slug)
        result[cat_id] = entries

    uncategorized = [s for slug, s in skills.items() if slug not in assigned]
    if uncategorized:
        result.setdefault("specialty", []).extend(
            sorted(uncategorized, key=lambda s: s["dir"])
        )

    return result


def load_profiles() -> dict:
    if PROFILES_PATH.is_file():
        return json.loads(PROFILES_PATH.read_text(encoding="utf-8"))["profiles"]
    return {}


def generate_md(skills: dict[str, dict], categorized: dict[str, list[dict]],
                profiles: dict) -> str:
    now = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    total = len(skills)

    lines = []

    lines.append("---")
    lines.append("name: ai-skills-registry")
    lines.append(f'description: "Unified registry of {total} skills — machine-readable index with routing, categories, use-case profiles, and invocation reference. Auto-generated from skills/*/SKILL.md. Re-run: python scripts/generate-skill-registry.py"')
    lines.append("metadata:")
    lines.append(f"  version: 1.0.0")
    lines.append(f"  generated: {now}")
    lines.append(f"  skill_count: {total}")
    lines.append(f"  category_count: {len(CATEGORIES)}")
    lines.append(f"  profile_count: {len(profiles)}")
    lines.append("---")
    lines.append("")
    lines.append(f"# AI Skills Registry ({total} skills)")
    lines.append("")
    lines.append("Machine-readable, agent-invokable, always regenerable.")
    lines.append("")
    lines.append("```")
    lines.append("Regenerate:  python scripts/generate-skill-registry.py")
    lines.append("JSON export: python scripts/generate-skill-registry.py --json")
    lines.append(f"Last built:  {now}")
    lines.append("```")
    lines.append("")

    # Quick-route decision tree
    lines.append("## Quick Route")
    lines.append("")
    lines.append("```")
    lines.append("What are you doing?")
    lines.append("│")
    lines.append("├─ Don't know yet ────────────────→ interview-me")
    lines.append("├─ Rough idea, need variants ─────→ idea-refine")
    lines.append("├─ Need a spec ───────────────────→ spec-driven-development")
    lines.append("├─ Have spec, need tasks ──────────→ planning-and-task-breakdown")
    lines.append("├─ Implementing code ──────────────→ incremental-implementation")
    lines.append("│   ├─ UI work ───────────────────→ frontend-ui-engineering")
    lines.append("│   ├─ Full site/landing page ────→ web-design-os")
    lines.append("│   ├─ API work ──────────────────→ api-and-interface-design")
    lines.append("│   ├─ Need doc-verified code ────→ source-driven-development")
    lines.append("│   └─ High stakes / unfamiliar ──→ doubt-driven-development")
    lines.append("├─ Writing/running tests ──────────→ test-driven-development")
    lines.append("├─ Something broke ────────────────→ systematic-debugging")
    lines.append("├─ Reviewing code ─────────────────→ code-review-and-quality")
    lines.append("│   ├─ Too complex ───────────────→ code-simplification")
    lines.append("│   ├─ Security concerns ─────────→ security-and-hardening")
    lines.append("│   └─ Performance concerns ──────→ performance-optimization")
    lines.append("├─ Writing copy ───────────────────→ copywriting")
    lines.append("│   ├─ Sales/direct response ─────→ direct-response-copy")
    lines.append("│   ├─ Ad copy (Meta) ────────────→ ad-copy")
    lines.append("│   ├─ Landing page bridge ───────→ landing-page-copy")
    lines.append("│   └─ Copy review ───────────────→ copychief")
    lines.append("├─ Marketing strategy ─────────────→ marketing-plan")
    lines.append("│   ├─ Positioning ───────────────→ product-positioning")
    lines.append("│   ├─ Launch plan ───────────────→ product-launch-gtm")
    lines.append("│   └─ Competitor analysis ───────→ competitor-profiling")
    lines.append("├─ Outreach / prospecting ─────────→ cold-email")
    lines.append("├─ Diagrams ───────────────────────→ excalidraw-diagram-generator")
    lines.append("│   ├─ UML ───────────────────────→ uml")
    lines.append("│   ├─ Cloud architecture ────────→ cloud")
    lines.append("│   └─ Knowledge graph ───────────→ graphify")
    lines.append("├─ Committing / branching ─────────→ git-workflow-and-versioning")
    lines.append("├─ CI/CD pipeline ─────────────────→ ci-cd-and-automation")
    lines.append("├─ Deploying ──────────────────────→ shipping-and-launch")
    lines.append("└─ Writing docs / ADRs ────────────→ documentation-and-adrs")
    lines.append("```")
    lines.append("")

    # Use-case profiles
    lines.append("## Use-Case Profiles")
    lines.append("")
    lines.append("Curated starting routes. Setup installs every skill; profiles focus the router.")
    lines.append("")
    for name, skill_list in sorted(profiles.items()):
        lines.append(f"### {name}")
        lines.append("")
        lines.append(", ".join(f"`{s}`" for s in skill_list))
        lines.append("")

    # Full registry by category
    lines.append("## Full Registry")
    lines.append("")

    for cat_id, cat in CATEGORIES.items():
        entries = categorized.get(cat_id, [])
        if not entries:
            continue
        lines.append(f"### {cat['label']} ({len(entries)})")
        lines.append("")
        lines.append("| Skill | Slug | Ver | Description |")
        lines.append("|-------|------|-----|-------------|")
        for s in entries:
            name = s["name"].replace("|", "\\|")
            desc = s["description"][:120].replace("|", "\\|").replace("\n", " ")
            if len(s["description"]) > 120:
                desc += "..."
            ver = s["version"] or "-"
            slug = s["dir"]
            lines.append(f"| {name} | `{slug}` | {ver} | {desc} |")
        lines.append("")

    # Invocation reference
    lines.append("## Invocation Reference")
    lines.append("")
    lines.append("| Tool | Invoke syntax | Skill directory |")
    lines.append("|------|---------------|-----------------|")
    lines.append("| Claude Code | `/skill-name` or auto-trigger | `~/.claude/skills/skill-name/SKILL.md` |")
    lines.append("| Codex CLI | `$skill-name` | `~/.codex/skills/skill-name/SKILL.md` |")
    lines.append("| Kimi Code | `$skill-name` | `~/.kimi-code/skills/skill-name/SKILL.md` |")
    lines.append("| OpenCode | `$skill-name` | `~/.config/opencode/skills/skill-name/SKILL.md` |")
    lines.append("| Universal | (any tool) | `~/.agents/skills/skill-name/SKILL.md` |")
    lines.append("")

    # Export section
    lines.append("## Export")
    lines.append("")
    lines.append("```bash")
    lines.append("# JSON (pipe to jq, import into dashboards, feed to other agents)")
    lines.append("python scripts/generate-skill-registry.py --json > skill-registry.json")
    lines.append("")
    lines.append("# Regenerate this file from current skills/ directory")
    lines.append("python scripts/generate-skill-registry.py")
    lines.append("")
    lines.append("# Route by use case")
    lines.append("python scripts/skill-router.py --use-case web-design")
    lines.append("python scripts/skill-router.py --all --json")
    lines.append("```")
    lines.append("")

    lines.append("---")
    lines.append(f"*Auto-generated {now} from {total} skills across {len(CATEGORIES)} categories.*")

    return "\n".join(lines) + "\n"


def generate_json(skills: dict[str, dict], categorized: dict[str, list[dict]],
                  profiles: dict) -> str:
    now = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    output = {
        "meta": {
            "generated": now,
            "skill_count": len(skills),
            "category_count": len(CATEGORIES),
            "profile_count": len(profiles),
            "regenerate": "python scripts/generate-skill-registry.py",
        },
        "categories": {},
        "profiles": profiles,
        "skills": {},
    }

    for cat_id, cat in CATEGORIES.items():
        output["categories"][cat_id] = {
            "label": cat["label"],
            "slugs": [s["dir"] for s in categorized.get(cat_id, [])],
        }

    for slug, s in sorted(skills.items()):
        cat_for = "uncategorized"
        for cid, cat in CATEGORIES.items():
            if slug in cat["skills"]:
                cat_for = cid
                break
        output["skills"][slug] = {
            "name": s["name"],
            "dir": s["dir"],
            "version": s["version"] or None,
            "description": s["description"],
            "category": cat_for,
            "invoke": f"/{slug}",
        }

    return json.dumps(output, indent=2, ensure_ascii=False) + "\n"


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--json", action="store_true", help="emit JSON instead of Markdown")
    parser.add_argument("--stdout", action="store_true", help="print to stdout instead of file")
    args = parser.parse_args()

    skills = collect_skills()
    if not skills:
        print("No skills found in skills/", file=sys.stderr)
        return 1

    categorized = categorize(skills)
    profiles = load_profiles()

    if args.json:
        content = generate_json(skills, categorized, profiles)
        if args.stdout:
            print(content)
        else:
            out = ROOT / "skill-registry.json"
            out.write_text(content, encoding="utf-8")
            print(f"Wrote {out} ({len(skills)} skills)")
    else:
        content = generate_md(skills, categorized, profiles)
        if args.stdout:
            print(content)
        else:
            OUTPUT_PATH.write_text(content, encoding="utf-8")
            print(f"Wrote {OUTPUT_PATH} ({len(skills)} skills)")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
