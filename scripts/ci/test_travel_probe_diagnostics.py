import unittest
from travel_probe_diagnostics import inspect, VSYNC

STARTUP = [
    'Godot Engine v4.7.2.stable.official',
    VSYNC,
    '     at: set_use_vsync (platform/linuxbsd/x11/gl_manager_x11.cpp:372)',
    'OpenGL API 4.6 - Compatibility - Using Device: Mesa - llvmpipe',
]
class TravelProbeDiagnosticsTests(unittest.TestCase):
    def test_only_exact_startup_pair(self):
        self.assertEqual(inspect(STARTUP + ['FILM621 receipt'], 'X11'), STARTUP[1:3])
        self.assertEqual(inspect(['Godot Engine v4.7.2', 'receipt'], 'headless'), [])
    def test_headless_rejects_warning(self):
        with self.assertRaises(ValueError): inspect(STARTUP, 'headless')
    def test_rejects_late_or_duplicate_warning(self):
        for lines in [STARTUP + [VSYNC], [STARTUP[0], STARTUP[3], 'receipt', *STARTUP[1:3]]]:
            with self.assertRaises(ValueError): inspect(lines, 'X11')
    def test_rejects_wrong_location_or_renderer(self):
        for index, replacement in [(2,' at: unrelated'), (3,'OpenGL API 4.6 - Hardware')]:
            lines = STARTUP.copy()
            lines[index] = replacement
            with self.assertRaises(ValueError): inspect(lines, 'X11')
    def test_rejects_other_runtime_errors_and_leaks(self):
        for msg in ['SCRIPT ERROR: bad script', 'ERROR: 2 resources still in use', 'WARNING: 1 ObjectDB instances were leaked at exit']:
            with self.assertRaises(ValueError): inspect(STARTUP + ['receipt', msg], 'X11')
