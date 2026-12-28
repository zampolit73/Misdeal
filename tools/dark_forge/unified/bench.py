"""Run before and after on the same checkout. Compare stdout byte for byte."""
import hashlib, json, statistics, subprocess, sys, time
from pathlib import Path

BASE = Path(__file__).resolve().parents[1]
CASES = {
    'references':'knowledge find DF-000405 --limit 3',
    'interface':'design clarity --role ui',
    'ux':'design learning --role ui',
    'mechanic':'design strategy --role designer',
    'knowledge':'knowledge find типографика --limit 3',
    'prepare':'forge plan --paths scripts/ui/table.gd',
    'recover':'forge next --id TABLE-HUD',
    'qa':'forge validate',
    'small_scope':'forge plan --paths docs/CONCEPT.md'
}

def run(new):
    if new:
        from core import Studio
        studio = Studio()
    report = {}
    for name, command in CASES.items():
        tool, *args = command.split()
        times, outputs = [], set()
        for _ in range(5):
            start = time.perf_counter()
            result = (studio.legacy(tool, args) if new else subprocess.check_output(
                [sys.executable, str(BASE/(tool+'.py')), *args]))
            times.append(round(1000*(time.perf_counter()-start), 3))
            outputs.add(hashlib.sha256(result).hexdigest())
        assert len(outputs)==1
        report[name] = dict(ms=times, median=statistics.median(times), sha256=outputs.pop())
    print(json.dumps(report, indent=2))

if __name__ == '__main__':
    run('--new' in sys.argv)
