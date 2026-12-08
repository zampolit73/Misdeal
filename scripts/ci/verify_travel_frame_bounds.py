#!/usr/bin/env python3
"""Require exact authored frame/pose/camera parity; report CPU seek times separately."""
import hashlib
import json
import statistics
import sys
from pathlib import Path
from travel_probe_diagnostics import inspect

CASES = [
    ('forge', 'curse_forge', 'dead_mans_shield'),
    ('merchant', 'candle_seller', 'knight'),
    ('road', 'lost_purse', 'safe'),
    ('road', 'whispering_well', 'rescue_blood'),
    ('camp', 'ash_rest', 'recruit'),
    ('relic', 'wizard_tithe', 'gold'),
    ('ritual', 'echo_crypt', 'relic_kept'),
    ('final', 'unsent_letters', 'release'),
    ('rescue', 'black_altar', 'rescue_blood'),
]


def require(ok, reason):
    if not ok:
        raise ValueError(reason)


def read(root, arm, renderer):
    file = root / f'{arm}.log'
    raw = file.read_bytes()
    log = raw.decode(errors='replace')
    require((root / f'{arm}.exit').read_text().strip() == '0', f'{arm} exit')
    allowed = inspect(log.splitlines(), renderer)
    rows = [json.loads(line[len('FILM621 '):]) for line in log.splitlines()
            if line.startswith('FILM621 ')]
    require([(r['family'], r['id'], r['action']) for r in rows] == CASES,
            f'{arm} exact case identity/coverage')
    for row in rows:
        require(row['arm'] == arm and row['renderer'] == renderer, 'arm/renderer')
        require(type(row['config_us']) is int and row['config_us'] > 0
                and len(row['seek_397_us']) == 3 and all(type(t) is int and t > 0
                    for t in row['seek_397_us']), 'timing receipt')
        states = row['state']
        require(len(states) == 9 and states[0] == states[-1], 'reseek equality')
        for state in states:
            require(set(state['actors']) == {'knight', 'ranger', 'mage', 'jack'},
                    'four exact actor identities')
            for pose in state['actors'].values():
                require(len(pose) == 8 and len(pose[-1]) == 64
                        and all(c in '0123456789abcdef' for c in pose[-1]), 'frame hash')
    return rows, hashlib.sha256(raw).hexdigest(), allowed


def verify(root, renderer):
    direct, direct_sha, direct_allowed = read(root, 'direct', renderer)
    cached, cached_sha, cached_allowed = read(root, 'cached', renderer)
    cases = []
    for a, b in zip(direct, cached):
        require(a['state'] == b['state'], f"{a['id']} exact motion/frame/state mismatch")
        cases.append({'family': a['family'], 'id': a['id'], 'action': a['action'],
                      'state_sha256': hashlib.sha256(json.dumps(a['state'], sort_keys=True).encode()).hexdigest(),
                      'direct_config_us': a['config_us'], 'cached_config_us': b['config_us'],
                      'direct_seek_397_us': a['seek_397_us'], 'cached_seek_397_us': b['seek_397_us'],
                      'direct_median_us': statistics.median(a['seek_397_us']),
                      'cached_median_us': statistics.median(b['seek_397_us'])})
    result = {'renderer': renderer, 'direct_log_sha256': direct_sha,
              'cached_log_sha256': cached_sha,
              'startup_diagnostics': {'direct': direct_allowed, 'cached': cached_allowed},
              'exact_cases': len(cases),
              'exact_sampled_states': len(cases)*9, 'cases': cases}
    (root / 'frame_bounds_results.json').write_text(json.dumps(result, indent=2)+'\n')
    print('TRAVEL_FRAME_BOUNDS', renderer, len(cases), 'exact films,', len(cases)*9, 'exact sampled states')
    return result


if __name__ == '__main__':
    verify(Path(sys.argv[1]), sys.argv[2])
