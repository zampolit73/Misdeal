import hashlib
import importlib.util
import json
from pathlib import Path
import struct
import subprocess
import sys
import tempfile
import unittest

SCRIPT = Path(__file__).resolve().parents[1] / "scripts" / "audio_probe.py"
spec = importlib.util.spec_from_file_location("audio_probe", SCRIPT)
probe = importlib.util.module_from_spec(spec)
spec.loader.exec_module(probe)


def chunk(tag, data):
    return tag + struct.pack("<I", len(data)) + data + b"\0" * (len(data) % 2)


def wav(samples, bits=16, channels=1, rate=8000, tag=1, extra=b""):
    width = bits // 8
    raw = b"".join(bytes([v + 128]) if width == 1 else
                   v.to_bytes(width, "little", signed=True) for v in samples)
    fmt = struct.pack("<HHIIHH", tag, channels, rate, rate * channels * width,
                      channels * width, bits)
    body = b"WAVE" + chunk(b"fmt ", fmt) + extra + chunk(b"data", raw)
    return b"RIFF" + struct.pack("<I", len(body)) + body


class AudioProbeTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.path = Path(self.temp.name) / "source.wav"

    def write(self, data):
        self.path.write_bytes(data)
        return self.path

    def rejected(self, data, status="INVALID_INPUT"):
        with self.assertRaises(probe.ProbeError) as caught:
            probe.analyze(self.write(data))
        self.assertEqual(caught.exception.status, status)

    def test_known_signal_all_widths(self):
        for bits in (8, 16, 24, 32):
            with self.subTest(bits=bits):
                half = 1 << (bits - 2)
                report = probe.analyze(self.write(wav([0, half, 0, -half], bits)))
                metric = report["channel_metrics"][0]
                self.assertAlmostEqual(metric["sample_peak_dbfs"], -6.020599913)
                self.assertAlmostEqual(metric["rms_dbfs"], -9.030899869)
                self.assertEqual(metric["dc_offset"], 0)
                self.assertEqual(report["frames"], 4)

    def test_silence_is_null_db_not_zero_db(self):
        report = probe.analyze(self.write(wav([0] * 8)))
        self.assertIsNone(report["channel_metrics"][0]["rms_dbfs"])
        self.assertEqual(report["silence"]["quiet_frames"], 8)
        self.assertIn("ZERO_SIGNAL", report["observations"])
        json.dumps(report, allow_nan=False)

    def test_stereo_cancellation_and_identical_channels(self):
        anti = [10000, -10000, -10000, 10000] * 4
        report = probe.analyze(self.write(wav(anti, channels=2)))
        self.assertIn("STEREO_MONO_CANCELLATION", report["observations"])
        self.assertIsNone(report["stereo_to_mono"]["rms_dbfs"])
        report = probe.analyze(self.write(wav([10000, 10000, -10000, -10000], channels=2)))
        self.assertAlmostEqual(report["stereo_to_mono"]["rms_relative_to_stereo_db"], 0)

    def test_full_scale_both_rails(self):
        report = probe.analyze(self.write(wav([-32768, 32767, 0])))
        self.assertEqual(report["channel_metrics"][0]["full_scale_samples"], 2)
        self.assertIn("FULL_SCALE_SAMPLES", report["observations"])
        self.assertEqual(report["status"], "MEASURED")

    def test_dc_offset_and_silence_edges(self):
        report = probe.analyze(self.write(wav([0, 0, 8000, 8000, 0])))
        self.assertEqual(report["silence"]["leading_s"], 2 / 8000)
        self.assertEqual(report["silence"]["trailing_s"], 1 / 8000)
        self.assertIn("POSSIBLE_DC_OFFSET", report["observations"])

    def test_truncated_and_inconsistent_data_rejected(self):
        data = wav([100] * 8)
        self.rejected(data[:-2])
        altered = bytearray(data[:-2])
        struct.pack_into("<I", altered, 4, len(altered) - 8)
        self.rejected(altered)

    def test_empty_and_partial_frame_rejected(self):
        self.rejected(wav([]))
        self.rejected(wav([1, 2, 3], channels=2))

    def test_unsupported_formats_are_not_quality_failures(self):
        self.rejected(wav([0, 1], tag=3), "UNSUPPORTED")
        self.rejected(wav([0, 1], tag=65534), "UNSUPPORTED")
        self.rejected(b"OggS" + b"0" * 16, "UNSUPPORTED")

    def test_alignment_rate_and_duplicate_fmt_rejected(self):
        data = bytearray(wav([1, 2]))
        struct.pack_into("<I", data, 28, 123)
        self.rejected(data)
        self.rejected(wav([1, 2], extra=chunk(b"fmt ", b"x" * 16)))

    def test_bounded_preflight(self):
        self.write(wav([1, 2, 3, 4]))
        for options in ({"max_bytes": 4}, {"max_samples": 3}):
            with self.assertRaises(probe.ProbeError) as caught:
                probe.analyze(self.path, **options)
            self.assertEqual(caught.exception.status, "LIMIT_EXCEEDED")

    def test_nonfinite_and_bad_options(self):
        self.write(wav([1, 2]))
        for value in (float("nan"), float("inf"), -121, 1, True):
            with self.assertRaises(probe.ProbeError):
                probe.analyze(self.path, silence_dbfs=value)
        for value in (0, -1, True, 1.5):
            with self.assertRaises(probe.ProbeError):
                probe.analyze(self.path, max_samples=value)

    def test_padding_ancillary_chunks_and_missing_terminal_pad(self):
        data = wav([1, 2, 3], bits=8, extra=chunk(b"JUNK", b"abc"))
        report = probe.analyze(self.write(data))
        self.assertEqual(report["frames"], 3)
        no_pad = bytearray(data[:-1])
        struct.pack_into("<I", no_pad, 4, len(no_pad) - 8)
        report = probe.analyze(self.write(no_pad))
        self.assertIn("MISSING_FINAL_PAD", report["observations"])

    def test_cli_json_exit_codes_and_source_integrity(self):
        data = wav([100, -100] * 10)
        self.write(data)
        for args, code, status in (([], 0, "MEASURED"),
                                   (["--max-samples", "1"], 3, "LIMIT_EXCEEDED"),
                                   (["--silence-dbfs", "nan"], 2, "INVALID_INPUT")):
            result = subprocess.run([sys.executable, str(SCRIPT), str(self.path), *args],
                                    capture_output=True, text=True, check=False)
            self.assertEqual(result.returncode, code, result.stderr)
            report = json.loads(result.stdout)
            self.assertEqual(report["status"], status)
            if code == 0:
                self.assertEqual(report["sha256"], hashlib.sha256(data).hexdigest())
            self.assertEqual(self.path.read_bytes(), data)

    def test_missing_file_and_directory(self):
        for path in (self.path, Path(self.temp.name)):
            with self.assertRaises(probe.ProbeError):
                probe.analyze(path)


if __name__ == "__main__":
    unittest.main()
