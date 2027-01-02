#!/usr/bin/env python3
"""Generate exact-byte source-media inventory for the internal raw export experiment."""
import argparse
import hashlib
import json
from pathlib import Path, PurePosixPath
import re
import subprocess

CONSERVATIVE = "conservative"
TRIMMED = "trimmed-final-five"
TRAVEL_TRIMMED = "trimmed-travel-02"
PROFILES = (CONSERVATIVE, TRIMMED, TRAVEL_TRIMMED)
BATCH02_ROOT = "assets/pixel/travel/batch_02/"
BATCH02_IDS = ("blood_ledger", "broken_crown", "candle_seller", "curse_forge",
               "debtor_bones", "rattling_bridge", "wizard_tithe")
TRAVEL_PREFIXES = tuple(BATCH02_ROOT + event + "/source/" for event in BATCH02_IDS) + (
    BATCH02_ROOT + "broken_crown/small_props/source/",)
TRAVEL_REFERENCERS = {
    "scripts/dev/pack_crown_small_props.gd",
    BATCH02_ROOT + "provenance.json",
    BATCH02_ROOT + "broken_crown/small_props/provenance.json",
}
TRAVEL_SOURCE_PNGS = tuple(prefix + "original_master.png" for prefix in TRAVEL_PREFIXES[:-1]) + tuple(
    TRAVEL_PREFIXES[-1] + name + ".png" for name in ("approved_master", "break_edit", "melt_edit", "wear_edit"))
TRAVEL_SOURCE_FILES = set(TRAVEL_SOURCE_PNGS) | {p + ".import" for p in TRAVEL_SOURCE_PNGS} | {
    TRAVEL_PREFIXES[-1] + "prompts.json"}
AUTHORING_PREFIX = "assets/pixel/events/final_five/sources/"
AUTHORING_REFERENCERS = {
    "scripts/dev/pack_final_five_assets.gd",
    "scripts/dev/install_echo_siege_art.ps1",
}
SUFFIXES = {".png", ".webp", ".jpg", ".jpeg", ".svg", ".bin"}
# These families are read through composed filenames, branch manifests, or
# texture widgets; source trees outside the reviewed families (especially archive and
# documentation) are deliberately not recursively copied.
DYNAMIC_FAMILIES = {
    "assets/audio/act1/": "Travel preview and Act II batch1 player AudioStreamOggVorbis.load_from_file with composed filename",
    "assets/pixel/travel/": "Travel loaders, relative scene/layer manifests and ignored Act II batches (conservative family)",
    "assets/pixel/card_unification_v1/": "card_unification_v1 ROOT + authored per-card/upgrade/event names",
    "assets/pixel/events/final_five/": "card_art_catalog / act_choice ID + branch paths",
    "assets/pixel/events/jack/": "act_choice _jack_detail_texture",
    "assets/pixel/ui/approved_event_choice_polish/context_v83/": "approved_event_choice_art dynamic event and action",
    "assets/pixel/ui/squad_dossier_d287/": "squad_dossier_v3 and battle_ds3_pass ornament loaders",
    "assets/pixel/ui/squad_dossier_d413/": "squad_dossier_v3 portraits, thumbnail substitution; d413 panel",
    "assets/pixel/ui/squad_dossier_d414/": "squad_dossier_d414 SVG names",
}
RAW_LOADER = re.compile(r"FileAccess\.(?:get_file_as_bytes|get_file_as_string|file_exists|open)|load_webp_path|runtime_webp_texture\.gd")
LITERAL = re.compile(r'res://(assets/[^"\s\'<>]+?\.(?:png|webp|jpg|jpeg|svg|bin))(?=["\s\'<>]|$)', re.IGNORECASE)
WEBP_PROPERTY = re.compile(r'webp_path\s*=\s*"res://(assets/[^"]+\.webp)"')

TABLE_DATA = ("assets/table_3d/runtime/body.glb", "assets/table_3d/runtime/folio_contact.bin")

def eligible(path):
    if path in TABLE_DATA:
        return True
    p = PurePosixPath(path)
    return ((path.startswith("assets/pixel/") and p.suffix.lower() in SUFFIXES
             or path.startswith("assets/audio/act1/") and p.suffix.lower() == ".ogg")
            and not p.is_absolute()
            and ".." not in p.parts and str(p) == path and "\\" not in path
            )

def get_tree(root):
    raw = subprocess.check_output(["git", "-C", str(root), "ls-tree", "-rz", "HEAD"])
    tree = {}
    for row in raw.decode().split("\0"):
        if not row:
            continue
        meta, path = row.split("\t", 1)
        mode, kind, oid = meta.split()
        if kind == "blob":
            tree[path] = (mode, oid)
    return tree

def original_bytes(root, tree, path):
    f = root / path
    mode, oid = tree[path]
    if mode not in ("100644", "100755") or f.is_symlink() or not f.is_file():
        raise ValueError(f"Not a tracked regular file: {path}")
    data = f.read_bytes()
    blob = hashlib.sha1(f"blob {len(data)}\0".encode() + data).hexdigest()
    if not data or blob != oid:
        raise ValueError(f"Source payload differs from Git HEAD or empty: {path}")
    return data

