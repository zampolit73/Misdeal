#!/usr/bin/env python3
"""Internal Godot ZIP export audit. Never publishes or modifies a player pack."""
import argparse
import hashlib
import json
from pathlib import Path, PurePosixPath
import re
import subprocess
from zipfile import ZipFile

EXCLUDE = ("addons/gut/", "tests/", "docs/", "assets/source_archive/")
RAW_SUFFIX = {".b64", ".txt", ".json"}
# Concrete representatives of runtime FileAccess reads, not exhaustive coverage.
PROBES = (
    "assets/pixel/battle/arenas/threadbare_theatre_approved_v1.webp.b64",
    "assets/pixel/units/hero_c3_d406/knight.webp.b64",
    "assets/pixel/units/combat_units_v3/part_00.txt",
    "assets/pixel/units/jack/atlas.webp.b64",
    "assets/pixel/table/offer_frame_d278_1.webp.b64",
    "resources/memory/fragments.json",
    "assets/pixel/travel/batch_02/blood_ledger/layers/base_1280.png",
    "assets/pixel/travel/last_dawn_posthouse/bone_pigeon.png",
    "assets/pixel/travel/act2_batch2/mill/plate.webp",
)
REMAP = re.compile(r'^path(?:\.[\w.-]+)?\s*=\s*"res://([^"]+)"\s*$', re.M)

