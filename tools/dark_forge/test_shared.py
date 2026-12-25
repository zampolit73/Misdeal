"""Run in the existing DARK FORGE coordination job, including sparse clones."""
import importlib.util
from pathlib import Path
import unittest

spec = importlib.util.spec_from_file_location("misdeal_shared", Path(__file__).with_name("shared.py"))
shared = importlib.util.module_from_spec(spec)
spec.loader.exec_module(shared)


class SharedContextTests(unittest.TestCase):
    def test_committed_skills(self):
        self.assertEqual(len(set(shared.ROLES)), 14)
        self.assertGreaterEqual(shared.tracked(), 14)
        self.assertIn(b"@AGENTS.md", shared.git("show", "HEAD:CLAUDE.md"))
        guide = shared.git("show", "HEAD:docs/forge/SHARED.md").decode()
        for name in shared.ROLES:
            self.assertIn(name, guide)

    def test_invalid_role(self):
        files = {name + "/SKILL.md": b"" for name in shared.ROLES}
        with self.assertRaisesRegex(ValueError, "front matter"):
            shared.validate(files, files.__getitem__)
