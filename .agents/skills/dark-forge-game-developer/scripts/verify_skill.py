#!/usr/bin/env python3
"""Static integrity check for this skill package. No network, no third-party libs."""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REQUIRED = (
    'SKILL.md', 'README.md',
    'references/ENGINE_MATRIX.md',
    'references/ARCHITECTURE_AND_CODE.md',
    'references/ROGUELIKE_COMBAT.md',
    'references/CARDS_AND_ECONOMY.md',
    'references/PROCGEN_AND_SAVES.md',
    'references/ASSET_PIPELINE.md',
    'references/QA_CI_RELEASE.md',
    'references/TEAM_HANDOFF.md',
    'references/UI_INTEGRATION.md',
    'templates/FEATURE_SPEC.md',
    'templates/TASK_CONTRACT.md',
    'templates/TECH_DECISION.md',
    'examples/VERTICAL_SLICE.md',
)

def main() -> int:
    errors = []
    for rel in REQUIRED:
        p = ROOT / rel
        if not p.is_file() or not p.read_text(encoding='utf-8').strip():
            errors.append(f'Missing/empty file: {rel}')

    if not (ROOT / 'SKILL.md').is_file():
        print('\n'.join(errors))
        return 1

    skill = (ROOT / 'SKILL.md').read_text(encoding='utf-8')
    if not skill.startswith('---\n') or '\n---\n' not in skill[4:]:
        errors.append('YAML frontmatter delimiter is missing')
    else:
        fm = skill.split('---', 2)[1]
        for field in ('name:', 'description:'):
            if not re.search(r'(?m)^' + re.escape(field), fm):
                errors.append(f'Frontmatter missing {field}')
        if 'name: dark-forge-game-developer' not in fm:
            errors.append('Unexpected skill name')

    for path in set(re.findall(r'`((?:references|templates|examples|scripts)/[^`\s]+)`', skill)):
        if not (ROOT / path).is_file():
            errors.append(f'SKILL.md points to nonexistent file: {path}')
    for p in ROOT.rglob('*.md'):
        if '\ufeff' in p.read_text(encoding='utf-8'):
            errors.append(f'Unexpected BOM inside {p.relative_to(ROOT)}')
    if errors:
        print('FAIL: ' + str(len(errors)) + ' issue(s):')
        for e in errors:
            print(' - ' + e)
        return 1
    print(f'PASS: skill package is structurally complete ({len(REQUIRED)} required files)')
    return 0

if __name__ == '__main__':
    sys.exit(main())
