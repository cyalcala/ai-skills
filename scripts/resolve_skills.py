"""Fast, compiled skill lookup: matches free-text situation description
against manifest/skill-resolution-index.json and prints candidate skills
plus any known composability relations, ranked, without reading CATALOG.md
or any SKILL.md.

Also resolves FORMATIONS -- assembled, multi-skill shapes (lead + routed
pool, parallel group, ordered sequence, or peer compose) derived directly
from skill-relations.json's compose/sequential/orchestrator/
run_all_applicable edges. A formation match is printed as ONE shape with
explicit member roles, not as N separate candidate cards you have to
mentally merge yourself -- see CATALOG.md's "Compiled fast path" section
for why that distinction matters. Edges that are really "pick one of
these, not several" (disambiguate_by_*, default_over, authoritative_over,
opt_in_only) are deliberately NOT formations; they stay attached to
individual skill results below.

This speeds up *discovery* only -- finding which skill(s) plausibly apply
and how they're documented to combine. It does not and cannot make the next
step (actually reading and applying a skill's instructions) sub-millisecond;
that step requires model reasoning, which this script has no part in.

Two trust tiers are mixed in every search (Tier 1: wide reference discovery)
but ranked and labeled apart (Tier 2: narrow, formation-eligible):
  - installed              -- this repo's own skills. Directly usable now.
  - reference_only(_aggregate) -- known to exist in ECC or ComposioHQ, name +
      one-line description only. NOT installed, NOT invocable as-is. Use
      --installed-only to see just what's actually usable right now.

Usage:
    python scripts/resolve_skills.py "audit my site for accessibility issues"
    python scripts/resolve_skills.py --top 3 --installed-only "diagram our AWS architecture"
    python scripts/resolve_skills.py --benchmark 200 "fix a flaky test"
"""

from __future__ import annotations

import argparse
import json
import re
import statistics
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
INDEX_PATH = ROOT / "manifest" / "skill-resolution-index.json"
TOKEN_RE = re.compile(r"[a-z0-9]+")


def tokenize(text: str) -> set[str]:
    return {w for w in TOKEN_RE.findall(text.lower()) if len(w) >= 3}


def load_index() -> dict:
    return json.loads(INDEX_PATH.read_text(encoding="utf-8"))


TRUST_RANK = {"installed": 2, "reference_only": 1, "reference_only_aggregate": 0}


def resolve(index: dict, query: str, top: int, installed_only: bool = False) -> list[tuple[str, float]]:
    tokens = tokenize(query)
    keyword_index: dict[str, list[str]] = index["keyword_index"]
    skills: dict[str, dict] = index["skills"]

    scores: dict[str, float] = {}
    for tok in tokens:
        for slug in keyword_index.get(tok, ()):
            scores[slug] = scores.get(slug, 0.0) + 1.0

    query_lower = query.lower()
    for slug, rec in skills.items():
        if slug in query_lower or rec["name"].lower() in query_lower:
            scores[slug] = scores.get(slug, 0.0) + 5.0

    if installed_only:
        scores = {slug: s for slug, s in scores.items() if skills[slug]["trust_status"] == "installed"}

    # Relevance first -- a highly-relevant reference_only match must outrank a
    # weakly-relevant installed one, or this stops being an honest discovery
    # tool. Trust tier only breaks a tie between equally relevant candidates.
    ranked = sorted(
        scores.items(),
        key=lambda kv: (kv[1], TRUST_RANK.get(skills[kv[0]]["trust_status"], 0)),
        reverse=True,
    )
    return ranked[:top]


def resolve_formations(index: dict, query: str, top: int) -> list[tuple[str, float]]:
    tokens = tokenize(query)
    formation_keywords: dict[str, list[str]] = index.get("formation_keyword_index", {})

    scores: dict[str, float] = {}
    for tok in tokens:
        for fid in formation_keywords.get(tok, ()):
            scores[fid] = scores.get(fid, 0.0) + 1.0

    ranked = sorted(scores.items(), key=lambda kv: kv[1], reverse=True)
    return ranked[:top]


def format_formation(index: dict, fid: str, score: float) -> str:
    f = index["formations"][fid]
    lines = [f"  FORMATION [{f['shape']}] {f['id']}  (score {score:g})"]
    lines.append(f"    {f['note']}")
    for m in f["members"]:
        lines.append(f"      - {m['skill']}  [{m['role']}]")
    cross = index.get("cross_cutting_modifiers", [])
    if cross:
        names = ", ".join(c["skill"] for c in cross)
        lines.append(f"    cross-cutting modifiers available (apply throughout, not a member): {names}")
    return "\n".join(lines)


