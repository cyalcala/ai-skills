#!/usr/bin/env python3
"""Check or apply updates for registry-backed skills in the local source tree.

This intentionally updates only skills declared in manifest/skill-lock.json with
a source URL and skillPath. Native skills and entries without a stable path are
left untouched and reported for human review.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import shutil
import subprocess
import tempfile
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MANIFEST_PATH = ROOT / "manifest" / "skill-lock.json"
SKILLS_DIR = ROOT / "skills"


def tree_hash(path: Path) -> str:
    digest = hashlib.sha256()
    for file in sorted(p for p in path.rglob("*") if p.is_file() and ".git" not in p.parts):
        digest.update(str(file.relative_to(path)).replace("\\", "/").encode())
        digest.update(file.read_bytes())
    return digest.hexdigest()


def clone(url: str, destination: Path, timeout: int) -> None:
    subprocess.run(
        ["git", "clone", "--depth", "1", "--filter=blob:none", url, str(destination)],
        check=True,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
        timeout=timeout,
    )


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true", help="copy changed registry skills into skills/")
    parser.add_argument("--check", action="store_true", help="check for updates without changing files (default)")
    parser.add_argument("--timeout", type=int, default=20, help="maximum seconds per source fetch (default: 20)")
    args = parser.parse_args()

    manifest = json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    updates: list[tuple[str, Path, Path, str]] = []
    skipped: list[str] = []

    with tempfile.TemporaryDirectory(prefix="ai-skills-update-", ignore_cleanup_errors=True) as temp:
        temp_root = Path(temp)
        for name, entry in manifest.get("skills", {}).items():
            url = entry.get("sourceUrl")
            skill_path = entry.get("skillPath")
            if not url or not skill_path:
                skipped.append(f"{name}: no sourceUrl + skillPath; manual review")
                continue
            checkout = temp_root / name
            try:
                clone(url, checkout, args.timeout)
            except (OSError, subprocess.CalledProcessError, subprocess.TimeoutExpired) as exc:
                skipped.append(f"{name}: fetch failed ({exc})")
                continue
            source = checkout / skill_path
            target = SKILLS_DIR / name
            if not source.is_dir() or not (source / "SKILL.md").is_file():
                skipped.append(f"{name}: skillPath not found: {skill_path}")
                continue
            source_hash = tree_hash(source)
            target_hash = tree_hash(target) if target.is_dir() else None
            if source_hash != target_hash:
                updates.append((name, source, target, source_hash))

        print(f"Registry-backed updates available: {len(updates)}")
        for name, _, target, _ in updates:
            print(f"- {name}: {target.relative_to(ROOT)}")
        for item in skipped:
            print(f"- skipped: {item}")

        if not args.apply or not updates:
            return 0

        if subprocess.run(["git", "status", "--porcelain"], cwd=ROOT, capture_output=True, text=True, check=True).stdout.strip():
            print("Refusing --apply with a dirty worktree. Commit or stash local changes first.")
            return 2

        stamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
        backup_root = ROOT / ".backups" / "registry-skills" / stamp
        backup_root.mkdir(parents=True)
        for name, source, target, source_hash in updates:
            if target.exists():
                shutil.copytree(target, backup_root / name)
                shutil.rmtree(target)
            shutil.copytree(source, target)
            manifest["skills"][name]["localTreeHash"] = source_hash
        MANIFEST_PATH.write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
        print(f"Applied {len(updates)} updates. Backups: {backup_root.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
