#!/usr/bin/env python3
"""Print the bundled skill set or a focused starting profile."""

from __future__ import annotations

import argparse
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SKILLS_DIR = ROOT / "skills"
PROFILES = ROOT / "manifest" / "use-case-profiles.json"


def skill_name(skill_dir: Path) -> str | None:
    text = (skill_dir / "SKILL.md").read_text(encoding="utf-8")
    match = re.search(r"^name:\s*([^\r\n]+)\s*$", text, re.MULTILINE)
    return match.group(1).strip().strip('"\'') if match else None


def inventory() -> dict[str, Path]:
    result: dict[str, Path] = {}
    for directory in sorted(SKILLS_DIR.iterdir()):
        if directory.is_dir() and (directory / "SKILL.md").is_file():
            name = skill_name(directory)
            if name:
                result[name] = directory
    return result


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--list", action="store_true", help="list available profiles")
    parser.add_argument("--use-case", metavar="NAME", help="print skills for a profile")
    parser.add_argument("--all", action="store_true", help="print every bundled skill")
    parser.add_argument("--json", action="store_true", help="emit machine-readable output")
    args = parser.parse_args()

    profiles = json.loads(PROFILES.read_text(encoding="utf-8"))["profiles"]
    inventory_map = inventory()

    if args.list or (not args.use_case and not args.all):
        payload = {"profiles": sorted(profiles), "skill_count": len(inventory_map)}
        if args.json:
            print(json.dumps(payload, indent=2))
        else:
            print(f"Profiles ({len(profiles)}):")
            for name in sorted(profiles):
                print(f"  {name}")
            print(f"\nFull bundle: {len(inventory_map)} skills")
        if not args.use_case and not args.all:
            return 0

    if args.all:
        selected = sorted(inventory_map)
        label = "all"
    else:
        label = args.use_case
        if label not in profiles:
            print(f"Unknown profile: {label}")
            print("Use --list to see available profiles.")
            return 2
        selected = profiles[label]

    missing = [name for name in selected if name not in inventory_map]
    if missing:
        print("Profile references missing skills: " + ", ".join(missing))
        return 1

    entries = [{"name": name, "directory": inventory_map[name].relative_to(ROOT).as_posix(), "invoke": f"${name}"} for name in selected]
    if args.json:
        print(json.dumps({"profile": label, "skills": entries}, indent=2))
    else:
        print(f"{label}: {len(entries)} skills")
        for entry in entries:
            print(f"  {entry['invoke']:<36} {entry['directory']}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
