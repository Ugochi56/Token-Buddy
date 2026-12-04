#!/usr/bin/env python3
"""Token Buddy v2 native Antigravity plugin installer (Windows, macOS, Linux).

Auto-detects the user's .gemini directory, installs Token Buddy as a native
Antigravity plugin (`<gemini>/config/plugins/token-buddy/`) bundling its skill,
always-on rules (`rules/AGENTS.md`), manifest (`plugin.json`), and logo, cleans
up any legacy loose v1 skill/GEMINI.md entries, creates the `token-buddy` CLI
launcher, and launches the dashboard once.

Usage:
  python install.py
  python install.py --uninstall
"""

from __future__ import annotations

import argparse
import os
import re
import shutil
import stat
import subprocess
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent
SKILL_SRC = REPO_ROOT / ".agents" / "skills" / "token-buddy"
SCRIPTS_DIR = SKILL_SRC / "scripts"
sys.path.insert(0, str(SCRIPTS_DIR))

import locate_gemini as lg  # noqa: E402

RULE_START = "<!-- TOKEN-BUDDY:START -->"
RULE_END = "<!-- TOKEN-BUDDY:END -->"


def _cleanup_legacy_v1(config_dir: Path, skills_dir: Path) -> None:
    """Remove legacy v1 loose skill copies and GEMINI.md block to avoid duplicates."""
    for legacy_name in ("token-buddy", "token-budget"):
        legacy_dir = skills_dir / legacy_name
        if legacy_dir.exists():
            shutil.rmtree(legacy_dir)

    gemini_md = config_dir / "GEMINI.md"
    if gemini_md.is_file():
        existing = gemini_md.read_text(encoding="utf-8")
        pattern = re.compile(rf"\n?{re.escape(RULE_START)}.*?{re.escape(RULE_END)}\n?", re.DOTALL)
        if pattern.search(existing):
            cleaned = pattern.sub("\n", existing).strip()
            if cleaned:
                gemini_md.write_text(cleaned + "\n", encoding="utf-8")
            else:
                gemini_md.unlink()


def _create_launcher(dashboard_path: Path) -> Path | None:
    bin_dir = Path.home() / ".local" / "bin"
    try:
        bin_dir.mkdir(parents=True, exist_ok=True)
    except OSError:
        return None

    if os.name == "nt":
        shim = bin_dir / "token-buddy.cmd"
        shim.write_text(f'@echo off\r\npython "{dashboard_path}" %*\r\n', encoding="utf-8")
        return shim

    shim = bin_dir / "token-buddy"
    shim.write_text(f'#!/usr/bin/env sh\nexec python3 "{dashboard_path}" "$@"\n', encoding="utf-8")
    shim.chmod(shim.stat().st_mode | stat.S_IXUSR | stat.S_IXGRP | stat.S_IXOTH)
    return shim


def install() -> int:
    if not SKILL_SRC.is_dir():
        print(f"Error: skill source not found at {SKILL_SRC}", file=sys.stderr)
        return 1

    info = lg.locate_gemini()
    config_dir = Path(str(info["config_dir"]))
    skills_dir = Path(str(info["skills_dir"]))
    plugins_dir = Path(str(info["plugins_dir"]))
    plugin_dest = plugins_dir / "token-buddy"

    _cleanup_legacy_v1(config_dir, skills_dir)

    plugins_dir.mkdir(parents=True, exist_ok=True)
    if plugin_dest.exists():
        shutil.rmtree(plugin_dest)
    plugin_dest.mkdir(parents=True, exist_ok=True)

    # Copy native plugin manifest, rules, README, logo, and skill
    for rel in ("plugin.json", "README.md"):
        src_file = REPO_ROOT / rel
        if src_file.is_file():
            shutil.copy2(src_file, plugin_dest / rel)

    rules_src = REPO_ROOT / "rules" / "AGENTS.md"
    if rules_src.is_file():
        (plugin_dest / "rules").mkdir(parents=True, exist_ok=True)
        shutil.copy2(rules_src, plugin_dest / "rules" / "AGENTS.md")

    logo_src = REPO_ROOT / "assets" / "token-buddy-banner.webp"
    if logo_src.is_file():
        (plugin_dest / "assets").mkdir(parents=True, exist_ok=True)
        shutil.copy2(logo_src, plugin_dest / "assets" / "token-buddy-banner.webp")

    skill_dest = plugin_dest / "skills" / "token-buddy"
    shutil.copytree(SKILL_SRC, skill_dest, ignore=shutil.ignore_patterns("__pycache__", "*.pyc"))

    dashboard_path = skill_dest / "scripts" / "dashboard.py"
    shim = _create_launcher(dashboard_path)

    print("Token Buddy v2 installed as a native Antigravity plugin!")
    print(f"  Detected .gemini : {info['gemini_root']}")
    print(f"  Plugin installed : {plugin_dest}")
    print("  Manage in UI     : /plugin -> Token Buddy (enable/disable in 1 click)")
    if shim:
        print(f"  CLI launcher     : {shim}")
        path_entries = [p.lower() for p in os.environ.get("PATH", "").split(os.pathsep)]
        if str(shim.parent).lower() not in path_entries:
            print(f"  Note: Add {shim.parent} to your PATH to run `token-buddy` directly.")

    subprocess.run([sys.executable, str(dashboard_path)], check=False)
    return 0


def uninstall() -> int:
    info = lg.locate_gemini()
    config_dir = Path(str(info["config_dir"]))
    skills_dir = Path(str(info["skills_dir"]))
    plugins_dir = Path(str(info["plugins_dir"]))

    plugin_dest = plugins_dir / "token-buddy"
    if plugin_dest.exists():
        shutil.rmtree(plugin_dest)
        print(f"Removed plugin: {plugin_dest}")

    _cleanup_legacy_v1(config_dir, skills_dir)

    bin_dir = Path.home() / ".local" / "bin"
    for name in ("token-buddy.cmd", "token-buddy"):
        p = bin_dir / name
        if p.exists():
            p.unlink()
            print(f"Removed launcher: {p}")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description="Install or uninstall Token Buddy v2 for Antigravity.")
    parser.add_argument("--uninstall", action="store_true", help="Remove Token Buddy plugin and launcher.")
    args = parser.parse_args()
    return uninstall() if args.uninstall else install()


if __name__ == "__main__":
    raise SystemExit(main())
