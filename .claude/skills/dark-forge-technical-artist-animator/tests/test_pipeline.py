"""Offline smoke/unit tests with generated synthetic frames; Pillow required."""
import json
import os
import sys
import tempfile
import unittest
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))
from pack_sprites import pack  # noqa: E402
from validate_atlas import validate  # noqa: E402


class TestPipeline(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        self.frames = self.root / "frames"
        self.frames.mkdir()
        for i in (1, 2, 10):
            im = Image.new("RGBA", (8, 12), (0, 0, 0, 0))
            for x in range(i % 3 + 1):
                im.putpixel((x, 3), (255, 0, 0, 255))
            im.save(self.frames / f"walk_{i}.png")

    def test_pack_natural_order_alpha_and_dimensions(self):
        png, js = self.root / "out" / "atlas.png", self.root / "out" / "atlas.json"
        m = pack(self.frames, png, js, columns=2, fps=8, padding=1,
                 pivot_x=0.5, pivot_y=0.75, clip="walk")
        self.assertEqual(m["frame_count"], 3)
        self.assertEqual([f["name"] for f in m["frames"]],
                         ["walk_1", "walk_2", "walk_10"])
        self.assertEqual((m["sheet"]["width"], m["sheet"]["height"]), (20, 28))
        with Image.open(png) as im:
            self.assertEqual(im.mode, "RGBA")
            self.assertEqual(im.getpixel((1, 4)), (255, 0, 0, 255))
            self.assertEqual(im.getpixel((0, 0))[3], 0)
        errors, _ = validate(js)
        self.assertEqual(errors, [])

    def test_reject_mismatched_canvas(self):
        Image.new("RGBA", (9, 12), "white").save(self.frames / "walk_99.png")
        with self.assertRaisesRegex(ValueError, "Mismatched canvas"):
            pack(self.frames, self.root / "out.png", self.root / "out.json")

    def test_reject_overwriting_input(self):
        with self.assertRaisesRegex(ValueError, "matches an input frame"):
            pack(self.frames, self.frames / "walk_1.png", self.root / "out.json")

    def test_invalid_frame_rect_is_detected(self):
        png, js = self.root / "atlas.png", self.root / "atlas.json"
        pack(self.frames, png, js)
        payload = json.loads(js.read_text(encoding="utf-8"))
        payload["frames"][0]["x"] = 9999
        js.write_text(json.dumps(payload), encoding="utf-8")
        errors, _ = validate(js)
        self.assertTrue(any("out of PNG bounds" in e for e in errors))

    def test_invalid_pivot_is_detected(self):
        png, js = self.root / "atlas.png", self.root / "atlas.json"
        pack(self.frames, png, js)
        payload = json.loads(js.read_text(encoding="utf-8"))
        payload["frames"][0]["pivot"]["x"] = -0.5
        js.write_text(json.dumps(payload), encoding="utf-8")
        errors, _ = validate(js)
        self.assertTrue(any("pivot" in e for e in errors))

    def test_reject_bad_image_reference(self):
        png, js = self.root / "atlas.png", self.root / "atlas.json"
        pack(self.frames, png, js)
        payload = json.loads(js.read_text(encoding="utf-8"))
        payload["image"] = "../other.png"
        js.write_text(json.dumps(payload), encoding="utf-8")
        errors, _ = validate(js)
        self.assertTrue(any("local PNG filename" in e for e in errors))


    def test_alpha_and_pixels_preserved_for_both_schemas(self):
        im = Image.new("RGBA", (8, 12), (12, 34, 56, 128))
        im.putpixel((0, 0), (78, 90, 12, 0))
        im.save(self.frames / "walk_1.png")
        for schema in ("dark-forge-sprite-atlas-1", "dark-forge.sprite-atlas.v1"):
            with self.subTest(schema=schema):
                png, js = self.root / f"{schema}.png", self.root / f"{schema}.json"
                m = pack(self.frames, png, js, schema=schema, padding=2, columns=2)
                f = m["frames"][0]
                x, y, w, h = f["rect"] if "rect" in f else [f[k] for k in ("x", "y", "width", "height")]
                with Image.open(png) as sheet:
                    self.assertEqual(sheet.crop((x,y,x+w,y+h)).tobytes(), im.tobytes())
                self.assertEqual(validate(js)[0], [])

    def test_reject_linked_source_even_with_overwrite(self):
        source = self.frames / "walk_1.png"
        before = source.read_bytes()
        for link_kind in ("hard", "symlink"):
            with self.subTest(link=link_kind):
                target = self.root / f"{link_kind}.png"
                if link_kind == "hard":
                    os.link(source, target)
                else:
                    target.symlink_to(source)
                with self.assertRaises(ValueError):
                    pack(self.frames, target, self.root / f"{link_kind}.json", overwrite=True)
                self.assertEqual(source.read_bytes(), before)

    def test_existing_outputs_require_explicit_overwrite(self):
        png, js = self.root / "atlas.png", self.root / "atlas.json"
        pack(self.frames, png, js)
        before = (png.read_bytes(), js.read_bytes())
        with self.assertRaisesRegex(ValueError, "Output exists"):
            pack(self.frames, png, js)
        self.assertEqual(before, (png.read_bytes(), js.read_bytes()))
        pack(self.frames, png, js, overwrite=True)
        self.assertEqual(validate(js)[0], [])

    def test_reject_separate_directories_before_writing(self):
        with self.assertRaisesRegex(ValueError, "same directory"):
            pack(self.frames, self.root / "images/a.png", self.root / "meta/a.json")
        self.assertFalse((self.root / "images").exists())

    def test_reject_outputs_inside_input_tree(self):
        with self.assertRaisesRegex(ValueError, "outside"):
            pack(self.frames, self.frames / "atlas.png", self.frames / "atlas.json")

    def test_reject_disguised_jpeg(self):
        Image.new("RGB", (8,12), "red").save(self.frames / "walk_1.png", format="JPEG")
        with self.assertRaisesRegex(ValueError, "Not a PNG"):
            pack(self.frames, self.root / "a.png", self.root / "a.json")

    def test_reject_duplicate_stems(self):
        (self.frames / "walk_1.PNG").write_bytes((self.frames / "walk_1.png").read_bytes())
        with self.assertRaisesRegex(ValueError, "Duplicate frame"):
            pack(self.frames, self.root / "a.png", self.root / "a.json")

    def test_invalid_numeric_parameters_do_not_write(self):
        for kwargs in ({"fps": float("nan")}, {"fps": float("inf")}, {"columns": True},
                       {"padding": False}, {"pivot_x": float("nan")}):
            with self.subTest(kwargs=kwargs), self.assertRaises(ValueError):
                pack(self.frames, self.root / "a.png", self.root / "a.json", **kwargs)
        self.assertFalse((self.root / "a.png").exists())

    def test_validator_rejects_corrupted_grid_and_types(self):
        png, js = self.root / "a.png", self.root / "a.json"
        original = pack(self.frames, png, js)
        variants = []
        for key,value in (("columns", 0), ("rows", 99), ("padding", -1), ("cell_width", 99)):
            m = json.loads(json.dumps(original)); m["sheet"][key] = value; variants.append(m)
        for key,value in (("loop", "false"), ("frame_count", True)):
            m = json.loads(json.dumps(original)); m[key] = value; variants.append(m)
        m = json.loads(json.dumps(original)); m["frames"][0]["index"] = False; variants.append(m)
        m = json.loads(json.dumps(original)); m["frames"][1]["x"] = m["frames"][0]["x"]; variants.append(m)
        for m in variants:
            with self.subTest(data=m):
                js.write_text(json.dumps(m))
                self.assertTrue(validate(js)[0])

    def test_validator_rejects_nonstandard_json(self):
        png, js = self.root / "a.png", self.root / "a.json"
        pack(self.frames, png, js)
        raw = js.read_text()
        for bad in ('{"extra":NaN,', '{"fps":8,"fps":8,', '{"extra":1e999,'):
            js.write_text(raw.replace('{', bad, 1))
            self.assertTrue(validate(js)[0])


if __name__ == "__main__":
    unittest.main()
