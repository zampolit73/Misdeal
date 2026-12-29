import json
from pathlib import Path
import tempfile
import unittest

import session


class Session(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.git = lambda *args: session.git(self.root, *args).strip()
        self.git('init', '-q', '-b', 'main')
        self.git('config', 'user.name', 'Test')
        self.git('config', 'user.email', 'test@example.invalid')
        self.git('config', 'commit.gpgsign', 'false')
        self.git('remote', 'add', 'origin', '.')
        self.board = self.root / session.BOARD
        self.board.parent.mkdir(parents=True)
        self.board.write_text(json.dumps(dict(version=2, focus='T', tasks=[dict(
            id='T', goal='Test', role='qa', next='Review', status='in_progress',
            paths=['ui'], owner='one', source='AGENTS.md', source_revision='a'*40,
            priority=1, needs=[], gates=['visual'], stream='ui')])))
        (self.root/'AGENTS.md').write_text('test')
        self.git('add', '.')
        self.git('commit', '-qm', 'first')
        self.base = self.git('rev-parse', 'HEAD')

    def test_compact(self):
        p = session.packet(self.root, self.base, 'T', 'one', ['ui/menu'], True)
        self.assertEqual(p['refresh'], [])
        self.assertEqual(p['commit_subject'], 'first')
        self.assertEqual(p['tasks'][0]['instructions'], '.agents/skills/dark-forge-qa-engineer/SKILL.md')
        self.assertEqual(p['tasks'][0]['pending'], ['visual'])
        self.assertFalse(p['conflicts'])
        self.assertIn('docs/PROJECT_STATE.md', p['missing'])
        self.assertEqual(p['source_blobs']['AGENTS.md'], self.git('rev-parse','HEAD:AGENTS.md'))

    def test_foreign_and_scope(self):
        for path, owner in [('UI/menu','two'),('audio','one')]:
            self.assertTrue(session.packet(self.root, None, 'T', owner, [path])['conflicts'])
        self.assertTrue(session.packet(self.root, requested=['ui'])['conflicts'])
        self.assertFalse(session.packet(self.root, requested=['ui2'])['conflicts'])

    def test_delta_after_limit_and_dirty(self):
        for i in range(22):
            (self.root/f'item{i}').touch()
        (self.root/'AGENTS.md').write_text('new')
        (self.root/'zz').touch()
        self.git('add','.')
        self.git('commit','-qm','delta')
        (self.root/'local').touch()
        p = session.packet(self.root, self.base, requested=['zz','local'])
        self.assertEqual(p['refresh'], ['AGENTS.md'])
        self.assertEqual(len(p['changed']), 15)
        self.assertEqual(p['changed_count'], 24)
        self.assertEqual(len(p['conflicts']), 2)
        self.board.write_text('{}')
        self.assertTrue(session.packet(self.root, requested=['other'])['conflicts'])

    def test_staged_changes_hidden_by_restored_worktree(self):
        for file in (self.board, self.root/'AGENTS.md'):
            original = file.read_bytes()
            file.write_bytes(original + b'\n')
            self.git('add', file.relative_to(self.root).as_posix())
            file.write_bytes(original)
        p = session.packet(self.root, self.base, requested=['AGENTS.md'])
        self.assertEqual(p['local_count'], 2)
        self.assertIn('AGENTS.md', p['refresh'])
        self.assertIn(['AGENTS.md', 'local_changes'], p['conflicts'])
        self.assertIn([session.BOARD, 'local_board'], p['conflicts'])

    def test_staged_and_unstaged_count_once(self):
        file = self.root/'AGENTS.md'
        file.write_text('first edit')
        self.git('add', 'AGENTS.md')
        file.write_text('second edit')
        p = session.packet(self.root, requested=['other'])
        self.assertEqual(p['local_count'], 1)
        self.assertFalse(p['conflicts'])

    def test_wrong_base_and_task(self):
        for spec in [dict(since='main'),dict(task_id='missing'),dict(requested=['../unsafe'])]:
            with self.assertRaises(ValueError):
                session.packet(self.root, **spec)
        self.git('switch','-qc','side')
        self.git('commit','--allow-empty','-qm','side')
        with self.assertRaises(ValueError):
            session.packet(self.root, check_main=True)


class Frames(unittest.TestCase):
    def test_required_captures(self):
        from visual import verify_set
        verify_set(['menu','table'], ['table','menu'])
        for wrong in ([], ['menu'], ['menu','menu'], ['menu','other']):
            with self.assertRaises(ValueError):
                verify_set(wrong, ['menu','table'])
