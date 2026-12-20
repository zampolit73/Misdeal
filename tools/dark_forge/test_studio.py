"""Misdeal process regressions, no network or Godot runtime required."""
import copy
import unittest
from unittest.mock import patch

import forge
import studio
import visual
from test_forge import fixture, command, REV, OTHER


def graph():
    return dict(revision=REV, files=["scripts/ui/hud_visual_v2.gd", "scripts/h.gd",
                "tests/unit/test_h.gd", "scripts/core/run_save_service.gd"],
                links={"tests/unit/test_h.gd": ["scripts/h.gd"],
                       "scripts/h.gd": ["scripts/ui/hud_visual_v2.gd", "tests/unit/test_h.gd"]})


class Studio(unittest.TestCase):
    def test_memory_and_source_guard(self):
        data = copy.deepcopy(studio.memory())
        with self.assertRaisesRegex(ValueError, "missing evidence"):
            studio.validate(data, set())
        data["art"].append(data["art"][0])
        with self.assertRaisesRegex(ValueError, "duplicate"):
            studio.validate(data)

    def test_hud_includes_approved_art_and_incident(self):
        r = studio.route(["scripts/ui/hud_visual_v2.gd"])
        self.assertTrue({"table-d", "hud-occlusion"} <= set(r["memory"]))
        self.assertEqual(r["mode"], "FAST")
        self.assertIn("layout", r["checks"])

    def test_full_union_and_cycles(self):
        index = graph()
        paths = index["files"][::3]
        result = studio.prepare(index, paths, gates=["custom"])
        self.assertEqual(result["tests"], ["tests/unit/test_h.gd"])
        self.assertEqual(result["plan"]["mode"], "FULL")
        self.assertTrue({"campaign", "regression", "visual", "custom"} <= set(result["plan"]["checks"]))
        self.assertEqual(studio.benchmark(index, paths)["tests"], 1)

    def test_missing_or_unknown(self):
        for paths in ([], ["gone.gd"], ["scripts/ui/hud_visual_v2.gd", "removed"]):
            self.assertEqual(studio.prepare(graph(), paths)["plan"]["mode"], "FULL")

    def test_batches_bounded_deduplicated_and_role_specific(self):
        paths = ["scripts/ui/label%d.gd" % i for i in range(21)]
        groups = list(studio.chunks(paths + paths + ["scripts/audio/v.gd"], 10))
        self.assertEqual([(r,len(items)) for r,items in groups],
                         [("ui",10), ("ui",10), ("ui",1), ("audio",1)])
        with self.assertRaises(ValueError):
            list(studio.chunks(paths, 11))

    def test_bad_pilot_stops_remainder(self):
        index = graph()
        packet = studio.prepare(index, index["files"])
        with patch("studio.subprocess.check_output", return_value=b"<<<<<<< conflict") as read:
            with self.assertRaisesRegex(ValueError, "conflict"):
                studio.audit(index, packet)
            self.assertEqual(read.call_count, 1)

    def test_rework_retains_failure_and_discards_pass(self):
        b = fixture()
        command(b, f"claim HUD --owner qa --revision {REV} --paths ui")
        command(b, f"submit HUD --owner qa --revision {OTHER} --stage source --next inspect")
        command(b, f"check HUD --owner qa --revision {OTHER} --gate native --result FAIL "
                   "--evidence capture.png --environment Godot")
        command(b, "rework HUD --owner qa --next fix")
        task = b["tasks"][0]
        self.assertEqual(task["failures"][0]["evidence"], "capture.png")
        self.assertNotIn("checks", task)

    def test_focused_and_full(self):
        packet = studio.prepare(graph(), ["scripts/ui/hud_visual_v2.gd"])
        for full, n in ((False, 1), (True, 614)):
            if full:
                packet["plan"]["mode"] = "FULL"
            report = f"test_h.gd\nTests {n}\nPassing Tests {n}\nAll tests passed!"
            with patch("studio.subprocess.check_output", side_effect=[REV, "", "4.7.2", report]) as run:
                self.assertEqual(studio.focused(packet, "godot")["count"], n)
                self.assertIn("-gdir=res://tests/unit" if full else "-gtest=res://tests/unit/test_h.gd",
                              run.call_args.args[0])
            with patch("studio.subprocess.check_output", side_effect=[REV, "", "4.7.2", "SCRIPT ERROR\n"+report]):
                with self.assertRaisesRegex(ValueError, "incomplete"):
                    studio.focused(packet, "godot")

    def test_no_dirty_or_stale_gut(self):
        for values in ([OTHER], [REV, "dirty"]):
            with patch("studio.subprocess.check_output", side_effect=values):
                with self.assertRaisesRegex(ValueError, "commit changes"):
                    studio.focused(dict(revision=REV), "godot")


