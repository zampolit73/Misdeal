import struct
import tempfile
import unittest
from pathlib import Path

from windows_check import check_pe, diagnostics


class ExportTests(unittest.TestCase):
    def test_platform(self):
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / 'sample.exe'
            for arch in (0x8664, 0x14c):
                path.write_bytes(b'MZ' + bytes(58) + struct.pack('<I', 64) + b'PE\0\0' + struct.pack('<H', arch))
                if arch == 0x8664:
                    check_pe(path)
                else:
                    with self.assertRaises(ValueError):
                        check_pe(path)

    def test_only_editor_exit_after_completed_copy(self):
        message = 'ERROR: 159 resources still in use at exit (run with --verbose for details).'
        complete = 'RAW_EXPORT_COMPLETE 982 326881009\n'
        self.assertEqual(diagnostics(complete + message, True), ([], [message]))
        self.assertEqual(diagnostics(message, True), ([message], []))
        self.assertEqual(diagnostics(complete + message, False), ([message], []))
        for error in ('SCRIPT ERROR: failed', 'ERROR: File missing', 'ERROR: new warning at exit'):
            self.assertEqual(diagnostics(complete + error, True), ([error], []))
