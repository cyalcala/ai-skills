"""Compile skill-registry.json + manifest/skill-relations.json into one fast,
keyword-indexed lookup file: manifest/skill-resolution-index.json.

This is a build step, not a router: it turns prose (CATALOG.md's hand-written
overlap-resolution notes, transcribed into manifest/skill-relations.json) and
the existing skill-registry.json into a flat dict a script can query with
plain dict lookups -- no file I/O, no parsing, no model inference per query.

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


def build() -> dict:
    registry = load_json(REGISTRY_PATH)
    relations = load_json(RELATIONS_PATH)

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
            "cross_cutting": slug in cross_cutting,
            "cross_cutting_note": cross_cutting.get(slug),
            "catalog_cluster": cluster_of.get(slug),
            "relations": edges_by_skill.get(slug, []),
        }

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
        },
        "skill_count": len(out_skills),
        "keyword_count": len(keyword_index),
        "edge_count": len(relations.get("edges", [])),
        "skills": out_skills,
        "keyword_index": keyword_index,
    }


def main() -> int:
    index = build()
    OUTPUT_PATH.write_text(
        json.dumps(index, indent=2, ensure_ascii=False, sort_keys=True) + "\n",
        encoding="utf-8",
    )
    print(
        f"Wrote {OUTPUT_PATH} "
        f"({index['skill_count']} skills, {index['keyword_count']} keywords, "
        f"{index['edge_count']} composability edges)"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
