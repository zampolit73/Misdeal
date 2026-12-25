"""Synthetic tests. These test the probe, not the quality of a real game."""
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from PIL import Image

PROBE = Path(__file__).with_name("visual_probe.py")


class ProbeTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)
        self.art = self.root / "art"
        self.art.mkdir()
        self.a = self.art / "a.png"
        self.b = self.art / "b.png"
        self.rules = self.root / "rules.json"
        img = Image.new("RGBA", (8, 4), (99, 0, 0, 0))
        img.putpixel((1, 2), (50, 12, 90, 255))
        img.putpixel((5, 2), (50, 12, 90, 255))
        img.save(self.a)

    def tearDown(self):
        self.tmp.cleanup()

    def run_probe(self, *args):
        p = subprocess.run([sys.executable, str(PROBE), *map(str, args)],
                           capture_output=True, text=True, check=False)
        return p.returncode, json.loads(p.stdout)

    def set_rules(self, **kwargs):
        self.rules.write_text(json.dumps({"rules":[{"glob":"*.png", **kwargs}]}))
        return self.rules

    def test_measure_only(self):
        code, data = self.run_probe("scan", self.art)
        self.assertEqual((code, data["status"]), (0, "MEASURED"))
        self.assertEqual(data["results"][0]["visible_rgba_colors"], 1)
        self.assertEqual(data["results"][0]["transparent_pixels"], 30)

    def test_grid_and_rules_pass(self):
        code, data = self.run_probe("scan", self.art, "--rules", self.set_rules(
            size=[8,4], grid=[2,1], require_transparency=True, max_colors=1, allow_empty_cells=False))
        self.assertEqual((code, data["status"]), (0, "PASS"))
        cells = data["results"][0]["grid"]["cells"]
        self.assertEqual([c["alpha_bbox_local"] for c in cells], [[1,2,2,3],[1,2,2,3]])

    def test_fail_wrong_size_and_grid(self):
        code, data = self.run_probe("scan", self.art, "--rules", self.set_rules(size=[2,2], grid=[3,1]))
        self.assertEqual((code, data["status"]), (1, "FAIL"))
        self.assertEqual(len(data["results"][0]["violations"]), 2)

    def test_empty_cells(self):
        code, data = self.run_probe("scan", self.art, "--rules", self.set_rules(grid=[4,1], allow_empty_cells=False))
        self.assertEqual(code, 1)
        self.assertIn("empty cell (1,0)", data["results"][0]["violations"])

    def test_hidden_rgb_and_duplicates(self):
        with Image.open(self.a) as original:
            img = original.copy()
        img.putpixel((0,0), (123, 123, 123, 0))
        img.save(self.b)
        code, data = self.run_probe("scan", self.art)
        self.assertEqual(code, 0)
        self.assertEqual(data["exact_duplicate_groups"], [["a.png", "b.png"]])
        code, data = self.run_probe("compare", self.a, self.b, "--threshold", 0)
        self.assertEqual((code, data["changed_pixels"]), (0,0))

    def test_visible_changed_pixels(self):
        with Image.open(self.a) as original:
            img = original.copy()
        img.putpixel((0,0), (8,8,8,255))
        img.save(self.b)
        diff = self.root / "diff.png"
        report = self.root / "report.json"
        code, data = self.run_probe("compare", self.a, self.b, "--threshold", .01,
                                    "--diff", diff, "--out", report)
        self.assertEqual((code, data["status"], data["changed_fraction"]), (1,"FAIL",1/32))
        self.assertTrue(diff.exists() and report.exists())
        self.assertEqual(data["changed_bbox"], [0,0,1,1])

    def test_different_sizes(self):
        Image.new("RGBA",(2,2)).save(self.b)
        code, data = self.run_probe("compare", self.a, self.b)
        self.assertEqual((code,data["status"]), (1,"FAIL"))
        self.assertNotIn("changed_fraction",data)

    def test_no_overwrite(self):
        old = self.a.read_bytes()
        code, data = self.run_probe("scan", self.art, "--out", self.a)
        self.assertEqual((code,data["status"]), (2,"ERROR"))
        self.assertEqual(self.a.read_bytes(), old)

    def test_corrupt_image(self):
        self.b.write_bytes(b"not an image")
        code, data = self.run_probe("scan", self.art)
        self.assertEqual((code,data["status"]), (2,"ERROR"))
        self.assertEqual(len(data["read_errors"]), 1)

    def test_invalid_rules(self):
        code, data = self.run_probe("scan", self.art, "--rules", self.set_rules(grid=[0,1]))
        self.assertEqual((code,data["status"]), (2,"ERROR"))

    def test_opaque_transparency_rule(self):
        Image.new("RGBA",(8,4),(2,3,4,255)).save(self.b)
        code, data = self.run_probe("scan", self.art, "--rules", self.set_rules(require_transparency=True))
        self.assertEqual((code,data["status"]), (1,"FAIL"))


if __name__ == "__main__":
    unittest.main()
