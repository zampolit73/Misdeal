"""DARK FORGE • compare Keeper XIII geometry production, Linux, stdlib only."""
import json
import os
from pathlib import Path
import platform
import statistics
import subprocess
import sys
import time
from inspect_mesh import compare


def design():
    # Axis Y through finger. Separate parts are intentional metal/stone/inlay.
    yield "bronze_band", "torus", [10, 1.24, 64, 16], [1, 1, 3], [90, 0, 0], [0, 0, 0], 0
    for i, y in enumerate([-3.05, 3.05]):
        yield f"gold_wire{i}", "torus", [10, .46, 64, 12], [1, 1, 1], [90, 0, 0], [0, y, 0], 0
    for name, radius, h, z, bevel in [
        ("bronze_base", 10.6, 2.65, 10.8, .58), ("gold_step", 10, .72, 12.27, .21),
        ("bronze_recess", 9.55, .47, 12.68, .13), ("gold_edge", 9.08, .45, 12.99, .14),
        ("onyx_table", 8.62, .8, 13.21, .30)
    ]:
        yield name, "cyl", [radius, h, 8], [1, 1.17, 1], [0, 0, 22.5], [0, 0, z], bevel

    def line(name, x, y, w, length, angle=0):
        z = 13.70 if name.startswith("serif") else 13.69 if name == "cross1" else 13.68
        return "gold_" + name, "box", [w, length, .24], [1, 1, 1], [0, 0, angle], [x, y, z], 0

    for i, a in enumerate([-29, 29]):
        yield line(f"cross{i}", -3.95, 0, [.37, .65][i], 5.35, a)
    for i, x in enumerate([-1.09, 1.59, 4.27]):
        yield line(f"stem{i}", x, 0, .55, 4.6)
    for i, x in enumerate([-5.2, -2.7, -1.09, 1.59, 4.27]):
        for j, sign in enumerate([-1, 1]):
            yield line(f"serif{i}_{j}", x, sign*2.27, 1.13 if i < 2 else 1.53, .23)
    for i, y in enumerate([-5.75, 5.75]):
        yield line(f"lozenge{i}", 0, y, 1.15, 1.15, 45)
        for j, x in enumerate([-2.48, 2.48]):
            yield line(f"rule{i}_{j}", x, y, 2.55, .14)


def pipe(parts):
    for name, kind, args, scale, rot, pos, bevel in parts:
        args = list(map(str, args))
        if kind in ("cyl", "torus"):
            args[2] = "segs=" + args[2]
        if kind == "torus":
            args[3] = "rings=" + args[3]
        op = f"{name} = {kind}({', '.join(args)})"
        if bevel:
            op += f" | bevel(top_rim, {bevel}, segs=3)"
        for key, values in [("scale", scale), ("rot", rot), ("move", pos)]:
            op += f" | {key}({', '.join(map(str, values))})"
        yield op


def run(cmd, folder):
    start = time.perf_counter_ns()
    proc = subprocess.Popen(cmd, cwd=folder)
    _, status, usage = os.wait4(proc.pid, 0)
    elapsed = (time.perf_counter_ns() - start) / 1e6
    proc.returncode = os.waitstatus_to_exitcode(status)
    if proc.returncode:
        raise subprocess.CalledProcessError(proc.returncode, cmd)
    return dict(ms=elapsed, cpu_ms=(usage.ru_utime+usage.ru_stime)*1000, rss_mib=usage.ru_maxrss/1024)


def main(folder):
    folder.mkdir(exist_ok=False, parents=True)
    parts = list(design())
    (folder/'ring.json').write_text(json.dumps(parts))
    (folder/'ring.sculta').write_text('\n'.join(pipe(parts))+'\n')
    commands = {
        'sculta': ['sculta', 'eval', '--strict', '--scene', '--out', 'sculta.obj', 'ring.sculta'],
        'blender': ['blender', '-b', '--factory-startup', '--python-exit-code', '1', '-P',
                    str(Path(__file__).with_name('model.py').resolve())]
    }
    report = {'system': platform.platform(), 'cpu': platform.processor(), 'versions': {}, 'runs': []}
    for key, cmd in commands.items():
        report['versions'][key] = subprocess.check_output([key, '--version'], text=True).splitlines()[0]
        run(cmd, folder)  # one discarded warmup per tool
    for i in range(10):
        for key in list(commands)[::(-1)**i]:
            obj = folder / (key+'.obj')
            obj.unlink()
            sample = run(commands[key], folder)
            report['runs'].append(dict(tool=key, iteration=i, size=obj.stat().st_size, **sample))
    for key in commands:
        report[key] = {m: statistics.median(row[m] for row in report['runs'] if row['tool']==key)
                       for m in ('ms', 'cpu_ms', 'rss_mib', 'size')}
        print(key, report[key])
    report['geometry'] = compare(folder, [p[0] for p in parts])
    report['cpu'] = next((s.split(':', 1)[1].strip() for s in Path('/proc/cpuinfo').read_text().splitlines() if s.startswith('model name')), platform.processor())
    (folder/'metrics.json').write_text(json.dumps(report, indent=2)+'\n')
    if report["geometry"]["max_vertex_distance"] > .001:
        raise ValueError("XIII geometry mismatch")


if __name__ == '__main__':
    main(Path(sys.argv[1]).resolve())
