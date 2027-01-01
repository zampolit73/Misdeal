"""Cross-client shelf checks with synthetic private IDs. No Drive credentials."""
import io
import json
from contextlib import redirect_stdout
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

import books
import design
import knowledge
import reading


class Shelf(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = books.library()

    def test_discovery(self):
        routes, notes, ed = self.data
        self.assertEqual((len(routes), len(notes), len(ed)), (14, 436, 30))
        for query, expected in books.FOCUS.items():
            self.assertEqual(books.search(self.data, query), expected.split())
        self.assertEqual(books.search(self.data, "TC05", "ui"), ["TC05"])
        self.assertEqual(books.search(self.data, "CH01")[0], "CH01")
        self.assertIn("RW04", books.search(self.data, "опора", "animator", 8))
        self.assertFalse(books.search(self.data, "zzxyz"))
        with self.assertRaises(ValueError):
            books.search(self.data, "бой", "qa,oops")

    def test_batch_parity_and_one_read(self):
        def emit(codes):
            with redirect_stdout(io.StringIO()) as result:
                reading.select(books.MAP, design.KEYS, "ui,qa", [], False, book=codes)
            return result.getvalue()
        expected = emit("TC") + emit("WP") + emit("UD")
        with patch.object(reading, "load", wraps=reading.load) as load:
            self.assertEqual(emit("TC,WP,TC,UD"), expected)
            self.assertEqual(load.call_count, 1)
        for invalid in ("TC,ZZ", "TC,", ",TC"):
            with self.assertRaises(ValueError):
                emit(invalid)

    def test_catalog_integrity(self):
        folder = "test_private_folder"
        with TemporaryDirectory() as temp:
            root = Path(temp)
            (root/"books").mkdir()
            (root/"sources.json").write_text(json.dumps({"books_folder": folder}))
            entries = {k: dict(name=k+" - Test."+fmt.lower(), id="test_private_id_"+k,
                               size=15, sha256=h) for k, (_, fmt, h) in self.data[2].items()}
            cat = dict(folder=folder, editions=entries)
            path = root/"books/catalog.json"
            path.write_text(json.dumps(cat))
            index = root/"books/INDEX.md"
            index.write_text(books.private_index(self.data, cat), encoding="utf-8")
            with redirect_stdout(io.StringIO()):
                books.check_private(root)
            index.write_text("stale")
            with self.assertRaises(ValueError):
                books.check_private(root)
            for key, value in [("id", entries["SH"]["id"]), ("id", "../bad"),
                               ("sha256", "0"*64), ("size", 0), ("name", "bad")]:
                bad = dict(entries, TC=dict(entries["TC"], **{key: value}))
                path.write_text(json.dumps(dict(cat, editions=bad)))
                with self.assertRaises(ValueError):
                    books.catalog_for(root, self.data[2])

    def test_export_isolation(self):
        folder = dict(id="test_books", mimeType="application/vnd.google-apps.folder",
                      name="DARK FORGE — Books", modifiedTime="time")
        media = dict(folder, id="unexpected", mimeType="application/pdf")
        with patch.object(knowledge, "FOLDER", "root", create=True), \
                patch.object(knowledge, "BOOKS_FOLDER", folder["id"]), \
                patch.object(knowledge, "api", return_value={"files": [folder, media]}) as api:
            self.assertEqual([x["id"] for x in knowledge.inventory()], ["unexpected"])
            self.assertEqual(api.call_count, 1)
            for files in ([], [dict(folder, name="other")], [dict(folder, mimeType="application/pdf")]):
                api.return_value = {"files": files}
                with self.assertRaises(ValueError):
                    knowledge.inventory()
