#!/usr/bin/env python3
"""Validate the portable skill bundle, profiles, and routing contract."""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SKILLS_DIR = ROOT / "skills"
REQUIRED = {
    "web-design-os", "experience-architect", "visual-qa", "creative-tech-selection",
    "cinematic-storytelling", "ai-asset-pipeline", "3d-web-experience", "generative-interaction", "award-critique",
}


def frontmatter(path: Path) -> tuple[str | None, str | None]:
    text = path.read_text(encoding="utf-8")
    if not text.startswith("---\n"):
        return None, None
    end = text.find("\n---", 4)
    if end < 0:
        return None, None
    block = text[4:end]
    name = re.search(r"^name:\s*(.+)$", block, re.MULTILINE)
    description = re.search(r"^description:\s*(.+)$", block, re.MULTILINE)
    return (name.group(1).strip().strip('"\'') if name else None,
            description.group(1).strip().strip('"\'') if description else None)


def main() -> int:
    errors: list[str] = []
    inventory: dict[str, Path] = {}
    for directory in sorted(SKILLS_DIR.iterdir()):
        if not directory.is_dir():
            continue
        skill_file = directory / "SKILL.md"
        if not skill_file.is_file():
            errors.append(f"missing SKILL.md: {directory.relative_to(ROOT)}")
            continue
        name, description = frontmatter(skill_file)
        if not name or not description:
            errors.append(f"invalid frontmatter: {skill_file.relative_to(ROOT)}")
            continue
        if name != directory.name and not (directory.name == "taste-skill" and name == "design-taste-frontend"):
            errors.append(f"folder/name mismatch: {directory.name} -> {name}")
        if not re.fullmatch(r"[a-z0-9-]+", name):
            errors.append(f"invalid skill name: {name}")
        if name in inventory:
            errors.append(f"duplicate skill name: {name}")
        inventory[name] = directory

    missing_required = sorted(REQUIRED - set(inventory))
    errors.extend(f"missing required design skill: {name}" for name in missing_required)

    for config in [ROOT / "manifest" / "use-case-profiles.json", ROOT / "manifest" / "skill-lock.json"]:
        try:
            json.loads(config.read_text(encoding="utf-8"))
        except Exception as exc:  # pragma: no cover - diagnostic path
            errors.append(f"invalid JSON {config.relative_to(ROOT)}: {exc}")

    profiles_path = ROOT / "manifest" / "use-case-profiles.json"
    profiles = json.loads(profiles_path.read_text(encoding="utf-8"))["profiles"]
    for profile, names in profiles.items():
        for name in names:
            if name not in inventory:
                errors.append(f"profile {profile} references missing skill: {name}")

    for path in [ROOT / "README.md", ROOT / "setup.sh", ROOT / "setup.ps1", ROOT / ".claude-plugin" / "marketplace.json"]:
        if path.exists() and re.search(r"\b(?:89|88) skills?\b", path.read_text(encoding="utf-8"), re.IGNORECASE):
            errors.append(f"stale hardcoded skill count in {path.relative_to(ROOT)}")

    if errors:
        print("Design OS validation failed:")
        for error in errors:
            print(f"- {error}")
        return 1
    print(f"Design OS validation passed: {len(inventory)} skills, {len(profiles)} use-case profiles")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
