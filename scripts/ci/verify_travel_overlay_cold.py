#!/usr/bin/env python3
"""Check fresh-process overlay selection, exact cache scope and optional reference parity."""
import argparse
import hashlib
import json
from pathlib import Path
from travel_probe_diagnostics import inspect

FAMILIES = {
    'forge': ['forge'],
    'merchant': ['forge', 'merchant'],
    'road': ['forge', 'road'],
    'camp': ['forge', 'rescue', 'camp'],
    'relic': ['forge', 'rescue', 'relic'],
    'ritual': ['forge', 'rescue', 'relic', 'ritual'],
    'final': ['forge', 'rescue', 'relic', 'final'],
    'rescue': ['forge', 'rescue'],
    'battle': [],
    'legacy': [],
}
PREFIX = 'TRAVEL_COLD622 '


def require(ok, reason):
    if not ok:
        raise ValueError(reason)


def digest(data):
    return hashlib.sha256(data).hexdigest()


def read(root, case, arm, renderer):
    path = root / f'{case}.log'
    raw = path.read_bytes()
    lines = raw.decode(errors='replace').splitlines()
    require((root / f'{case}.exit').read_text().strip() == '0', f'{case} exit')
    allowed = inspect(lines, renderer)
    rows = [json.loads(l[len(PREFIX):]) for l in lines if l.startswith(PREFIX)]
    require(len(rows) == 1, f'{case} one receipt')
    r = rows[0]
    require((r['case'], r['arm'], r['renderer']) == (case, arm, renderer), f'{case} identity')
    require(r['before'] == [] and r['failures'] == [], f'{case} cold success')
    expected = FAMILIES[case]
    expected_path = f'res://scripts/travel/cinematic_v5/{case}_v5.gd' if expected else ''
    require(r['path'] == expected_path, f'{case} actual film')
    if arm == 'candidate':
        require(r['after_packed'] == [] and sorted(r['after_ready']) == sorted(expected), f'{case} cache scope')
    else:
        require(sorted(r['after_packed']) == sorted(k for k, v in FAMILIES.items() if v),
                f'{case} eager reference')
    duration = 6.6 if expected else 4.0
    states = r['states']
    require([s['time'] for s in states] == [min(t, duration) for t in [0, 1.8, 3.22, 5.2, 6.6, 0]],
            f'{case} sampled times')
    require(states[0] == states[-1], f'{case} reseek')
    for state in states:
        require(isinstance(state['caption'], str) and isinstance(state['wizard'], str), f'{case} chrome')
        if expected:
            require(set(state['actors']) == {'knight', 'ranger', 'mage'}, f'{case} actual party')
            for actor in state['actors'].values():
                require(len(actor) == 6 and len(actor[-1]) == 64
                        and all(c in '0123456789abcdef' for c in actor[-1]), f'{case} pixel digest')
    require(all(type(r[k]) is int and r[k] > 0 for k in ['load_us', 'ready_us']), f'{case} timing')
    return r, digest(raw), allowed


def verify(candidate, renderer, reference=None):
    results = []
    for case in FAMILIES:
        row, sha, allowed = read(candidate, case, 'candidate', renderer)
        out = {k: v for k, v in row.items() if k not in ['states', 'failures']}
        out['log_sha256'] = sha
        out['startup_diagnostics'] = allowed
        out['state_sha256'] = digest(json.dumps(row['states'], sort_keys=True).encode())
        if reference:
            control, control_sha, control_allowed = read(reference, case, 'reference', renderer)
            require(row['states'] == control['states'], f'{case} exact state parity')
            out['reference'] = {k: v for k, v in control.items() if k not in ['states', 'failures']}
            out['reference']['log_sha256'] = control_sha
            out['reference']['startup_diagnostics'] = control_allowed
        results.append(out)
    return {'renderer': renderer, 'cases': results, 'exact_cases': len(results),
            'paired_reference': reference is not None}


if __name__ == '__main__':
    p = argparse.ArgumentParser()
    p.add_argument('candidate', type=Path)
    p.add_argument('renderer', choices=['headless', 'X11'])
    p.add_argument('--reference', type=Path)
    args = p.parse_args()
    result = verify(args.candidate, args.renderer, args.reference)
    (args.candidate / 'overlay_cold_results.json').write_text(json.dumps(result, indent=2)+'\n')
    print('TRAVEL_COLD_VERIFIED', result['exact_cases'], 'paired', result['paired_reference'])
