"""Unit tests for local event-log integrity probe; no game engine is involved."""
import json
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / 'scripts' / 'qa_probe.py'


def event(run_id, seq, kind, **kwargs):
    return dict(run_id=run_id, seq=seq, type=kind, **kwargs)


class ProbeTests(unittest.TestCase):
    def run_probe(self, records, policy=None):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / 'events.jsonl'
            lines = [(x if isinstance(x, str) else json.dumps(x)) for x in records]
            path.write_text('\n'.join(lines) + '\n', encoding='utf-8')
            cmd = [sys.executable, str(SCRIPT), '--events', str(path)]
            if policy is not None:
                p = Path(tmp) / 'policy.json'
                p.write_text(json.dumps(policy), encoding='utf-8')
                cmd += ['--policy', str(p)]
            proc = subprocess.run(cmd, capture_output=True, text=True, check=False)
            self.assertTrue(proc.stdout.strip(), proc.stderr)
            return proc.returncode, json.loads(proc.stdout)

    def good(self):
        return [event('r', 1, 'run_started', seed=0),
                event('r', 2, 'room_entered', room_id='a'),
                event('r', 3, 'run_ended', result='victory', duration_s=10)]

    def test_valid_log(self):
        code, report = self.run_probe(self.good())
        self.assertEqual(code, 0)
        self.assertEqual(report['summary']['victories'], 1)

    def test_interleaved_multiple_runs(self):
        code, report = self.run_probe([event('a', 1, 'run_started', seed=1), event('b', 1, 'run_started', seed=2), event('b', 2, 'run_ended', result='defeat', duration_s=3), event('a', 2, 'run_ended', result='victory', duration_s=7)])
        self.assertEqual(code, 0)
        self.assertEqual(report['summary']['win_rate_decided'], .5)

    def test_nonmonotonic_sequence_invalid(self):
        code, report = self.run_probe(self.good() + [event('r', 2, 'room_entered')])
        self.assertEqual(code, 2)
        self.assertTrue(any('NON_MONOTONIC_SEQ' in x for x in report['errors']))

    def test_missing_terminal_invalid(self):
        code, _ = self.run_probe(self.good()[:-1])
        self.assertEqual(code, 2)

    def test_json_syntax_invalid(self):
        code, _ = self.run_probe(['{invalid json'])
        self.assertEqual(code, 2)

    def test_policy_crash_violation(self):
        records = self.good()
        records.insert(2, event('r', 3, 'crash_detected'))
        records[-1]['seq'] = 4
        code, report = self.run_probe(records, {'max_crashes': 0})
        self.assertEqual(code, 1)
        self.assertTrue(report['policy_failures'])

    def test_rate_small_sample_is_incomplete(self):
        code, report = self.run_probe(self.good(), {'min_runs_for_rate': 20, 'max_win_rate': 0.8})
        self.assertEqual(code, 3)
        self.assertEqual(report['policy_status'], 'INCOMPLETE')
        self.assertTrue(any('INSUFFICIENT_SAMPLE' in x for x in report['warnings']))

    def test_rate_threshold_enforced_when_enough(self):
        code, report = self.run_probe(self.good(), {'min_runs_for_rate': 1, 'max_win_rate': 0.8})
        self.assertEqual(code, 1)
        self.assertTrue(any('ABOVE_MAX_WIN_RATE' in x for x in report['policy_failures']))

    def test_bool_seq_is_invalid(self):
        records = self.good()
        records[0]['seq'] = True
        code, report = self.run_probe(records)
        self.assertEqual(code, 2)
        self.assertTrue(any('INVALID_SEQ' in x for x in report['errors']))

    def test_out_of_order_start_invalid(self):
        records = [event('r', 1, 'room_entered'), event('r', 2, 'run_started', seed=5), event('r', 3, 'run_ended', result='defeat', duration_s=3)]
        code, _ = self.run_probe(records)
        self.assertEqual(code, 2)

    def test_policy_typo_is_invalid(self):
        code, report = self.run_probe(self.good(), {'max_crashses': 0})
        self.assertEqual(code, 2)
        self.assertTrue(any('POLICY_UNKNOWN_KEY' in x for x in report['errors']))

    def test_no_runs_invalid(self):
        code, _ = self.run_probe([])
        self.assertEqual(code, 2)

    def test_infinite_duration_invalid(self):
        records = self.good()
        records[-1]['duration_s'] = float('inf')
        code, _ = self.run_probe(records)
        self.assertEqual(code, 2)

    def test_negative_seed_is_allowed(self):
        records = self.good()
        records[0]['seed'] = -123
        code, _ = self.run_probe(records)
        self.assertEqual(code, 0)

    def test_duplicate_start_invalid(self):
        code, _ = self.run_probe([event('r', 1, 'run_started', seed=5),event('r', 2, 'run_started', seed=5),event('r', 3, 'run_ended', result='defeat', duration_s=2)])
        self.assertEqual(code, 2)


    def test_invalid_result_containers_have_structured_error(self):
        for result in ([], {}, True, None, 42):
            with self.subTest(result=result):
                records = self.good(); records[-1]['result'] = result
                code, report = self.run_probe(records)
                self.assertEqual(code, 2)
                self.assertTrue(any('INVALID_RESULT' in e for e in report['errors']))

    def test_strict_json_rejects_constants_duplicate_keys_and_overflow(self):
        for value in ('NaN', 'Infinity', '-Infinity', '1e999'):
            with self.subTest(value=value):
                records = self.good(); records[-1] = json.dumps(records[-1])[:-1] + ',"extra":' + value + '}'
                code, report = self.run_probe(records)
                self.assertEqual(code, 2)
        records = self.good(); records[0] = '{"run_id":"a","run_id":"b","seq":1,"type":"run_started","seed":0}'
        self.assertEqual(self.run_probe(records)[0], 2)

    def test_invalid_dataset_does_not_evaluate_policy(self):
        code, report = self.run_probe(self.good() + ['{bad'], {'min_runs_for_rate': 1, 'max_win_rate': 0})
        self.assertEqual(code, 2)
        self.assertEqual(report['policy_failures'], [])
        self.assertEqual(report['policy_status'], 'NOT_EVALUATED')
        self.assertTrue(all(c['result'] == 'NOT RUN' for c in report['policy_checks']))

    def test_policy_pass_is_distinct_from_no_policy(self):
        _, absent = self.run_probe(self.good())
        code, passed = self.run_probe(self.good(), {'min_runs_for_rate': 1, 'max_win_rate': 1})
        self.assertEqual(absent['policy_status'], 'NOT_REQUESTED')
        self.assertEqual(code, 0)
        self.assertEqual(passed['status'], 'POLICY_PASSED')
        self.assertEqual(passed['policy_checks'][0]['result'], 'PASS')

    def test_mixed_failed_and_incomplete_checks(self):
        records = self.good(); records[1]['type'] = 'crash_detected'
        code, report = self.run_probe(records, {'max_crashes': 0, 'min_runs_for_rate': 20, 'max_win_rate': .8})
        self.assertEqual(code, 1)
        self.assertEqual(report['policy_status'], 'FAIL')
        self.assertEqual({c['result'] for c in report['policy_checks']}, {'FAIL','NOT RUN'})

    def test_output_cannot_overwrite_inputs_or_hardlinks(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp); events = root / 'events.jsonl'; policy = root / 'policy.json'
            events.write_text('\n'.join(json.dumps(e) for e in self.good()))
            policy.write_text('{"max_crashes":0}')
            for source in (events, policy):
                before = source.read_bytes()
                link = root / ('linked_' + source.name); os.link(source, link)
                for output in (source, link):
                    proc = subprocess.run([sys.executable,str(SCRIPT),'--events',str(events),'--policy',str(policy),'--out',str(output)], capture_output=True, text=True)
                    self.assertEqual(proc.returncode, 2)
                    self.assertEqual(source.read_bytes(), before)

    def test_aborted_only_is_not_a_rate_sample(self):
        records = self.good(); records[-1]['result'] = 'aborted'
        code, report = self.run_probe(records, {'min_runs_for_rate': 1, 'max_win_rate': 1})
        self.assertEqual(code, 3)
        self.assertEqual(report['summary']['decided_runs'], 0)


if __name__ == '__main__':
    unittest.main()
