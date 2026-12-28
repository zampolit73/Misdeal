import json
import os
import unittest
from unittest.mock import patch
import hybrid
import desktop

class HybridTest(unittest.TestCase):
    def setUp(self):
        self.tasks=json.loads((hybrid.HERE.parents[2]/hybrid.BOARD).read_text(encoding='utf8'))
        self.sha='f'*40
        self.key=self.tasks['tasks'][0]['id']

    def test_no_desktop_pinned(self):
        with patch.object(hybrid.Studio,'revision',return_value='unversioned'), patch.object(
                hybrid,'get_json',side_effect=[{'sha':self.sha},self.tasks]) as get:
            app=hybrid.Hybrid()
            result=app.execute('dashboard')
            self.assertEqual(result['mode'],'github')
            self.assertIn('/'+self.sha+'/',get.call_args.args[0])
            self.assertEqual(app.execute('handoff',self.key)['revision'],self.sha)
            with self.assertRaises(ValueError):app.execute('handoff','NOT-A-REAL-ID')
            self.assertEqual(get.call_count,2)

    def test_offline(self):
        with patch.object(hybrid,'get_json',side_effect=TimeoutError):
            self.assertEqual(hybrid.snapshot()['mode'],'local-unverified')
            with self.assertRaises(RuntimeError):hybrid.snapshot('github')

    def test_stale_and_dirty(self):
        for dirty in ('','M board.json'):
            with patch.object(hybrid.Studio,'revision',return_value=self.sha),patch.object(
                    hybrid.Studio,'git',side_effect=[dirty,json.dumps(self.tasks)]),patch.object(
                    hybrid,'get_json',side_effect=[{'sha':self.sha},self.tasks]):
                result=hybrid.snapshot()
                self.assertEqual(result['mode'],'github' if dirty else 'synced')

    def test_ci(self):
        with patch.dict(os.environ,GITHUB_SHA='not-head'):
            with self.assertRaises(ValueError):hybrid.snapshot('ci')
        with patch.dict(os.environ,GITHUB_SHA=hybrid.Studio().revision()):
            data=hybrid.snapshot('ci')
            self.assertEqual(len(data['tasks']),sum(data['counts'].values()))
            self.assertIn(data['revision'],hybrid.summary(data))
            for t in data['tasks']:
                if t['owner'] and t['status'] in ('in_progress','review'):
                    self.assertEqual(t['cycle']['action'],'verify_session')

    def test_no_sync_when_dirty_or_wrong_branch(self):
        for branch,dirty in [(b'main',b'M file'),(b'feature',b'')]:
            with patch.object(desktop.subprocess,'check_output',side_effect=[
                    b'https://github.com/zampolit73/Misdeal.git',branch,dirty]) as cmd:
                with self.assertRaises(SystemExit):desktop.sync()
                self.assertFalse(any('fetch' in c.args[0] for c in cmd.call_args_list))
