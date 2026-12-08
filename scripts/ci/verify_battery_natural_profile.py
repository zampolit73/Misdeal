#!/usr/bin/env python3
"""Validate raw performance receipts and actual natural-route semantics independently.
No hardware FPS or exact RNG comparison claim. Legacy diagnostics remain visible.
"""
import argparse
import json
from pathlib import Path
from verify_battery_loader_candidate import BOOT_NATIVE, TRIAL, WARM, BOOT, markers, require
from verify_battery_natural_campaign import verify_case


def verify(root, renderer, arm, role, seed, policy, mode, require_swaps=True):
    name = f'{role}-{seed}'
    semantic = verify_case(root, role, seed, policy, mode, require_warm=arm!='legacy')
    result = semantic['result']
    path = root / f'{name}.log'
    log = path.read_text(errors='replace')
    profiles = markers(log, 'BATTERY_PROFILE ')
    host = json.loads((root/f'{name}.host.json').read_text())
    require(len(profiles)==1, f'{name}: missing or duplicate performance receipt')
    p = profiles[0]
    require((p['role'], p['seed'], p['mode'], p['renderer'], p['arm']) ==
            (role, int(seed), mode, renderer, {'legacy':'','single':'1','boot':'boot'}[arm]),
            'profile identity')
    require(host['arm']==arm and host['renderer']==renderer and host['exit_code']==0
            and 0<p['first_main_action_us']<p['terminal_us']<=host['wall_us']
            and host['peak_rss_kib']>0 and p['peak_sampled_static_bytes']>0, 'host or startup timing')
    for name2 in ('process_intervals','draw_intervals'):
        d = p[name2]
        if renderer=='headless' and name2=='draw_intervals':
            require(d=={'frames':0}, 'headless draw signal is synthetic')
            continue
        require(d['frames']>0 and 0<=d['p50_us']<=d['p95_us']<=d['p99_us']<=d['max_us']
                and 0<=d['over_100ms']<=d['over_50ms']<=d['frames'], f'invalid {name2}')
    require(sum(x['frames'] for x in p['outgoing_scene_intervals'].values())==p['process_intervals']['frames']
            and max(x['max_us'] for x in p['outgoing_scene_intervals'].values())==p['process_intervals']['max_us']
            and sum(x['over_50ms'] for x in p['outgoing_scene_intervals'].values())==p['process_intervals']['over_50ms'],
            'scene/process counters disagree')
    warm = markers(log,WARM)
    boot = markers(log,BOOT)
    if arm=='boot':
        require(len(boot)==1 and boot[0]['paths']==[x for x in BOOT_NATIVE if x!=TRIAL]
                and boot[0]['before_scene'] and boot[0]['initial_frames']==0
                and boot[0]['unique_scripts']>0 and boot[0]['main_thread_us']>0,
                'wrong boot scope or lifecycle')
    else:
        require(not boot,'unexpected boot prep')
    cold = [w['scene'] for w in warm if not w['boot_prepared']]
    if arm=='single':require(len(cold)==len(warm),'single arm unexpectedly retained boot paths')
    presses = markers(log,'BATTERY_PROFILE_PRESS ')
    require(p['native_presses']==len(presses),'native count mismatch')
    if renderer=='headless': require(not presses,'headless native receipt')
    else:
        require([x['index'] for x in presses]==list(range(1,len(presses)+1))
                and all(sum((a-b)**2 for a,b in zip(x['point'],x['actual']))<=1.001
                        for x in presses),'native pointer ledger')
        actions = [x['action'] for x in presses]
        if result['slot']:
            require(actions.count('deal')==1,'missing physical offer decision')
            if result['status']=='resolved':
                require(actions.count('natural_continue')==(2 if mode=='choose' else 1),
                        'missing actual Continue')
                if mode=='choose':
                    require('battle_start' in actions and 'battle_continue' in actions and 'reward' in actions,
                            'missing actual canonical battle/reward input')
        else: require(not presses,'physical target without natural offer')
    swaps=markers(log,'BATTERY_PROFILE_SWAP ')
    if require_swaps:
        scenes=[row['path'] for row in markers(log,'CONTROL ') if row['kind']=='scene'][1:]
        require(bool(swaps) and [x['scene'] for x in swaps]==scenes[:len(swaps)]
                and len(scenes)-len(swaps) in (0,1),'completed transition ledger')
        require(all(x['load_wall_us']>0 and x['instantiate_us']>=0 and x['add_child_ready_us']>=0
                    and x['transition_wall_us']>=sum(x[k] for k in
                        ('load_wall_us','instantiate_us','add_child_ready_us')) for x in swaps),
                'invalid completed transition phase timing')
    diagnostics=semantic['engine_diagnostics']
    # Legacy exit leaks are a comparison observation, not acceptance. Runtime
    # errors are never allowed even there.
    lifecycle_only=all('leaked at exit' in x or 'still in use at exit' in x for x in diagnostics)
    clean=not diagnostics
    out={'arm':arm,'renderer':renderer,'case':name,'semantic':semantic,'profile':p,'host':host,
         'boot':boot,'transition_count':len(warm),'not_boot_prepared':cold,'completed_swaps':swaps,
         'clean':clean,'script_budget_pass': bool(warm) and semantic['max_main_thread_us']<=16667,
         'full_process_budget_50ms_pass':p['process_intervals']['over_50ms']==0}
    (root/f'{name}.verified.json').write_text(json.dumps(out,indent=2)+'\n')
    print('BATTERY_PROFILE_VERIFIED',json.dumps({k:v for k,v in out.items() if k not in ['semantic','profile','boot','not_boot_prepared','completed_swaps']}))
    require(clean or (arm=='legacy' and lifecycle_only),'engine diagnostics: '+str(diagnostics[:3]))
    # Report cold paths / actual frame misses without implying a release pass.
    return out


if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('root',type=Path)
    for name in ['renderer','arm','role','seed','policy','mode']:p.add_argument(name)
    a=p.parse_args()
    verify(a.root,a.renderer,a.arm,a.role,a.seed,a.policy,a.mode)
