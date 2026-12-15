import json
import unittest

from run_f5_lifetime import inspect, shutdown_failures


def row(prefix, data):
    return prefix + json.dumps(data)


MARKER = "TRAVEL_LOAD_LIFETIME_RESULT direct 1 1 0"
SAMPLES = [row("TRAVEL_LOAD_SAMPLE ", {"iteration": i, "mode": "direct", "orphan_nodes": 0}) for i in range(2)]
LEAK = "WARNING: 1 ObjectDB instance was leaked at exit (run with `--verbose` for details)."
AT = "   at: cleanup (core/object/object.cpp:2536)"
RES = "ERROR: 1 resources still in use at exit."
RES_AT = "   at: clear (core/io/resource.cpp:817)"


class LifetimeTest(unittest.TestCase):
    def load(self, lines, display="headless"):
        return inspect("\n".join(lines), MARKER, "load", display, "direct", 1)

    def test_clean(self):
        self.assertEqual(self.load(SAMPLES+[MARKER])["shutdown_status"], "NO_OBSERVED_DIAGNOSTIC")

    def test_singular_and_verbose_resource_open(self):
        result = self.load(SAMPLES+[MARKER, LEAK, AT, RES, RES_AT])
        self.assertEqual(result["shutdown_status"], "OPEN")
        self.assertEqual([item["count"] for item in result["diagnostics"]], [1,1])

    def test_runtime_or_unexpected_error_fails(self):
        for tail in ([LEAK, MARKER, AT], [MARKER, LEAK], [MARKER, "ERROR: unknown"], [MARKER, "SCRIPT ERROR: bad"]):
            with self.subTest(tail=tail), self.assertRaises(ValueError):
                self.load(SAMPLES+tail)

    def test_missing_duplicate_or_orphan_fails(self):
        for lines in (SAMPLES, SAMPLES+[MARKER,MARKER], SAMPLES[:1]+[MARKER],
                      [SAMPLES[0], row("TRAVEL_LOAD_SAMPLE ", {"iteration":1,"mode":"direct","orphan_nodes":1}), MARKER]):
            with self.subTest(lines=lines), self.assertRaises(ValueError):
                self.load(lines)

    def test_loader_diagnostics_remain_visible_without_failing_game_exit(self):
        result = self.load(SAMPLES+[MARKER, LEAK, AT])
        self.assertEqual(shutdown_failures([dict(result, family="load", name="control")]), [])

    def test_native_requires_open_gl(self):
        with self.assertRaises(ValueError):
            self.load(SAMPLES+[MARKER], "native")
        self.assertEqual(self.load(["OpenGL API 4.5 - Compatibility"]+SAMPLES+[MARKER], "native")["functional_gate"], "PASS")

    def test_f5_requires_exact_scope(self):
        env = row("F5_QUIT_ENV ", {"headless":True,"display":"headless","mode":"main","cycles":0})
        sample = row("F5_QUIT_SAMPLE ", {"label":"main_0","orphan_nodes":0})
        checks = [row("F5_QUIT_CHECK ", {"pass":True,"check":str(i)}) for i in range(3)]
        marker = "F5_QUIT_RESULT main 3 3 0"
        def run(lines, display):
            return inspect("\n".join(lines), marker,"f5",display,"main",0)
        self.assertEqual(run([env,sample,*checks,marker],"headless")["functional_gate"], "PASS")
        clean = [env,sample,*checks,marker]
        for tail in ([], [LEAK, AT], [RES, RES_AT], ["Leaked instance: AudioStreamWAV:123"],
                     ["  Resource still in use: res://sound.wav"]):
            with self.subTest(tail=tail):
                result = run(clean+tail, "headless")
                self.assertEqual(result["functional_gate"], "PASS")
                case = dict(result, family="f5", name="f5-main")
                self.assertEqual(shutdown_failures([case]), ["f5-main"] if tail else [])
        for lines, display in [([env,sample,*checks,marker],"native"),([env,sample,*checks[:2],marker],"headless")]:
            with self.assertRaises(ValueError):
                run(lines,display)


if __name__ == "__main__":
    unittest.main()
