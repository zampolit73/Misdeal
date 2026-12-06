#!/usr/bin/env python3
"""Measure actual raw/import coexistence and byte-identical ZIP payloads (read only)."""
import argparse
from collections import defaultdict
import hashlib
import json
from pathlib import Path, PurePosixPath
import re
from zipfile import ZipFile

from audit_export_footprint import REMAP, sha256

# Positive static references are blockers. Absence is NEVER exclusion evidence:
# dynamic paths, ResourceLoader.exists, relative resources and F6 must be reviewed.
QUOTED_RES = re.compile(r'["\']res://([^"\'\r\n]+)["\']')
IMPORT_OP = re.compile(r'(?:\b(?:preload|load)\s*\(|\bResourceLoader\.(?:exists|load)\s*\()')

def imported_references(root, wanted, tracked):
    result = defaultdict(set)
    for path in tracked:
        if not path.startswith(("scenes/", "scripts/", "resources/")):
            continue
        suffix = PurePosixPath(path).suffix
        if suffix not in (".gd", ".tscn", ".tres"):
            continue
        if path.startswith("scripts/ci/"):
            continue
        for i, line in enumerate((root / path).read_text(encoding="utf-8").splitlines(), 1):
            if (suffix in (".tscn", ".tres") and line.lstrip().startswith("[ext_resource")
                    or suffix == ".gd" and IMPORT_OP.search(line)):
                for target in QUOTED_RES.findall(line):
                    if target in wanted:
                        result[target].add(f"{path}:{i}")
    return {p: sorted(r) for p, r in result.items()}

def family(p):
    return "/".join(PurePosixPath(p).parts[:4])

def zip_sha(z, info):
    digest = hashlib.sha256()
    with z.open(info) as f:
        for block in iter(lambda: f.read(1024*1024), b""):
            digest.update(block)
    return digest.hexdigest()

