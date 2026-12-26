"""Run with python3 tools/dark_forge/test_knowledge.py."""
from contextlib import redirect_stdout
import io
import json
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch
import knowledge as k


class Knowledge(unittest.TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.p = Path(tmp.name)
        config = dict(folder="root", catalog="cat", registry="reg",
                      names={"a":"ART_STANDARD","b":"SELECTION","c":"RESEARCH_HISTORY"})
        (self.p/"sources.json").write_text(k.dump(config), encoding="utf8")
        k.configure(self.p)
        self.ids = [f"DF-{i:06d}" for i in range(1,413)]

    def api(self, path, raw=False, **params):
        if path.endswith("/files"):
            return {"files":[dict(name=i,id=i,modifiedTime="v1",
                                  mimeType="application/vnd.google-apps."+("document" if len(i)==1 else "spreadsheet"))
                             for i in ["a","b","c","cat","reg"]]}
        if raw:
            return "Text\n"
        if "/values/" not in path:
            names = ["Каталог"] if path.endswith("/cat") else ["Реестр DF","R2 Trace"]
            return {"sheets":[{"properties":dict(sheetId=i,title=n)} for i,n in enumerate(names)]}
        if "/cat/" in path:
            return {"values":[[]]*4+[["","ID"]]+[["",i] for i in self.ids]}
        return {"values":[["ID"]]+[[i] for i in self.ids]}

    def test_stage_and_damage(self):
        with patch.object(k, "api", self.api):
            k.fetch(self.p)
        out = self.p/"out"
        k.build(self.p, out)
        k.find(out,"DF-000412",3)
        (out/"ART_STANDARD.md").write_text("changed")
        with self.assertRaisesRegex(ValueError,"Checksum"):
            k.check(out)

    def test_batch_uses_one_validated_snapshot(self):
        with patch.object(k, "api", self.api):
            k.fetch(self.p)
        out = self.p/"out"
        k.build(self.p, out)
        with patch.object(k, "check", wraps=k.check) as checked, \
                redirect_stdout(io.StringIO()) as result:
            k.find(out, "DF-000002", 3, ["DF-000412", "DF-000002"])
        self.assertEqual(checked.call_count, 1)
        for key in ["DF-000002", "DF-000412"]:
            self.assertEqual(result.getvalue().count(key), 3)
        with self.assertRaisesRegex(ValueError, "No results"):
            k.find(out, "DF-000002", 1, ["absent-term"])

    def test_batch_revalidates_and_does_not_read_after_check(self):
        with patch.object(k, "api", self.api):
            k.fetch(self.p)
        out = self.p/"out"
        k.build(self.p, out)
        original = k.check

        def change_after_check(*args, **kwargs):
            result = original(*args, **kwargs)
            (out/"tables/catalog-0.jsonl").write_text("unverified", encoding="utf-8")
            return result

        with patch.object(k, "check", change_after_check), redirect_stdout(io.StringIO()) as result:
            k.find(out, "DF-000412", 3)
        self.assertEqual(result.getvalue().count("DF-000412"), 3)
        with self.assertRaisesRegex(ValueError, "Checksum"), redirect_stdout(io.StringIO()) as result:
            k.find(out, "DF-000002", 3, ["DF-000412"])
        self.assertEqual(result.getvalue(), "")

    def test_inconsistent_registry(self):
        with patch.object(k, "api", self.api):
            k.fetch(self.p)
        p = self.p/"reg.json"
        tabs = json.loads(k.read(p))
        tabs[0]["rows"].pop()
        p.write_text(k.dump(tabs), encoding="utf8")
        with self.assertRaisesRegex(ValueError,"DF mismatch"):
            k.build(self.p,self.p/"out")

    def test_sensitive_content(self):
        with patch.object(k, "api", self.api):
            k.fetch(self.p)
        (self.p/"a.md").write_text("https://example.org/?Signature=test")
        with self.assertRaisesRegex(ValueError,"sensitive"):
            k.build(self.p,self.p/"out")


if __name__ == "__main__":
    unittest.main()