def select(root, tree):
    reasons = {}
    missing_literals = {}
    def add(p, why):
        if not eligible(p):
            return
        if "%s" in p:
            pattern = re.compile(re.escape(p).replace("%s", ".+"))
            matches = [q for q in tree if eligible(q) and pattern.fullmatch(q)]
            if not matches:
                missing_literals.setdefault(p, set()).add(why)
            for q in matches:
                reasons.setdefault(q, set()).add(why + " (resolved tracked template)")
            return
        if p in tree:
            reasons.setdefault(p, set()).add(why)
        else:
            missing_literals.setdefault(p, set()).add(why)
    for model in TABLE_DATA:
        if model in tree:
            add(model, "3D dealer and folio data read directly by the player")
    for path in tree:
        for prefix, why in DYNAMIC_FAMILIES.items():
            if path.startswith(prefix):
                add(path, why)
    for path in tree:
        # Read only actual retained code, not markdown or source archive.
        if path.startswith("scripts/") and path.endswith(".gd"):
            if path.startswith("scripts/ci/") or path.startswith("scripts/dev/pack_"):
                continue
            code = (root / path).read_text(encoding="utf-8")
            if RAW_LOADER.search(code):
                for p in LITERAL.findall(code):
                    add(p, "literal in " + path)
        elif path.startswith("scenes/") and path.endswith(".tscn"):
            for p in WEBP_PROPERTY.findall((root / path).read_text(encoding="utf-8")):
                add(p, "raw webp_path property in " + path)
        elif path.startswith("resources/travel/") and path.endswith(".json"):
            for p in LITERAL.findall((root / path).read_text(encoding="utf-8")):
                add(p, "literal in Travel motion manifest " + path)
    return reasons, missing_literals

def profile_exclusions(profile):
    if profile == CONSERVATIVE:
        return ()
    if profile == TRIMMED:
        return (AUTHORING_PREFIX,)
    if profile == TRAVEL_TRIMMED:
        return (AUTHORING_PREFIX,) + TRAVEL_PREFIXES
    raise ValueError(f"Unknown internal export profile {profile}")

def authoring_exclusion(root, tree, profile):
    exclusions = profile_exclusions(profile)
    if not exclusions:
        return ()
    if profile == TRAVEL_TRIMMED:
        unexpected = {p for p in tree if p.startswith(TRAVEL_PREFIXES)} - TRAVEL_SOURCE_FILES
        if unexpected:
            raise ValueError(f"Unreviewed Travel source files: {sorted(unexpected)}")
    # Fail on new positive references, including obvious composed family paths.
    # This is a deliberately narrow reviewed namespace, not a general proof of
    # reachability. Packed event fixtures still exercise actual loaders.
    for p in tree:
        if (p.startswith(("scripts/ci/", *exclusions,
              "assets/source_archive/")) or not p.startswith(("scripts/", "scenes/", "resources/", "assets/", "addons/"))
              or PurePosixPath(p).suffix.lower() not in (".gd", ".tscn", ".tres", ".json", ".ps1")):
            continue
        code = (root / p).read_text(encoding="utf-8").replace("\\", "/").lower()
        if p not in AUTHORING_REFERENCERS and ("final_five/sources/" in code or ("final_five" in code and re.search(r"(?<![a-z0-9_])sources/", code))):
            raise ValueError(f"New possible runtime authoring-source reference: {p}")
        if profile == TRAVEL_TRIMMED and p not in TRAVEL_REFERENCERS:
            batch_context = (any(token in code for token in ("batch_02", "batch02", "small_props"))
                             or p.startswith((BATCH02_ROOT, "resources/travel/batch_02/")))
            if (any(prefix in code for prefix in TRAVEL_PREFIXES) or
                    (batch_context and re.search(r"(?<![a-z0-9_])source/|original_master\.png|approved_master\.png|provenance\.json", code))):
                raise ValueError(f"New possible runtime Travel authoring-source reference: {p}")
    return exclusions

def generate(root, profile=CONSERVATIVE):
    tree = get_tree(root)
    reasons, unresolved = select(root, tree)
    exclusions = authoring_exclusion(root, tree, profile)
    records = []
    for path, why in sorted(reasons.items()):
        if path.startswith(exclusions):
            continue
        data = original_bytes(root, tree, path)
        records.append({"path": path, "sha256": hashlib.sha256(data).hexdigest(),
                        "bytes": len(data), "git_blob": tree[path][1], "reasons": sorted(why)})
    result = {"schema": "misdeal-internal-raw-art-manifest-v1",
            "source_revision": subprocess.check_output(["git","-C",str(root),"rev-parse","HEAD"],text=True).strip(),
            "scope": "Explicit tracked files from reviewed dynamic families and raw-loader literal paths, including retained F6 reference compatibility; conservative diagnostic, not proven minimal or complete live dependency closure. Includes original OGG from the composed Travel audio family. No source_archive/docs entries. Untracked/optional literal references reported separately, never copied.",
            "files": records, "total_bytes": sum(r["bytes"] for r in records),
            "unresolved_literal_paths": {p: sorted(v) for p,v in sorted(unresolved.items())}}
    if exclusions:
        result["profile"] = profile
        result["excluded_authoring_prefixes"] = list(exclusions)
        result["excluded_tracked_paths"] = sorted(p for p in tree if p.startswith(exclusions))
        result["scope"] += " Reviewed Final Five offline PNG masters/prompts omitted only in this diagnostic; runtime WebP assets retained."
        if profile == TRAVEL_TRIMMED:
            result["scope"] += " Reviewed Travel Batch 02 offline masters/edits/prompts omitted; retained stage layers, Pilot 01 and Batch 03 masters."
    return result

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--root",type=Path,required=True)
    p.add_argument("--output",type=Path,required=True)
    p.add_argument("--profile",choices=PROFILES,default=CONSERVATIVE)
    args=p.parse_args()
    data=generate(args.root.resolve(),args.profile)
    args.output.write_text(json.dumps(data,indent=2,ensure_ascii=False)+"\n",encoding="utf-8")
    print(f"Manifest: {len(data['files'])} tracked raw files, {data['total_bytes']} bytes, {len(data['unresolved_literal_paths'])} unresolved literal paths")

if __name__=="__main__":
    main()
