#!/usr/bin/env python3
"""Check required skill-package paths and YAML-frontmatter basics (stdlib only)."""
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parent.parent
REQUIRED = [
    "SKILL.md", "README.md", "PROJECT_SETUP.md", "references/TEAM_HANDOFF.md",
    "references/2D_PIXEL_PIPELINE.md", "references/3D_RIGGING_PIPELINE.md",
    "references/ANIMATION_COMBAT.md", "references/ENGINE_IMPORT.md",
    "references/VFX_SHADERS.md", "references/ART_DIRECTION_SYNC.md",
    "references/QUALITY_AND_DELIVERY.md", "templates/ASSET_REQUEST.md",
    "templates/ANIMATION_SPEC.md", "templates/HANDOFF.md",
    "templates/QA_REPORT.md", "templates/asset_manifest.example.json",
    "examples/ASH_WARDEN_PIPELINE.md", "scripts/pack_sprites.py",
    "scripts/validate_atlas.py", "tests/test_pipeline.py"
]


def run():
    errors = [f"missing: {rel}" for rel in REQUIRED if not (ROOT / rel).is_file()]
    skill = (ROOT / "SKILL.md").read_text(encoding="utf-8")
    if not skill.startswith("---\n"):
        errors.append("SKILL.md requires frontmatter")
    else:
        m = re.search(r"\A---\n(.*?)\n---\n", skill, flags=re.S)
        if not m:
            errors.append("SKILL.md missing closing frontmatter marker")
        else:
            header = m.group(1)
            if not re.search(r"^name: dark-forge-technical-artist-animator$", header, flags=re.M):
                errors.append("wrong frontmatter name")
            if not re.search(r"^description:", header, flags=re.M):
                errors.append("missing frontmatter description")
    # Main SKILL.md lists paths in backticks; verify all localized references.
    for path in re.findall(r"`((?:references|templates|examples|scripts|tests)/[^`\n]+?)`", skill):
        if path.endswith("/") or "<" in path or " " in path:
            continue
        if not (ROOT / path).is_file():
            errors.append(f"broken SKILL.md link: {path}")
    for message in errors:
        print("FAIL:", message)
    print(f"Checked {len(REQUIRED)} required files and main skill references")
    if errors:
        return 1
    print("PASS: skill package structure")
    return 0


if __name__ == "__main__":
    sys.exit(run())
