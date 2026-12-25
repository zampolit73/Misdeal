#!/usr/bin/env python3
"""Validate the DARK FORGE QA skill package structure and relative references."""
from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
# The Skills service normalizes UI metadata/icons after a successful push.
# Hash source instructions and utilities, not those platform-managed files.
MANAGED_PATHS = {'agents/openai.yaml', 'assets/icon.svg'}
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--refresh-manifest', action='store_true',
                    help='Refresh expected hashes after intentional package changes')
args = parser.parse_args()

def inventory():
    return [{'path': str(p.relative_to(ROOT)), 'size_bytes': p.stat().st_size,
             'sha256': hashlib.sha256(p.read_bytes()).hexdigest()}
            for p in sorted(ROOT.rglob('*'))
            if p.is_file() and p.name != 'PACKAGE_MANIFEST.json'
            and str(p.relative_to(ROOT)) not in MANAGED_PATHS
            and '__pycache__' not in p.parts and p.suffix != '.pyc'
            and not any(part.startswith('.') for part in p.relative_to(ROOT).parts)]

if args.refresh_manifest:
    (ROOT / 'PACKAGE_MANIFEST.json').write_text(json.dumps({
        'skill_name': 'dark-forge-qa-engineer', 'version': '2.0.0',
        'description': 'Integrity inventory of the QA skill package; not game test evidence',
        'excluded_managed_paths': sorted(MANAGED_PATHS),
        'included_files': inventory()}, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
REQUIRED = [
    'SKILL.md', 'README.md', 'PROJECT_SETUP.md',
    'references/QA_STRATEGY_AND_GATES.md', 'references/BUG_TRIAGE.md',
    'references/ENGINE_TESTING.md', 'references/ROGUELIKE_PROCGEN.md',
    'references/DECKBUILDER_BALANCE.md', 'references/ANIMATION_UI_ACCESSIBILITY.md',
    'references/PERFORMANCE_COMPATIBILITY.md', 'references/EVIDENCE_AND_TELEMETRY.md',
    'references/TEAM_HANDOFF.md', 'references/RELEASE_CI.md',
    'templates/TEST_PLAN.md', 'templates/TEST_CASE.md', 'templates/BUG_REPORT.md',
    'templates/QA_REPORT.md', 'templates/QA_HANDOFF.md', 'templates/RELEASE_CHECKLIST.md',
    'templates/qa_policy.example.json', 'examples/VERTICAL_SLICE_QA.md',
    'examples/sample_runs.jsonl', 'scripts/qa_probe.py', 'tests/test_qa_probe.py'
]
errors = []
for rel in REQUIRED:
    target = ROOT / rel
    if not target.is_file() or target.stat().st_size == 0:
        errors.append('missing/empty ' + rel)

skill = (ROOT / 'SKILL.md').read_text(encoding='utf-8')
if not skill.startswith('---\n') or not re.search(r'(?m)^name: dark-forge-qa-engineer$', skill):
    errors.append('missing YAML frontmatter/name')
for m in set(re.findall(r'(?:references|templates|examples|scripts|tests)/[A-Za-z0-9_.-]+', skill)):
    if not (ROOT / m).is_file():
        errors.append('broken link ' + m)
try:
    manifest = json.loads((ROOT / 'PACKAGE_MANIFEST.json').read_text(encoding='utf-8'))
    if manifest.get('version') != '2.0.0' or manifest.get('included_files') != inventory():
        errors.append('PACKAGE_MANIFEST.json is stale or package contents changed; review changes before refresh')
except (OSError, ValueError, AttributeError) as exc:
    errors.append('cannot validate PACKAGE_MANIFEST.json: ' + str(exc))
print('PACKAGE ' + ('FAIL' if errors else 'PASS') + f' | required={len(REQUIRED)} actual={sum(p.is_file() for p in ROOT.rglob("*"))}')
for error in errors:
    print(' - ' + error)
sys.exit(1 if errors else 0)
