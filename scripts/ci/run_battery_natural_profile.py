#!/usr/bin/env python3
"""Run one isolated route and capture Linux child peak RSS and real wall time."""
import argparse
import json
import os
from pathlib import Path
import resource
import subprocess
import tempfile
import time


def main():
    p = argparse.ArgumentParser()
    p.add_argument('dest', type=Path)
    p.add_argument('renderer', choices=['headless', 'X11'])
    p.add_argument('arm', choices=['legacy', 'single', 'boot'])
    p.add_argument('role')
    p.add_argument('seed')
    p.add_argument('policy')
    p.add_argument('mode')
    args = p.parse_args()
    args.dest.mkdir(parents=True, exist_ok=True)
    base = args.dest / f'{args.role}-{args.seed}'
    godot = os.environ.get('GODOT', 'godot')
    flags = ['--headless'] if args.renderer == 'headless' else [
        '--windowed', '--resolution', '1280x720', '--rendering-method',
        'gl_compatibility', '--audio-driver', 'Dummy']
    with tempfile.TemporaryDirectory(prefix='misdeal-control-battery-profile-', dir='/tmp') as home:
        env = dict(os.environ, XDG_DATA_HOME=home, MISDEAL_QA_WARM_SCENE_SCRIPTS={
            'legacy': '', 'single': '1', 'boot': 'boot'}[args.arm])
        start = time.monotonic_ns()
        with base.with_suffix('.log').open('wb') as log:
            try:
                code = subprocess.run([godot, *flags, '--path', '.', '--script',
                    'res://scripts/dev/battery_natural_profile_run.gd', '--fixed-fps',
                    '60', '--', args.role, args.seed, args.policy, 'staged', args.mode],
                    env=env, stdout=log, stderr=subprocess.STDOUT, timeout=900).returncode
            except subprocess.TimeoutExpired:
                code = 124
        elapsed = time.monotonic_ns() - start
        peak = resource.getrusage(resource.RUSAGE_CHILDREN).ru_maxrss
    base.with_suffix('.exit').write_text(str(code)+'\n')
    base.with_suffix('.host.json').write_text(json.dumps({
        'wall_us': elapsed//1000, 'peak_rss_kib': peak, 'exit_code': code,
        'renderer': args.renderer, 'arm': args.arm})+'\n')
    print(args.arm, args.role, args.seed, code, flush=True)


if __name__ == '__main__':
    main()