def sha256(path):
    digest = hashlib.sha256()
    with path.open("rb") as f:
        for block in iter(lambda: f.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()

def git(root, *args):
    return subprocess.check_output(["git", "-C", str(root), *args]).decode()

def path_group(path):
    for prefix in EXCLUDE:
        if path.startswith(prefix):
            return prefix.rstrip("/")
    if path.startswith(("scripts/dev/", "scenes/dev/")):
        return "developer_routes"
    if path.startswith("assets/audio/ambience/"):
        return "ambience"
    if path.startswith(".godot/"):
        return "unmapped_engine_internal"
    return "other"

def archive_inventory(path):
    with ZipFile(path) as z:
        entries = [i for i in z.infolist() if not i.is_dir()]
        names = {i.filename for i in entries}
        if len(names) != len(entries):
            raise ValueError("Duplicate ZIP members")
        for name in names:
            n = PurePosixPath(name)
            if n.is_absolute() or ".." in n.parts or "\\" in name or str(n) != name:
                raise ValueError(f"Unexpected ZIP member: {name}")
        if "project.binary" not in names:
            raise ValueError("Missing exported project.binary")
        if bad := z.testzip():
            raise ValueError(f"ZIP CRC failure: {bad}")
        # Attribute internal Godot data through the actual exported remap file.
        aliases = {}
        sources = set()
        broken_remaps = []
        for n in sorted(names):
            if n.endswith((".remap", ".import")):
                source = n.rsplit(".", 1)[0]
                sources.add(source)
                targets = REMAP.findall(z.read(n).decode("utf-8"))
                for target in targets:
                    if target in names:
                        aliases.setdefault(target, set()).add(source)
                    else:
                        # Platform-specific imports may reference an unused variant.
                        broken_remaps.append([source, target])
            elif not n.startswith(".godot/"):
                sources.add(n)
        groups = {}
        for i in entries:
            labels = {path_group(s) for s in aliases.get(i.filename, {i.filename})}
            for g in labels:
                row = groups.setdefault(g, {"members": 0, "uncompressed_bytes": 0})
                row["members"] += 1
                row["uncompressed_bytes"] += i.file_size
        return {
            "archive_sha256": sha256(path), "archive_bytes": path.stat().st_size,
            "zip_members": len(entries), "zip_crc_verified": True,
            "uncompressed_bytes": sum(i.file_size for i in entries),
            "groups": groups, "sources": sorted(sources),
            "members": sorted(names),
            "unmapped_internal": sorted(n for n in names if n.startswith(".godot/") and n not in aliases),
            "remap_targets_not_in_pack": broken_remaps,
        }

def inspect_probes(root, path):
    with ZipFile(path) as z:
        names = set(z.namelist())
        result = {}
        for p in PROBES:
            if not (root / p).is_file():
                raise ValueError(f"Tracked probe source missing: {p}")
            direct = p in names
            result[p] = {
                "source_sha256": sha256(root / p),
                "raw_member": direct,
                "raw_sha256_match": hashlib.sha256(z.read(p)).hexdigest() == sha256(root / p) if direct else None,
                "import_or_remap_member": p + ".import" in names or p + ".remap" in names,
            }
        return result

def compare_runtime_rows(log, probes):
    rows = [json.loads(line.removeprefix("PACK_PROBE ")) for line in log.read_text(encoding="utf-8").splitlines()
            if line.startswith("PACK_PROBE ")]
    if len(rows) != len(probes) or {r["path"] for r in rows} != {"res://" + p for p in probes}:
        raise ValueError("Incomplete or duplicate runtime path evidence")
    for row in rows:
        p = row["path"].removeprefix("res://")
        expected = probes[p]
        if row["raw"] != expected["raw_member"]:
            raise ValueError(f"Actual FileAccess disagrees with ZIP member: {p}")
        if row["raw"] and row["raw_sha256"] != expected["source_sha256"]:
            raise ValueError(f"Actual FileAccess did not read original bytes: {p}")
    return rows

def inspect(root, baseline, candidate):
    a = archive_inventory(baseline)
    b = archive_inventory(candidate)
    tracked = set(git(root, "ls-files", "-z").split("\0")) - {""}
    text_candidates = {p for p in tracked if p.startswith(("assets/", "resources/"))
                       and PurePosixPath(p).suffix in RAW_SUFFIX and not p.startswith(EXCLUDE)}
    am, bm = set(a["members"]), set(b["members"])
    asrc, bsrc = set(a["sources"]), set(b["sources"])
    with ZipFile(candidate) as z:
        raw_mismatches = sorted(p for p in text_candidates & bm
                                if hashlib.sha256(z.read(p)).hexdigest() != sha256(root / p))
    result = {
        "schema": "misdeal-internal-export-footprint-v1",
        "source_revision": git(root, "rev-parse", "HEAD").strip(),
        "baseline": a, "candidate": b,
        "excluded_source_paths_remaining": sorted(p for p in bsrc if p.startswith(EXCLUDE)),
        "excluded_group_members": {k:v for k,v in b["groups"].items() if k in {p.rstrip("/") for p in EXCLUDE}},
        "source_paths_removed": sorted(asrc - bsrc),
        "source_paths_added": sorted(bsrc - asrc),
        "raw_text_candidate_paths": len(text_candidates),
        "raw_text_direct_in_baseline": len(text_candidates & am),
        "raw_text_direct_in_candidate": len(text_candidates & bm),
        "raw_text_candidate_paths_not_direct": sorted(text_candidates - bm),
        "raw_text_candidate_sha256_mismatches": raw_mismatches,
        "raw_text_candidate_exact_count": len(text_candidates & bm) - len(raw_mismatches),
        "probes": {"baseline": inspect_probes(root, baseline), "candidate": inspect_probes(root, candidate)},
        "scope": "Windows Desktop data ZIP comparison; candidate excludes four developer/source groups and includes selected text filters. Not an executable, legal clearance, complete runtime dependency proof, or exclusion approval. Developer scenes/scripts are intentionally retained because actual production code references them. Raw image and .gdignore losses may remain. No pack uploaded.",
    }
    return result

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", required=True, type=Path)
    parser.add_argument("--baseline", required=True, type=Path)
    parser.add_argument("--candidate", required=True, type=Path)
    parser.add_argument("--output", required=True, type=Path)
    parser.add_argument("--baseline-runtime-log", type=Path)
    parser.add_argument("--candidate-runtime-log", type=Path)
    args = parser.parse_args()
    result = inspect(args.root.resolve(), args.baseline, args.candidate)
    if (args.baseline_runtime_log is None) != (args.candidate_runtime_log is None):
        parser.error("Supply both runtime probe logs or neither")
    if args.baseline_runtime_log:
        result["runtime_probes"] = {
            "baseline": compare_runtime_rows(args.baseline_runtime_log, result["probes"]["baseline"]),
            "candidate": compare_runtime_rows(args.candidate_runtime_log, result["probes"]["candidate"]),
        }
    # This is the narrow data-footprint test only, never a player/release gate.
    result["footprint_checks_pass"] = not any(result[k] for k in (
        "excluded_source_paths_remaining", "excluded_group_members",
        "raw_text_candidate_paths_not_direct", "raw_text_candidate_sha256_mismatches",
    ))
    args.output.write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    for key in ("baseline", "candidate"):
        data = result[key]
        print(f"{key}: {data['zip_members']} members, {data['archive_bytes']} bytes, CRC pass")
    print(f"raw text: {result['raw_text_direct_in_baseline']} -> {result['raw_text_direct_in_candidate']} / {result['raw_text_candidate_paths']}")
    print("Exclusion leaks:", len(result["excluded_source_paths_remaining"]), result["excluded_group_members"])
    print("Diagnostic only: no release authorization.")
    if not result["footprint_checks_pass"]:
        raise SystemExit(1)

if __name__ == "__main__":
    main()