class Visual(unittest.TestCase):
    def test_colour_layout_and_texture(self):
        ref = dict(grid="00"*432, mean=[0,0,0], edges=4)
        self.assertEqual(visual.compare(ref, ref)["review"], [])
        alt = dict(grid="ff"*432, mean=[0,24,0], edges=10)
        self.assertEqual(set(visual.compare(alt, ref)["review"]), {"palette", "texture", "composition"})
        with self.assertRaises(ValueError):
            visual.compare(dict(ref, grid=""), ref)

    def test_movement_and_contacts(self):
        track = dict(min_height=90, max_height=120, max_step=30, max_overlap=.4, frame_ms=17,
                     max_slide=2, frames=[dict(ms=16,actors={"a":[1,0,50,100]})])
        self.assertEqual(visual.tracks(track), [])
        track["frames"].append(dict(ms=25, actors={"a":[99,0,50,100], "b":[99,0,50,130]}, planted=["a"]))
        self.assertEqual({f[-1] for f in visual.tracks(track)},
                         {"frame_budget","motion","scale","overlap","foot_slide"})
        track["frames"][0]["ms"] = float("nan")
        with self.assertRaises(ValueError):
            visual.tracks(track)

    def test_modal_trace(self):
        samples = [dict(frame=i, alpha=.5,y=i*3) for i in range(4)]
        self.assertEqual(visual.motion(samples, list(range(45)))["max_y_step"], 3)
        with self.assertRaises(ValueError):
            visual.motion(samples, [1,0])


class Series(unittest.TestCase):
    def setUp(self):
        self.board = fixture()
        command(self.board, f"add SET --stream visual --role artist --goal arenas --next pilot "
                f"--source test.md --revision {REV} --gates visual --items hall lab")
        command(self.board, f"claim SET --owner me --revision {REV} --paths art")

    def test_pilot_first_and_per_item_review(self):
        import json
        import tempfile
        from pathlib import Path
        with tempfile.TemporaryDirectory() as tmp:
            file = Path(tmp)/"review.json"
            proof = dict(result="PASS", by="me", revision=REV, environment="Godot",
                         evidence="hall.png actual first arena", item="hall")
            file.write_text(json.dumps(proof))
            command(self.board, f"checkpoint SET --owner me --next series --pilot {file}")
            proof.update(revision=OTHER, items={"hall":"scale checked"})
            submit = f"submit SET --owner me --revision {OTHER} --next review --stage source --checks {file}"
            file.write_text(json.dumps(dict(visual=proof)))
            with self.assertRaisesRegex(ValueError, "incomplete item"):
                command(copy.deepcopy(self.board), submit)
            proof["items"]["lab"] = "crowd clear"
            file.write_text(json.dumps(dict(visual=proof)))
            command(self.board, submit)
            command(self.board, "rework SET --owner me --next retry")
            self.assertNotIn("pilot", self.board["tasks"][-1])

    def test_series_requires_pilot(self):
        with self.assertRaisesRegex(ValueError, "missing pilot"):
            command(self.board, f"submit SET --owner me --revision {OTHER} --next review --stage source")

    def test_docs_do_not_request_travel_motion(self):
        self.assertEqual(studio.route(["docs/travel.md"])["mode"], "FAST")


class Paired(unittest.TestCase):
    def test_drift_and_missing_pairs(self):
        import wager
        row = dict(hz="60", max_front_after="14", ticks="5", events="2", won="1", incoming="8",
                   trace="a", event_hash="b", hidden_after="0", peak_pct_after="20",
                   jack_pct_after="5", abrupt_steps_after="0")
        self.assertFalse(wager.compare({"a":row},{"a":row})["review"])
        after = dict(row, max_front_after="15", jack_pct_after="8", won="0")
        self.assertEqual(len(wager.compare({"a":row},{"a":after})["review"]), 3)
        with self.assertRaises(ValueError):
            wager.compare({"a":row}, {})


class ImageFiles(unittest.TestCase):
    def test_pixels_and_blank_frame(self):
        try:
            from PIL import Image, ImageDraw
        except ImportError:
            self.skipTest("Pillow available in native job")
        import tempfile
        from pathlib import Path
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder)/"01-sample.png"
            img = Image.new("RGB", (1280,720))
            img.save(path)
            with self.assertRaisesRegex(ValueError, "blank"):
                visual.measure(path)
            ImageDraw.Draw(img).rectangle((100,100,900,600), fill="red")
            img.save(path)
            first = visual.measure(path)
            self.assertEqual(visual.compare(first,first)["review"], [])
            img.resize((960,540)).save(path)
            with self.assertRaisesRegex(ValueError, "size"):
                visual.measure(path)
