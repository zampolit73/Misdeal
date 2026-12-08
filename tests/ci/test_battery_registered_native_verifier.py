"""Contract tests for the verifier; synthetic fixtures are NOT native evidence."""
import json
import struct
import sys
import tempfile
import unittest
import zlib
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / 'scripts/ci'))
from verify_battery_loader_candidate import BOOT_NATIVE, BOOT_STAGED, CASES, WARM, BOOT, read_route
from verify_battery_registered_native import BASE, PREFIX, verify


def png(color):
    def chunk(typ, payload):
        return struct.pack('>I', len(payload)) + typ + payload + struct.pack('>I', zlib.crc32(typ + payload))
    raw = (b'\0' + bytes(color) * 1280) * 720
    return b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', 1280, 720, 8, 2, 0, 0, 0)) + chunk(b'IDAT', zlib.compress(raw)) + chunk(b'IEND', b'')


def marker(prefix, data):
    return prefix + json.dumps(data) + '\n'


class CanonicalVerifierTest(unittest.TestCase):
    def fixture(self, root, case, mutate=None):
        checks, slot, resolved, pending, scenes = CASES[case]
        mode = case.split('-')[0]
        boot = dict(before_scene=True, initial_frames=0, paths=BOOT_STAGED, unique_scripts=17,
                    main_thread_us=1000000, static_memory_delta_bytes=42406899)
        log = marker(BOOT, boot)
        for scene in scenes:
            log += marker(WARM, dict(scene=scene, scripts=1, main_thread_us=200,
                                    threaded_wait_us=2000, loaded=True, subthreads=False, boot_prepared=True))
        receipt = dict(checks=checks, slot=slot, resolved=resolved, last_deal_pending=pending,
                       mode=mode, variant=int(case[-1]), failures=0)
        log += marker('BATTERY610_REGISTERED_RESULT ', receipt)
        actions = ['main_continue', 'select_offer']
        if mode == 'win':
            actions += ['battle_start', 'battle_continue', 'main_continue', 'reward_option']
        if mode == 'loss':
            actions += ['battle_start', 'main_continue']
        names = BASE[mode].copy()
        if mode == 'win':
            names[2:2] = ['03_warning', '04_discharge']
        rows = [dict(kind='press', action=a, index=i+1, point=[100,200], actual=[100,200]) for i,a in enumerate(actions)]
        rows += [dict(kind='capture', name=name, renderer='X11', width=1280,height=720) for name in names]
        rows += [dict(kind='summary', presses=len(actions), captures=names.copy(), renderer='X11', hazard={'warnings':int(mode=='win'),'resolves':int(mode=='win')})]
        for i,name in enumerate(names):
            (root/(name+'.png')).write_bytes(png([i, 0, 0]))
        if mutate:
            log, rows = mutate(log, rows)
        log += ''.join(marker(PREFIX, row) for row in rows)
        (root/(case+'.log')).write_text(log)
        (root/(case+'.exit')).write_text('0\n')

    def test_each_case(self):
        for case in CASES:
            with self.subTest(case=case), tempfile.TemporaryDirectory() as d:
                root = Path(d)
                self.fixture(root, case)
                verify(root, case)
                self.assertTrue((root/'canonical_native_results.json').is_file())

    def test_rejects_wrong_pointer_missing_stage_wrong_renderer_and_engine_error(self):
        def pointer(log, rows):
            rows[0]['actual'] = [200,300]
            return log, rows
        def missing(log, rows):
            return log, [r for r in rows if r.get('name') != '01_table']
        def renderer(log, rows):
            rows[-1]['renderer'] = 'headless'
            return log, rows
        def engine(log, rows):
            return log+'WARNING: ObjectDB instances were leaked at exit\n', rows
        for mutation in [pointer, missing, renderer, engine]:
            with self.subTest(mutation=mutation.__name__), tempfile.TemporaryDirectory() as d:
                root = Path(d)
                self.fixture(root, 'win-0', mutation)
                with self.assertRaises(ValueError):
                    verify(root, 'win-0')

    def test_return_to_main_requires_prepared_scope_not_only_fast_timing(self):
        main = 'res://scenes/main/main.tscn'
        self.assertIn(main, BOOT_NATIVE)
        for missing, unprepared in [(True, True), (False, True), (False, False)]:
            with self.subTest(missing=missing, unprepared=unprepared), tempfile.TemporaryDirectory() as d:
                root = Path(d)
                paths = [p for p in BOOT_NATIVE if not missing or p != main]
                log = marker(BOOT, dict(before_scene=True, initial_frames=0, paths=paths,
                                        unique_scripts=27, main_thread_us=1000000, static_memory_delta_bytes=100))
                log += marker(WARM, dict(scene=main, scripts=1, main_thread_us=150,
                                         threaded_wait_us=2000, loaded=True, subthreads=False, boot_prepared=not unprepared))
                (root/'native.log').write_text(log)
                (root/'native.exit').write_text('0')
                if missing or unprepared:
                    with self.assertRaises(ValueError):
                        read_route(root, 'native', True)
                else:
                    _, result = read_route(root, 'native', True)
                    self.assertTrue(result['interactive_warm_budget_pass'])


if __name__ == '__main__':
    unittest.main()
