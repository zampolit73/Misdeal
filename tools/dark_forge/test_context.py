"""Exercise real tree scanning, stale inputs and fail-closed work resumption."""
import json
from pathlib import Path
import subprocess
import tempfile
import unittest

import context


class IndexTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.git("init", "-q")
        for path, data in {
            "project.godot": 'run/main_scene="res://screen.tscn"',
            "screen.tscn": 'path="res://scripts/hud.gd"',
            "scripts/hud.gd": 'class_name HUD\nconst ICON = preload("res://art/icon.png")',
            "art/icon.png": "bytes",
            "tests/unit/test_screen.gd": 'var hud = HUD.new()',
            "scripts/dev/hud_smoke.gd": 'var screen = load("res://screen.tscn")',
            "scripts/other.gd": "var hidden = HUD_OLD.new()",
        }.items():
            file = self.root / path
            file.parent.mkdir(exist_ok=True, parents=True)
            file.write_text(data)
        self.git("add", ".")
        self.git("commit", "-qm", "fixture")
        self.data = context.build(self.root)

    def git(self, *args):
        subprocess.run(["git", "-c", "user.name=Test", "-c", "user.email=test@example.invalid",
                        *args], cwd=self.root, check=True)

    def test_reverse_paths_classes_and_two_hops(self):
        scope = context.lookup(self.data, ["scripts/hud.gd"])
        self.assertEqual(scope["uses"]["paths"], ["art/icon.png"])
        self.assertEqual(scope["used_by"]["paths"], ["screen.tscn", "tests/unit/test_screen.gd"])
        self.assertEqual(scope["test_candidates"]["paths"],
                         ["scripts/dev/hud_smoke.gd", "tests/unit/test_screen.gd"])
        self.assertEqual(context.lookup(self.data, ["art", "absent"])["unmatched"], ["absent"])

    def test_sparse_and_dirty_checkout_still_scans_committed_tree(self):
        (self.root / "screen.tscn").unlink()
        (self.root / "project.godot").write_text("changed")
        self.assertEqual(context.build(self.root), self.data)

    def test_reject_stale_map(self):
        path = self.root / "index.json"
        path.write_text(json.dumps(self.data))
        self.assertEqual(context.load_index(path, self.root), self.data)
        self.git("commit", "--allow-empty", "-qm", "new head")
        with self.assertRaisesRegex(ValueError, "HEAD"):
            context.load_index(path, self.root)

    def test_history_has_no_pass_and_does_not_match_unrelated_files(self):
        task = dict(status="accepted", revision=self.data["revision"], id="fixture", goal="test",
                    checks={"integration": {"evidence": "report.md notes", "result": "PASS"}})
        self.assertEqual(context.history([task], ["other"], self.root), [])
        hits = context.history([task], ["scripts"], self.root)
        self.assertEqual(hits[0]["evidence"], {"integration": "report.md"})
        self.assertNotIn("PASS", str(hits))


class CycleTests(unittest.TestCase):
    def test_dependencies_owner_and_review(self):
        task = dict(status="todo", gates=["native", "visual"])
        self.assertEqual(context.cycle(task, ["A"], None)["action"], "resolve_blocker")
        task.update(status="review", owner="mine", checks={"native": {"result": "PASS"}})
        self.assertEqual(context.cycle(task, [], None)["action"], "verify_session")
        self.assertEqual(context.cycle(task, [], "mine")["pending"], ["visual"])
        for result, action in (("FAIL", "rework"), ("BLOCKED", "resolve_blocker"),
                               ("NOT RUN", "collect_evidence"),
                               ("PASS", "verify_published_review_before_accept")):
            task["checks"]["visual"] = {"result": result}
            self.assertEqual(context.cycle(task, [], "mine")["action"], action)
        self.assertEqual(context.cycle(task, [], "mine", True)["action"], "rework")
