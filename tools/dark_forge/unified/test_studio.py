import json, os, tempfile, unittest
from pathlib import Path
from unittest.mock import patch
from core import Studio, HERE
import opengame

class Tests(unittest.TestCase):
    def setUp(self):
        self.s=Studio()
    def test_isolation(self):
        with tempfile.TemporaryDirectory() as d:
            path=Path(d)/'profile.json'
            p=dict(root='.',id='demo',sources={'decision':'note'},board='board.json',engine='Other',genre='sim',style='ink')
            path.write_text(json.dumps(p))
            (Path(d)/'board.json').write_text('{"tasks":[]}')
            s=Studio(path)
            self.assertEqual(s.dashboard()['project'],'demo')
            with self.assertRaises(ValueError):s.file('../notes')
            with self.assertRaises(ValueError):s.legacy('forge',['list'])
            for txt in ['old','new']:
                (Path(d)/'note').write_text('rule '+txt)
                self.assertIn(txt,s.search('rule')['matches'][0]['excerpt'])
    def test_queue(self):
        h=self.s.handoff('TYPO-FIT')
        self.assertEqual(h['task'],'TYPO-FIT')
        self.assertIn('acceptance',h)
        for cmd in ['claim','accept','submit','push','shell']:
            with self.assertRaises(ValueError): self.s.execute(cmd)
    def test_safety(self):
        for q in ['--help','x\ny','a'*401]:
            with self.assertRaises(ValueError): self.s.execute('route',q)
        for q in ['sets * * secret','video * * ../','screens hud * fantasy X']:
            with self.assertRaises(ValueError): opengame.options(q)
        self.assertIsNone(opengame.clean({'page':'https://opengame.io.example.com/'})['page'])
        with patch.dict(os.environ,DF_OPENGAME='0'):
            self.assertIn('offline',opengame.search('sets * strategy *'))
        with self.assertRaises(ValueError):self.s.execute('compare','../file.png one.png')
    def test_routing(self):
        import reading
        samples='баланс спрайт код интерфейс релиз анимация тест звук anti-slop очередь стиль лицо город vfx'.split()
        for q,r in zip(samples,reading.ALIASES,strict=True):
            self.assertEqual(self.s.route(q)['role'],r)
        self.assertEqual(self.s.route('build')['role'],'developer')
        self.assertEqual(self.s.execute('quality','code|scripts/core/example.gd')['scope']['plan']['mode'],'FULL')
        self.assertEqual(self.s.route('save')['plan']['mode'],'FULL')
        self.assertEqual(self.s.route('doc',['docs/CONCEPT.md'])['plan']['mode'],'FAST')
        self.assertIn('native',self.s.route('UX')['plan']['checks'])
    def test_cache(self):
        for i in range(2): self.s.execute('ux','clarity')
        self.assertEqual(self.s.metrics['hits'],1)

if __name__=='__main__': unittest.main()
