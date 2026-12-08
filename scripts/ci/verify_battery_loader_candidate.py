#!/usr/bin/env python3
"""Strict 6.11 loader experiment: exact staged outcomes and actual timing receipts."""
import hashlib
import json
import re
import sys
from pathlib import Path

BAD = re.compile(r'^ERROR:|^SCRIPT ERROR:|ObjectDB instances were leaked at exit|resources still in use at exit|Leaked instance:|Resource still in use:', re.M)
WARM = 'SCENE_SCRIPT_WARM '
TABLE = 'res://scenes/table/table.tscn'
BATTERY = 'res://scenes/battle/last_battery/battle.tscn'
REWARD = 'res://scenes/reward/reward.tscn'
ORDINARY = 'res://scenes/battle/battle.tscn'
TRIAL = 'res://scenes/dev/battery_campaign_trial/battle.tscn'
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


def read_route(root, name):
    raw = (root / f'{name}.log').read_bytes()
    log = raw.decode('utf-8', errors='replace')
    exit_code = int((root / f'{name}.exit').read_text())
    warm = markers(log, WARM)
    require(bool(warm), f'{name}: missing actual warm-single receipt')
    for row in warm:
        require(row['loaded'] is True and row['subthreads'] is False, f'{name}: wrong loader / missing resource')
        require(row['scripts'] > 0 and row['main_thread_us'] >= 0 and row['threaded_wait_us'] >= 0,
                f'{name}: invalid timing or dependency receipt')
    return log, {'name': name, 'exit_code': exit_code, 'log_sha256': hashlib.sha256(raw).hexdigest(),
                 'engine_diagnostics': [line for line in log.splitlines() if BAD.search(line)], 'transitions': warm,
                 'max_main_thread_us': max(row['main_thread_us'] for row in warm)}


def verify(root, mode):
    results = []
    if mode == 'staged':
        for name, (checks, slot, resolved, pending, scenes) in CASES.items():
            log, result = read_route(root, name)
            expected = {'checks': checks, 'failures': 0, 'mode': name.split('-')[0], 'variant': int(name[-1]),
                        'slot': slot, 'resolved': resolved, 'last_deal_pending': pending}
            require(markers(log, 'BATTERY610_REGISTERED_RESULT ') == [expected], f'{name}: staged receipt mismatch')
            require([row['scene'] for row in result['transitions']] == scenes, f'{name}: transition coverage differs')
            result['receipt'] = expected
            results.append(result)
    elif mode == 'native':
        _, result = read_route(root, 'native')
        require({TABLE, TRIAL, REWARD} <= {row['scene'] for row in result['transitions']}, 'native: missing critical transition')
        native = json.loads((root / 'native_results.json').read_text())
        require(native['measured_native_match'] is True and native['checks'] == 55 and native['presses'] == 7,
                'native: incomplete exact reference verification')
        result['native_reference_match'] = True
        results.append(result)
    else:
        raise ValueError('expected staged or native')
    clean = all(result['exit_code'] == 0 and not result['engine_diagnostics'] for result in results)
    (root / 'loader_metrics.json').write_text(json.dumps({'mode': mode, 'strict_clean': clean, 'routes': results}, indent=2) + '\n')
    print('BATTERY611_LOADER', mode, 'strict_clean', clean, 'routes', len(results))
    return 0 if clean else 1


if __name__ == '__main__':
    sys.exit(verify(Path(sys.argv[1]), sys.argv[2]))
