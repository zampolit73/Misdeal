import struct
import tempfile
import unittest
from pathlib import Path

from windows_check import check_pe, diagnostics
from package_audit import index, check_paths, package_files, digest, dev_filter


class ExportTests(unittest.TestCase):
    def test_runtime_table_data(self):
        from package_audit import check_table_data
        files = {"assets/table_3d/runtime/body.glb", "assets/table_3d/runtime/folio_contact.bin",
                 "assets/pixel/table/d416_clean_center/table_clean.webp",
                 "assets/table_3d/keeper_goldwork.svg.import"}
        check_table_data(files)
        for raw in files:
            with self.assertRaisesRegex(ValueError, "Missing 3D table data"):
                check_table_data((files - {raw}) | {raw + ".import"})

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

    def test_exit_diagnostics_block_every_stage(self):
        complete = 'RAW_EXPORT_COMPLETE 982 326881009\n'
        self.assertEqual(diagnostics(complete), [])
        for error in ('SCRIPT ERROR: failed', 'ERROR: File missing', 'ERROR: new warning at exit',
                      'ERROR: 159 resources still in use at exit (run with --verbose for details).',
                      'WARNING: 1 ObjectDB instances were leaked at exit.',
                      'ERROR: Pages in use exist at exit in PagedAllocator: N12VariantPools11BucketSmallE'):
            self.assertEqual(diagnostics(complete + error), [error])
            self.assertEqual(diagnostics(error), [error])

    def test_developer_exclusions(self):
        check_paths(['project.binary', 'assets/play.png'], ['gut.ttf'])
        for item in ['.gutconfig.json', 'docs/qa/unused.png', 'assets/pixel/prompts.txt', 'assets/a/provenance.json', 'tools/config.json', 'THIRD_PARTY_ASSETS.json', 'addons/gut/font.fnt', 'tests/example.gd.remap',
                     '.godot/imported/gut.ttf-1122.fontdata', '.claude/script']:
            with self.assertRaises(ValueError):
                check_paths([item], ['gut.ttf'])

    def test_transitive_dev_dependencies(self):
        import subprocess
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            (root / 'scripts/dev').mkdir(parents=True)
            (root / 'main.gd').write_text('preload("res://scripts/dev/audio.gd")')
            (root / 'scripts/dev/audio.gd').write_text('Probe.new()')
            (root / 'scripts/dev/probe.gd').write_text('class_name Probe')
            (root / 'scripts/dev/unrelated.gd').write_text('pass')
            subprocess.run(['git', 'init', '-q'], cwd=root, check=True)
            subprocess.run(['git', 'add', '.'], cwd=root, check=True)
            self.assertEqual(dev_filter(root), (['scripts/dev/unrelated.gd'],
                             ['scripts/dev/audio.gd', 'scripts/dev/probe.gd']))

    def test_complete_package(self):
        with tempfile.TemporaryDirectory() as folder:
            output = Path(folder)
            for name in ['Misdeal.exe', 'Misdeal.pck', 'credits.txt']:
                (output / name).write_bytes(b'fixture')
            notices = {'credits.txt': digest(output / 'credits.txt')}
            self.assertEqual(set(package_files(output, notices)), {'Misdeal.exe', 'Misdeal.pck'})
            (output / 'nested').mkdir()
            for name in ['nested/plugin.dll', 'extra.zip']:
                (output / name).touch()
                with self.assertRaises(ValueError):
                    package_files(output, notices)
                (output / name).unlink()
            (output / 'credits.txt').write_bytes(b'changed')
            with self.assertRaises(ValueError):
                package_files(output, notices)

    def test_directory_bounds_and_duplicate_entries(self):
        with tempfile.TemporaryDirectory() as folder:
            p = Path(folder) / 'sample.pck'
            header = struct.pack('<4s5I2Q', b'GDPC', 4, 4, 7, 2, 2, 40, 44)
            record = struct.pack('<I4sQQ16sI', 4, b'test', 0, 4, bytes(16), 0)
            p.write_bytes(header + b'1234' + struct.pack('<I', 1) + record)
            self.assertEqual(index(p), {'test'})
            p.write_bytes(header + b'1234' + struct.pack('<I', 2) + record * 2)
            with self.assertRaises(ValueError):
                index(p)
            p.write_bytes(header + b'1234' + struct.pack('<II', 1, 65535))
            with self.assertRaises(ValueError):
                index(p)
