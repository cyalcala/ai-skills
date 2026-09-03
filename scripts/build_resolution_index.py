"""Compile skill-registry.json + manifest/skill-relations.json +
manifest/reference-skills.json into one fast, keyword-indexed lookup file:
manifest/skill-resolution-index.json.

Formations (the assembled-shape layer) are derived directly from
skill-relations.json's edges -- NOT a separate hand-maintained file. An
edge whose relation is "orchestrator", "compose", "sequential", or
"run_all_applicable" describes skills genuinely meant to be used together
(as opposed to "disambiguate_by_*"/"default_over"/"authoritative_over"/
"opt_in_only" edges, which describe picking ONE of several alternatives --
not a formation). Deriving formations from the same edges that already
back individual skill relations means there is exactly one source of
truth (CATALOG.md's audited prose, transcribed once into
skill-relations.json); nothing here is invented or hand-duplicated.

This is a build step, not a router: it turns prose (CATALOG.md's hand-written
overlap-resolution notes, transcribed into manifest/skill-relations.json),
the existing skill-registry.json, and the wider reference catalog (ECC and
ComposioHQ/awesome-claude-skills metadata, from manifest/reference-skills.json)
into a flat dict a script can query with plain dict lookups -- no file I/O,
no parsing, no model inference per query.

Every skill carries a trust_status:
  - "installed"        -- one of this repo's own skills. Directly usable.
  - "reference_only"    -- known to exist in ECC or ComposioHQ, name+one-line
                           description only. NOT installed, NOT invocable,
                           NOT formation-eligible until individually promoted
                           (hash-pinned, license-checked, blocked-surfaces
                           declared -- see AGK's ADR-0007/ADR-0008).
  - "reference_only_aggregate" -- same as above, but one entry standing in for
                           many near-identical items (the 832 Composio
                           per-app automation skills) to avoid diluting
                           search relevance with near-duplicates.
manifest/reference-skills.json documents this boundary in full; this script
only reads it, it never grants a reference entry any new capability.

Run: python scripts/build_resolution_index.py
Safe to re-run: always overwrites manifest/skill-resolution-index.json.
"""

from __future__ import annotations

import json
import re
from pathlib import Path
from datetime import datetime, timezone

ROOT = Path(__file__).resolve().parent.parent
REGISTRY_PATH = ROOT / "skill-registry.json"
RELATIONS_PATH = ROOT / "manifest" / "skill-relations.json"
REFERENCE_PATH = ROOT / "manifest" / "reference-skills.json"
OUTPUT_PATH = ROOT / "manifest" / "skill-resolution-index.json"

STOPWORDS = {
    "the", "a", "an", "and", "or", "of", "to", "for", "in", "on", "with",
    "this", "that", "is", "are", "as", "by", "its", "it", "be", "when",
    "use", "using", "not", "any", "than", "into", "from", "your", "you",
    "their", "each", "one", "own", "will", "can", "should", "then", "also",
}

TOKEN_RE = re.compile(r"[a-z0-9]+")


def tokenize(text: str) -> set[str]:
    words = TOKEN_RE.findall(text.lower())
    return {w for w in words if len(w) >= 3 and w not in STOPWORDS}


