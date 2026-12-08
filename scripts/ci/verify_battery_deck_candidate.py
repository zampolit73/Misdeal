#!/usr/bin/env python3
"""Two independent model-only deal/old-save runs, never evidence of real combat."""
import hashlib
import json
import sys
from pathlib import Path

from verify_battery_loader_candidate import BAD, markers, require


def verify(root):
    samples = []
    for i in (1, 2):
        log = (root / f'final-{i}.log').read_bytes()
        code = int((root / f'final-{i}.exit').read_text())
        text = log.decode('utf-8', errors='replace')
        require(code == 0 and not BAD.search(text), f'candidate model {i}: engine or exit failure')
        rows = markers(text, 'BATTERY_DECK_PASS ')
        require(len(rows) == 1, f'candidate model {i}: missing unique receipt')
        row = rows[0]
        require(row['mode'] == 'off_deck_candidate_model' and row['base_count'] == 47
                and row['fixture_count'] == 48 and row['old_save_disk_roundtrip'] == [46,47]
                and row['runs'] == 288 and row['checks'] > 12000, 'candidate pool/save/checks mismatch')
        require(0 < row['runs_with_offer'] < row['runs']
                and set(row['appearances_by_role']) == {'knight','ranger','mage'}
                and all(0 < x <= 96 for x in row['appearances_by_role'].values())
                and sum(row['appearances_by_role'].values()) == row['runs_with_offer'],
                'candidate role coverage mismatch')
        require(all(6 <= int(k) <= 12 and v > 0 for k,v in row['first_offer'].items())
                and sum(row['first_offer'].values()) == row['runs_with_offer'],
                'candidate first offer distribution mismatch')
        require(row['chosen'] > 0 and row['rejected'] > 0 and row['held'] > 0
                and row['held'] == row['returned'] and row['returns_at_intervention'] > 0
                and row['chosen'] + row['rejected'] == row['runs_with_offer'],
                'candidate choose/reject/hold coverage mismatch')
        samples.append({'log_sha256':hashlib.sha256(log).hexdigest(), 'receipt':row})
    require(samples[0]['receipt'] == samples[1]['receipt'], 'fresh process seeded model receipts differ')
    result = {'model_only': True, 'exact_fresh_process_match': True, 'samples':samples}
    (root / 'deck_candidate_results.json').write_text(json.dumps(result, indent=2)+'\n')
    print('BATTERY_DECK_MODEL_VERIFIED', json.dumps(samples[0]['receipt'],sort_keys=True))


if __name__ == '__main__':
    verify(Path(sys.argv[1]))
