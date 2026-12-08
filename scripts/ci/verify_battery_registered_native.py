#!/usr/bin/env python3
"""Canonical staged Last Battery; actual X11 input, captures and strict outcome."""
import hashlib
import json
import struct
import sys
from pathlib import Path

from verify_battery_loader_candidate import CASES, markers, read_staged_case, require

PREFIX = 'BATTERY_CANONICAL_NATIVE '
BASE = {
    'win': ['01_table', '02_preparation', '05_result', '06_reward', '07_reward_resumed', '08_table_after'],
    'loss': ['01_table', '02_preparation', '05_loss', '06_loss_resumed'],
    'reject': ['01_table', '02_ordinary_prep', '03_hub_after'],
}
OPTIONAL = ['03_warning', '04_discharge']


def verify(root, case):
    require(case in CASES, 'unknown canonical case')
    outcome = case.split('-')[0]
    actual = read_staged_case(root, case, True)
    require(actual['exit_code'] == 0 and not actual['engine_diagnostics'],
            'canonical engine exit is not clean')
    require(actual['interactive_warm_budget_pass'], 'canonical synchronous budget failed')
    rows = markers((root / f'{case}.log').read_text(errors='replace'), PREFIX)
    summary = [row for row in rows if row['kind'] == 'summary']
    press = [row for row in rows if row['kind'] == 'press']
    captures = [row for row in rows if row['kind'] == 'capture']
    require(len(rows) == len(press) + len(captures) + 1 and len(summary) == 1
            and rows[-1] == summary[0] and summary[0]['renderer'] == 'X11',
            'missing native X11 summary or unexpected marker')
    require(summary[0]['presses'] == len(press) and
            [row['index'] for row in press] == list(range(1, len(press)+1)),
            'actual native signal receipt mismatch')
    for row in press:
        require(len(row['point']) == len(row['actual']) == 2 and
                sum((a-b)**2 for a, b in zip(row['point'], row['actual'])) <= 1.0,
                'pointer did not reach button')
    actions = [row['action'] for row in press]
    prefix = ['main_continue', 'select_offer']
    if outcome == 'win':
        expected = prefix + ['battle_start', 'battle_continue', 'main_continue']
        require(actions[:len(expected)] == expected and len(actions) > len(expected)
                and all(action == 'reward_option' for action in actions[len(expected):]),
                'canonical win/reward input sequence mismatch')
    elif outcome == 'loss':
        require(actions == prefix + ['battle_start', 'main_continue'], 'canonical loss/resume input sequence mismatch')
    else:
        require(actions == prefix, 'canonical rejection input sequence mismatch')

    names = [row['name'] for row in captures]
    extras = [name for name in OPTIONAL if name in names]
    hazard = summary[0]["hazard"]
    require(0 <= hazard["resolves"] <= hazard["warnings"], "invalid actual hazard counters")
    if outcome == "win" and hazard["resolves"] > 0:
        require(extras == OPTIONAL, "missing visible first resolved bolt stages")
    if outcome == "reject":
        require(hazard == {"warnings": 0, "resolves": 0}, "rejected card hazard ran")
    expected = BASE[outcome][:2] + (extras if outcome != 'reject' else []) + BASE[outcome][2:]
    require(names == expected and summary[0]['captures'] == names, 'missing/wrong canonical capture stages')
    require({p.stem for p in root.glob('*.png')} == set(names), 'unexpected/missing canonical PNG files')
    frames = []
    for row in captures:
        require(row['renderer'] == 'X11' and (row['width'], row['height']) == (1280,720),
                'capture lacks actual X11 dimensions')
        data = (root / (row['name'] + '.png')).read_bytes()
        require(data[:8] == b'\x89PNG\r\n\x1a\n' and struct.unpack('>II', data[16:24]) == (1280,720),
                'invalid canonical PNG dimensions')
        frames.append({'name': row['name'], 'sha256': hashlib.sha256(data).hexdigest()})
    # A resumed reward/loss can legitimately render the same checkpoint,
    # unlike the independent Table, Preparation, warning/discharge, etc.
    distinct = [f['sha256'] for f in frames if f['name'] not in ('07_reward_resumed', '06_loss_resumed')]
    require(len(set(distinct)) == len(distinct), 'duplicate unrelated canonical stages')
    result = {'case': case, 'renderer': 'X11', 'route': actual, 'presses': actions,
              'frames': frames, 'hazard': hazard, 'warning_captured': '03_warning' in names,
              'discharge_captured': '04_discharge' in names}
    (root / 'canonical_native_results.json').write_text(json.dumps(result, indent=2)+'\n')
    print('BATTERY_CANONICAL_NATIVE_VERIFIED', case, actual['receipt']['checks'], 'checks', len(actions), 'presses', len(frames), 'frames')


if __name__ == '__main__':
    verify(Path(sys.argv[1]), sys.argv[2])
