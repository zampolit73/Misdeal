"""Small isolated regressions; the integration job tests the actual game ZIP."""
import hashlib
import json
from pathlib import Path
import subprocess
import struct
import sys
import tempfile
import unittest
from zipfile import ZipFile
from audit_raw_export import IMAGES, verify_archive, verify_runtime
from raw_export_manifest import AUTHORING_PREFIX, TRIMMED, TRAVEL_TRIMMED, TRAVEL_PREFIXES, profile_exclusions, eligible, generate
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

    def test_travel_trim_scope_and_fail_closed_on_new_source(self):
        subprocess.run(["git", "init", "-q", str(self.root)], check=True)
        src = TRAVEL_PREFIXES[0] + "original_master.png"
        live = "assets/pixel/travel/batch_02/blood_ledger/layers/base_1280.png"
        pilot = "assets/pixel/travel/pilot_01/lost_purse/source/original_master.png"
        batch3 = "assets/pixel/travel/batch_03/stage/master/scene.webp"
        for path in (src,live,pilot,batch3):
            self.put(path,b"fixture")
        def save():
            subprocess.run(["git","-C",str(self.root),"add","."],check=True)
            subprocess.run(["git","-C",str(self.root),"-c","user.name=test","-c","user.email=test@example.invalid","commit","-qm","fixture"],check=True)
        save()
        original = generate(self.root,TRIMMED)
        candidate = generate(self.root,TRAVEL_TRIMMED)
        self.assertEqual(candidate["excluded_authoring_prefixes"],list(profile_exclusions(TRAVEL_TRIMMED)))
        self.assertEqual({r["path"] for r in original["files"]},{src,live,pilot,batch3})
        self.assertEqual({r["path"] for r in candidate["files"]},{live,pilot,batch3})
        self.put("scripts/travel/new.gd",b'const ROOT = "res://assets/pixel/travel/batch_02/"\nvar path = ROOT + "blood_ledger/source/" + "original_master.png"')
        save()
        with self.assertRaisesRegex(ValueError,"Travel authoring-source reference"):
            generate(self.root,TRAVEL_TRIMMED)
        (self.root/"scripts/travel/new.gd").unlink()
        self.put(TRAVEL_PREFIXES[0]+"unreviewed.png",b"new")
        save()
        with self.assertRaisesRegex(ValueError,"Unreviewed Travel source files"):
            generate(self.root,TRAVEL_TRIMMED)

    def test_travel_paired_package_rejects_removal_outside_delta(self):
        src = TRAVEL_PREFIXES[0] + "original_master.png"
        final_source = AUTHORING_PREFIX + "a.png"
        live = "assets/pixel/travel/pilot_01/lost_purse/source/original_master.png"
        def row(path,data):
            return {"path":path,"reasons":[],**self.record(data)}
        source = {"source_revision":"fixture","profile":TRIMMED,
                  "excluded_authoring_prefixes":[AUTHORING_PREFIX],
                  "files":[row(src,b"source"),row(live,b"live")]}
        dest = {"source_revision":"fixture","profile":TRAVEL_TRIMMED,
                "excluded_authoring_prefixes":list(profile_exclusions(TRAVEL_TRIMMED)),
                "files":[source["files"][1]]}
        a,b = self.root/"d.zip",self.root/"e.zip"
        def make(zip_path,keep_source,keep_live=True):
            with ZipFile(zip_path,"w") as z:
                z.writestr(".godot/uid_cache.bin",struct.pack("<I",0))
                z.writestr(".godot/global_script_class_cache.cfg",'list=[{"a": 1}]')
                if keep_live:
                    z.writestr(live,b"live")
                if keep_source:
                    z.writestr(src,b"source")
        make(a,True);make(b,False)
        self.assertEqual(compare(a,b,source,dest)["removed_raw_originals"],1)
        make(b,False,False)
        with self.assertRaisesRegex(ValueError,"Unexpected pack delta"):
            compare(a,b,source,dest)
        with self.assertRaisesRegex(ValueError,"Bad paired manifest scope"):
            compare(a,b,source,{**dest,"excluded_authoring_prefixes":[final_source]})

    def test_travel_batch02_gate_requires_all_contexts(self):
        terminal = "TRAVEL_BATCH02_PACK_RESULT 3292 3292 0 cases=217"
        self.assertEqual(inspect(terminal,"travel_batch02")["functional_gate"],"PASS")
        for invalid in (terminal.replace("217","216"),terminal.replace("3292 3292","3292 3291"),terminal+"\nERROR: missing texture",terminal+"\n"+terminal):
            with self.assertRaises(ValueError):
                inspect(invalid,"travel_batch02")

    def test_v5_road_requires_current_full_route(self):
        marker = "TRAVEL_ROAD_V5_LIVE_SMOKE: 112 contexts · 2581 checks · 0 failures (fallback-only=false)"
        self.assertEqual(inspect(marker, "v5_road")["functional_gate"], "PASS")
        for bad in (marker.replace("2581", "2245"), marker.replace("2581", "2580"),
                    marker.replace("2581", "2207"), marker.replace("112", "111"),
                    marker.replace("false", "true"), marker.replace("0 failures", "1 failures")):
            with self.assertRaises(ValueError):
                inspect(bad, "v5_road")

    def test_v5_gate_requires_full_normal_run_and_rejects_preterminal_errors(self):
        marker = "TRAVEL_MERCHANT_V5_LIVE_SMOKE: 69 V5 contexts · 1879 checks · 0 failures (fallback-only=false)"
        self.assertEqual(inspect(marker, "v5_merchant")["functional_gate"], "PASS")
        for bad in (marker.replace("69 V5","68 V5"),marker.replace("1879","1878"),
                    marker.replace("0 failures","1 failures"),marker.replace("false","true"),
                    marker+"\n"+marker, marker+"\n"+marker.replace("0 failures","7 failures"),
                    "ERROR: missing texture\n"+marker):
            with self.assertRaises(ValueError):
                inspect(bad,"v5_merchant")
        relic = "TRAVEL_RELIC_V5_LIVE_SMOKE: 39 contexts · 1017 checks · 0 failures"
        teardown = "ERROR: 1 resources still in use at exit (run with --verbose for details).\n   at: clear (core/io/resource.cpp:822)"
        self.assertEqual(inspect(relic+"\n"+teardown,"v5_relic")["shutdown_status"],"OPEN")
        for bad in (teardown+"\n"+relic,relic+"\n"+teardown+"\nERROR: playback failed",relic+"\n"+teardown.replace("at: clear","at: something_else")):
            with self.assertRaises(ValueError):
                inspect(bad,"v5_relic")

    def test_blood_ledger_requires_all_actual_routes_once_and_in_order(self):
        rows=["BLOOD_LEDGER_PILOT_PASS: "+mode for mode in ["relic","scar","leave","no_travel","4/4 actual routes"]]
        log="\n".join(rows)
        self.assertEqual(inspect(log,"blood_ledger")["functional_gate"],"PASS")
        for bad in ("\n".join(rows[1:]), "\n".join([rows[1],rows[0],*rows[2:]]),
                    log+"\n"+rows[0],log+"\nERROR: unexpected",rows[-1]):
            with self.assertRaises(ValueError):
                inspect(bad,"blood_ledger")

    def test_clean_shutdown_gate_retains_evidence_and_fails_open_diagnostics(self):
        marker = "TRAVEL_FORGE_V5_LIVE_SMOKE: 19 V5 contexts · 236 checks · 0 failures (fallback-only=false)"
        leak = "WARNING: 4 ObjectDB instances were leaked at exit (run with --verbose for details).\n   at: cleanup (core/object/object.cpp:2536)"
        log, out = self.root / "runtime.log", self.root / "gate.json"
        cmd = [sys.executable, str(Path(__file__).with_name("check_packed_runtime_log.py")),
               "--stage","v5_forge","--log",str(log),"--output",str(out),"--require-clean"]
        log.write_text(marker+"\n"+leak+"\n",encoding="utf-8")
        self.assertEqual(subprocess.run(cmd,capture_output=True).returncode,1)
        evidence = json.loads(out.read_text())
        self.assertEqual(evidence["functional_gate"],"PASS")
        self.assertEqual(evidence["shutdown_gate"],"FAIL")
        self.assertEqual(evidence["shutdown_diagnostics"][0]["count"],4)
        log.write_text(marker+"\n",encoding="utf-8")
        self.assertEqual(subprocess.run(cmd,capture_output=True).returncode,0)
        self.assertEqual(json.loads(out.read_text())["shutdown_gate"],"PASS")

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
