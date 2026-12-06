#!/usr/bin/env python3
"""Prove the trimmed internal ZIP loses only the reviewed offline authoring namespace."""
import argparse
import hashlib
import json
from pathlib import Path
import struct
from zipfile import ZipFile

from audit_export_footprint import REMAP, sha256
from audit_raw_duplication import zip_sha
from raw_export_manifest import CONSERVATIVE, TRIMMED, TRAVEL_TRIMMED, profile_exclusions

UID = ".godot/uid_cache.bin"
CLASSES = ".godot/global_script_class_cache.cfg"

def uid_rows(data):
    # Observed Godot 4.7.2 export cache: LE u32 count, then LE u64 UID,
    # u32 UTF-8 path length, path bytes. Reject format drift and duplicates.
    if len(data) < 4:
        raise ValueError("Truncated UID cache")
    count = struct.unpack_from("<I", data)[0]
    pos, rows = 4, {}
    for _ in range(count):
        if pos+12 > len(data):
            raise ValueError("Truncated UID row")
        uid, size = struct.unpack_from("<QI", data, pos)
        pos += 12
        if pos+size > len(data) or not size or uid in rows:
            raise ValueError("Invalid UID row")
        rows[uid] = data[pos:pos+size].decode("utf-8")
        pos += size
    if pos != len(data):
        raise ValueError("Trailing UID cache data")
    return rows

def class_rows(data):
    text = data.decode("utf-8").strip()
    if not text.startswith("list=[{") or not text.endswith("}]"):
        raise ValueError("Unexpected class cache encoding")
    rows = text[len("list=[{"):-len("}]")].split("}, {")
    if len(rows) != len(set(rows)):
        raise ValueError("Duplicate class metadata")
    return sorted(rows)

def compare(baseline, candidate, source_manifest, trimmed_manifest):
    src = {r["path"]: r for r in source_manifest["files"]}
    dst = {r["path"]: r for r in trimmed_manifest["files"]}
    src_profile = source_manifest.get("profile", CONSERVATIVE)
    dst_profile = trimmed_manifest.get("profile")
    if ((src_profile, dst_profile) not in ((CONSERVATIVE, TRIMMED), (TRIMMED, TRAVEL_TRIMMED))
            or source_manifest.get("excluded_authoring_prefixes", []) != list(profile_exclusions(src_profile))
            or trimmed_manifest.get("excluded_authoring_prefixes") != list(profile_exclusions(dst_profile))
            or source_manifest["source_revision"] != trimmed_manifest["source_revision"]
            or len(src) != len(source_manifest["files"]) or len(dst) != len(trimmed_manifest["files"])):
        raise ValueError("Bad paired manifest scope")
    delta = tuple(p for p in profile_exclusions(dst_profile) if p not in profile_exclusions(src_profile))
    wanted = {p for p in src if p.startswith(delta)}
    if not wanted or dst != {p:r for p,r in src.items() if p not in wanted}:
        raise ValueError("Candidate altered a retained manifest row")
    with ZipFile(baseline) as a, ZipFile(candidate) as b:
        A = {i.filename:i for i in a.infolist() if not i.is_dir()}
        B = {i.filename:i for i in b.infolist() if not i.is_dir()}
        if len(A) != len([i for i in a.infolist() if not i.is_dir()]) or len(B) != len([i for i in b.infolist() if not i.is_dir()]):
            raise ValueError("Duplicate ZIP members")
        # For each removed original, include every real imported target.
        aliases = {}
        for p in A:
            if not p.endswith((".import", ".remap")):
                continue
            for t in REMAP.findall(a.read(p).decode("utf-8")):
                if t in A:
                    aliases.setdefault(t, set()).add(p.rsplit(".",1)[0])
        targets = {t for t, paths in aliases.items() if any(p.startswith(delta) for p in paths)}
        if any(any(not p.startswith(delta) for p in aliases[t]) for t in targets):
            raise ValueError("An authoring import target also serves a retained resource")
        removed = set(A)-set(B)
        expected_remove = {p for p in A if p.startswith(delta)} | targets
        if set(B)-set(A) or removed != expected_remove:
            raise ValueError(f"Unexpected pack delta: removed mismatch {sorted(removed^expected_remove)[:10]}, added {sorted(set(B)-set(A))[:10]}")
        if bad := a.testzip():
            raise ValueError(f"Baseline ZIP CRC failure: {bad}")
        if bad := b.testzip():
            raise ValueError(f"Candidate ZIP CRC failure: {bad}")
        for p in wanted:
            if p not in removed or zip_sha(a, A[p]) != src[p]["sha256"]:
                raise ValueError(f"Baseline omitted exact source original: {p}")
        exact = 0
        changed = {}
        for p in sorted(B):
            h_a, h_b = zip_sha(a, A[p]), zip_sha(b, B[p])
            if h_a == h_b:
                exact += 1
            elif p in (UID, CLASSES):
                changed[p] = [h_a,h_b]
            else:
                raise ValueError(f"Retained member changed: {p}")
        old_uid, new_uid = uid_rows(a.read(UID)), uid_rows(b.read(UID))
        omitted_uid = {uid:path for uid,path in old_uid.items() if uid not in new_uid}
        if (any(not p.startswith(tuple("res://"+prefix for prefix in delta)) for p in omitted_uid.values())
                or new_uid != {uid:path for uid,path in old_uid.items() if uid not in omitted_uid}):
            raise ValueError("UID cache changed a retained binding")
        if class_rows(a.read(CLASSES)) != class_rows(b.read(CLASSES)):
            raise ValueError("Global script class metadata changed")
        return {
            "schema":"misdeal-internal-trimmed-export-comparison-v1",
            "source_revision":source_manifest["source_revision"],
            "baseline_profile":src_profile,"candidate_profile":dst_profile,"delta_prefixes":list(delta),
            "baseline":{"archive_sha256":sha256(baseline),"bytes":baseline.stat().st_size,"members":len(A)},
            "candidate":{"archive_sha256":sha256(candidate),"bytes":candidate.stat().st_size,"members":len(B)},
            "bytes_saved":baseline.stat().st_size-candidate.stat().st_size,
            "removed_members":sorted(removed),"removed_raw_originals":len(wanted),
            "removed_import_targets":len(targets),"added_members":0,
            "common_members_exact_sha256":exact,"changed_engine_metadata":changed,
            "uid_bindings_removed":len(omitted_uid),"retained_uid_bindings_exact":len(new_uid),
            "global_class_records_identical":len(class_rows(a.read(CLASSES))),
            "scope":"Internal data ZIP only; removed an explicitly reviewed authoring-source namespace, not live media. Both CRCs pass and all retained payloads match SHA except two semantically checked Godot caches. Not a release/license/complete dependency proof.",
            "pass":True,
        }

def main():
    p=argparse.ArgumentParser(description=__doc__)
    for name in ("baseline","candidate","baseline-manifest","candidate-manifest","output"):
        p.add_argument("--"+name,type=Path,required=True)
    a=p.parse_args()
    result=compare(a.baseline,a.candidate,json.loads(a.baseline_manifest.read_text()),json.loads(a.candidate_manifest.read_text()))
    a.output.write_text(json.dumps(result,indent=2)+"\n")
    print(f"Paired ZIP proof: {result['bytes_saved']} bytes saved; {result['common_members_exact_sha256']} retained payload SHA matches; engine cache semantics preserved.")

if __name__ == "__main__":
    main()
