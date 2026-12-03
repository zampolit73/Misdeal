"""Reproduce selected Travel detail crops for Art Correction 8.3.

No new painting or scene edits. Default check verifies decoded pixels and
leaves the tree untouched; --write creates the lossless WebP derivatives.
Requires Pillow, already used by the developer art tooling.
"""
from pathlib import Path
from PIL import Image
import argparse
import hashlib
import json

ROOT = Path(__file__).resolve().parents[2]
TRAVEL = Path("assets/pixel/travel")
OUT = Path("assets/pixel/ui/approved_event_choice_polish/context_v83")

# Half-open source rectangles (left, top, right, bottom); all have the exact
# 384:160 aspect. Alpha patches use the actual registered master/coordinates.
MOON = TRAVEL / "batch_03/scene_09_moon_seal"
ECHO = TRAVEL / "batch_03/scene_10_echo_crypt"
DEBTOR = TRAVEL / "batch_02/debtor_bones"
CROWN = TRAVEL / "batch_02/broken_crown/small_props"

RECIPES = {
    "moon_seal/keep": (MOON / "master/scene.webp", MOON / "layers/entry.png", (660,286,1044,446)),
    "moon_seal/sell": (MOON / "master/scene.webp", MOON / "outcomes/sell.png", (880,337,1264,497)),
    "moon_seal/burn": (MOON / "master/scene.webp", MOON / "outcomes/burn.png", (896,337,1280,497)),
    "debtor_bones/safe": (DEBTOR / "outcomes/leave/final.png", None, (575,353,911,493)),
    "debtor_bones/break": (DEBTOR / "outcomes/break/final.png", None, (687,323,1071,483)),
    "broken_crown/break": (CROWN / "layers/base_1280.png", CROWN / "layers/break_state.png", (615,303,999,463)),
    "broken_crown/melt": (CROWN / "layers/base_1280.png", CROWN / "layers/melt_state.png", (615,303,999,463)),
}
for action, rect in {
    "relic_forced": (495,270,1263,590),
    "relic_kept": (495,270,1263,590),
    "empty_plain": (243,353,627,513),
    "empty_kept": (243,353,627,513),
    "gold_plain": (216,347,600,507),
    "gold_kept": (216,347,600,507),
    "listen_plain": (259,344,643,504),
    "listen_kept": (259,344,643,504),
}.items():
    RECIPES[f"echo_crypt/{action}"] = (ECHO / "master/scene.webp", ECHO / f"outcomes/{action}.png", rect)


def render(recipe):
    base, overlay, rect = recipe
    with Image.open(ROOT / base) as src:
        assert src.size == (1280,720), base
        image = src.convert("RGBA")
    if overlay is not None:
        with Image.open(ROOT / overlay) as src:
            assert src.size == image.size and src.mode == "RGBA", overlay
            image.alpha_composite(src)
    x0,y0,x1,y1 = rect
    assert 0 <= x0 < x1 <= image.width and 0 <= y0 < y1 <= image.height
    assert (x1-x0)*160 == (y1-y0)*384
    image = image.convert("RGB").crop(rect)
    if image.size != (384,160):
        image = image.resize((384,160), Image.Resampling.LANCZOS)
    return image


def sha(path):
    return hashlib.sha256((ROOT / path).read_bytes()).hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write", action="store_true")
    parser.add_argument("--manifest", action="store_true")
    args = parser.parse_args()
    manifest = {}
    for key, recipe in RECIPES.items():
        relative = OUT / (key + ".webp")
        dst = ROOT / relative
        image = render(recipe)
        if args.write:
            dst.parent.mkdir(parents=True, exist_ok=True)
            image.save(dst, lossless=True, method=6, exact=True)
        with Image.open(dst) as actual:
            assert actual.size == (384,160) and actual.convert("RGB").tobytes() == image.tobytes(), relative
        base, overlay, rect = recipe
        manifest[key] = {
            "output": str(relative), "sha256": sha(relative), "crop": list(rect),
            "sources": {str(p): sha(p) for p in [base, overlay] if p is not None},
        }
    print(json.dumps(manifest, indent=2) if args.manifest else f"Exact source pixels verified on {len(manifest)} contextual exports.")


if __name__ == "__main__":
    main()
