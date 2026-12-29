"""Account for each tracked file at HEAD and the policy baseline, without inferring rights."""
import argparse
from collections import Counter
import json
from pathlib import Path
from check_licenses import git, relevant, sha256


def tree(root, ref):
    files = {}
    for row in git(root, 'ls-tree', '-rz', ref).split(b'\0'):
        if row:
            meta, name = row.split(b'\t', 1)
            files[name.decode()] = meta.decode().split()[-1]
    return files


def inventory(root):
    revision = git(root, 'rev-parse', 'HEAD').decode().strip()
    registry = json.loads(git(root, 'show', revision + ':THIRD_PARTY_ASSETS.json'))
    base = registry['baseline_commit']
    old, now = tree(root, base), tree(root, revision)
    batches = {p: r['id'] for r in registry['new_resources'] for p in r['files']}
    historical = [(p, r['id']) for r in registry['legacy_items'] for p in r['paths']]
    items = []
    for path in sorted(now.keys() | old.keys()):
        row = dict(path=path, baseline_blob=old.get(path), current_blob=now.get(path))
        matches = [key for p, key in historical if path == p or path.startswith(p + '/')]
        if path not in now:
            group = 'removed'
        elif path in batches:
            group = 'registered'
            row['batch'] = batches[path]
        elif matches:
            group = 'legacy'
            row['legacy'] = matches
        elif relevant(path):
            group = 'unmapped-baseline' if old.get(path) == now[path] else 'unregistered-change'
        else:
            group = 'other-source-or-metadata'
        row['category'] = group
        if group in ('unmapped-baseline', 'legacy', 'unregistered-change', 'registered'):
            p = root / path
            if p.is_symlink() or not p.is_file():
                raise ValueError('Full checkout required: ' + path)
            row['sha256'] = sha256(p)
        items.append(row)
    return dict(revision=revision, baseline=base, counts=dict(Counter(
        x['category'] for x in items)), files=items)


if __name__ == '__main__':
    args = argparse.ArgumentParser(description=__doc__)
    args.add_argument('output', type=Path)
    target = args.parse_args().output
    root = Path(__file__).resolve().parents[2]
    if target.resolve().is_relative_to(root):
        raise ValueError('Write inventory outside the source checkout')
    if git(root, 'status', '--porcelain', '--untracked-files=no'):
        raise ValueError('Tracked files differ from HEAD')
    report = inventory(root)
    print('INVENTORY', report['revision'], report['counts'])
    unmatched = [r['path'] for r in report['files'] if r['category'] == 'unmapped-baseline']
    print('BASELINE GROUPS', Counter('/'.join(p.split('/')[:2]) for p in unmatched).most_common(24))
    target.write_text(json.dumps(report, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
