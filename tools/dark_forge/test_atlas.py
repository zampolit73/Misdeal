import unittest
from check_atlas import check


class ProfileTests(unittest.TestCase):
    def setUp(self):
        self.m = dict(schema="dark-forge-sprite-atlas-1", fps=12, frame_count=8,
                      sheet=dict(columns=4, padding=1),
                      frames=[dict(pivot=dict(x=0.5, y=1)) for _ in range(8)])

    def test_new(self):
        check(self.m)

    def test_single(self):
        self.m.update(frame_count=1, frames=self.m["frames"][:1])
        self.m["sheet"]["columns"] = 1
        check(self.m)

    def test_wrong_rate(self):
        self.m["fps"] = 8
        with self.assertRaisesRegex(ValueError, "fps"):
            check(self.m)

    def test_wrong_anchor(self):
        self.m["frames"][-1]["pivot"]["y"] = 0.0
        with self.assertRaisesRegex(ValueError, "pivot"):
            check(self.m)

    def test_wrong_grid(self):
        self.m["sheet"]["columns"] = 8
        with self.assertRaisesRegex(ValueError, "columns"):
            check(self.m)
