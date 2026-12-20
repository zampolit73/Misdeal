"""Regression coverage for scope, reservations, evidence and batched reads."""
import os
import subprocess
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

import forge
from performance import capture_required, hud_only, plan
from test_forge import REV, command, fixture

ICON = "assets/ui/table_hud_d/coin.png"
SCENE = "scripts/table/table_scenery.gd"


class PerformanceTests(unittest.TestCase):
    def test_icon_keeps_render(self):
        result = plan([ICON, "docs/forge/board.json", "CHANGELOG.md"])
        self.assertEqual(result["mode"], "FAST")
        self.assertTrue({"native", "visual", "self"} <= set(result["checks"]))

    def test_mixed_changes_never_skip(self):
        for path in (SCENE, "scripts/qa/table_3d_session.gd", "tools/table_3d/body.glb",
                     "scripts/ui/unknown.gd", "assets/ui/table_hud_d/other.tres", "project.godot"):
            self.assertFalse(hud_only([ICON, path]))
            self.assertNotEqual(plan([ICON, path])["mode"], "FAST")

    def test_risk_overrides_size(self):
        self.assertEqual(plan([ICON], ["input"])["mode"], "STANDARD")
        self.assertEqual(plan([SCENE], ["motion"])["mode"], "STANDARD")
        self.assertIn("motion", plan([SCENE], ["motion"])["checks"])
        self.assertEqual(plan(["scripts/core/run_save_service.gd"])["mode"], "FULL")
        for risk in ("release", "rules", "balance", "save", "progression"):
            run = plan([ICON], [risk], ["custom"])
            self.assertEqual(run["mode"], "FULL")
            self.assertIn("custom", run["checks"])
            self.assertIn("campaign", run["checks"])
        self.assertIn("license", plan([ICON], ["release"])["checks"])
        with self.assertRaises(ValueError):
            plan([ICON], ["misspelled"])

    def test_no_unsafe_default(self):
        with patch.dict(os.environ, {"BEFORE": REV, "GITHUB_EVENT_NAME": "workflow_dispatch"}):
            self.assertTrue(capture_required())
        with patch.dict(os.environ, {"BEFORE": REV, "GITHUB_EVENT_NAME": "push"}):
            with patch("performance.subprocess.check_output", return_value=os.fsencode(ICON) + b"\0"):
                self.assertFalse(capture_required())
            with patch("performance.subprocess.check_output", return_value=b""):
                self.assertTrue(capture_required())
            with patch("performance.subprocess.check_output", side_effect=subprocess.CalledProcessError(1, "git")):
                self.assertTrue(capture_required())

    def test_resume_does_not_change_tasks(self):
        b = fixture()
        b["tasks"][1]["stream"] = "table"
        command(b, f"claim HUD --owner hud --revision {REV} --paths ui")
        self.assertEqual(forge.choose(b, stream="table")["id"], "HUD")
        self.assertEqual(forge.dispatch(b, ["UI/coin.png"])["reserved_by"], ["HUD"])
        with self.assertRaises(ValueError):
            forge.choose(b, owner="missing")
        with self.assertRaises(ValueError):
            forge.choose(b, task_id="HUD", stream="combat")
        command(b, f"claim MAGE --owner alt --revision {REV} --paths scenes")
        with self.assertRaises(ValueError):
            forge.choose(b, stream="table")
        self.assertEqual(forge.choose(b, stream="table", owner="hud")["id"], "HUD")

    def test_no_headless_visual_acceptance(self):
        for gate in ("visual", "native", "motion", "hardware"):
            with self.assertRaisesRegex(ValueError, "rendered"):
                forge.proof_path(gate, dict(result="PASS", environment="Godot headless-2D",
                                            evidence="absent.png"))

    def test_proof_type_and_repository(self):
        for evidence in ("note.txt", "../wrong.png", "https://example.org/shot.png"):
            with self.assertRaises(ValueError):
                forge.proof_path("visual", dict(result="PASS", environment="F5", evidence=evidence))
        link = "https://github.com/zampolit73/Misdeal/actions/runs/123/job/456 F5_TABLE_PASS"
        self.assertIsNone(forge.proof_path("visual", dict(result="PASS", environment="F5", evidence=link)))

    def test_local_missing_proof_cannot_be_accepted(self):
        b = fixture()
        b["tasks"][0]["gates"] = ["visual"]
        command(b, f"claim HUD --owner ui --revision {REV} --paths ui")
        command(b, f"submit HUD --owner ui --revision {REV} --stage source --next inspect")
        command(b, f"check HUD --owner ui --revision {REV} --gate visual --result PASS "
                   "--environment F5 --evidence absent.png")
        args = forge.parser().parse_args(["accept", "HUD", "--owner", "ui", "--revision", REV])
        forge.apply(b, args)
        with self.assertRaisesRegex(ValueError, "absent.png"):
            forge.verify_transition(b, args)

    def test_sources_one_git_call(self):
        b = fixture()
        with patch.object(forge, "git", return_value="100644 blob " + REV + " 12\ttest.md\0") as git:
            forge.validate(b, sources="tracked")
            self.assertEqual(git.call_count, 1)
        with patch.object(forge, "git", return_value=""):
            with self.assertRaisesRegex(ValueError, "test.md"):
                forge.validate(b, sources="tracked")

    def test_empty_or_symlink_not_evidence(self):
        with tempfile.TemporaryDirectory() as tmp, patch.object(forge, "ROOT", Path(tmp)):
            shot = Path(tmp) / "shot.png"
            shot.touch()
            with self.assertRaises(ValueError):
                forge.verify_files({"shot.png"})
            shot.write_bytes(b"fixture")
            forge.verify_files({"shot.png"})
            (Path(tmp) / "link.png").symlink_to(shot)
            with self.assertRaises(ValueError):
                forge.verify_files({"link.png"})

    def test_run_revision_and_job(self):
        base = "https://github.com/zampolit73/Misdeal/actions/runs/42"
        check = dict(result="PASS", evidence=base + "/job/9 F5")
        task = dict(revision=REV, checks={"native": check})
        payload = {"runs/42": dict(head_sha=REV, conclusion="failure"),
                   "jobs/9": dict(run_id=42, conclusion="success")}
        forge.verify_runs(task, payload.__getitem__)
        payload["jobs/9"]["run_id"] = 45
        with self.assertRaisesRegex(ValueError, "job"):
            forge.verify_runs(task, payload.__getitem__)
        check["evidence"] = base
        with self.assertRaisesRegex(ValueError, "failed run"):
            forge.verify_runs(task, payload.__getitem__)
        payload["runs/42"].update(head_sha="b"*40, conclusion="success")
        with self.assertRaisesRegex(ValueError, "revision"):
            forge.verify_runs(task, payload.__getitem__)

    def test_artifact_must_be_live(self):
        check = dict(result="PASS", evidence="https://github.com/zampolit73/Misdeal/actions/runs/1/artifacts/2")
        task = dict(revision=REV, checks={"visual": check})
        payload = {"runs/1": dict(head_sha=REV, conclusion="success"),
                   "artifacts/2": dict(workflow_run={"id": 1}, expired=True, size_in_bytes=40)}
        with self.assertRaisesRegex(ValueError, "expired"):
            forge.verify_runs(task, payload.__getitem__)
        payload["artifacts/2"]["expired"] = False
        forge.verify_runs(task, payload.__getitem__)

    def test_brief_delta_truncation_visible(self):
        with patch.object(forge, "git", side_effect=["b"*40, "", "a\0"*27]):
            delta = forge.brief_changes(REV)
        self.assertEqual((len(delta["changed"]), delta["total"]), (25, 27))
