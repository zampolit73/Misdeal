from pathlib import Path
from tempfile import TemporaryDirectory
from unittest import TestCase,skipUnless
from importlib.util import find_spec
import json

from v5 import metrics,variants


class Studio55(TestCase):
    def setUp(self):
        scope=TemporaryDirectory()
        self.addCleanup(scope.cleanup)
        self.d=Path(scope.name)

    def test_shelf_is_independent(self):
        for src,names in [(None,['shelf','bronze']),(Path('a.obj'),['shelf'])]:
            with self.assertRaises(ValueError):
                variants.build(src,names,self.d)

    def test_overlap(self):
        f=self.d/'jobs'
        clocks=dict(started_at='2026-01-01T00:00:00Z',completed_at='2026-01-01T00:01:00Z')
        job=dict(name='capture',id=1,head_sha='abc',conclusion='success',
                 steps=[dict(name='import',**clocks)],**clocks)
        f.write_text(json.dumps(dict(jobs=[job,job])))
        rows=metrics.analyze([f])['jobs']
        self.assertEqual([r['seconds'] for r in rows],[60,60])
        self.assertEqual(rows[0]['slowest'],'import')

    def test_retries(self):
        f=self.d/'timing'
        f.write_text(json.dumps(dict(total_seconds=8,stages=dict(build=3,check=5),retries=1)))
        job=metrics.analyze([f])['jobs'][0]
        self.assertEqual((job['slowest'],job['retries']),('check',1))

    @skipUnless(find_spec('PIL') and find_spec('numpy'),'image extras')
    def test_masks(self):
        from PIL import Image
        a,b=self.d/'a.png',self.d/'b.png'
        for f,p in ((a,0),(b,1)):
            im=Image.new('RGBA',(5,5))
            im.paste((127,64,40,255),(p,0,p+3,3))
            im.save(f)
        self.assertEqual(metrics.compare(a,a)['warnings'],[])
        self.assertIn('silhouette',metrics.compare(a,b)['warnings'])
        Image.new('RGB',(5,5)).save(b)
        with self.assertRaises(ValueError):
            metrics.compare(a,b)
