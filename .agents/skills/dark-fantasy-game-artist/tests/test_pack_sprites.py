"""Regression checks for Artist CLI and its legacy atlas contract; no engine."""
import json
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

from PIL import Image

SCRIPT = Path(__file__).resolve().parents[1] / 'scripts/pack_sprites.py'


class ArtistPackingTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        self.frames = self.root / 'frames'; self.frames.mkdir()
        for n in (1,2,10):
            Image.new('RGBA', (8,12), (n,2,3,128)).save(self.frames / f'walk_{n}.PNG')
        self.png = self.root / 'atlas.png'; self.meta = self.root / 'atlas.json'
        self.before = {p.name:p.read_bytes() for p in self.frames.iterdir()}

    def run_pack(self, *extra, output=None, meta=None):
        return subprocess.run([sys.executable, str(SCRIPT), '--input', str(self.frames),
                               '--output', str(output or self.png), '--meta', str(meta or self.meta),
                               '--columns','2','--fps','8','--padding','1',*extra], capture_output=True, text=True)

    def assert_sources_preserved(self):
        self.assertEqual(self.before, {p.name:p.read_bytes() for p in self.frames.iterdir()})

    def test_legacy_schema_geometry_order_and_alpha(self):
        result=self.run_pack('--schema','dark-forge.sprite-atlas.v1'); self.assertEqual(result.returncode,0,result.stderr)
        m=json.loads(self.meta.read_text()); self.assertEqual(m['schema'],'dark-forge.sprite-atlas.v1')
        self.assertEqual(m['canvas_size'],[17,25])
        self.assertEqual([f['source'] for f in m['frames']],['walk_1.PNG','walk_2.PNG','walk_10.PNG'])
        with Image.open(self.png) as atlas:
            self.assertEqual(atlas.getpixel((0,0)),(1,2,3,128))
            self.assertEqual(atlas.getpixel((8,0)),(0,0,0,0))
        self.assert_sources_preserved()

    def test_reject_source_destinations_and_hardlinks(self):
        source=self.frames/'walk_1.PNG'
        linked=self.root/'linked.png'; os.link(source,linked)
        for output,meta in ((source,self.meta),(self.png,source),(linked,self.meta)):
            with self.subTest(output=output,meta=meta):
                result=self.run_pack('--overwrite',output=output,meta=meta)
                self.assertEqual(result.returncode,2,result.stderr); self.assert_sources_preserved()

    def test_reject_invalid_numbers(self):
        for arg,value in (('--fps','nan'),('--fps','inf'),('--columns','0'),('--padding','-1'),('--pivot-y','2')):
            with self.subTest(arg=arg,value=value):
                self.assertEqual(self.run_pack(arg,value).returncode,2)
                self.assertFalse(self.png.exists()); self.assert_sources_preserved()

    def test_reject_bad_output_layout(self):
        for output,meta in ((self.png,self.png),(self.root/'images/a.png',self.root/'metadata/a.json')):
            with self.subTest(output=output,meta=meta):
                self.assertEqual(self.run_pack(output=output,meta=meta).returncode,2)
                self.assertFalse(output.exists()); self.assert_sources_preserved()

    def test_corrupt_input_is_controlled_error(self):
        (self.frames/'walk_99.png').write_text('invalid')
        result=self.run_pack(); self.assertEqual(result.returncode,2)
        self.assertNotIn('Traceback',result.stderr); self.assertFalse(self.png.exists())

    def test_default_profile(self):
        subprocess.run([sys.executable, str(SCRIPT), '--input', str(self.frames),
            '--output', str(self.png), '--meta', str(self.meta)], check=True, capture_output=True)
        m=json.loads(self.meta.read_text())
        self.assertEqual((m['schema'],m['fps'],m['sheet']['padding']),('dark-forge-sprite-atlas-1',12,1))
        self.assert_sources_preserved()

    def test_explicit_canonical_schema(self):
        result=self.run_pack('--schema','dark-forge-sprite-atlas-1')
        self.assertEqual(result.returncode,0,result.stderr)
        m=json.loads(self.meta.read_text()); self.assertEqual(m['sheet']['width'],20)
        self.assertEqual(m['sheet']['height'],28); self.assert_sources_preserved()

    def test_existing_exports_are_not_silently_replaced(self):
        self.assertEqual(self.run_pack().returncode,0)
        old=self.png.read_bytes()
        self.assertEqual(self.run_pack().returncode,2); self.assertEqual(old,self.png.read_bytes())
        self.assertEqual(self.run_pack('--overwrite').returncode,0)
        self.assert_sources_preserved()


if __name__=='__main__':
    unittest.main()
