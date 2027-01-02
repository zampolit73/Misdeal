"""Verify the external Godot pack and stage notices in a disposable Windows build."""
from collections import Counter
from hashlib import file_digest
import json
from pathlib import PurePosixPath
import os
import re
import subprocess
import sys
import shutil
import struct


def digest(path):
    with path.open('rb') as f:
        return file_digest(f, 'sha256').hexdigest()


def index(path):
    # Godot 4.7.2 core/io/file_access_pack.cpp, plain external PCK v3/v4.
    size = path.stat().st_size
    with path.open('rb') as f:
        magic, version, major, minor, patch, flags, base, directory = struct.unpack('<4s5I2Q', f.read(40))
        if (magic != b'GDPC' or version not in (3, 4) or (major, minor, patch) != (4, 7, 2)
                or flags & ~2 or not 40 <= directory < size):
            raise ValueError('Unexpected engine version or pack format')
        f.seek(directory)
        count, = struct.unpack('<I', f.read(4))
        if not 0 < count <= 1000000:
            raise ValueError('Invalid PCK count')
        names = set()
        for _ in range(count):
            length, = struct.unpack('<I', f.read(4))
            if not 0 < length < 8192:
                raise ValueError('Invalid PCK path length')
            name = f.read(length).rstrip(b'\0').decode().removeprefix('res://')
            if not name or '\0' in name or '\\' in name or '..' in name.split('/') or name.startswith('/') or name in names:
                raise ValueError(f'Invalid PCK path {name!r}')
            offset, length, _, file_flags = struct.unpack('<QQ16sI', f.read(36))
            if base + offset + length > size or file_flags:
                raise ValueError(f'Unexpected PCK record {name}')
            names.add(name)
        return names


def check_paths(paths, dev_names):
    rejected = []
    for p in paths:
        key = p.lower()
        if (key in ('.gutconfig.json', 'third_party_assets.json') or key.startswith(('tools/', 'docs/', 'addons/gut/', 'addons/misdeal_raw_export_probe/', 'tests/',
                            '.agents/', '.claude/', 'assets/source_archive/'))
                or (key.startswith('assets/') and (key.endswith('provenance.json')
                    or ('prompt' in key and key.endswith(('.txt', '.json')))))
                or PurePosixPath(key).name == 'source_code_pro.fnt'
                or any(key.startswith('.godot/imported/' + n + '-') for n in dev_names)):
            rejected.append(p)
    if rejected:
        raise ValueError(f'Development resources present: {sorted(rejected)[:8]}')


def trace_sources(root, names, registry):
    # Presence of a remap or import shows a reference, not necessarily a raw copy.
    sys.path.insert(0, str(root / 'scripts/dev'))
    from check_licenses import relevant
    base = registry['baseline_commit']
    def tracked(rev):
        lines = subprocess.check_output(['git', 'ls-tree', '-rz', rev], cwd=root)
        records = (s.split(b'\t', 1) for s in lines.split(b'\0') if s)
        return {path.decode(): meta.split()[-1] for meta, path in records}
    old, now = tracked(base), tracked('HEAD')
    known = {p for r in registry['new_resources'] for p in r['files']}
    legacy = [p for r in registry['legacy_items'] for p in r['paths']]
    groups = {'direct': [], 'import_or_remap': [], 'no_direct_match': []}
    for name, blob in sorted(now.items()):
        if (name in known or old.get(name) != blob or not relevant(name)
                or any(name == p or name.startswith(p + '/') for p in legacy)):
            continue
        if name in names:
            groups['direct'].append(name)
        elif name + '.import' in names or name + '.remap' in names:
            groups['import_or_remap'].append(name)
        else:
            groups['no_direct_match'].append(name)
    return groups


def dev_filter(root):
    """Keep dev files referenced by production paths and their transitive dependencies."""
    tracked = subprocess.check_output(['git', 'ls-files', '-z'], cwd=root).decode().split('\0')
    code = {p: (root / p).read_text(encoding='utf-8') for p in tracked
            if p.endswith(('.gd', '.tscn', '.tres', '.godot'))
            and not p.startswith(('addons/', 'tools/', 'tests/', 'docs/', 'assets/source_archive/'))}
    dev = {p for p in code if p.startswith(('scripts/dev/', 'scenes/dev/', 'scripts/qa/', 'scenes/qa/'))}
    classes = {}
    for path in dev:
        if not re.fullmatch(r'[a-zA-Z0-9_./-]+', path):
            raise ValueError('Review dev filter path: ' + path)
        match = re.search(r'(?m)^class_name\s+(\w+)', code[path])
        if match:
            classes[match[1]] = path
    keep = set()
    todo = list(code.keys() - dev)
    while todo:
        path = todo.pop()
        source = code[path]
        refs = set(re.findall(r"""res://([^"'\s]+)""", source)) & dev
        refs.update(classes[name] for name in set(re.findall(r'\w+', source)) & classes.keys())
        todo.extend(refs - keep)
        keep.update(refs)
    return sorted(dev - keep), sorted(keep)


