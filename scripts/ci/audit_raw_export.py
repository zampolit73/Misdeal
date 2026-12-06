#!/usr/bin/env python3
"""Audit an internal data ZIP and its actual isolated FileAccess probe."""
import argparse
import hashlib
import json
from pathlib import Path, PurePosixPath
from zipfile import ZipFile

from audit_export_footprint import EXCLUDE, RAW_SUFFIX, archive_inventory, sha256
from raw_export_manifest import CONSERVATIVE, TRIMMED, eligible, generate, get_tree, original_bytes

EXCLUDED = EXCLUDE + ("addons/misdeal_raw_export_probe/",)
IMAGES = {
    "assets/pixel/travel/batch_02/blood_ledger/layers/base_1280.png",
    "assets/pixel/travel/last_dawn_posthouse/bone_pigeon.png",
    "assets/pixel/travel/act2_batch2/mill/plate.webp",
}

def read_rows(log, prefix):
    return [json.loads(line[len(prefix):]) for line in log.splitlines() if line.startswith(prefix)]

def verify_runtime(log, expected):
    rows = read_rows(log, "RAW_FILE ")
    if len(rows) != len(expected) or {r["path"] for r in rows} != set(expected):
        raise ValueError("Incomplete or duplicate raw runtime rows")
    if any(r["ok"] is not True or r["sha256"] != expected[r["path"]]["sha256"] for r in rows):
        raise ValueError("Raw runtime SHA mismatch")
    images = read_rows(log, "RAW_IMAGE ")
    if len(images) != len(IMAGES) or {r["path"].removeprefix("res://") for r in images} != IMAGES:
        raise ValueError("Incomplete or duplicate image runtime evidence")
    for r in images:
        if (r["ok"] is not True or r["decoded"] is not True or r["width"] <= 0 or r["height"] <= 0
                or (r["path"].endswith(".png") and (r["resource"] is not True or r["texture"] is not True))):
            raise ValueError(f"Image decode or PNG ResourceLoader failed: {r['path']}")
    if [l for l in log.splitlines() if l.startswith("RAW_RUNTIME_RESULT ")] != [
            f"RAW_RUNTIME_RESULT {len(expected)} {len(expected)} 0"]:
        raise ValueError("Invalid raw runtime completion marker")
    if any(s in log for s in ("SCRIPT ERROR", "Parse Error", "Failed to load script", "ERROR:")):
        raise ValueError("Engine errors in raw runtime probe")
    audio = read_rows(log, "RAW_AUDIO ")
    expected_audio = {p for p in expected if p.endswith(".ogg")}
    if len(audio) != len(expected_audio) or {r["path"] for r in audio} != expected_audio:
        raise ValueError("Incomplete or duplicate OGG runtime evidence")
    if any(r["decoded"] is not True or r["imported"] is not True or r["seconds"] <= 0 for r in audio):
        raise ValueError("Raw or imported OGG stream failed")
    return images, audio

def verify_archive(pack, expected, raw_text, extra_excluded=()):
    inventory = archive_inventory(pack)
    names = set(inventory["members"])
    excluded = EXCLUDED + tuple(extra_excluded)
    leaks = sorted(p for p in set(inventory["sources"]) | names if p.startswith(excluded))
    if leaks or any(inventory["groups"].get(x.rstrip("/"), {}).get("members") for x in excluded):
        raise ValueError(f"Excluded content leaked: {leaks[:10]}")
    with ZipFile(pack) as z:
        for p, row in {**expected, **raw_text}.items():
            if p not in names:
                raise ValueError(f"Missing direct member: {p}")
            data = z.read(p)
            if len(data) != row["bytes"] or hashlib.sha256(data).hexdigest() != row["sha256"]:
                raise ValueError(f"Packed bytes differ: {p}")
    return {k: v for k, v in inventory.items() if k not in ("sources", "members", "unmapped_internal", "remap_targets_not_in_pack")}

def audit(root, pack, manifest, runtime_log, export_log):
    data = json.loads(manifest.read_text(encoding="utf-8"))
    profile = data.get("profile", CONSERVATIVE)
    if profile not in (CONSERVATIVE, TRIMMED) or data != generate(root, profile):
        raise ValueError("Manifest differs from fresh tracked source inventory")
    expected = {r["path"]: r for r in data["files"]}
    if len(expected) != len(data["files"]) or not expected or any(not eligible(p) for p in expected):
        raise ValueError("Invalid manifest paths")
    if data["unresolved_literal_paths"]:
        raise ValueError("Unresolved literal references; review manifest selection")
    marker = f"RAW_EXPORT_COMPLETE {len(expected)} {data['total_bytes']}"
    log = export_log.read_text(encoding="utf-8")
    if [l for l in log.splitlines() if l.startswith("RAW_EXPORT_COMPLETE ")] != [marker] or "RAW_EXPORT:" in log:
        raise ValueError("Exporter did not complete exact raw copy")
    tree = get_tree(root)
    extra_excluded = tuple(data.get("excluded_authoring_prefixes", []))
    raw_text = {}
    for p in sorted(tree):
        if (p.startswith(("assets/", "resources/")) and not p.startswith(EXCLUDE + extra_excluded)
                and PurePosixPath(p).suffix in RAW_SUFFIX):
            content = original_bytes(root, tree, p)
            raw_text[p] = {"bytes": len(content), "sha256": hashlib.sha256(content).hexdigest()}
    result = verify_archive(pack, expected, raw_text, extra_excluded)
    images, audio = verify_runtime(runtime_log.read_text(encoding="utf-8"), expected)
    return {
        "schema": "misdeal-internal-raw-export-audit-v1", "source_revision": data["source_revision"],
        "manifest_sha256": sha256(manifest), "archive": result,
        "exact_raw_files": len(expected), "exact_raw_bytes": data["total_bytes"],
        "exact_text_files": len(raw_text), "runtime_exact_raw_files": len(expected),
        "runtime_images": images, "runtime_audio": audio, "exclusion_leaks": 0,
        "unresolved_literal_paths": data["unresolved_literal_paths"],
        "scope": "Conservative internal data ZIP diagnostic; not a complete dependency closure, executable, rights clearance, or release authorization.",
        "profile": profile, "excluded_authoring_prefixes": list(extra_excluded),
        "pass": True,
    }

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("root", "pack", "manifest", "runtime-log", "export-log", "output"):
        parser.add_argument("--" + name, type=Path, required=True)
    a = parser.parse_args()
    result = audit(a.root.resolve(), a.pack, a.manifest, a.runtime_log, a.export_log)
    a.output.write_text(json.dumps(result, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"Raw export audit: {result['exact_raw_files']} original binary files and {result['exact_text_files']} original text files; CRC, SHA and isolated FileAccess pass.")
    print(f"Data ZIP: {result['archive']['archive_bytes']} bytes; {result['archive']['zip_members']} entries. Diagnostic only.")

if __name__ == "__main__":
    main()
