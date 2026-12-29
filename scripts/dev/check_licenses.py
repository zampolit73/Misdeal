#!/usr/bin/env python3
"""Misdeal license preflight: local, stdlib only; does not run Godot or contact the network."""
import argparse
import hashlib
import json
from pathlib import Path, PurePosixPath
import re
import subprocess
import sys

ALLOWED = {"MIT", "MIT-0", "BSD-2-Clause", "BSD-3-Clause", "Apache-2.0",
           "ISC", "0BSD", "CC0-1.0", "OFL-1.1", "CC-BY-3.0", "CC-BY-4.0"}
MEDIA = {".png", ".jpg", ".jpeg", ".webp", ".gif", ".svg", ".avif", ".bmp",
         ".tga", ".psd", ".aseprite", ".ase", ".kra", ".wav", ".ogg", ".mp3",
         ".flac", ".aac", ".opus", ".mp4", ".webm", ".ogv", ".ttf", ".otf",
         ".woff", ".woff2", ".fnt", ".glb", ".gltf", ".fbx", ".obj", ".blend",
         ".b64", ".gdshader", ".gdshaderinc", ".dll", ".so", ".dylib"}
SHA256 = re.compile(r"^[a-f0-9]{64}$")
COMMIT = re.compile(r"^[a-f0-9]{40}$")


def git(root, *args):
    return subprocess.check_output(["git", "-C", str(root), *args])


def sha256(path):
    digest = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def safe_path(root, raw):
    if not isinstance(raw, str) or not raw or "\\" in raw:
        raise ValueError(f"Invalid repository path: {raw!r}")
    p = PurePosixPath(raw)
    if p.is_absolute() or ".." in p.parts or str(p) != raw or raw == ".":
        raise ValueError(f"Invalid repository path: {raw!r}")
    result = root.joinpath(*p.parts)
    if not result.resolve().is_relative_to(root.resolve()):
        raise ValueError(f"Path escapes repository: {raw}")
    return result


def relevant(path):
    p = PurePosixPath(path)
    if p.suffix.lower() in {".import", ".uid"}:
        return False
    if p.parts[0] == "assets":
        return p.suffix.lower() != ".md"
    if p.parts[0] in {"addons", "shaders"}:
        return True
    return p.suffix.lower() in MEDIA


def changed_paths(root, baseline):
    if not COMMIT.fullmatch(baseline):
        raise ValueError("Baseline must be a full Git commit SHA")
    subprocess.run(["git", "-C", str(root), "merge-base", "--is-ancestor",
                    baseline, "HEAD"], check=True, capture_output=True)
    raw = git(root, "diff", "--name-only", "-z", "--diff-filter=ACMRT",
              "--no-renames", baseline, "--")
    raw += git(root, "ls-files", "--others", "--exclude-standard", "-z")
    return sorted({p for p in raw.decode("utf-8", errors="strict").split("\0")
                   if p and relevant(p) and (root / p).is_file()})


