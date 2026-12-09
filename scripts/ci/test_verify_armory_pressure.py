#!/usr/bin/env python3
"""Guard excluded natural draws without letting missing fights become passes."""
import copy
import unittest
from pathlib import Path
from unittest.mock import patch

from verify_armory_pressure import inspect_no_eligible, pair


class IneligiblePressureTest(unittest.TestCase):
    def setUp(self):
        self.end = {
            "kind":"pressure_end", "status":"no_eligible_offer", "role":"mage",
            "seed":29006, "policy":"baseline", "boss_plan":"assault",
            "target_slot":3, "mode":"control",
            "state":{"slot":2,"card":"","boss":False,"failed":False},
            "offers":["candle_seller","cursed_armory"],
            "offer_cards":[
                {"id":"candle_seller","tier":0,"resolution_type":"event","type_label":"СОБЫТИЕ"},
                {"id":"cursed_armory","tier":0,"resolution_type":"combat","type_label":"БОЙ"},
            ],
            "selected":["lost_purse","bone_patrol"],
        }
        self.control = [{"kind":"deal","slot":1,"chosen":"lost_purse"},
                        {"kind":"deal","slot":2,"chosen":"bone_patrol"}, self.end]

    def check(self, trial=(), sweeps=()):
        return inspect_no_eligible(Path("test.log"), self.end, self.control, trial, sweeps,
                                   "control","mage",29006,"baseline","assault",3)

    def test_verified_exclusion(self):
        self.assertEqual(self.check()["status"], "no_eligible_offer")

    def test_ordinary_offer_rejected(self):
        self.end["offers"][1] = "bone_patrol"
        self.end["offer_cards"][1]["id"] = "bone_patrol"
        with self.assertRaises(AssertionError):
            self.check()

    def test_late_click_rejected(self):
        self.control.append({"kind":"deal","slot":3,"chosen":"candle_seller"})
        with self.assertRaises(AssertionError):
            self.check()

    def test_target_activity_rejected(self):
        with self.assertRaises(AssertionError):
            self.check(trial=[{"kind":"battle_start"}])

    def test_excluded_pair_not_matched(self):
        a = self.check()
        with patch("verify_armory_pressure.inspect", side_effect=[a,copy.deepcopy(a)]):
            result = pair(Path("."), ["mage","29006","baseline","assault","3"])
        self.assertFalse(result["matched"])
        self.assertEqual(result["status"], "no_eligible_offer")

    def test_asymmetric_or_divergent_pair_rejected(self):
        a = self.check()
        b = copy.deepcopy(a)
        b["deal_state"]["slot"] = 1
        for other in ({"status":"resolved"}, b):
            with patch("verify_armory_pressure.inspect", side_effect=[a,other]):
                with self.assertRaises(AssertionError):
                    pair(Path("."), ["mage","29006","baseline","assault","3"])


if __name__ == "__main__":
    unittest.main()