def package_files(output, notices):
    expected = {'Misdeal.exe', 'Misdeal.pck'} | set(notices)
    actual = set()
    for path in output.rglob('*'):
        name = path.relative_to(output).as_posix()
        if path.is_symlink() or getattr(path, 'is_junction', lambda: False)():
            raise ValueError('Linked package entry: ' + name)
        if path.is_dir():
            continue
        if not path.is_file():
            raise ValueError('Unexpected package entry: ' + name)
        actual.add(name)
    if actual != expected:
        raise ValueError(f'Package differs from manifest: {sorted(actual ^ expected)[:10]}')
    for name, sha in notices.items():
        if digest(output / name) != sha:
            raise ValueError('Changed staged notice: ' + name)
    return {name: digest(output / name) for name in ('Misdeal.exe', 'Misdeal.pck')}


def check_table_data(names):
    required = {"assets/table_3d/runtime/body.glb", "assets/table_3d/runtime/folio_contact.bin",
                "assets/pixel/table/d416_clean_center/table_clean.webp",
                "assets/table_3d/keeper_goldwork.svg.import"}
    missing = required - set(names)
    if missing:
        raise ValueError(f"Missing 3D table data: {sorted(missing)}")


def audit(root, output, report, excluded, retained):
    pack = output / 'Misdeal.pck'
    names = index(pack)
    # Check the source names as well as imported font textures and GUT icons.
    gut = root / 'addons/gut'
    dev_assets = {p.name.lower() for p in gut.rglob('*') if p.is_file() and p.suffix.lower()
                  in ('.ttf', '.otf', '.fnt', '.png', '.svg', '.webp')}
    if not dev_assets or 'project.binary' not in names:
        raise ValueError('Unexpected addon inventory or missing project settings')
    check_paths(names, dev_assets)
    check_table_data(names)
    leaks = {n for p in excluded for n in (p, p + '.remap', p + 'c') if n in names}
    if leaks:
        raise ValueError(f'Unexpected dev files: {sorted(leaks)[:8]}')
    print('DEV_FILTER', len(excluded), 'excluded,', len(retained), 'retained')
    registry = json.loads((root / 'THIRD_PARTY_ASSETS.json').read_text(encoding='utf-8'))
    files = {'THIRD_PARTY_NOTICES.md', 'licenses/shader-math/Hoskins-MIT.txt', 'docs/provenance/december-rights.md', 'docs/provenance/windows-package-review.md', 'docs/audio/THIRD_PARTY_AUDIO_LICENSES.md',
             'docs/D373_RECORDED_FOLEY_CREDITS.md'}
    for entry in registry['legacy_items']:
        for path, expected_digest in entry.get('files', {}).items():
            source = root / path
            if not source.resolve().is_relative_to(root.resolve()) or digest(source) != expected_digest:
                raise ValueError('Changed legacy evidence: ' + path)
    for entry in registry['legacy_items'] + registry['new_resources']:
        files.update(entry.get('license_files', []))
    expected = {'licenses/godot-4.7.2/' + n for n in ('AUTHORS.md', 'LICENSE.txt', 'COPYRIGHT.txt')}
    if not expected <= files:
        raise ValueError('Missing engine notices')
    notices = {}
    for name in sorted(files):
        source = root / name
        if not source.resolve().is_relative_to(root.resolve()) or source.is_symlink() or not source.stat().st_size:
            raise ValueError('Invalid notice path')
        dest = output / name
        if dest.exists() or not dest.resolve().is_relative_to(output.resolve()):
            raise ValueError('Unsafe staging destination')
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(source, dest)
        notices[name] = digest(dest)
        if notices[name] != digest(source):
            raise ValueError(f'Notice differs: {name}')
    binaries = package_files(output, notices)
    print('PACK_AUDIT', len(names), 'paths,', len(notices), 'notices; GUT and tests absent')
    print('PACK_GROUPS', Counter(n.split('/')[0] for n in names).most_common(15))
    review = trace_sources(root, names, registry)
    print('BASELINE_MATCHES', {k: len(v) for k, v in review.items()})
    report.write_text(json.dumps(dict(revision=os.environ['GITHUB_SHA'], baseline_matches=review,
                                      dev_excluded=excluded, dev_retained=retained,
                                      binaries=binaries, notices=notices, paths=sorted(names)),
                                 indent=2) + '\n', encoding='utf-8')
