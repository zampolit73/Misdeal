"""Offline checks for the same sparse checkout used by DARK FORGE coordination."""
from contextlib import redirect_stdout
import io
import json
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory
import unittest

import design


class Design(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.cards, cls.sources = design.load()

    def test_examples(self):
        queries = [
            "шкала риска на боевых картах", "максимальные HP при найме Мага",
            "смена приказа и первая цель", "читаемость карт и размер текста",
            "видимость замаха босса", "удержание карты перед боем",
            "последствия на Южной дороге", "подготовка к XIII",
            "лишние клики после награды", "реплика Хранителя у колодца",
        ]
        for query, key in zip(queries, design.KEYS, strict=True):
            with self.subTest(query=query):
                self.assertEqual([x["key"] for x in design.choose(self.cards, query)], [key])

    def test_deterministic_selection_and_size(self):
        for index, card in enumerate(self.cards, 1):
            for token in (card["key"], str(index), card["df"]):
                self.assertEqual(design.choose(self.cards, token), [card])
            with redirect_stdout(io.StringIO()) as out:
                design.render(card, self.sources)
            self.assertLess(len(out.getvalue()), 1200)
            self.assertNotIn("https://", out.getvalue())
            with redirect_stdout(io.StringIO()) as out:
                design.render(card, self.sources, True)
            self.assertIn(self.sources[card["refs"][0]][1], out.getvalue())

    def test_no_forced_choice(self):
        for text in ("", "исправить импорт", "целостность файла", "review build"):
            self.assertEqual(design.choose(self.cards, text), [])
        self.assertEqual(len(design.choose(self.cards, "экономика сюжет")), 2)

    def test_paths_exist_and_sources_distinct(self):
        paths = subprocess.check_output(["git", "ls-files"], cwd=design.ROOT, text=True)
        files = set(paths.splitlines())
        self.assertEqual(len(set(c["df"] for c in self.cards)), len(self.cards))
        for card in self.cards:
            self.assertTrue(set(card["paths"]) <= files, card["key"])
        self.assertGreaterEqual(len(self.sources), 91)

    def test_rejects_pending_unknown_or_duplicated_source(self):
        with TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root/"SOURCES.md").write_bytes((design.DOC/"SOURCES.md").read_bytes())
            for code in ("P01", "B99", "B07"):
                cards = json.loads((design.DOC/"design.json").read_text(encoding="utf-8"))
                cards[0]["refs"].append(code)
                (root/"design.json").write_text(json.dumps(cards), encoding="utf-8")
                with self.assertRaises(ValueError):
                    design.load(root)


class RelatedTopics(unittest.TestCase):
    def cli(self, *args):
        import sys
        return subprocess.run([sys.executable, design.__file__, *args],
                              capture_output=True, text=True, encoding="utf-8")

    def test_batch_matches_single_calls(self):
        for flag in ([], ["--full"]):
            batch = self.cli("systems", "--also", "бой", "--also", "найм", *flag)
            self.assertEqual(batch.returncode, 0, batch.stderr)
            expected = "".join(self.cli(q, *flag).stdout for q in ["systems", "combat"])
            self.assertEqual(batch.stdout, expected)

    def test_no_partial_output(self):
        for topic in ["review build", "экономика сюжет", ""]:
            proc = self.cli("strategy", "--also", topic)
            self.assertEqual(proc.returncode, 2)
            self.assertEqual(proc.stdout, "")
            self.assertIn(repr(topic), proc.stderr)

    def test_ref_snapshot_once(self):
        import sys
        from unittest.mock import patch
        import knowledge
        args = ["design.py", "фокус Таро", "--also", "learning", "--also", "сбор Таро", "--refs"]
        with patch.object(sys, "argv", args), patch.object(knowledge, "configure"), \
                patch.object(knowledge, "check") as check, patch.object(knowledge, "search") as search, \
                redirect_stdout(io.StringIO()) as out:
            design.main()
        check.assert_called_once()
        self.assertEqual(len([s for s in out.getvalue().splitlines() if "· DF-" in s]), 3)
        cards, _ = design.load()
        self.assertEqual([x.args[2] for x in search.call_args_list], [cards[3]["df"], cards[8]["df"]])
        self.assertIs(search.call_args_list[0].args[1], search.call_args_list[1].args[1])

    def test_ref_failure_is_visible(self):
        with TemporaryDirectory() as tmp:
            proc = self.cli("learning", "--refs", "--root", tmp)
        self.assertNotEqual(proc.returncode, 0)
        self.assertIn("Missing library", proc.stderr)
        self.assertIn("learning", proc.stdout)

    def test_tarot_specific_and_isolated(self):
        cards, sources = design.load()
        files = set(subprocess.check_output(["git", "ls-files"], cwd=design.ROOT, text=True).splitlines())
        for topic, key in [("фокус Таро", "learning"), ("tarot focus", "learning"),
                           ("сбор Таро", "clarity"), ("переворот Таро", "clarity"),
                           ("tarot return", "clarity")]:
            card, = design.choose(cards, topic)
            self.assertEqual(card["key"], key)
            self.assertIn("Таро", card["question"])
            self.assertTrue(set(card["paths"]) <= files)
            self.assertNotIn("case", design.choose(cards, key)[0])
            with redirect_stdout(io.StringIO()) as out:
                design.render(card, sources)
            self.assertLess(len(out.getvalue()), 1200)

    def test_provenance(self):
        cards, sources = design.load()
        self.assertGreaterEqual(len(sources), 125)
        for c in cards:
            self.assertTrue(set(c["evidence"]) <= set(c["refs"]))
        with TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root/"SOURCES.md").write_bytes((design.DOC/"SOURCES.md").read_bytes())
            for bad in ["P01", "B24", "Z00", "B12", "M07"]:
                c = cards[0]
                c["evidence"][0] = bad
                if bad not in c["refs"]:
                    c["refs"].append(bad)
                (root/"design.json").write_text(json.dumps(cards), encoding="utf-8")
                with self.assertRaises(ValueError):
                    design.load(root)
                cards, _ = design.load()
