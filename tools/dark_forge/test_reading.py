"""Regression checks for local book routing, including sparse CI checkouts."""
from contextlib import redirect_stdout
import io
from pathlib import Path
import subprocess
import sys
import unittest
from unittest.mock import patch

import design
import reading
import shared

BOOKS = design.DOC / "BOOKS.md"


class Reading(unittest.TestCase):
    def test_every_route_and_committed_brief(self):
        routes, tips, notes = reading.load(BOOKS, design.KEYS)
        self.assertEqual(len(notes), 240)
        self.assertEqual(len(routes), 14)
        for alias, name in zip(reading.ALIASES, shared.ROLES, strict=True):
            path = f"{shared.SOURCE}/{name}/SKILL.md"
            skill = shared.git("show", "HEAD:" + path).decode()
            self.assertIn(tips[alias], skill)
            self.assertIn("--role " + alias + "`", skill)
            for index, topic in enumerate(design.KEYS):
                with redirect_stdout(io.StringIO()) as out:
                    reading.select(BOOKS, design.KEYS, name, [topic, topic], False)
                self.assertEqual(len(out.getvalue().splitlines()), 1)
                self.assertIn(notes[routes[alias][index]][2], out.getvalue())

    def test_damage_rejected(self):
        text = BOOKS.read_text(encoding="utf-8")
        for old, bad in [("98–100 Несколько", "98–99 Несколько"), ("8–10", "8–13"), ("| SH01 |", "| SH02 |"),
                         ("| designer | BA08", "| designer | BAD"),
                         ("| strategy | systems |", "| systems | strategy |")]:
            with patch.object(Path, "read_text", return_value=text.replace(old, bad)):
                with self.assertRaises(ValueError):
                    reading.load(BOOKS, design.KEYS)

    def cli(self, *args):
        return subprocess.run([sys.executable, design.__file__, *args], capture_output=True,
                              text=True, encoding="utf-8")

    def test_fast_and_regular_paths(self):
        for args in [[], ["--role", "ui"]]:
            a = self.cli("фокус Таро", *args)
            b = self.cli("фокус", "Таро", *args)
            self.assertEqual(a.returncode, 0, a.stderr)
            self.assertEqual(a.stdout, b.stdout)
            self.assertEqual("HO04" in a.stdout, bool(args))
        batch = self.cli("фокус Таро", "--role", "ui", "--also", "сбор Таро")
        self.assertEqual(batch.stdout.count("ui · "), 2)
        self.assertIn("HO11", batch.stdout)

    def test_sample_and_errors(self):
        self.assertIn("ME02 · фрагмент · PDF 11–12", self.cli("--role", "ui", "--full").stdout)
        for args in [["--list"], ["--refs"], ["--also", "story"], ["story", "--also", "???"],
                     ["story", "--role", "unknown"]]:
            result = self.cli("--role", "ui", *args)
            self.assertNotEqual(result.returncode, 0)
            self.assertFalse(result.stdout)

    def test_shared_exercise_once_and_atomic_failure(self):
        result = self.cli("combat", "--role", "designer,qa,designer")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stdout.count("designer,qa · BA10"), 1)
        self.assertEqual(result.stdout.count("Проба —"), 1)
        for roles in ("qa,unknown", "designer,", ",ui"):
            error = self.cli("combat", "--role", roles)
            self.assertNotEqual(error.returncode, 0)
            self.assertFalse(error.stdout)

    def test_new_books_reach_each_role(self):
        routes, _, _ = reading.load(BOOKS, design.KEYS)
        for role, codes in routes.items():
            self.assertTrue({"BA", "AD", "SE", "KR", "WE"} <= {c[:2] for c in codes}, role)
        self.assertEqual(self.cli("--role", "designer").stdout,
                         self.cli("--role=designer").stdout)

    def test_default_never_reads_books(self):
        with patch.object(sys, "argv", ["design.py", "systems"]), \
                patch.object(reading, "load", side_effect=AssertionError), redirect_stdout(io.StringIO()):
            design.main()
