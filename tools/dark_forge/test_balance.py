import io
import unittest

import balance


class FightPairs(unittest.TestCase):
    header = "revision,encounter,party,formation,plan,seed,won,hp_left,seconds,timeout\n"
    before = "before,gate,mage,0,hunt,7,0,0,5,0\n"
    after = "after,gate,mage,0,hunt,7,1,0.5,4,0\n"

    def read(self, data):
        return balance.compare(io.StringIO(self.header + data))

    def test_reversed_and_separate_acts(self):
        data = self.after + self.before
        rows, examples = self.read(data + data.replace("gate", "act2_gate")
                                   .replace("before", "tmp").replace("after", "before").replace("tmp", "after"))
        self.assertEqual(rows, [(("I", "hunt"), {"gain": 1}, 50),
                                (("II", "hunt"), {"loss": 1}, -50)])
        self.assertEqual(examples[(("II", "hunt"), "loss")][-1], "7")

    def test_incomplete_and_expired_do_not_count(self):
        for old, new in [("mage", "knight"), (",7,", ",8,"), (",0,hunt", ",1,hunt"),
                         ("gate", "road"), ("hunt", "defense")]:
            rows, _ = self.read(self.before + self.after.replace(old, new))
            self.assertEqual(sum(c["only_before"] + c["only_after"] for _, c, _ in rows), 2)
            self.assertTrue(all(d is None for _, _, d in rows))
        rows, _ = self.read(self.before[:-2] + "1\n" + self.after)
        self.assertEqual(rows[0][1], {"timeout": 1})
        self.assertIsNone(rows[0][2])

    def test_invalid_or_duplicate(self):
        for bad in ["", self.before * 2, self.after.replace("0.5", "nan"),
                    self.after.replace("0.5", "2"), self.before.replace("before", "old"),
                    self.before.replace("mage", "")]:
            with self.assertRaises(ValueError):
                self.read(bad)
