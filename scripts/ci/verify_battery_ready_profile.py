#!/usr/bin/env python3
"""Check actual ready sub-phase receipts; absence of a natural offer is not coverage."""
import argparse
import json
from pathlib import Path

from verify_battery_loader_candidate import BATTERY, TABLE, markers, require
from verify_battery_natural_profile import verify

BATTLE_SECTIONS = {'ui_kit','signals_and_tactics','encounter_and_audio',
                   'arena_backdrop','labels_and_objective','spawn_heroes',
                   'spawn_enemies','spawn_special','target_and_preparation',
                   'planning_prepare','planning_build','planning_heroes','planning_and_defeat'}
ROLE_SECTIONS = {'operator_atlas','sentry_atlas','clock_validation',
                 'install_and_readback','final_labels'}
TABLE_SECTIONS = {'ui_kit','controls','navigation','memory','refresh_or_camp'}


def verify_ready(root,renderer,arm,role,seed,policy,mode):
    report=verify(root,renderer,arm,role,seed,policy,mode)
    name=f'{role}-{seed}'
    log=(root/f'{name}.log').read_text()
    scenes=[x['path'] for x in markers(log,'CONTROL ') if x['kind']=='scene']
    battles=markers(log,'BATTLE_READY_PROFILE ')
    tables=markers(log,'TABLE_READY_PROFILE ')
    roles=[x for x in battles if x['scope']=='battery_roles']
    base=[x for x in battles if x['scope']=='base']
    require(len(roles)==scenes.count(BATTERY) and all(r['scene']==BATTERY and r['encounter']=='last_battery' for r in roles),
            'missing actual Battery role initialization')
    require([x['scene'] for x in base]==[x for x in scenes if x.endswith('/battle.tscn')],
            'missing base fight initialization')
    require(len(tables)==scenes.count(TABLE),'missing actual Table initialization')
    require(len(roles)+len(base)==len(battles),'unexpected scope')
    for row,keys in [(r,ROLE_SECTIONS) for r in roles]+[(r,BATTLE_SECTIONS) for r in base]+[(r,TABLE_SECTIONS) for r in tables]:
        s=row['sections_us']
        require(set(s)==keys and all(type(x) is int and x>=0 for x in s.values()),
                'invalid ready phase schema')
    result={'name':name,'renderer':renderer,'arm':arm,'actual_battery_mounts':len(roles),
            'battle_ready':battles,'table_ready':tables,'log_sha256':report['semantic']['sha256'],
            'full_process_budget_50ms_pass':report['full_process_budget_50ms_pass']}
    (root/f'{name}.ready.json').write_text(json.dumps(result,indent=2)+'\n')
    print('BATTERY_READY_VERIFIED',name,'mounts',len(roles),'tables',len(tables),'base battles',len(base))
    return result


if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('root',type=Path)
    for name in ['renderer','arm','role','seed','policy','mode']:p.add_argument(name)
    a=p.parse_args()
    verify_ready(a.root,a.renderer,a.arm,a.role,a.seed,a.policy,a.mode)