def format_result(index: dict, slug: str, score: float) -> str:
    rec = index["skills"][slug]
    status = rec["trust_status"]
    if status == "installed":
        banner = "INSTALLED -- directly usable"
    elif status == "reference_only_aggregate":
        banner = f"REFERENCE ONLY (aggregate of {rec.get('aggregate_app_count', '?')} items) -- NOT invocable, requires individual promotion"
    else:
        banner = f"REFERENCE ONLY ({rec.get('source_repo', 'external')}) -- NOT installed, NOT invocable until promoted"

    lines = [f"  {slug}  (score {score:g}, cluster: {rec['catalog_cluster'] or 'uncataloged'})  [{banner}]"]
    if rec.get("invoke"):
        lines.append(f"    invoke: {rec['invoke']}")
    if rec.get("source_path"):
        lines.append(f"    source: {rec.get('source_repo')} :: {rec['source_path']}")
    if rec.get("description"):
        desc = rec["description"]
        lines.append(f"    {desc[:200]}{'...' if len(desc) > 200 else ''}")
    if rec.get("cross_cutting"):
        lines.append(f"    cross-cutting modifier: {rec['cross_cutting_note']}")
    for rel in rec.get("relations", []):
        others = ", ".join(rel["with"])
        lines.append(f"    [{rel['relation']}] with {others}: {rel['note']}")
    if status == "installed" and not rec.get("relations") and not rec.get("cross_cutting"):
        lines.append("    (no cataloged composability relation -- see CATALOG.md's uncataloged_note)")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("query", nargs="*", help="free-text description of the situation")
    parser.add_argument("--top", type=int, default=5, help="max candidates to show (default 5)")
    parser.add_argument("--top-formations", type=int, default=2, help="max formations to show (default 2)")
    parser.add_argument("--no-formations", action="store_true", help="skip formation resolution, show individual candidates only")
    parser.add_argument("--installed-only", action="store_true", help="only show installed (Tier 2, formation-eligible) skills, hide reference_only candidates")
    parser.add_argument("--benchmark", type=int, default=0, metavar="N", help="repeat the resolve N times and report timing stats instead of results")
    args = parser.parse_args()

    query = " ".join(args.query) if args.query else ""
    if not query:
        parser.error("provide a query, e.g. python scripts/resolve_skills.py \"audit my site for accessibility\"")

    load_start = time.perf_counter()
    index = load_index()
    load_elapsed_ms = (time.perf_counter() - load_start) * 1000

    def full_resolve():
        formation_hits = [] if args.no_formations else resolve_formations(index, query, args.top_formations)
        skill_hits = resolve(index, query, args.top, args.installed_only)
        return formation_hits, skill_hits

    if args.benchmark:
        samples_us = []
        for _ in range(args.benchmark):
            t0 = time.perf_counter()
            full_resolve()
            samples_us.append((time.perf_counter() - t0) * 1_000_000)
        print(f"index load: {load_elapsed_ms:.3f} ms (one-time, {index['installed_count']} installed + {index['reference_count']} reference = {index['skill_count']} entries, {index['keyword_count']} keywords, {index['formation_count']} formations)")
        print(f"formation + skill resolve() over {args.benchmark} runs, query={query!r}:")
        print(f"  min:    {min(samples_us):.2f} us")
        print(f"  median: {statistics.median(samples_us):.2f} us")
        print(f"  mean:   {statistics.mean(samples_us):.2f} us")
        print(f"  max:    {max(samples_us):.2f} us")
        return 0

    t0 = time.perf_counter()
    formation_hits, skill_hits = full_resolve()
    elapsed_us = (time.perf_counter() - t0) * 1_000_000

    print(f"query: {query!r}")
    print(f"index load: {load_elapsed_ms:.3f} ms (one-time) | resolve: {elapsed_us:.2f} us (this lookup, index already in memory)")

    if formation_hits:
        print(f"top {len(formation_hits)} formation(s) -- assembled shape, not individual picks:")
        for fid, score in formation_hits:
            print(format_formation(index, fid, score))
        print()

    if not skill_hits and not formation_hits:
        print("no keyword matches -- try different phrasing, or check CATALOG.md / ComposioHQ/awesome-claude-skills directly")
        return 0
    if skill_hits:
        print(f"top {len(skill_hits)} individual candidate(s) (includes formation members and anything not part of a formation):")
        for slug, score in skill_hits:
            print(format_result(index, slug, score))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