def verify_candidate(root, registry, folder=None):
    """A rights review applies only to the inspected build and exact staged bytes."""
    release = registry['release']
    path = safe_path(root, release['package_review_report'])
    if sha256(path) != release.get('package_review_sha256'):
        raise ValueError('Package review digest missing or changed')
    report = json.loads(path.read_text(encoding='utf-8'))
    rev = report['revision']
    if not COMMIT.fullmatch(rev) or report['profile'] != 'windows-x64' or not report['review'].strip():
        raise ValueError('Invalid candidate review')
    subprocess.run(['git', '-C', str(root), 'merge-base', '--is-ancestor', rev, 'HEAD'],
                   check=True, capture_output=True)
    # The registry is excluded from the pack. Only the evidence pointer may change.
    prior = json.loads(git(root, 'show', rev + ':THIRD_PARTY_ASSETS.json'))
    now = dict(registry, release=dict(release, package_review_report=None))
    now['release'].pop('package_review_sha256')
    prior['release'].update(package_review_report=None)
    prior['release'].pop('package_review_sha256', None)
    if prior != now:
        raise ValueError('Registry changed since package inspection')
    skip = ('docs/', 'tests/', 'THIRD_PARTY_ASSETS.json', 'scripts/dev/check_licenses.py',
            '.github/workflows/release-rights-audit.yml', 'CHANGELOG.md')
    delta = git(root, 'diff', '--no-renames', '--name-only', '-z', rev, '--')
    delta += git(root, 'ls-files', '--others', '--exclude-standard', '-z')
    changed = {p for p in delta.decode().split('\0') if p and not (
        p.startswith(skip[:2]) or p in skip[2:])}
    if changed:
        raise ValueError('Package inputs changed: ' + str(sorted(changed)[:5]))
    notices, binaries = report['notices'], report['binaries']
    if set(binaries) != {'Misdeal.exe', 'Misdeal.pck'} or not all(
            SHA256.fullmatch(h) for h in binaries.values()):
        raise ValueError('Missing or invalid package fingerprints')
    expected = {'THIRD_PARTY_NOTICES.md', release['godot_license_bundle']}
    for item in registry['legacy_items'] + registry['new_resources']:
        expected.update(item.get('license_files', []))
    if not expected <= set(notices) or set(binaries) & set(notices):
        raise ValueError('Incomplete package notice list')
    for name, digest in notices.items():
        if sha256(safe_path(root, name)) != digest:
            raise ValueError('Changed package notice: ' + name)
    paths = report['paths']
    if 'project.binary' not in paths or len(paths) != len(set(paths)):
        raise ValueError('Incomplete or duplicate PCK inventory')
    # Godot uses the source URI digest as a path identifier for imported assets.
    tracked = set(git(root, 'ls-tree', '-r', '--name-only', '-z', rev).decode().split('\0'))
    sources = set()
    for name in paths:
        if name.startswith(('docs/', 'tools/', 'tests/', 'addons/', 'assets/source_archive/')):
            raise ValueError('Excluded file in PCK: ' + name)
        if name in {'project.binary', '.godot/global_script_class_cache.cfg', '.godot/uid_cache.bin'}:
            continue
        if name.startswith('.godot/imported/'):
            continue
        source = name.removesuffix('.import').removesuffix('.remap')
        if source.endswith('.gdc'):
            source = source[:-1]
        if source not in tracked:
            raise ValueError('Unknown pack source: ' + name)
        sources.add(source)
    ids = {hashlib.md5(('res://' + name).encode(), usedforsecurity=False).hexdigest()
           for name in sources}
    for name in paths:
        if name.startswith('.godot/imported/') and name.rsplit('-', 1)[-1].split('.')[0] not in ids:
            raise ValueError('Unknown Godot import: ' + name)
    if folder is not None:
        if folder.is_symlink() or getattr(folder, 'is_junction', lambda: False)():
            raise ValueError('Linked staging root')
        staged = {}
        for item in folder.rglob('*'):
            if item.is_symlink() or getattr(item, 'is_junction', lambda: False)():
                raise ValueError('Linked package entry')
            if not item.is_dir():
                if not item.is_file():
                    raise ValueError('Invalid package entry')
                staged[item.relative_to(folder).as_posix()] = sha256(item)
        if staged != {**binaries, **notices}:
            raise ValueError('Staged package differs from reviewed package')
    print('Reviewed candidate:', rev, 'staged bytes checked:', folder is not None)


