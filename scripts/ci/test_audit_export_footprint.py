import json
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
from zipfile import ZipFile

import audit_export_footprint as audit


class AuditExportFootprintTest(unittest.TestCase):
    def setUp(self):
        self.tmp = TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)

    def pack(self, items):
        path = self.root / "fixture.zip"
        with ZipFile(path, "w") as z:
            for name, data in items:
                z.writestr(name, data)
        return path

    def test_remap_attribution(self):
        path = self.pack([
            ("project.binary", "placeholder"),
            ("addons/gut/font.ttf.import", '[remap]\npath="res://.godot/imported/font.fontdata"\n'),
            (".godot/imported/font.fontdata", "font"),
            ("assets/a.webp.remap", '[remap]\npath="res://.godot/exported/texture.res"\n'),
            (".godot/exported/texture.res", "texture"),
            (".godot/uid_cache.bin", "cache"),
        ])
        result = audit.archive_inventory(path)
        self.assertEqual(result["groups"]["addons/gut"]["members"], 2)
        self.assertEqual(result["unmapped_internal"], [".godot/uid_cache.bin"])
        self.assertEqual(result["remap_targets_not_in_pack"], [])
        self.assertTrue(result["zip_crc_verified"])

    def test_remap_target_missing_is_reported(self):
        path = self.pack([("project.binary", "p"), ("a.png.import", 'path="res://missing.ctex"\n')])
        self.assertEqual(audit.archive_inventory(path)["remap_targets_not_in_pack"], [["a.png", "missing.ctex"]])

    def test_reject_missing_project(self):
        with self.assertRaisesRegex(ValueError, "project.binary"):
            audit.archive_inventory(self.pack([("asset.png", "x")]))

    def test_reject_unsafe_path(self):
        with self.assertRaisesRegex(ValueError, "Unexpected ZIP member"):
            audit.archive_inventory(self.pack([("project.binary", "p"), ("../asset.png", "x")]))

    def test_runtime_probe_requires_actual_hash(self):
        p = self.root / "runtime.log"
        probes = {"assets/a.b64": {"raw_member": True, "source_sha256": "actual"}}
        row = {"path": "res://assets/a.b64", "raw": True, "raw_sha256": "actual"}
        p.write_text("PACK_PROBE " + json.dumps(row) + "\n")
        self.assertEqual(audit.compare_runtime_rows(p, probes), [row])
        row["raw_sha256"] = "other"
        p.write_text("PACK_PROBE " + json.dumps(row) + "\n")
        with self.assertRaisesRegex(ValueError, "original bytes"):
            audit.compare_runtime_rows(p, probes)

    def test_runtime_probe_rejects_missing_or_extra_rows(self):
        p = self.root / "runtime.log"
        p.write_text("PACK_PROBE_RESULT 0\n")
        with self.assertRaisesRegex(ValueError, "Incomplete"):
            audit.compare_runtime_rows(p, {"assets/a.b64": {"raw_member": False}})


if __name__ == "__main__":
    unittest.main()
