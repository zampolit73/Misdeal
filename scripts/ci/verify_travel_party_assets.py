#!/usr/bin/env python3
"""Verify exact committed-party allocation, authored texture bytes and pose parity."""
import argparse
import hashlib
import json
from pathlib import Path
from travel_probe_diagnostics import inspect

CASES = {
    'camp_knight': (['knight', 'ranger'], False, True),
    'camp_mage': (['mage', 'ranger'], False, True),
    'camp_solo': (['mage'], False, True),
    'rescue_duo': (['knight', 'mage'], False, True),
    'jack_yes': (['ranger'], True, True),
    'jack_no': (['ranger'], False, True),
    'road_duo': (['knight', 'mage'], False, False),
    'relic_solo': (['ranger'], False, False),
}
ALL_REAR = ['knight', 'mage', 'ranger']
ALL_LIVING = ['jack', *ALL_REAR]
PREFIX = 'PARTY623 '


def require(ok, reason):
    if not ok:
        raise ValueError(reason)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def read(root, case, arm, renderer):
    raw = (root / f'{case}.log').read_bytes()
    lines = raw.decode(errors='replace').splitlines()
    require((root / f'{case}.exit').read_text().strip() == '0', f'{case} exit')
    allowed = inspect(lines, renderer)
    rows = [json.loads(l[len(PREFIX):]) for l in lines if l.startswith(PREFIX)]
    require(len(rows) == 1, f'{case} one receipt')
    r = rows[0]
    require((r['case'], r['arm'], r['renderer']) == (case, arm, renderer), f'{case} identity')
    require(r['failures'] == [] and type(r['config_us']) is int and r['config_us'] > 0, f'{case} configure')
    party, companion, living = CASES[case]
    needed = sorted(party + (['jack'] if companion else []))
    require(r['party'] == sorted(party) and r['companion'] is companion, f'{case} party')
    require(r['rear_rows'] == (sorted(party) if arm == 'candidate' else ALL_REAR), f'{case} rear allocations')
    require(r['living_rows'] == ((needed if arm == 'candidate' else ALL_LIVING) if living else []), f'{case} living allocations')
    assets = r['assets']
    counts = {role: 6 for role in party}
    if living:
        counts.update({f'living_{role}': 4 for role in needed})
    require(set(assets) == set(counts), f'{case} texture rows')
    for key, count in counts.items():
        require(len(assets[key]) == count, f'{case} exact cel count')
        for cel in assets[key]:
            require(len(cel) == 4 and all(len(h) == 64 and all(c in '0123456789abcdef' for c in h) for h in cel[:2]), f'{case} visual/logical digests')
    require(len(r['states']) == 10 and r['states'][0] == r['states'][-1], f'{case} exact reseek')
    for state in r['states']:
        require(set(state['actors']) == set(needed), f'{case} exact actors')
    out = {k: v for k, v in r.items() if k not in ('states','assets','failures')}
    out['log_sha256'] = sha(raw)
    out['asset_sha256'] = sha(json.dumps(assets, sort_keys=True).encode())
    out['state_sha256'] = sha(json.dumps(r['states'], sort_keys=True).encode())
    out['startup_diagnostics'] = allowed
    return r, out


def verify(root, renderer, reference=None):
    cases = []
    for case in CASES:
        r, out = read(root, case, 'candidate', renderer)
        if reference:
            q, control = read(reference, case, 'reference', renderer)
            require(r['states'] == q['states'] and r['assets'] == q['assets'], f'{case} exact pixels/poses')
            out['reference'] = control
        cases.append(out)
    result = {'renderer': renderer, 'paired_reference': reference is not None, 'cases': cases,
              'exact_cases': len(cases), 'sampled_states': 10*len(cases)}
    (root/'party_assets_results.json').write_text(json.dumps(result, indent=2)+'\n')
    print('TRAVEL_PARTY_ASSETS', renderer, len(cases), 'cases', 'paired', reference is not None)
    return result


if __name__ == '__main__':
    p = argparse.ArgumentParser()
    p.add_argument('root', type=Path)
    p.add_argument('renderer', choices=['headless','X11'])
    p.add_argument('--reference', type=Path)
    args = p.parse_args()
    verify(args.root, args.renderer, args.reference)
