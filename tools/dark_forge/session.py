"""One revision-pinned handoff for Work, Codex and Claude. No credentials or writes."""
import argparse
import json
import re
import subprocess

import forge
import context

BOARD = 'docs/forge/board.json'
SOURCES = ('AGENTS.md', 'CLAUDE.md', 'docs/forge/SHARED.md', 'docs/forge/CLAUDE_START.md',
           'docs/forge/SESSION.md', 'docs/HANDOFF.md', 'docs/CONCEPT.md',
           'docs/PROJECT_STATE.md', 'docs/DECISIONS.md', 'docs/ROADMAP.md', BOARD)


def git(root, *args):
    return subprocess.check_output(['git', '-C', root, *args]).decode('utf-8')


def paths(raw):
    return [s for s in raw.split('\0') if s]


def conflicts(tasks, requested, changed, task_id, owner):
    hits = []
    for path in requested:
        forge.path_key(path)
        for t in tasks.values():
            if t['status'] not in forge.LIVE:
                continue
            if t['id'] == task_id and t['owner'] == owner and t['status'] == 'in_progress':
                continue
            if any(forge.overlaps(path, q) for q in t['paths']):
                hits.append([path, 'reserved', t['id']])
        if any(forge.overlaps(path, q) for q in changed):
            hits.append([path, 'changed_since_base'])
    return hits


def packet(root, since=None, task_id=None, owner=None, requested=(), check_main=False):
    def g(*args):
        return git(root, *args)
    head = g('rev-parse', 'HEAD').strip()
    if check_main:
        remote = g('ls-remote', '--exit-code', 'origin', 'refs/heads/main').split()[0]
        if remote != head:
            raise ValueError('HEAD differs from origin/main. Review the new base before editing.')
    if requested and any(not p for p in requested):
        raise ValueError('Empty path')
    delta = []
    if since:
        if not re.fullmatch(forge.SHA, since):
            raise ValueError('Full base SHA required')
        g('merge-base', '--is-ancestor', since, head)
        delta = paths(g('diff', '--name-only', '--no-renames', '-z', since, head))
    board = json.loads(g('show', head + ':' + BOARD))
    tasks = forge.validate(board)
    if task_id is not None and task_id not in tasks:
        raise ValueError('Unknown task ID')
    if owner and not task_id:
        raise ValueError('An owner requires an explicit task ID')
    active = [t for t in tasks.values() if t['status'] in forge.LIVE]
    selected = [tasks[task_id]] if task_id else active
    cards = []
    for t in selected:
        waiting = [k for k in t['needs'] if tasks[k]['status'] != 'accepted']
        c = {k: t.get(k) for k in ('id','role','status','owner','goal','next','paths',
                                  'source','source_revision','revision','gates','reason')}
        c['waiting'] = waiting
        c['pending'] = context.cycle(t, waiting, owner)['pending']
        c['failed'] = [k for k, v in t.get('checks', {}).items() if v.get('result') == 'FAIL']
        cards.append(c)
    for c in cards:
        role = forge.ROLES[c['role']]
        skill = role if role.startswith('dark-') else 'dark-forge-' + role
        c['instructions'] = f'.agents/skills/{skill}/SKILL.md'
    sources = list(dict.fromkeys([*SOURCES, *(c['source'] for c in cards),
                                  *(c['instructions'] for c in cards)]))
    blobs = {}
    for line in paths(g('--literal-pathspecs', 'ls-tree', '-z', head, '--', *sources)):
        meta, name = line.split('\t', 1)
        blobs[name] = meta.split()[2]
    # The working tree can match HEAD even when the index contains other edits.
    dirty = set(paths(g('diff', '--cached', '--name-only', '--no-renames', '-z', head)))
    dirty.update(paths(g('diff', '--name-only', '--no-renames', '-z')))
    dirty.update(paths(g('ls-files', '--others', '--exclude-standard', '-z')))
    blocks = conflicts(tasks, requested, delta, task_id, owner)
    if requested:
        for p in requested:
            if any(forge.overlaps(p, d) for d in dirty):
                blocks.append([p, 'local_changes'])
        if BOARD in dirty:
            blocks.append([BOARD, 'local_board'])
        if task_id:
            t = tasks[task_id]
            if t['status'] != 'in_progress' or t['owner'] != owner:
                blocks.append([task_id, 'no_active_claim'])
            elif any(not any(forge.path_key(p).startswith(forge.path_key(q)) for q in t['paths'])
                     for p in requested):
                blocks.append([task_id, 'outside_claim'])
    if g('rev-parse', 'HEAD').strip() != head:
        raise ValueError('HEAD moved while reading')
    return dict(project='Misdeal', revision=head, since=since, checked_main=check_main,
                commit_subject=g('show', '-s', '--format=%s', head).strip()[:180],
                changed_count=len(delta), changed=delta[:15], local_count=len(dirty),
                source_blobs=blobs, refresh=[p for p in sources if not since or p in delta or p in dirty],
                missing=[p for p in sources if p not in blobs], tasks=cards,
                reservations=[t['id'] for t in active], conflicts=blocks)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--since')
    parser.add_argument('--id')
    parser.add_argument('--owner')
    parser.add_argument('--paths', nargs='+', default=[])
    parser.add_argument('--check-main', action='store_true')
    args = parser.parse_args()
    data = packet(forge.ROOT, args.since, args.id, args.owner, args.paths, args.check_main)
    print(json.dumps(data, ensure_ascii=False, separators=(',', ':')))
    if data['conflicts']:
        raise SystemExit(2)


if __name__ == '__main__':
    main()
