"""DARK FORGE 2.5. Select the cheapest safe path. No network or writes."""
import os
import re
import subprocess
from pathlib import PurePosixPath

# Only changes isolated from the room, rig, gameplay and shared render code
# can omit the cinematic inspection. Unknown or mixed inputs retain coverage.
HUD = {"scripts/qa/table_view_smoke.gd", "scripts/ui/hud_visual_v2.gd",
       "tests/unit/test_hud_visual_v2.gd"}
FULL = ("scripts/core/", "scripts/save/", "scripts/autoload/", "scripts/combat/",
        "scripts/battle/", "scripts/run/", "scripts/campaign/", "resources/cards/",
        "resources/enemies/", "addons/", ".github/workflows/")
CRITICAL = {"save", "progression", "rules", "balance", "release", "migration",
            "architecture", "dependencies"}
TARGETED = {"motion", "integration", "input", "shader", "physics", "performance", "layout"}


# Optional branch previews only. Never substitute these for a final gate.
PREVIEW = {
    "watch": {"scripts/qa/table_3d_vigil.gd"},
    "hall": {"scripts/qa/table_3d_scriptorium.gd", "scripts/qa/table_3d_hall.gd"},
    "dealer": {"scripts/qa/dealer_body.gd", "scripts/qa/dealer_fabric.gd",
               "scripts/qa/dealer_drape.gd"},
}


def preview_scope(paths):
    changed = set(paths) - {"docs/forge/board.json"}
    return next((name for name, allowed in PREVIEW.items() if changed and changed <= allowed), None)


def hud_only(paths):
    def hud(p):
        return p in HUD or (p.startswith("assets/ui/table_hud_d/") and
                            p.endswith((".png", ".svg", ".webp", ".import")))
    return (any(hud(p) for p in paths) and
            all(".." not in PurePosixPath(p).parts and
                (hud(p) or p in {"CHANGELOG.md", "docs/forge/board.json"} or
                 (p.startswith("docs/") and p.endswith(".md"))) for p in paths))


def plan(paths, risks=(), gates=()):
    """Classify an actual diff or proposed scope. Preserve every explicit gate."""
    risks, checks = set(risks), set(gates)
    if risks - CRITICAL - TARGETED:
        raise ValueError("unknown risk")
    for path in paths:
        if not path or path.startswith("/") or ".." in path.split("/") or "\\" in path:
            raise ValueError("expected repository-relative paths")
    visual = hud_only(paths) or any(
        p.startswith(("assets/", "scripts/ui/", "scripts/table/", "scripts/qa/dealer",
                      "scripts/qa/table_3d", "scenes/", "tools/table_3d/"))
        or p.endswith((".gdshader", ".glb", ".tscn")) for p in paths)
    if visual or risks & {"layout", "shader", "motion", "physics"}:
        checks.update(("native", "visual"))
    if risks & {"motion", "physics"}:
        checks.add("motion")
    if "performance" in risks:
        checks.add("hardware")
    if "balance" in risks:
        checks.add("paired")
    if "release" in risks:
        checks.update(("owner", "license"))
    if (risks & CRITICAL or checks & {"campaign", "paired", "owner", "license"} or
            any(p.startswith(FULL) or p in {"project.godot", "export_presets.cfg"} or
                re.search(r"(save|run_state|progression|migration|balance)", p.lower()) for p in paths)):
        mode = "FULL"
        checks.update(("regression", "campaign"))
    elif (not risks and paths and
          not checks - {"native", "visual", "layout"} and
          (hud_only(paths) or all(p.endswith(".md") for p in paths))):
        mode = "FAST"
    else:
        mode = "STANDARD"
        checks.add("targeted")
    checks.add("self")
    result = {"mode": mode, "checks": sorted(checks), "hud_only": hud_only(paths)}
    scope = preview_scope(paths)
    if (scope and mode != "FULL" and "hardware" not in checks and
            not risks - {"motion", "shader", "layout"}):
        result["preview"] = scope
    return result


def capture_required():
    base = os.environ.get("BEFORE", "")
    if os.environ.get("GITHUB_EVENT_NAME") != "push" or not re.fullmatch("[0-9a-f]{40}", base):
        return True
    try:
        # No rename folding. A move out of a critical folder still counts.
        changed = subprocess.check_output(
            ["git", "diff", "--no-renames", "--name-only", "-z", base, "HEAD"])
        paths = [os.fsdecode(p) for p in changed.split(b"\0") if p]
    except (OSError, subprocess.CalledProcessError):
        return True
    return not hud_only(paths)


if __name__ == "__main__":
    print("capture=" + ("true" if capture_required() else "false"))
