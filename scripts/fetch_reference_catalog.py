"""One-time-ish maintenance script: extracts name+description metadata (not
full skill bodies) from local clones of affaan-m/ECC and
ComposioHQ/awesome-claude-skills, and writes manifest/reference-skills.json.

This is deliberately NOT wired into build_resolution_index.py's normal run --
it requires two local git clones passed explicitly, and refreshing the
reference catalog is a conscious, occasional action (mirroring AGK's
MANUAL_READ_ONLY / no-silent-phone-home posture), not something that fires on
every build.

Only name + one-line description + source path are extracted. Full SKILL.md
bodies, scripts, and reference files are never read into this repo -- see
manifest/reference-skills.json's own header for the boundary this implies.

The composio-skills/ subfolder (833 auto-generated per-third-party-app
"X-automation" skills wired to the Composio MCP Gateway) is deliberately
aggregated into ONE reference entry rather than indexed individually: they
are near-identical in shape, would dilute keyword-search relevance for
everything else, and -- more importantly -- each one is a live
credential/action-granting integration, not passive reference content. The
full list of app names is preserved inside that one entry for anyone who
needs to know a specific app is covered, without letting 833 near-duplicates
compete in ranked search results.

Usage:
    python scripts/fetch_reference_catalog.py \
        --ecc-clone /path/to/ECC \
        --acs-clone /path/to/awesome-claude-skills
"""

from __future__ import annotations

import argparse
import json
import re
from pathlib import Path
from datetime import datetime, timezone

ROOT = Path(__file__).resolve().parent.parent
OUTPUT_PATH = ROOT / "manifest" / "reference-skills.json"

FRONTMATTER_RE = re.compile(r"^---\s*\n(.*?)\n---\s*\n", re.DOTALL)


def parse_frontmatter(text: str) -> dict[str, str]:
    match = FRONTMATTER_RE.match(text)
    if not match:
        return {}
    block = match.group(1)
    fields: dict[str, str] = {}
    current_key = None
    for line in block.splitlines():
        if not line.strip():
            continue
        if re.match(r"^[A-Za-z0-9_-]+:", line):
            key, _, value = line.partition(":")
            key = key.strip()
            value = value.strip().strip('"').strip("'")
            fields[key] = value
            current_key = key
        elif current_key and line.startswith((" ", "\t")):
            # naive continuation for wrapped scalar values; skip nested maps/lists
            continue
    return fields


def read_skill(skill_md: Path) -> dict[str, str] | None:
    try:
        text = skill_md.read_text(encoding="utf-8", errors="replace")
    except OSError:
        return None
    fm = parse_frontmatter(text)
    name = fm.get("name")
    description = fm.get("description", "")
    if not name:
        return None
    return {"name": name, "description": description}


def extract_ecc(clone_dir: Path) -> list[dict]:
    entries = []
    skills_dir = clone_dir / "skills"
    if not skills_dir.is_dir():
        return entries
    for skill_md in sorted(skills_dir.glob("*/SKILL.md")):
        rec = read_skill(skill_md)
        if not rec:
            continue
        slug = skill_md.parent.name
        entries.append({
            "slug": f"ecc-{slug}",
            "name": rec["name"],
            "description": rec["description"],
            "source_repo": "affaan-m/ECC",
            "source_path": f"skills/{slug}/SKILL.md",
            "trust_status": "reference_only",
        })
    return entries


def extract_acs(clone_dir: Path) -> tuple[list[dict], dict]:
    entries = []
    composio_apps: list[str] = []
    composio_dir = clone_dir / "composio-skills"

    for skill_md in sorted(clone_dir.glob("*/SKILL.md")):
        if composio_dir in skill_md.parents:
            continue
        rec = read_skill(skill_md)
        if not rec:
            continue
        slug = skill_md.parent.name
        entries.append({
            "slug": f"acs-{slug}",
            "name": rec["name"],
            "description": rec["description"],
            "source_repo": "ComposioHQ/awesome-claude-skills",
            "source_path": f"{slug}/SKILL.md",
            "trust_status": "reference_only",
        })

    if composio_dir.is_dir():
        for skill_md in sorted(composio_dir.glob("*/SKILL.md")):
            composio_apps.append(skill_md.parent.name)

    aggregate = {
        "slug": "acs-composio-app-automations",
        "name": "composio-app-automations (aggregate)",
        "description": (
            f"{len(composio_apps)} auto-generated, per-third-party-app automation skills "
            "under composio-skills/, each wiring into the Composio MCP Gateway with live "
            "app authentication (e.g. Slack, Adobe, Ahrefs -- one per connected app). "
            "Aggregated into this single entry rather than indexed individually: they are "
            "near-identical in shape (would dilute keyword search) and each is a "
            "credential/action-granting integration, not passive reference content -- "
            "none are formation-eligible or invocable without their own individual "
            "promotion review, same as any other unpromoted specialist capability."
        ),
        "source_repo": "ComposioHQ/awesome-claude-skills",
        "source_path": "composio-skills/*/SKILL.md",
        "trust_status": "reference_only_aggregate",
        "app_count": len(composio_apps),
        "app_slugs": composio_apps,
    }
    return entries, aggregate


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--ecc-clone", required=True, type=Path)
    parser.add_argument("--acs-clone", required=True, type=Path)
    args = parser.parse_args()

    ecc_entries = extract_ecc(args.ecc_clone)
    acs_entries, composio_aggregate = extract_acs(args.acs_clone)

    output = {
        "schema_version": 1,
        "generated_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "generated_by": "scripts/fetch_reference_catalog.py",
        "boundary_note": (
            "Name + one-line description only, extracted from local clones and never "
            "committed as skill bodies. trust_status=reference_only means: known to exist, "
            "surfaced in scripts/resolve_skills.py output, but NOT installed, NOT "
            "invocable, and NOT formation-eligible until individually promoted the same way "
            "affaan-m/ECC's security-scan was (hash-pinned, license-checked, blocked-surfaces "
            "declared -- see AGK's ADR-0007/ADR-0008 for that process)."
        ),
        "sources": {
            "affaan-m/ECC": {"skill_count": len(ecc_entries), "clone_root_relative": "skills/*/SKILL.md"},
            "ComposioHQ/awesome-claude-skills": {
                "top_level_skill_count": len(acs_entries),
                "composio_app_automation_count": composio_aggregate["app_count"],
                "clone_root_relative": "*/SKILL.md (top level), composio-skills/*/SKILL.md (aggregated)",
            },
        },
        "entries": ecc_entries + acs_entries + [composio_aggregate],
    }

    OUTPUT_PATH.write_text(json.dumps(output, indent=2, ensure_ascii=False, sort_keys=True) + "\n", encoding="utf-8")
    print(
        f"Wrote {OUTPUT_PATH}: "
        f"{len(ecc_entries)} ECC + {len(acs_entries)} ComposioHQ top-level "
        f"+ 1 aggregate ({composio_aggregate['app_count']} Composio app automations inside it)"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
