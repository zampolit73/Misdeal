"""Focused tests of the evidence comparator; never a substitute for Godot."""
import copy
import json
from pathlib import Path
import tempfile
import unittest

from compare_act1_control_replay import compare


class ReplayComparison(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.a, self.b = (Path(self.temp.name) / x for x in ("a.log", "b.log"))
        config = {"role": "knight", "seed": 29004, "policy": "recruit", "boss_plan": "staged"}
        battle = {"won": True, "hp": {"knight": 19.5}, "seconds": 3.0}
        rows = [
            {"kind": "begin", "frame": 0, "user_data": "/tmp/misdeal-control-a"},
            {"kind": "deal", "frame": 10, "offered": ["a", "b"], "chosen": "a"},
            {"kind": "battle_result", "frame": 100, **battle},
            {"kind": "summary", "frame": 130, "status": "ended",
             "state": {"boss": True, "failed": False, "hp": {"knight": 19.5}},
             "battle_results": [battle]},
        ]
        self.rows = [{**config, **row} for row in rows]
        self.write(self.a, self.rows)

    @staticmethod
    def write(path, rows):
        path.write_text("engine log\n" + "\n".join("CONTROL " + json.dumps(r) for r in rows) + "\n")

    def repeat(self):
        rows = copy.deepcopy(self.rows)
        rows[0]["user_data"] = "/tmp/misdeal-control-b"
        return rows

    def test_equal_different_profile(self):
        self.write(self.b, self.repeat())
        result = compare(self.a, self.b)
        self.assertTrue(result["decision_trace_equal"])
        self.assertTrue(result["observer_timing_equal"])
        self.assertEqual(result["semantic_sha256"][0], result["semantic_sha256"][1])

    def test_timing_only_and_debug(self):
        rows = self.repeat()
        rows[2]["frame"] += 3
        rows[2]["seconds"] = 3.05
        rows[3]["battle_results"][0]["seconds"] = 3.05
        rows.insert(2, {**rows[1], "kind": "table_debug", "frame": 50})
        self.write(self.b, rows)
        result = compare(self.a, self.b)
        self.assertTrue(result["decision_trace_equal"])
        self.assertFalse(result["observer_timing_equal"])
        self.assertEqual([0, 1], result["periodic_debug_rows_excluded"])

    def test_generated_name_serial_only(self):
        a, b = copy.deepcopy(self.rows), self.repeat()
        a[1]["button"], b[1]["button"] = "@Button@185", "@Button@282"
        self.write(self.a, a)
        self.write(self.b, b)
        self.assertTrue(compare(self.a, self.b)["decision_trace_equal"])
        b[1]["button"] = "OtherChoice"
        self.write(self.b, b)
        self.assertFalse(compare(self.a, self.b)["decision_trace_equal"])

    def test_first_real_divergence(self):
        rows = self.repeat()
        rows[1]["chosen"] = "b"
        rows[-1]["state"] = {"boss": False, "failed": True, "hp": {"knight": 0}}
        self.write(self.b, rows)
        result = compare(self.a, self.b)
        self.assertFalse(result["decision_trace_equal"])
        self.assertEqual(["victory", "defeat"], result["outcomes"])
        self.assertEqual("$.chosen", result["first_decision_trace_difference"]["path"])

    def test_hp_not_normalized(self):
        rows = self.repeat()
        rows[2]["hp"]["knight"] = 19.4
        self.write(self.b, rows)
        self.assertEqual("$.hp.knight", compare(self.a, self.b)["first_decision_trace_difference"]["path"])

    def test_reject_incomplete_or_wrong_plan(self):
        rows = self.repeat()
        self.write(self.b, rows[:-1])
        with self.assertRaises(ValueError):
            compare(self.a, self.b)
        for row in rows:
            row["boss_plan"] = "assault"
        self.write(self.b, rows)
        with self.assertRaises(ValueError):
            compare(self.a, self.b)

    def test_reject_same_profile(self):
        self.write(self.b, self.rows)
        with self.assertRaises(ValueError):
            compare(self.a, self.b)


if __name__ == "__main__":
    unittest.main()
