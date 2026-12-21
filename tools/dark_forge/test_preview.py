import json
from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest.mock import patch

import preview
from performance import plan, preview_scope

WATCH = "scripts/qa/table_3d_vigil.gd"
BOARD = "docs/forge/board.json"


class PreviewTests(unittest.TestCase):
    def test_known_scopes_keep_final_gates(self):
        for name, path in (("watch", WATCH), ("dealer", "scripts/qa/dealer_body.gd"),
                           ("hall", "scripts/qa/table_3d_scriptorium.gd")):
            result = plan([path, BOARD], ["motion"], ["manual"])
            self.assertEqual(result["preview"], name)
            self.assertTrue({"native", "visual", "motion", "targeted", "self", "manual"} <= set(result["checks"]))
        self.assertNotIn("preview", plan([WATCH], gates=["hardware"]))
        for risk in ("rules", "balance", "release", "input", "performance"):
            self.assertNotIn("preview", plan([WATCH], [risk]))

    def test_mixed_or_empty_diff(self):
        for other in ["scripts/qa/table_3d_session.gd", "project.godot",
                      "scripts/qa/dealer_body.gd", "scripts/qa/table_3d_stage.gd",
                      "scripts/qa/table_3d_vigil.gd.uid", "scripts/core/run_state.gd"]:
            self.assertIsNone(preview_scope([WATCH, other]))
        for paths in ([], [BOARD], ["README.md"]):
            self.assertIsNone(preview_scope(paths))

    def test_whole_tree_and_mode(self):
        with tempfile.TemporaryDirectory() as d:
            def git(*args):
                return subprocess.check_output(["git", "-C", d, *args])
            git("init", "-q")
            git("config", "user.name", "Fixture")
            git("config", "user.email", "fixture@example.invalid")
            src = Path(d, WATCH)
            src.parent.mkdir(parents=True)
            src.write_text("A")
            git("add", ".")
            git("commit", "-qm", "base")
            base = git("rev-parse", "HEAD").decode().strip()
            with patch.object(preview, "git", git):
                with self.assertRaises(ValueError):
                    preview.scope(base)
                src.write_text("B")
                git("commit", "-qam", "sculpt")
                self.assertEqual(preview.scope(base)["suite"], "watch")
                git("update-index", "--chmod=+x", WATCH)
                git("commit", "-qm", "mode")
                with self.assertRaises(ValueError):
                    preview.scope(base)
                git("mv", WATCH, "other.gd")
                git("commit", "-qm", "rename")
                with self.assertRaises(ValueError):
                    preview.scope(base)

    def test_native_failure_and_incomplete_logs(self):
        markers = "LIVE_PREVIEW_PASS watch\nLIVE_CASTLE_PASS\nLIVE_VIGIL_PASS"
        preview.check(markers, "watch", False)
        with self.assertRaises(ValueError):
            preview.check(markers, "watch", True)
        for error in ("SCRIPT ERROR", "ERROR: bad", "LIVE_TABLE_FAIL", "Shader compilation failed"):
            with self.assertRaises(ValueError):
                preview.check(markers+"\nLIVE_WATCH_PASS\n"+error, "watch", True)
        with self.assertRaises(ValueError):
            preview.check("LIVE_PREVIEW_PASS dealer", "dealer", True)

    def test_pairs_must_be_complete(self):
        with tempfile.TemporaryDirectory() as d, patch.object(preview, "ROOT", Path(d)):
            for side in ("before", "after"):
                root = Path(d, side)
                root.mkdir()
                for _, files in preview.takes("watch", True).values():
                    for file in files:
                        (root/file).write_bytes(side.encode())
            meta = dict(base="a"*40, candidate="b"*40, suite="watch")
            preview.report(meta, True)
            page = Path(d, "compare.html").read_text()
            data = json.loads(page.split("const data=")[1].split(", select=")[0])
            self.assertEqual(len(data["Дозорный"][1]), 24)
            self.assertEqual(len(data["Фазы ночи"][1]), 5)
            (root/"watch_0_23.webp").unlink()
            with self.assertRaises(FileNotFoundError):
                preview.report(meta, True)

    def test_wrong_revision_is_never_published(self):
        meta = dict(base="a"*40, candidate="b"*40, suite="watch")
        with patch.object(preview, "git", return_value=b"b"*40):
            with self.assertRaisesRegex(ValueError, "wrong render revision"):
                preview.render(meta, "before")
        with tempfile.TemporaryDirectory() as d, patch.object(preview, "ROOT", Path(d)):
            path = Path(d, "960x540", "before")
            path.mkdir(parents=True)
            (path/"revision").write_text(meta["candidate"])
            with self.assertRaisesRegex(ValueError, "mismatched preview revision"):
                preview.compare(meta)
            self.assertFalse((path.parent/"compare.html").exists())
