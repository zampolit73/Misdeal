"""Read Misdeal's current task board without a running desktop or tunnel."""
import argparse
import html
import json
import os
import re
import sys
import subprocess
import urllib.request
from collections import Counter
from pathlib import Path

from core import Studio, HERE
import forge
from context import cycle

REPO = 'zampolit73/Misdeal'
URL = 'https://github.com/' + REPO
BOARD = 'docs/forge/board.json'


def get_json(url):
    request = urllib.request.Request(url, headers={'User-Agent': 'Misdeal-Studio-8'})
    with urllib.request.urlopen(request, timeout=6) as response:
        return json.loads(response.read(2_000_000))


def packet(board, revision, mode, local=None, task=None):
    tasks = forge.validate(board, sources=False)
    if task is not None and task not in tasks:
        raise ValueError('Unknown task ID')
    profile = json.loads((HERE / 'misdeal.json').read_text(encoding='utf-8'))
    ordered = sorted(tasks.values(), key=lambda t: t['priority'])
    cards = []
    for t in ordered:
        if task is not None and t['id'] != task:
            continue
        waiting = [i for i in t['needs'] if tasks[i]['status'] != 'accepted']
        card = {k: t.get(k) for k in ('id','status','goal','role','owner','next','paths',
                                       'source','source_revision','gates','checks','failures','revision')}
        card['dependencies'] = waiting
        card['cycle'] = cycle(t, waiting, None)
        # An observer has no local diff or authority to sign off a review.
        card['cycle'].pop('reviewed_paths_changed', None)
        cards.append(card)
    return dict(project='misdeal', repository=REPO, revision=revision, mode=mode,
                local_revision=local, engine=profile['engine'], genre=profile['genre'],
                style=profile['style'], constraints=profile['constraints'],
                decisions=profile['sources']['decision'],
                counts=dict(Counter(t['status'] for t in ordered)),
                active=[t['id'] for t in ordered if t['status'] in forge.LIVE],
                queue=[t for t in cards if t['status']=='todo' and not t['dependencies']][:3],
                tasks=cards)


def snapshot(source='auto', task=None):
    local = Studio(HERE / 'misdeal.json')
    head = local.revision()
    if source == 'ci':
        if head != os.environ.get('GITHUB_SHA') or not re.fullmatch(forge.SHA, head):
            raise ValueError('Checkout does not match workflow SHA')
        return packet(json.loads(local.git('show', head+':'+BOARD)), head, 'ci', task=task)
    if source != 'local':
        try:
            sha = get_json('https://api.github.com/repos/'+REPO+'/commits/main')['sha']
            if not re.fullmatch(forge.SHA, sha):
                raise ValueError('Invalid GitHub revision')
            if source == 'auto' and head == sha and not local.git('status','--porcelain','--',BOARD):
                board = json.loads(local.git('show', sha+':'+BOARD))
                mode = 'synced'
            else:
                board = get_json('https://raw.githubusercontent.com/'+REPO+'/'+sha+'/'+BOARD)
                mode = 'github'
        except (OSError, KeyError, TypeError, ValueError, subprocess.SubprocessError) as exc:
            if source == 'github':
                raise RuntimeError('Could not verify GitHub main') from exc
        else:
            return packet(board, sha, mode, head, task)
    board = json.loads((local.root / BOARD).read_text(encoding='utf-8'))
    return packet(board, head, 'local-unverified', head, task)


class Hybrid(Studio):
    def __init__(self):
        super().__init__(HERE / 'misdeal.json')
        self.current = None

    def execute(self, action, q=''):
        if action not in ('dashboard','tasks','handoff'):
            return super().execute(action, q)
        with self.lock:
            if action == 'dashboard' or not self.current:
                self.current = snapshot()
            data = self.current
        if action == 'dashboard':
            return {k:v for k,v in data.items() if k!='tasks'}
        if action == 'tasks':
            return [{k:t[k] for k in ('id','goal','status','role','next')} for t in data['tasks']
                    if q.casefold() in (t['id']+' '+t['goal']+' '+t['status']).casefold()]
        for t in data['tasks']:
            if t['id']==q:
                return dict(t, task=q, evidence_revision=t['revision'], revision=data['revision'],
                            project='misdeal', mode=data['mode'], constraints=data['constraints'],
                            decisions=data['decisions'], acceptance=t['gates'], results=t['checks'],
                            risks=t['failures'], references=[t['source'],t['source_revision']])
        raise ValueError('Unknown task ID')


def summary(data):
    sha = data['revision']
    rows = ['# DARK FORGE 8 · Misdeal', f'[Снимок {sha[:9]}]({URL}/commit/{sha}) · '
            f'[Работа с телефона]({URL}/blob/{sha}/docs/forge/MOBILE.md)',
            'Перед изменениями сверьте main и владельца. Сводка не резервирует задачи.',
            ' · '.join(f'{k} {v}' for k,v in data['counts'].items())]
    def clean(x):
        return html.escape(' '.join(str(x).split()))[:700]
    for t in data['tasks']:
        if len(data['tasks']) > 1 and t['status'] in forge.END:
            continue
        rows.append('### '+t['id']+' · '+t['status'])
        rows.append('<p>'+clean(t['goal'])+'<br>Роль — '+clean(t['role'])+
                    ' · Владелец — '+clean(t['owner'] or 'нет')+
                    '<br>Зависимости — '+clean(', '.join(t['dependencies']) or 'нет')+
                    '<br>Проверки — '+clean(', '.join(t['cycle']['pending']) or 'нет')+
                    '<br>Дальше — '+clean(t['next'])+'</p>')
    return '\n\n'.join(rows)+'\n'


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('source', nargs='?', default='auto', choices=['auto','github','local','ci','web'])
    parser.add_argument('--id')
    args=parser.parse_args()
    if args.source=='web':
        from local import serve
        serve(Hybrid())
    else:
        data=snapshot(args.source,args.id)
        if args.source=='ci':
            with open(os.environ['GITHUB_STEP_SUMMARY'],'a',encoding='utf-8') as out:
                out.write(summary(data))
            print('Studio snapshot',data['revision'],len(data['tasks']),'tasks',file=sys.stderr)
        print(json.dumps(data, ensure_ascii=False, indent=2))