def load_json(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


FORMATION_RELATIONS = {"orchestrator", "compose", "sequential", "run_all_applicable"}


def role_for(relation: str, index: int) -> str:
    if relation == "orchestrator":
        return "lead" if index == 0 else "routed_pool"
    if relation == "run_all_applicable":
        return "parallel"
    if relation == "sequential":
        return f"step_{index + 1}"
    return "compose_peer"  # relation == "compose"


def build_formations(relations: dict) -> tuple[dict, dict]:
    formations: dict[str, dict] = {}
    formation_keywords: dict[str, list[str]] = {}
    counters: dict[str, int] = {}

    for edge in relations.get("edges", []):
        relation = edge["relation"]
        if relation not in FORMATION_RELATIONS:
            continue
        counters[relation] = counters.get(relation, 0) + 1
        fid = f"{relation}-{counters[relation]}"
        members = edge["members"]

        label = f"{relation}: " + " + ".join(members[:3])
        if len(members) > 3:
            label += f" (+{len(members) - 3} more)"

        formations[fid] = {
            "id": fid,
            "shape": relation,
            "label": label,
            "members": [{"skill": m, "role": role_for(relation, i)} for i, m in enumerate(members)],
            "note": edge["note"],
        }

        tokens = tokenize(label)
        for m in members:
            tokens |= tokenize(m.replace("-", " "))
        tokens |= tokenize(edge["note"])
        for tok in tokens:
            formation_keywords.setdefault(tok, []).append(fid)

    for tok, ids in formation_keywords.items():
        formation_keywords[tok] = sorted(set(ids))

    return formations, formation_keywords


def build() -> dict:
    registry = load_json(REGISTRY_PATH)
    relations = load_json(RELATIONS_PATH)
    reference = load_json(REFERENCE_PATH) if REFERENCE_PATH.exists() else {"entries": []}

    skills_in: dict = registry.get("skills", {})
    cross_cutting = {e["skill"]: e["note"] for e in relations.get("cross_cutting_modifiers", [])}

    cluster_of: dict[str, str] = {}
    for cluster in relations.get("clusters", []):
        for slug in cluster.get("members", []):
            cluster_of[slug] = cluster["id"]

    edges_by_skill: dict[str, list[dict]] = {}
    for edge in relations.get("edges", []):
        members = edge["members"]
        for slug in members:
            edges_by_skill.setdefault(slug, []).append({
                "relation": edge["relation"],
                "with": [m for m in members if m != slug],
                "note": edge["note"],
            })

    formations, formation_keyword_index = build_formations(relations)

    out_skills: dict[str, dict] = {}
    keyword_index: dict[str, list[str]] = {}

    for slug, rec in skills_in.items():
        name = rec.get("name", slug)
        description = rec.get("description") or ""
        category = rec.get("category")
        invoke = rec.get("invoke")

        out_skills[slug] = {
            "name": name,
            "dir": rec.get("dir", slug),
            "description": description,
            "category": category,
            "invoke": invoke,
            "trust_status": "installed",
            "cross_cutting": slug in cross_cutting,
            "cross_cutting_note": cross_cutting.get(slug),
            "catalog_cluster": cluster_of.get(slug),
            "relations": edges_by_skill.get(slug, []),
        }

        tokens = tokenize(name.replace("-", " ")) | tokenize(description)
        for tok in tokens:
            keyword_index.setdefault(tok, []).append(slug)

    reference_count = 0
    skipped_collisions: list[str] = []
    for entry in reference.get("entries", []):
        slug = entry["slug"]
        if slug in out_skills:
            # An installed skill already owns this slug (e.g. ecc-security-scan
            # is both this repo's promoted adaptation AND the raw ECC source's
            # own slug once prefixed). Never let a reference_only entry
            # overwrite an installed one -- installed status is a stronger,
            # already-reviewed claim.
            skipped_collisions.append(slug)
            continue
        name = entry.get("name", slug)
        description = entry.get("description", "")
        trust_status = entry.get("trust_status", "reference_only")

        out_skills[slug] = {
            "name": name,
            "dir": None,
            "description": description,
            "category": entry.get("source_repo"),
            "invoke": None,
            "trust_status": trust_status,
            "cross_cutting": False,
            "cross_cutting_note": None,
            "catalog_cluster": None,
            "relations": [],
            "source_repo": entry.get("source_repo"),
            "source_path": entry.get("source_path"),
        }
        if trust_status == "reference_only_aggregate":
            out_skills[slug]["aggregate_app_count"] = entry.get("app_count")
        reference_count += 1

        # Index name + description only -- never the aggregate's app_slugs list,
        # which would otherwise inject ~832 near-duplicate keyword contributions.
        tokens = tokenize(name.replace("-", " ")) | tokenize(description)
        for tok in tokens:
            keyword_index.setdefault(tok, []).append(slug)

    for tok, slugs in keyword_index.items():
        keyword_index[tok] = sorted(set(slugs))

    return {
        "schema_version": 1,
        "generated_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "generated_by": "scripts/build_resolution_index.py",
        "sources": {
            "registry": "skill-registry.json",
            "relations": "manifest/skill-relations.json (hand-transcribed from CATALOG.md)",
            "reference": "manifest/reference-skills.json (ECC + ComposioHQ metadata, reference_only)",
        },
        "cross_cutting_modifiers": [
            {"skill": e["skill"], "note": e["note"]}
            for e in relations.get("cross_cutting_modifiers", [])
        ],
        "skill_count": len(out_skills),
        "installed_count": len(skills_in),
        "reference_count": reference_count,
        "reference_collisions_skipped": skipped_collisions,
        "keyword_count": len(keyword_index),
        "edge_count": len(relations.get("edges", [])),
        "formation_count": len(formations),
        "skills": out_skills,
        "keyword_index": keyword_index,
        "formations": formations,
        "formation_keyword_index": formation_keyword_index,
    }


def main() -> int:
    index = build()
    OUTPUT_PATH.write_text(
        json.dumps(index, indent=2, ensure_ascii=False, sort_keys=True) + "\n",
        encoding="utf-8",
    )
    print(
        f"Wrote {OUTPUT_PATH} "
        f"({index['installed_count']} installed + {index['reference_count']} reference_only "
        f"= {index['skill_count']} entries, {index['keyword_count']} keywords, "
        f"{index['edge_count']} composability edges, {index['formation_count']} formations)"
    )
    if index["reference_collisions_skipped"]:
        print(
            "  skipped reference entries (slug already installed, installed wins): "
            + ", ".join(index["reference_collisions_skipped"])
        )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
