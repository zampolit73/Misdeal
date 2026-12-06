"""Small isolated regressions; the integration job tests the actual game ZIP."""
import hashlib
import json
from pathlib import Path
import subprocess
import struct
import tempfile
import unittest
from zipfile import ZipFile
from audit_raw_export import IMAGES, verify_archive, verify_runtime
from raw_export_manifest import AUTHORING_PREFIX, TRIMMED, eligible, generate
from check_packed_runtime_log import inspect
from audit_raw_duplication import analyze
from compare_trimmed_export import compare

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

    def test_trimmed_manifest_retains_live_webp_and_rejects_new_reference(self):
        subprocess.run(["git", "init", "-q", str(self.root)], check=True)
        source = AUTHORING_PREFIX + "banner_seamstress/option_1.png"
        live = "assets/pixel/events/final_five/banner_seamstress/card.webp"
        self.put(source, b"source")
        self.put(live, b"live")
        self.put("scripts/dev/pack_final_five_assets.gd", ('FileAccess.get_file_as_bytes("res://' + source + '")').encode())
        self.put("scripts/ui/catalog.gd", b'var root = "res://assets/pixel/events/final_five/"')
        def save():
            subprocess.run(["git", "-C", str(self.root), "add", "."], check=True)
            subprocess.run(["git", "-C", str(self.root), "-c", "user.name=test", "-c", "user.email=test@example.invalid", "commit", "-qm", "fixture"], check=True)
        save()
        self.assertEqual({r["path"] for r in generate(self.root)["files"]}, {source, live})
        d = generate(self.root, TRIMMED)
        self.assertEqual({r["path"] for r in d["files"]}, {live})
        self.assertEqual(d["excluded_authoring_prefixes"], [AUTHORING_PREFIX])
        self.put("scripts/ui/catalog.gd", ('FileAccess.get_file_as_bytes("res://' + source + '")').encode())
        save()
        with self.assertRaisesRegex(ValueError, "runtime authoring-source reference"):
            generate(self.root, TRIMMED)

    def test_exact_terminal_diagnostics_not_runtime_error_allowlist(self):
        terminal = "ACT II natural campaign: 126/126 checks; 0 failures"
        error = "ERROR: 1 resources still in use at exit (run with --verbose for details)."
        location = "   at: clear (core/io/resource.cpp:822)"
        warn = "WARNING: 44 ObjectDB instances were leaked at exit (run with `--verbose` for details)."
        warn_location = "   at: cleanup (core/object/object.cpp:2536)"
        valid = "\n".join([terminal,warn,warn_location,error,location])
        self.assertEqual(inspect(valid, "act2")["shutdown_status"], "OPEN")
        self.assertEqual(inspect(valid, "act2")["shutdown_diagnostics"][1]["count"], 1)
        for invalid in [
            "\n".join([error,location,terminal]), terminal+"\n"+error,
            valid+"\nERROR: missing art", terminal+"\n"+error+"\n   at: unrelated",
            terminal+"\n"+terminal, terminal.replace("126/126","125/126"),
            "SCRIPT ERROR: missing script\n"+valid,
        ]:
            with self.assertRaises(ValueError, msg=invalid):
                inspect(invalid, "act2")
        self.assertEqual(inspect("FINAL_FIVE_PACK_RESULT 59 59 0\n"+warn+"\n"+warn_location, "final_five")["shutdown_status"], "OPEN")
        with self.assertRaises(ValueError):
            inspect("FINAL_FIVE_PACK_RESULT 59 59 0\n"+error+"\n"+location, "final_five")

    def test_actual_duplication_counts_shared_targets_once_and_keeps_paths(self):
        path1, path2 = "assets/pixel/travel/a.png", "assets/pixel/travel/b.png"
        target = ".godot/imported/shared.ctex"
        pack = self.root / "dups.zip"
        with ZipFile(pack, "w") as z:
            for path in (path1, path2):
                z.writestr(path, b"same")
                z.writestr(path+".import", f'path="res://{target}"')
            z.writestr(target, b"other")
        manifest = {"source_revision":"fixture","files":[
            {"path":p,"bytes":4,"reasons":[],**self.record(b"same")} for p in (path1,path2)]}
        result = analyze(pack, manifest, {path1:["scenes/live.tscn:1"]})
        self.assertEqual(result["paired_raw_paths"], 2)
        self.assertEqual(result["paired_unique_import_targets"], 1)
        self.assertEqual(result["paired_raw_paths_with_positive_static_import_reference"], 1)
        self.assertEqual(result["exact_duplicate_groups"], 2) # payload and same .import
        self.assertEqual(result["allow_remove"], [])

    def test_paired_package_requires_exact_retained_data_and_uid_class_semantics(self):
        src = AUTHORING_PREFIX+"a.png"
        live = "assets/pixel/events/final_five/story/card.webp"
        target = ".godot/imported/a.ctex"
        retained = ".godot/imported/live.ctex"
        meta = ".godot/global_script_class_cache.cfg"
        uid = ".godot/uid_cache.bin"
        def uid_data(rows):
            return struct.pack("<I",len(rows))+b"".join(struct.pack("<QI",i,len(p))+p for i,p in rows)
        def row(path,data):
            return {"path":path,"reasons":[],**self.record(data)}
        C = {"source_revision":"fixture","files":[row(src,b"source"),row(live,b"live")]}
        D = {"source_revision":"fixture","profile":TRIMMED,"excluded_authoring_prefixes":[AUTHORING_PREFIX],"files":[C["files"][1]]}
        a,b = self.root/"c.zip",self.root/"d.zip"
        old_uid = [(1,("res://"+src).encode()),(2,("res://"+live).encode())]
        def make(path,trimmed,corrupt=False,shared=False):
            with ZipFile(path,"w") as z:
                z.writestr("project.binary",b"project")
                z.writestr(live,b"oops" if corrupt else b"live")
                z.writestr(live+".import",f'path="res://{target if shared else retained}"')
                z.writestr(retained,b"image")
                z.writestr(meta,'list=[{"a": 1}, {"b": 2}]' if trimmed else 'list=[{"b": 2}, {"a": 1}]')
                z.writestr(uid,uid_data(old_uid[1:] if trimmed else old_uid))
                if not trimmed:
                    z.writestr(src,b"source")
                    z.writestr(src+".import",f'path="res://{target}"')
                    z.writestr(target,b"master")
        make(a,False);make(b,True)
        r=compare(a,b,C,D)
        self.assertTrue(r["pass"]);self.assertEqual(r["removed_raw_originals"],1);self.assertEqual(r["uid_bindings_removed"],1)
        make(b,True,corrupt=True)
        with self.assertRaisesRegex(ValueError,"Retained member changed"):
            compare(a,b,C,D)
        make(a,False,shared=True);make(b,True)
        with self.assertRaisesRegex(ValueError,"also serves a retained resource"):
            compare(a,b,C,D)

if __name__ == "__main__":
    unittest.main()
