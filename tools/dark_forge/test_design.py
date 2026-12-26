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