def validate(root, release=False, inventory=False, package_dir=None):
    errors, warnings = [], []
    manifest = json.loads((root / "THIRD_PARTY_ASSETS.json").read_text(encoding="utf-8"))
    if manifest["schema_version"] != 1:
        raise ValueError("Unsupported registry schema")
    notices = (root / "THIRD_PARTY_NOTICES.md").read_text(encoding="utf-8")
    if not notices.strip():
        errors.append("THIRD_PARTY_NOTICES.md is empty")

    def evidence(path):
        return bool(path and safe_path(root, path).is_file())

    ids = set()
    registered = {}
    for entry in manifest["legacy_items"]:
        item_id = entry["id"]
        if item_id in ids:
            errors.append(f"Duplicate ID: {item_id}")
        ids.add(item_id)
        if not entry["paths"] or not all(safe_path(root, p).exists() for p in entry["paths"]):
            errors.append(f"{item_id}: legacy paths missing; update the registry after removal")
        if not evidence(entry.get("evidence")):
            errors.append(f"{item_id}: missing provenance document")
        pinned = entry.get("files", {})
        if "files" in entry and (not isinstance(pinned, dict) or not pinned):
            raise ValueError(f"{item_id}: invalid legacy file map")
        for path, digest in pinned.items():
            actual = safe_path(root, path)
            if (not isinstance(digest, str) or not SHA256.fullmatch(digest)
                    or not actual.is_file() or sha256(actual) != digest):
                errors.append(f"{item_id}: legacy hash mismatch for {path}")
        if pinned and item_id.startswith("legacy-") and all(p.startswith("assets/audio/") for p in entry["paths"]):
            if set(pinned) != set(entry["paths"]):
                errors.append(f"{item_id}: incomplete audio fingerprints")
        if entry.get("review") and not evidence(entry["review"]):
            errors.append(f"{item_id}: missing review document")
        status = entry["status"]
        if status not in {"documented", "verified", "excluded"}:
            errors.append(f"{item_id}: invalid legacy status")
        if status == "verified":
            if not entry.get("licenses") or any(x not in ALLOWED for x in entry["licenses"]):
                errors.append(f"{item_id}: license not allowed for distribution")
            if not entry.get("license_files") or not all(evidence(p) for p in entry["license_files"]):
                errors.append(f"{item_id}: original license evidence missing")
            if item_id not in notices:
                errors.append(f"{item_id}: no third-party notice")
        elif status == "excluded":
            if not evidence(entry.get("export_evidence")):
                errors.append(f"{item_id}: exclusion not evidenced")
        elif release:
            errors.append(f"{item_id}: documented, not verified or excluded")
        else:
            warnings.append(f"{item_id}: legacy documentation only; release review pending")

    for entry in manifest["new_resources"]:
        item_id = entry["id"]
        if item_id in ids:
            errors.append(f"Duplicate ID: {item_id}")
        ids.add(item_id)
        if entry.get("status") != "verified":
            errors.append(f"{item_id}: not verified")
        if not all(isinstance(entry.get(k), str) and entry[k].strip()
                   for k in ("author", "revision", "obtained_on", "origin")):
            errors.append(f"{item_id}: missing author/revision/date/origin")
        if not evidence(entry.get("evidence")):
            errors.append(f"{item_id}: missing provenance document")
        origin = entry.get("origin")
        licenses = entry.get("licenses", [])
        if origin == "third-party":
            if not licenses or any(x not in ALLOWED for x in licenses):
                errors.append(f"{item_id}: license not in commercial allowlist")
            if not str(entry.get("source_url", "")).startswith("https://"):
                errors.append(f"{item_id}: missing HTTPS original source")
            if not entry.get("license_files") or not all(evidence(p) for p in entry["license_files"]):
                errors.append(f"{item_id}: original license/notice file missing")
            if item_id not in notices:
                errors.append(f"{item_id}: no third-party notice")
        elif origin in {"original", "generated"}:
            if licenses != ["PROJECT-ORIGIN"] or not entry.get("rights_review"):
                errors.append(f"{item_id}: project-origin declaration/rights review missing")
        else:
            errors.append(f"{item_id}: unknown origin")
        files = entry.get("files", {})
        if not isinstance(files, dict) or not files:
            errors.append(f"{item_id}: files must map paths to SHA-256")
            continue
        for path, digest in files.items():
            actual = safe_path(root, path)
            if path in registered:
                errors.append(f"{path}: duplicate resource registration")
            registered[path] = item_id
            if not isinstance(digest, str) or not SHA256.fullmatch(digest):
                errors.append(f"{path}: invalid SHA-256")
            elif not actual.is_file() or sha256(actual) != digest:
                errors.append(f"{path}: missing file or SHA-256 changed; re-review required")

    changes = changed_paths(root, manifest["baseline_commit"])
    for path in changes:
        if path not in registered:
            errors.append(f"Unregistered changed resource: {path}")
            if inventory:
                print(f"  {sha256(root / path)}  {path}")
    audit = manifest["legacy_audit"]
    if audit.get("completed") is not True or not evidence(audit.get("report")):
        message = "Pre-baseline asset and dependency inventory has not been fully reviewed"
        (errors if release else warnings).append(message)
    if release:
        for field in ("godot_license_bundle", "package_review_report"):
            if not evidence(manifest.get("release", {}).get(field)):
                errors.append(f"Release evidence missing: {field}")
        if not errors:
            # Refuse an incomplete baseline even if a document says it was reviewed.
            legacy = [p for x in manifest['legacy_items'] for p in x['paths']]
            for p in git(root, 'ls-files', '-z').decode().split('\0'):
                if p and relevant(p) and p not in registered and not any(
                        p == q or p.startswith(q + '/') for q in legacy):
                    errors.append('Unreviewed tracked resource: ' + p)
            if not errors:
                verify_candidate(root, manifest, package_dir)
    for msg in warnings:
        print("WARN:", msg)
    for msg in errors:
        print("FAIL:", msg, file=sys.stderr)
    print(f"License preflight: {'RELEASE' if release else 'DEV'}; "
          f"{len(changes)} changed resource(s), {len(registered)} registered path(s), "
          f"{len(warnings)} warning(s), {len(errors)} error(s)")
    return 1 if errors else 0


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--root", type=Path, default=Path(__file__).resolve().parents[2])
    p.add_argument("--release", action="store_true", help="Require release evidence and resolved legacy audit")
    p.add_argument("--inventory", action="store_true", help="Print SHA-256 for unregistered changed resources")
    p.add_argument('--package-dir', type=Path, help='Also require byte-identical staged release files')
    a = p.parse_args()
    if a.package_dir and not a.release:
        p.error('--package-dir requires --release')
    try:
        return validate(a.root.resolve(), a.release, a.inventory, a.package_dir)
    except (OSError, ValueError, KeyError, TypeError, subprocess.CalledProcessError) as exc:
        print(f"FAIL: license preflight could not validate: {exc}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    sys.exit(main())
