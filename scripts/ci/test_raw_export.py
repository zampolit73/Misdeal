"""Small isolated regressions; the integration job tests the actual game ZIP."""
import hashlib
import json
from pathlib import Path
import subprocess
import tempfile
import unittest
from zipfile import ZipFile
from audit_raw_export import IMAGES, verify_archive, verify_runtime
from raw_export_manifest import eligible, generate

class RawExportTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)
        self.addCleanup(self.tmp.cleanup)

    def put(self, path, content):
        p = self.root / path
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_bytes(content)

    def test_manifest_tracks_dynamic_families_and_templates_only(self):
        subprocess.run(["git", "init", "-q", str(self.root)], check=True)
        paths = [
            "assets/pixel/travel/tiny.png", "assets/pixel/table/portrait_a.webp",
            "assets/audio/act1/stone-step.ogg", "assets/pixel/battle/legacy.bin",
        ]
        for path in paths:
            self.put(path, b"source")
        self.put("assets/source_archive/no.png", b"exclude")
        self.put("assets/audio/act1/ignore.txt", b"exclude")
        self.put("assets/pixel/misc/unrelated.png", b"exclude")
        self.put("scripts/game.gd", b'FileAccess.get_file_as_bytes("res://assets/pixel/table/portrait_%s.webp")\nFileAccess.get_file_as_bytes("res://assets/pixel/battle/legacy.bin")')
        subprocess.run(["git", "-C", str(self.root), "add", "."], check=True)
        subprocess.run(["git", "-C", str(self.root), "-c", "user.name=test", "-c", "user.email=test@example.invalid", "commit", "-qm", "fixture"], check=True)
        self.put("assets/pixel/travel/untracked.png", b"not tracked")
        result = generate(self.root)
        self.assertEqual({r["path"] for r in result["files"]}, set(paths))
        self.assertEqual(result["total_bytes"], len(paths)*6)
        self.assertEqual(result["unresolved_literal_paths"], {})
        self.put(paths[0], b"changed")
        with self.assertRaisesRegex(ValueError, "differs"):
            generate(self.root)

    def test_path_scope(self):
        for p in ("assets/pixel/../bad.png", "assets/source_archive/bad.png", "assets/audio/act1/../bad.ogg",
                  "assets/audio/other/bad.ogg", "assets/audio/act1/bad.txt", "assets/pixel/a//b.png"):
            self.assertFalse(eligible(p), p)

    def record(self, data=b"source"):
        return {"sha256": hashlib.sha256(data).hexdigest(), "bytes": len(data)}

    def test_archive_requires_exact_bytes_and_excludes_addon(self):
        p = self.root / "test.zip"
        path = "assets/pixel/travel/a.png"
        expected = {path: self.record()}
        def pack(data, extra=None):
            with ZipFile(p, "w") as z:
                z.writestr("project.binary", b"fixture")
                z.writestr(path, data)
                if extra:
                    z.writestr(extra, b"leak")
        pack(b"source")
        self.assertTrue(verify_archive(p, expected, {})["zip_crc_verified"])
        pack(b"wrong!")
        with self.assertRaisesRegex(ValueError, "differ"):
            verify_archive(p, expected, {})
        pack(b"source", "addons/misdeal_raw_export_probe/plugin.gd")
        with self.assertRaisesRegex(ValueError, "leaked"):
            verify_archive(p, expected, {})

    def test_runtime_rejects_missing_duplicate_and_audio_failures(self):
        path = "assets/audio/act1/stone-step.ogg"
        expected = {path: self.record()}
        raw = "RAW_FILE " + json.dumps({"path": path, "sha256": expected[path]["sha256"], "ok": True})
        image = ["RAW_IMAGE " + json.dumps({"path": "res://" + p, "decoded": True, "width": 1,
                 "height": 1, "resource": True, "texture": True, "ok": True}) for p in sorted(IMAGES)]
        audio = "RAW_AUDIO " + json.dumps({"path": path, "decoded": True, "seconds": 0.1, "imported": True})
        marker = "RAW_RUNTIME_RESULT 1 1 0"
        log = "\n".join([raw, *image, audio, marker])
        self.assertEqual(len(verify_runtime(log, expected)[1]), 1)
        for bad in (log + "\n" + raw, log.replace(audio, ""), log.replace('"decoded": true', '"decoded": false'),
                    log.replace(marker, "RAW_RUNTIME_RESULT 1 0 1"), log + "\nERROR: missing file"):
            with self.assertRaises(ValueError):
                verify_runtime(bad, expected)

if __name__ == "__main__":
    unittest.main()
