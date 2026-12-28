"""Regression checks for local book routing, including sparse CI checkouts."""
from contextlib import redirect_stdout
from concurrent.futures import ThreadPoolExecutor
import io
from pathlib import Path
import subprocess
import sys
import unittest
from unittest.mock import patch

import design
import reading
import shared
from unified import core

BOOKS = design.DOC / "BOOKS.md"


class Reading(unittest.TestCase):
    def test_every_route_and_committed_brief(self):
        routes, tips, notes = reading.load(BOOKS, design.KEYS)
        self.assertEqual(len(notes), 436)
        self.assertEqual(len(routes), 14)
        for alias, name in zip(reading.ALIASES, shared.ROLES, strict=True):
            path = f"{shared.SOURCE}/{name}/SKILL.md"
            skill = shared.git("show", "HEAD:" + path).decode()
            self.assertIn("**Misdeal · 7.4**", skill)
            self.assertIn(tips[alias], skill)
            self.assertIn("--role " + alias + "`", skill)
            for index, topic in enumerate(design.KEYS):
                with redirect_stdout(io.StringIO()) as out:
                    reading.select(BOOKS, design.KEYS, name, [topic, topic], False)
                self.assertEqual(len(out.getvalue().splitlines()), 1)
                self.assertIn(notes[routes[alias][index]][2], out.getvalue())

    def test_damage_rejected(self):
        text = BOOKS.read_text(encoding="utf-8")
        for old, bad in [("98–100 Несколько", "98–99 Несколько"),
                         ("121–125 Изоляция", "122–125 Изоляция"),
                         ("90–100 Решение", "90–101 Решение"),
                         ("| NT11 | 284–301", "| NT11 | 283–301"), ("| ME01 | 7–18", "| ME01 | 7–19"), ("| SH01 |", "| SH02 |"),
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

    def test_full_edition_and_errors(self):
        self.assertIn("ME02 · PDF 19–40", self.cli("--role", "ui", "--full").stdout)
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
            self.assertEqual(set(reading.BOUNDS), {c[:2] for c in codes}, role)
        self.assertEqual(self.cli("--role", "designer").stdout,
                         self.cli("--role=designer").stdout)

    def test_each_role_must_retain_each_edition(self):
        text = BOOKS.read_text(encoding="utf-8")
        row = next(s for s in text.splitlines() if s.startswith("| designer |"))
        self.assertIn(" NO04 ", row)
        with patch.object(Path, "read_text", return_value=text.replace(row, row.replace(" NO04 ", " "))):
            with self.assertRaisesRegex(ValueError, "Missing book for designer"):
                reading.load(BOOKS, design.KEYS)

    def test_edition_filter(self):
        self.assertEqual(len(reading.BOUNDS), 30)
        self.assertEqual(len(reading.ADDITIONS), 18)
        self.assertEqual(sum(n for n, _, _ in reading.ADDITIONS.values()), 198)
        routes, _, _ = reading.load(BOOKS, design.KEYS)
        for book in reading.ADDITIONS:
            result = self.cli("--role", "designer,qa", "--book", book)
            self.assertEqual(result.returncode, 0, result.stderr)
            codes = [s.split(" · ")[1] for s in result.stdout.splitlines()]
            expected = {c for r in ("designer", "qa") for c in routes[r] if c.startswith(book)}
            self.assertCountEqual(codes, expected)
            self.assertIn("EPUB §" if book == "CH" else "PDF", result.stdout)
        for args in [[], ["--role", "ui", "--full"], ["story", "--role", "ui"],
                     ["--role", "qa", "--also", "clarity"], ["--role", "ui", "--book", "ZZ"]]:
            result = self.cli("--book", "NT", *args)
            self.assertNotEqual(result.returncode, 0)
            self.assertFalse(result.stdout)

    def test_studio_matches_cli_and_falls_back_on_changed_code(self):
        studio = core.Studio(core.HERE / "misdeal.json")
        for action, query, role in [("ux", "фокус Таро", "ui"), ("design", "combat", "designer"),
                                    ("art", "clarity", "director")]:
            self.assertEqual(studio.execute(action, query), self.cli(query, "--role", role).stdout)
        self.assertEqual(studio.legacy("design", ["--role", "developer"]).decode(),
                         self.cli("--role", "developer").stdout)
        for query in ("???", "экономика сюжет"):
            with self.assertRaises(ValueError):
                studio.execute("design", query)
        self.assertEqual(studio.metrics["processes"], 0)
        with patch.object(core, "STARTUP", ()):
            self.assertEqual(studio.execute("design", "systems"),
                             self.cli("systems", "--role", "designer").stdout)
        self.assertEqual(studio.metrics["processes"], 1)

    def test_cache_checks_inputs_before_and_after(self):
        studio = core.Studio(core.HERE / "misdeal.json")
        current = core.stamps((*core.DESIGN_FILES, BOOKS.parent / "design.json",
                               BOOKS, BOOKS.parent / "SOURCES.md"))
        changed = current[:-2] + (b"edited", current[-1])
        with patch.object(core, "stamps", side_effect=[current, current, changed, current]):
            studio.execute("design", "story")
            with self.assertRaisesRegex(ValueError, "Inputs changed"):
                studio.execute("design", "story")
        self.assertFalse(studio.metrics["hits"])

    def test_independent_outputs(self):
        queries = [("story", "designer"), ("фокус Таро", "ui"), (None, "qa")] * 3
        expected = [design.brief(*args) for args in queries]
        with redirect_stdout(io.StringIO()) as stdout, ThreadPoolExecutor(3) as pool:
            self.assertEqual(list(pool.map(lambda args: design.brief(*args), queries)), expected)
        self.assertFalse(stdout.getvalue())

    def test_default_never_reads_books(self):
        with patch.object(sys, "argv", ["design.py", "systems"]), \
                patch.object(reading, "load", side_effect=AssertionError), redirect_stdout(io.StringIO()):
            design.main()
