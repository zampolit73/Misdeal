#!/usr/bin/env python3
"""Compare exact staged Battery and selected Travel routes from source and an isolated mounted data ZIP."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import subprocess
import tempfile

from verify_battery_loader_candidate import CASES, read_staged_case
from verify_travel_party_assets import CASES as PARTY_CASES, verify as verify_party
from travel_probe_diagnostics import inspect


def require(ok, detail):
    if not ok:
        raise ValueError(detail)


def sha(path):
    digest = hashlib.sha256()
    with path.open('rb') as stream:
        while chunk := stream.read(1024 * 1024):
            digest.update(chunk)
    return digest.hexdigest()


def run(root, pack, dest, mount, godot, path, case, args, warm=False):
    """Packed processes have an empty working directory and no --path to the source."""
    dest.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix='misdeal-battery610-' if warm else 'misdeal-control-624-', dir='/tmp') as home:
        env = dict(os.environ, XDG_DATA_HOME=home, MISDEAL_QA_WARM_SCENE_SCRIPTS='boot' if warm else '')
        mount_args = ['--main-pack', str(pack)] if mount else ['--path', str(root)]
        with tempfile.TemporaryDirectory(prefix='misdeal-pack-cwd-') as empty, (dest / f'{case}.log').open('wb') as log:
            try:
                status = subprocess.run([godot, '--headless', *mount_args, '--fixed-fps', '60',
                    '--script', path, '--', *args], cwd=empty if mount else root,
                    env=env, stdout=log, stderr=subprocess.STDOUT, timeout=180).returncode
            except subprocess.TimeoutExpired:
                status = 124
    (dest / f'{case}.exit').write_text(str(status)+'\n')
    print(f'{dest.parent.name}/{dest.name}/{case}: {status}', flush=True)


def verify_pair(dest):
    stages = {}
    parties = {}
    for arm in ('source', 'packed'):
        base = dest / arm
        stages[arm] = []
        for name in CASES:
            result = read_staged_case(base/'staged', name, True)
            raw = (base/'staged'/f'{name}.log').read_text()
            inspect(raw.splitlines(), 'headless')
            require(result['exit_code']==0 and not result['engine_diagnostics'] and result['interactive_warm_budget_pass'], f'{arm}/{name}: strict staged gate')
            stages[arm].append(result)
        parties[arm] = verify_party(base/'party', 'headless')
    for s, p in zip(stages['source'], stages['packed'], strict=True):
        require(s['receipt']==p['receipt'], f"changed stage {s['name']}")
        require([r['scene'] for r in s['transitions']]==[r['scene'] for r in p['transitions']], f"changed transitions {s['name']}")
    for s, p in zip(parties['source']['cases'], parties['packed']['cases'], strict=True):
        require(all(s[k]==p[k] for k in ('case','party','companion','rear_rows','living_rows','asset_sha256','state_sha256')), f"changed party {s['case']}")
    return {'staged': stages, 'party': parties, 'stage_exact_cases': len(CASES), 'stage_checks_per_arm': sum(v[0] for v in CASES.values()),
        'party_exact_cases': len(PARTY_CASES), 'party_sampled_states': 10*len(PARTY_CASES)}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('pack', type=Path)
    parser.add_argument('dest', type=Path)
    args = parser.parse_args()
    root = Path(__file__).resolve().parents[2]
    pack, dest = args.pack.resolve(), args.dest.resolve()
    require(pack.is_file() and pack.stat().st_size>0 and root not in pack.parents and root not in dest.parents, 'Use an external mounted ZIP and evidence directory')
    godot = os.environ.get('GODOT', 'godot')
    for arm in ('source', 'packed'):
        base = dest / arm
        for name in CASES:
            mode, variant = name.split('-')
            run(root, pack, base/'staged', arm=='packed', godot, 'res://scripts/dev/battery_registered_smoke.gd', name, [mode, variant], warm=True)
        for case in PARTY_CASES:
            run(root, pack, base/'party', arm=='packed', godot, 'res://scripts/dev/travel_party_assets_probe.gd', case, [case, 'candidate'])
    result = verify_pair(dest)
    result['pack_sha256'] = sha(pack)
    result['pack_bytes'] = pack.stat().st_size
    result['scope'] = 'Internal mounted data ZIP, debug headless QA; no executable, rights clearance, or ordinary loader claim.'
    (dest/'battery-packed-results.json').write_text(json.dumps(result, indent=2)+'\n')
    print('BATTERY Packed verified:',result['stage_exact_cases'], 'canonical routes and',result['party_exact_cases'],'party cases in both arms')


if __name__ == '__main__':
    main()
