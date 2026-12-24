import json
from pathlib import Path
from tempfile import TemporaryDirectory
from unittest import TestCase
from unittest.mock import patch

from lab import stages
from v5 import commands, budgets, variants, review


class Five(TestCase):
    def setUp(self):
        tmp=TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root=Path(tmp.name)

    def test_time(self):
        with patch('time.time_ns',side_effect=[0,10**9,3*10**9]):
            path=self.root/'log'
            commands.tick(path,'github')
            commands.tick(path,'github',True)
            result=commands.tick(path,'finish')
            self.assertEqual(result['retries'],1)
            self.assertEqual(result['stages'],{'github':3})
            with self.assertRaises(ValueError):
                commands.tick(path,'render')

    def test_variants(self):
        for names in ([],['bronze']*2,['library','bronze'],['bad']):
            with self.assertRaises(ValueError):
                variants.build(Path('sample.obj'),names,self.root)
        self.assertGreaterEqual(len(json.loads((variants.HERE/'materials.json').read_text())['presets']),27)

    def test_recover(self):
        a=self.root/'a.obj'
        b=self.root/'b.png'
        a.write_text('input')
        def invoke():
            b.write_text('ok')
            return 'strict=PASS'
        def render(refresh=False):
            return stages.cached(['jolteon','render',a,'--out',b],{},self.root,refresh,invoke)[1]
        self.assertFalse(render())
        b.unlink()
        self.assertTrue(render())
        self.assertEqual(b.read_text(),'ok')
        next(self.root.rglob('data')).write_text('broken')
        self.assertFalse(render())
        self.assertFalse(render(True))
        a.write_text('changed')
        self.assertFalse(render())

    def test_motion(self):
        data={str(hz):dict(frames=12*hz,lowest=1.09,min_pad_distance=.18,
                          max_curl=.79,max_step=4/hz,peak_acceleration=115) for hz in (30,60,120)}
        budgets.check(data)
        for key,value in [('lowest',1.08),('max_step',.25),('frames',0),('peak_acceleration',180)]:
            with self.subTest(key=key),self.assertRaises(ValueError):
                budgets.check({**data,'60':{**data['60'],key:value}})

    def test_drift(self):
        roots=[self.root/'a',self.root/'b']
        for root in roots:
            root.mkdir()
            (root/'source.txt').write_text(root.name)
            (root/'stone_000.jpg').touch()
            (root/'frames.jsonl').write_text(json.dumps(dict(camera=root.name,fov=32,take='stone',frame=0)))
        with self.assertRaisesRegex(ValueError,'Camera drift'):
            review.panel(roots,['stone'],self.root/'out')
        (roots[1]/'stone_000.jpg').unlink()
        with self.assertRaisesRegex(ValueError,'unpaired'):
            review.panel(roots,['stone'],self.root/'out')

    def test_p95(self):
        pair=[dict(takes=dict(table=dict(draws=dict(p95=v)))) for v in (380,425)]
        self.assertEqual(len(review.regressions(pair,['table'])),1)
        self.assertFalse(review.regressions(pair[::-1],['table']))
