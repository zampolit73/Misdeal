#!/usr/bin/env python3
"""Real campaign candidate pilot: preserve outcome and engine gates separately."""
import json
import sys
from pathlib import Path

from verify_battery_loader_candidate import BATTERY, TABLE, REWARD, markers, read_route, require

CARD = 'last_battery'
MAIN = 'res://scenes/main/main.tscn'


def verify_case(root, role, seed, policy, mode, require_warm=True):
    name = f'{role}-{seed}'
    log, receipt = read_route(root, name, require_warm=require_warm)
    rows = markers(log, 'BATTERY_NATURAL_RESULT ')
    require(len(rows) == 1 and receipt['exit_code'] == 0, f'{name}: no valid terminal result')
    r = rows[0]
    terminal = log.index('BATTERY_NATURAL_RESULT ')
    drained = markers(log, 'QA_EXIT_DRAIN ')
    require(len(drained) == 1 and drained[0]['wall_ms'] == 2000 and drained[0]['voices'] >= 0
            and terminal < log.index('QA_EXIT_DRAIN ') and 'CONTROL ' not in log[terminal:],
            f'{name}: missing post-terminal drain or extra gameplay after terminal')
    require((r['role'], r['seed'], r['policy'], r['mode']) == (role, int(seed), policy, mode),
            f'{name}: pilot identity mismatch')
    require(markers(log, 'BATTERY_NATURAL_POOL ') == [{'count': 48, 'candidate': 1}],
            f'{name}: candidate was not appended once')
    control = markers(log, 'CONTROL ')
    scenes = [x['path'] for x in control if x['kind'] == 'scene']
    require(scenes[:4] == [MAIN, 'res://scenes/intro/intro.tscn',
                           'res://scenes/class_select/class_select.tscn', TABLE],
            f'{name}: missing real Main/class/table prefix')
    deals = [x for x in control if x['kind'] == 'deal']
    require([x['slot'] for x in deals] == list(range(1, len(deals)+1))
            and [x['chosen'] for x in deals] == r['selected']
            and all(x['chosen'] in x['offered'] for x in deals),
            f'{name}: real deal ledger mismatch')
    target = [x for x in deals if CARD in x['offered']]
    require(len(target) <= 1 and all(6 <= x['slot'] <= 8 for x in target),
            f'{name}: repeated/early candidate offer')
    if target:
        t = target[0]
        require(r['slot'] == t['slot'] and r['offer'] == t['offered']
                and r['choice'] == t['chosen'] and (t['chosen'] == CARD) == (mode == 'choose'),
                f'{name}: candidate offer/choice mismatch')
    else:
        require(r['slot'] == 0 and not r['offer'] and not r['choice'],
                f'{name}: fabricated candidate offer')
    starts = [x for x in control if x['kind'] == 'battle_start' and x['encounter'] == CARD]
    results = [x for x in control if x['kind'] == 'battle_result' and x['encounter'] == CARD]
    require(len(starts) == len(results) == len(r['attempts']), f'{name}: battle ledger mismatch')
    if r['attempts']:
        require(BATTERY in scenes and r['formation'] in (0,1) and mode == 'choose',
                f'{name}: missing actual canonical scene')
        for start, end, attempt in zip(starts, results, r['attempts']):
            require(attempt['before'] == {hero: start['state']['hp'][hero] for hero in start['state']['party']}
                    and attempt['won'] == end['won'] and attempt['seconds'] == end['seconds']
                    and attempt['units'] == end['units'] and attempt['seconds'] > 0
                    and 0 <= attempt['resolves'] <= attempt['warnings'], f'{name}: battle receipt differs')
    else:
        require(BATTERY not in scenes, f'{name}: canonical arena mounted without actual combat')
    if r['status'] == 'resolved':
        require(target and r['state']['slot'] == r['slot'] and not r['state']['card']
                and r['table_resumed'], f'{name}: failed table resume')
        if mode == 'choose':
            require(r['attempts'] and r['attempts'][-1]['won'] and r['reward_resumed']
                    and REWARD in scenes, f'{name}: missing actual win/reward resume')
        else:
            require(not r['attempts'] and not r['reward_resumed'], f'{name}: rejected card fought')
    elif r['status'] == 'no_offer':
        require(not target and len(deals) == 8 and r['state']['slot'] == 8,
                f'{name}: incomplete no-offer prefix')
    elif r['status'] == 'early_end':
        require(r['state']['failed'], f'{name}: early end not actual loss')
    else:
        raise ValueError(f'{name}: unexpected terminal {r["status"]}')
    # Never hide raw engine diagnostics even when gameplay ledger is coherent.
    return {'name':name, 'sha256':receipt['log_sha256'], 'engine_diagnostics':receipt['engine_diagnostics'],
            'max_main_thread_us':receipt['max_main_thread_us'], 'result':r}


def verify(root, groups):
    cases = []
    for group in groups:
        cases.extend((group, line.split()) for line in (group/'cases.tsv').read_text().splitlines() if line.strip())
    require(cases and len({(g, r, s) for g,(r,s,_,_) in cases}) == len(cases), 'duplicate or empty case list')
    rows, errors = [], []
    for group, case in cases:
        try:
            row = verify_case(group, *case)
            row['group'] = group.name
            rows.append(row)
        except (ValueError, KeyError, OSError, AssertionError) as exc:
            errors.append({'group':group.name, 'case':case, 'error':str(exc)})
    wins = [r['result'] for r in rows if r['result']['status']=='resolved' and r['result']['mode']=='choose']
    rejects = [r['result'] for r in rows if r['result']['status']=='resolved' and r['result']['mode']=='reject']
    no_offers = [r['result'] for r in rows if r['result']['status']=='no_offer']
    clean = not errors and all(not r['engine_diagnostics'] for r in rows)
    coverage = bool(wins and rejects and no_offers)
    result = {'off_deck_real_campaign_pilot':True,'legacy_global_rng':True,'exact_seed_replay_claim':False,
              'clean':clean, 'coverage':coverage, 'cases':len(cases), 'errors':errors,
              'wins':len(wins),'rejects':len(rejects),'no_offers':len(no_offers),
              'early_ends':sum(r['result']['status']=='early_end' for r in rows),'rows':rows}
    (root/'natural_campaign_results.json').write_text(json.dumps(result, indent=2)+'\n')
    print('BATTERY_NATURAL_CAMPAIGN', {key:value for key,value in result.items() if key!='rows'})
    return 0 if clean and coverage else 1


if __name__ == '__main__':
    root = Path(sys.argv[1])
    sys.exit(verify(root, [root/x for x in sys.argv[2:]] or [root]))
