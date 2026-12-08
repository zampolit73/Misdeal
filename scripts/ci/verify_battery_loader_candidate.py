#!/usr/bin/env python3
"""Strict 6.11 loader experiment: exact staged outcomes and actual timing receipts."""
import hashlib
import json
import re
import sys
from pathlib import Path

BAD = re.compile(r'^ERROR:|^SCRIPT ERROR:|ObjectDB instances were leaked at exit|resources still in use at exit|Leaked instance:|Resource still in use:', re.M)
WARM = 'SCENE_SCRIPT_WARM '
BOOT = 'SCENE_SCRIPT_BOOT '
WARM_BUDGET_US = 16_667  # synchronous preparation only, not full frame/transition
TABLE = 'res://scenes/table/table.tscn'
BATTERY = 'res://scenes/battle/last_battery/battle.tscn'
REWARD = 'res://scenes/reward/reward.tscn'
ORDINARY = 'res://scenes/battle/battle.tscn'
TRIAL = 'res://scenes/dev/battery_campaign_trial/battle.tscn'
BOOT_STAGED = [TABLE, ORDINARY, BATTERY, REWARD]
BOOT_NATIVE = BOOT_STAGED + [
    'res://scenes/main/main.tscn',
    'res://scenes/intro/intro.tscn', 'res://scenes/class_select/class_select.tscn',
    'res://scenes/event/act_choice.tscn', 'res://scenes/event/whispering_well.tscn',
    'res://scenes/run_end/run_end.tscn', 'res://scenes/battle/cursed_armory/battle.tscn',
    'res://scenes/battle/cursed_kennels/battle.tscn', TRIAL,
]
CASES = {
    'win-0': (23, 6, 6, False, [TABLE, BATTERY, REWARD, REWARD, TABLE]),
    'win-3': (23, 7, 7, False, [TABLE, BATTERY, REWARD, REWARD, TABLE]),
    'loss-1': (21, 6, 5, True, [TABLE, BATTERY, BATTERY]),
    'reject-2': (13, 7, 6, False, [TABLE, ORDINARY]),
}


def require(ok, message):
    if not ok:
        raise ValueError(message)


def markers(log, prefix):
    return [json.loads(line[len(prefix):]) for line in log.splitlines() if line.startswith(prefix)]


def read_route(root, name, boot=False, require_warm=True):
    raw = (root / f'{name}.log').read_bytes()
    log = raw.decode('utf-8', errors='replace')
    exit_code = int((root / f'{name}.exit').read_text())
    warm = markers(log, WARM)
    require(bool(warm) if require_warm else not warm, f'{name}: unexpected warm-single receipt state')
    for row in warm:
        require(row['loaded'] is True and row['subthreads'] is False, f'{name}: wrong loader / missing resource')
        require(row['scripts'] > 0 and row['main_thread_us'] >= 0 and row['threaded_wait_us'] >= 0,
                f'{name}: invalid timing or dependency receipt')
    result = {'name': name, 'exit_code': exit_code, 'log_sha256': hashlib.sha256(raw).hexdigest(),
                 'engine_diagnostics': [line for line in log.splitlines() if BAD.search(line)], 'transitions': warm,
                 'max_main_thread_us': max((row['main_thread_us'] for row in warm), default=None)}
    if boot:
        prep = markers(log, BOOT)
        require(len(prep) == 1 and log.index(BOOT) < log.index(WARM), f'{name}: missing single pre-transition boot')
        prep = prep[0]
        require(prep['before_scene'] is True and prep['initial_frames'] == 0, f'{name}: warmup ran after startup')
        require(prep['paths'] == (BOOT_NATIVE if name == 'native' else BOOT_STAGED), f'{name}: unexpected boot scope')
        require(prep['unique_scripts'] > 0 and prep['main_thread_us'] > 0 and prep['static_memory_delta_bytes'] > 0,
                f'{name}: missing actual startup metrics')
        require(all(row.get('boot_prepared') is True and row['scene'] in prep['paths'] for row in warm), f'{name}: cold transition outside boot scope')
        result['boot'] = prep
        result['warm_budget_us'] = WARM_BUDGET_US
        result['interactive_warm_budget_pass'] = result['max_main_thread_us'] <= WARM_BUDGET_US
    return log, result


def read_staged_case(root, name, boot):
    checks, slot, resolved, pending, scenes = CASES[name]
    log, result = read_route(root, name, boot)
    expected = {'checks': checks, 'failures': 0, 'mode': name.split('-')[0], 'variant': int(name[-1]),
                'slot': slot, 'resolved': resolved, 'last_deal_pending': pending}
    require(markers(log, 'BATTERY610_REGISTERED_RESULT ') == [expected], f'{name}: staged receipt mismatch')
    require([row['scene'] for row in result['transitions']] == scenes, f'{name}: transition coverage differs')
    result['receipt'] = expected
    return result


def verify(root, mode):
    boot = mode.endswith("_boot")
    mode = mode.removesuffix("_boot")
    results = []
    if mode == 'staged':
        for name in CASES:
            results.append(read_staged_case(root, name, boot))
    elif mode == 'native':
        _, result = read_route(root, 'native', boot)
        require({TABLE, TRIAL, REWARD} <= {row['scene'] for row in result['transitions']}, 'native: missing critical transition')
        native = json.loads((root / 'native_results.json').read_text())
        require(native['measured_native_match'] is True and native['checks'] == 55 and native['presses'] == 7,
                'native: incomplete exact reference verification')
        result['native_reference_match'] = True
        results.append(result)
    else:
        raise ValueError('expected staged or native')
    clean = all(result['exit_code'] == 0 and not result['engine_diagnostics'] for result in results)
    budget = all(r.get('interactive_warm_budget_pass', True) for r in results)
    (root / 'loader_metrics.json').write_text(json.dumps({'mode': mode + ('_boot' if boot else ''), 'strict_clean': clean, 'interactive_warm_budget_pass': budget, 'routes': results}, indent=2) + '\n')
    print('BATTERY611_LOADER', mode, 'strict_clean', clean, 'routes', len(results))
    return 0 if clean and budget else 1


if __name__ == '__main__':
    sys.exit(verify(Path(sys.argv[1]), sys.argv[2]))
