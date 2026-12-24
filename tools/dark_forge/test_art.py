import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
from lab import author


class StudioTests(unittest.TestCase):
    def test_routes(self):
        for suffix, expected in [('obj','preview'),('glb','preview'),('svg','engraving'),('sculta','model')]:
            self.assertEqual(author.route(Path('art.'+suffix)), expected)
        with self.assertRaises(ValueError):
            author.route(Path('rig.glb'), 'signet-lod')
        with self.assertRaises(ValueError):
            author.route(Path('body.blend'))

    def test_experimental_only(self):
        with self.assertRaises(ValueError):
            author.route(Path('cloth.bd'))
        self.assertEqual(author.route(Path('cloth.bd'), experimental=True), 'cloth')

    def test_cache_integrity(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            src, prev, exe = [root/n for n in ('a.obj','b.obj','tool')]
            for p in (src, prev, exe):
                p.write_bytes(b'v1')
            def render(*args):
                for name in ('before.png','after.png'):
                    Path(name).write_bytes(b'\x89PNG\r\n\x1a\n'+b'data')
                return {}
            with patch.object(author.shutil,'which',return_value=str(exe)), patch.object(author,'make',side_effect=render):
                def study(**opts):
                    return author.execute(src,root/'out',before=prev,**opts)
                original = study()
                self.assertFalse(original['cache_hit'])
                self.assertTrue(study()['cache_hit'])
                for p in (src, prev, exe):
                    p.write_bytes(b'v2')
                    self.assertFalse(study()['cache_hit'])
                hit=study()
                self.assertTrue(hit['cache_hit'])
                (Path(hit['checkpoint'])/'after.png').unlink()
                self.assertFalse(study()['cache_hit'])
                self.assertFalse(study(refresh=True)['cache_hit'])
                self.assertTrue((Path(original['checkpoint'])/'after.png').exists())
                self.assertEqual((Path(original['checkpoint'])/'source.obj').read_bytes(), b'v1')
                with patch.object(author,'make',return_value={}):
                    with self.assertRaises(ValueError):
                        study(refresh=True)
                self.assertTrue(study()['cache_hit'])

    def test_no_external_inputs(self):
        with tempfile.TemporaryDirectory() as tmp:
            src=Path(tmp)/'test.obj'
            src.write_text('mtllib external.mtl')
            with patch.object(author.shutil,'which',return_value=str(src)):
                with self.assertRaises(ValueError):
                    author.execute(src,Path(tmp)/'out')
