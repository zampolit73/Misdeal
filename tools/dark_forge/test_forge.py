"""Queue unit tests plus two offline clients against a temporary origin."""
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

import forge

REV = "a" * 40
OTHER = "b" * 40


def card(key, stream):
    return dict(id=key, role="ui", priority=1, source_revision=REV, stream=stream,
                status="todo", source="test.md", needs=[], gates=["native"], goal="test", next="capture")


def fixture():
    return dict(version=2, focus="HUD", tasks=[card("HUD", "table"), card("MAGE", "act2")])


def command(board, args):
    forge.apply(board, forge.parser().parse_args(args.split()))


class QueueTests(unittest.TestCase):
    def setUp(self):
        self.b = fixture()
        self.a, self.z = self.b["tasks"]

    def claim(self):
        command(self.b, f"claim HUD --owner alice --revision {REV} --paths ui/hud.gd")

    def submit(self):
        self.claim()
        command(self.b, f"submit HUD --owner alice --revision {OTHER} --stage source --next inspect")

    def check(self, status="PASS", rev=OTHER):
        command(self.b, f"check HUD --owner qa --gate native --revision {rev} --result {status} "
                        "--evidence test.md --environment Godot")

    def test_batch_submit_preserves_each_gate_and_rejects_stale_evidence(self):
        self.claim()
        self.a["gates"].append("integration")
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "checks.json"
            args = f"submit HUD --owner alice --stage source --revision {OTHER} --next review --checks {path}"
            proof = {gate: dict(revision=OTHER, result="PASS", by="qa", environment="Godot",
                                evidence="test.md proof") for gate in self.a["gates"]}
            path.write_text(json.dumps(proof))
            command(self.b, args)
            self.assertEqual(self.a["checks"], proof)
            command(self.b, "rework HUD --owner alice --next correction")
            proof["native"]["revision"] = REV
            path.write_text(json.dumps(proof))
            with self.assertRaisesRegex(ValueError, "invalid evidence"):
                command(self.b, args)

    def test_topic_over_focus(self):
        self.assertEqual(forge.choose(self.b)["id"], "HUD")
        self.assertEqual(forge.choose(self.b, "act2")["id"], "MAGE")
        with self.assertRaises(ValueError):
            forge.choose(self.b, "unknown")

    def test_recover_owner(self):
        command(self.b, f"claim MAGE --owner bob --revision {REV} --paths data")
        self.assertEqual(forge.choose(self.b, owner="bob")["id"], "MAGE")

    def test_cycle(self):
        self.a["needs"], self.z["needs"] = ["MAGE"], ["HUD"]
        with self.assertRaisesRegex(ValueError, "cycle"):
            forge.validate(self.b)

    def test_missing_dependency(self):
        self.z["needs"] = ["no"]
        with self.assertRaises(ValueError):
            forge.validate(self.b)

    def test_pending(self):
        self.z["needs"] = ["HUD"]
        with self.assertRaisesRegex(ValueError, "dependency"):
            command(self.b, f"claim MAGE --owner bob --revision {REV} --paths test")

    def test_folder_collision(self):
        self.claim()
        with self.assertRaisesRegex(ValueError, "reserved"):
            command(self.b, f"claim MAGE --owner bob --revision {REV} --paths UI")

    def test_parallel(self):
        self.claim()
        command(self.b, f"claim MAGE --owner bob --revision {REV} --paths ui/hud.gd.uid")
        self.assertEqual(self.z["owner"], "bob")

    def test_traversal(self):
        for path in ("/root", "a/../b", "a//b", "c:\\files", "*"):
            with self.assertRaises(ValueError):
                forge.path_key(path)

    def test_wrong_writer(self):
        self.claim()
        with self.assertRaises(ValueError):
            command(self.b, "release HUD --owner bob --reason test --next later")

    def test_stale_evidence(self):
        self.submit()
        with self.assertRaises(ValueError):
            self.check(rev=REV)

    def test_missing_evidence(self):
        self.submit()
        with self.assertRaisesRegex(ValueError, "incomplete"):
            command(self.b, f"accept HUD --owner alice --revision {OTHER}")

    def test_failed_check(self):
        self.submit()
        self.check("FAIL")
        with self.assertRaisesRegex(ValueError, "incomplete"):
            command(self.b, f"accept HUD --owner alice --revision {OTHER}")

    def test_rework(self):
        self.submit()
        self.check()
        command(self.b, "rework HUD --owner alice --next recapture")
        self.assertNotIn("checks", self.a)
        self.assertEqual(self.a["owner"], "alice")

    def test_complete_unlocks(self):
        self.z["needs"] = ["HUD"]
        self.submit()
        self.check()
        command(self.b, f"accept HUD --owner alice --revision {OTHER}")
        self.assertEqual(forge.choose(self.b)["id"], "MAGE")
        self.assertNotIn("paths", self.a)

    def test_pause(self):
        t = card("RELEASE-Q08", "release")
        t.update(status="blocked", reason="owner", gates=["owner", "license"])
        self.b["tasks"].append(t)
        with self.assertRaisesRegex(ValueError, "approval"):
            command(self.b, "resume RELEASE-Q08 --reason green")

    def test_failed_edit_is_atomic(self):
        with tempfile.TemporaryDirectory() as d:
            f = Path(d) / "board.json"
            original = json.dumps(self.b)
            f.write_text(original)
            with self.assertRaises(ValueError):
                with forge.transaction(f) as b:
                    b["focus"] = "missing"
            self.assertEqual(f.read_text(), original)
            with forge.transaction(f):
                with self.assertRaises(FileExistsError):
                    with forge.transaction(f):
                        self.fail()