def analyze(pack, manifest, refs):
    expected = {r["path"]: r for r in manifest["files"]}
    if not expected or len(expected) != len(manifest["files"]):
        raise ValueError("Empty or duplicate raw manifest")
    with ZipFile(pack) as z:
        entries = [i for i in z.infolist() if not i.is_dir()]
        names = {i.filename: i for i in entries}
        if len(entries) != len(names):
            raise ValueError("Duplicate archive members")
        aliases = defaultdict(set)
        remaps = {}
        for name in sorted(names):
            if not name.endswith((".import", ".remap")):
                continue
            source = name.rsplit(".", 1)[0]
            found = REMAP.findall(z.read(name).decode("utf-8"))
            targets = sorted(set(t for t in found if t in names))
            remaps.setdefault(source, {})[name] = targets
            for target in targets:
                aliases[target].add(source)
        def bytes_of(paths):
            return sum(names[p].compress_size for p in set(paths))
        rows = []
        families = defaultdict(lambda: {"raw_files": 0, "raw_compressed_bytes": 0,
                                        "paired_raw_files": 0, "paired_raw_compressed_bytes": 0,
                                        "import_payload_targets": set(), "sidecars": set(),
                                        "raw_with_static_import_reference": 0})
        total_targets, total_sidecars, exclusive_targets = set(), set(), set()
        for p, record in sorted(expected.items()):
            if p not in names or names[p].file_size != record["bytes"]:
                raise ValueError(f"Missing or wrong-size raw original: {p}")
            sidecars = sorted(remaps.get(p, {}))
            targets = sorted({t for s in sidecars for t in remaps[p][s]})
            t_shared = sorted(t for t in targets if aliases[t] - expected.keys())
            f = families[family(p)]
            f["raw_files"] += 1
            f["raw_compressed_bytes"] += names[p].compress_size
            if targets:
                f["paired_raw_files"] += 1
                f["paired_raw_compressed_bytes"] += names[p].compress_size
                f["import_payload_targets"].update(targets)
                f["sidecars"].update(sidecars)
                total_targets.update(targets)
                total_sidecars.update(sidecars)
                exclusive_targets.update(set(targets)-set(t_shared))
            if refs.get(p):
                f["raw_with_static_import_reference"] += 1
            rows.append({"path": p, "raw_compressed_bytes": names[p].compress_size,
                         "raw_uncompressed_bytes": names[p].file_size,
                         "remap_sidecars": sidecars, "present_import_targets": targets,
                         "target_aliases_outside_raw_manifest": {t: sorted(aliases[t]-expected.keys()) for t in t_shared},
                         "static_import_reference_locations": refs.get(p, []),
                         "selection_reasons": record["reasons"]})
        paired = [r for r in rows if r["present_import_targets"]]
        family_rows = []
        for k, v in families.items():
            targets = v.pop("import_payload_targets")
            sidecars = v.pop("sidecars")
            family_rows.append({"family": k, **v, "unique_import_payload_targets": len(targets),
                                "import_payload_compressed_bytes": bytes_of(targets),
                                "sidecar_compressed_bytes": bytes_of(sidecars)})
        # Identical CRC+length is only a prefilter. Stream SHA-256 before calling
        # two differently named members byte-identical. Paths remain distinct.
        buckets = defaultdict(list)
        for info in entries:
            if info.file_size > 0:
                buckets[(info.file_size, info.CRC)].append(info)
        duplicate_groups = []
        for candidates in buckets.values():
            if len(candidates) < 2:
                continue
            hashes = defaultdict(list)
            for info in candidates:
                hashes[zip_sha(z, info)].append(info)
            for digest, members in hashes.items():
                if len(members) < 2:
                    continue
                sizes = [i.compress_size for i in members]
                duplicate_groups.append({"sha256": digest, "uncompressed_bytes_each": members[0].file_size,
                    "members": sorted(i.filename for i in members),
                    "raw_manifest_members": sorted(i.filename for i in members if i.filename in expected),
                    "compressed_bytes_total": sum(sizes),
                    "same_bytes_redundancy_if_paths_could_be_aliased": sum(sizes)-min(sizes)})
        duplicate_groups.sort(key=lambda g: (-g["same_bytes_redundancy_if_paths_could_be_aliased"], g["sha256"]))
        return {
            "schema": "misdeal-internal-raw-duplication-audit-v1",
            "source_revision": manifest["source_revision"],
            "archive_bytes": pack.stat().st_size, "zip_members": len(entries),
            "compressed_payload_bytes": sum(i.compress_size for i in entries),
            "raw_manifest_paths": len(rows), "raw_compressed_bytes": bytes_of(expected),
            "paired_raw_paths": len(paired), "paired_raw_compressed_bytes": sum(r["raw_compressed_bytes"] for r in paired),
            "raw_without_present_import_target": len(rows)-len(paired),
            "raw_without_present_import_target_compressed_bytes": bytes_of(r["path"] for r in rows if not r["present_import_targets"]),
            "paired_unique_import_targets": len(total_targets),
            "paired_import_compressed_bytes": bytes_of(total_targets),
            "paired_import_sidecar_compressed_bytes": bytes_of(total_sidecars),
            "paired_targets_with_alias_outside_raw_manifest": len(total_targets-exclusive_targets),
            "paired_targets_without_alias_outside_raw_manifest_compressed_bytes": bytes_of(exclusive_targets),
            "paired_raw_paths_with_positive_static_import_reference": sum(bool(r["static_import_reference_locations"]) for r in paired),
            "paired_raw_paths_without_positive_static_import_reference": sum(not r["static_import_reference_locations"] for r in paired),
            "exact_duplicate_groups": len(duplicate_groups),
            "exact_duplicate_group_members": sum(len(g["members"]) for g in duplicate_groups),
            "same_bytes_redundancy_if_paths_could_be_aliased": sum(g["same_bytes_redundancy_if_paths_could_be_aliased"] for g in duplicate_groups),
            "family_rows": sorted(family_rows, key=lambda r: -r["paired_raw_compressed_bytes"]),
            "largest_pairs": sorted(paired, key=lambda r: -r["raw_compressed_bytes"])[:25],
            "rows": rows, "byte_identical_groups": duplicate_groups,
            "allow_remove": [],
            "scope": "Actual ZIP compressed member sizes. Raw/import coexistence is not byte identity; a shared import target is counted once globally. Family subtotals may overlap across families. SHA-confirmed identical payloads still have distinct names. Positive static import references block naive removal; absence is not a complete dependency closure. No removal authorized or predicted savings.",
        }

def main():
    from raw_export_manifest import get_tree
    p = argparse.ArgumentParser(description=__doc__)
    for name in ("root", "pack", "manifest", "audit", "output"):
        p.add_argument("--"+name, type=Path, required=True)
    a = p.parse_args()
    m = json.loads(a.manifest.read_text(encoding="utf-8"))
    prior = json.loads(a.audit.read_text(encoding="utf-8"))
    if (prior["pass"] is not True or prior["archive"]["zip_crc_verified"] is not True
            or prior["manifest_sha256"] != sha256(a.manifest)
            or prior["archive"]["archive_sha256"] != sha256(a.pack)):
        raise SystemExit("Actual passed raw archive audit/manifest binding required")
    refs = imported_references(a.root, {r["path"] for r in m["files"]}, get_tree(a.root))
    r = analyze(a.pack, m, refs)
    r["archive_sha256"] = prior["archive"]["archive_sha256"]
    a.output.write_text(json.dumps(r, indent=2, ensure_ascii=False)+"\n", encoding="utf-8")
    print(f"Raw/import coexistence: {r['paired_raw_paths']}/{r['raw_manifest_paths']} raw paths, "
          f"{r['paired_raw_compressed_bytes']} raw + {r['paired_import_compressed_bytes']} unique import compressed bytes.")
    print(f"Exact byte-identical payload groups: {r['exact_duplicate_groups']}; no path removals authorized.")

if __name__ == "__main__":
    main()