def run(cwd, *args, ok=True):
    result = subprocess.run(args, cwd=cwd, text=True, capture_output=True)
    if bool(result.returncode) == ok:
        raise AssertionError((args, result.returncode, result.stdout, result.stderr))
    return result.stdout.strip() if ok else result.stderr.strip()


class IntegrationTests(unittest.TestCase):
    def test_concurrent_clients(self):
        with tempfile.TemporaryDirectory() as d:
            temp = Path(d)
            origin = temp / "origin.git"
            run(temp, "git", "init", "--bare", "-b", "main", str(origin))
            repo = temp / "a"
            run(temp, "git", "clone", str(origin), "a")

            def git(*args):
                return run(repo, "git", *args)

            git("config", "user.email", "test@example.invalid")
            git("config", "user.name", "Fixture")
            board = repo / "docs/forge/board.json"
            board.parent.mkdir(parents=True)
            board.write_text(json.dumps(fixture()))
            (repo / "test.md").write_text("fixture")
            git("add", ".")
            git("commit", "-m", "start")
            git("push", "origin", "main")
            base = git("rev-parse", "HEAD")
            run(temp, "git", "clone", str(origin), "b")
            (repo / "unrelated").write_text("preserve")
            git("add", "unrelated")
            # Exercise the real Git operations, redirected to the test worktree.
            def publish(where, args):
                with patch.object(forge, "ROOT", where), patch.object(forge, "BOARD", where / "docs/forge/board.json"):
                    forge.publish(forge.parser().parse_args(args.split()))

            publish(repo, f"claim HUD --owner alice --revision {base} --paths ui --publish {base}")
            self.assertEqual(git("diff", "--cached", "--name-only"), "unrelated")
            self.assertEqual(git("diff", "--name-only", base, "origin/main"), "docs/forge/board.json")
            with self.assertRaisesRegex(ValueError, "moved"):
                publish(temp / "b", f"claim MAGE --owner bob --revision {base} --paths ui --publish {base}")
            head = git("rev-parse", "origin/main")
            with self.assertRaisesRegex(ValueError, "reserved"):
                publish(temp / "b", f"claim MAGE --owner bob --revision {head} --paths ui/test --publish {head}")
            git("restore", "--staged", "unrelated")
            git("merge", "--ff-only", "origin/main")
            with patch.object(forge, "ROOT", repo), patch.object(forge, "BOARD", board):
                (repo / "ui").mkdir()
                (repo / "ui/test").write_text("candidate")
                git("add", "ui/test")
                git("commit", "-m", "untracked work")
                with self.assertRaisesRegex(ValueError, "checkpoint"):
                    forge.integration(json.loads(board.read_text()), head)
                with forge.transaction(board) as b:
                    command(b, "checkpoint HUD --owner alice --next reviewed")
                git("commit", "-am", "checkpoint")
                forge.integration(b, head)
                result = git("rev-parse", "HEAD")
                git("push", "origin", "main")
                publish(repo, f"submit HUD --owner alice --stage source --next inspect --revision {result} --publish {result}")
                review = git("rev-parse", "origin/main")
                publish(repo, f"check HUD --owner qa --revision {result} --gate native --result PASS "
                              f"--environment Godot --evidence test.md --publish {review}")
                checked = git("rev-parse", "origin/main")
                git("merge", "--ff-only", "origin/main")
                publish(repo, f"accept HUD --owner alice --revision {result} --publish {checked}")
                git("merge", "--ff-only", "origin/main")
                accepted = json.loads(board.read_text())
                forge.integration(accepted, checked)
                (repo / "ui/test").write_text("unreviewed")
                git("commit", "-am", "different input")
                with self.assertRaisesRegex(ValueError, "checkpoint"):
                    forge.integration(accepted, checked)


if __name__ == "__main__":
    unittest.main()
