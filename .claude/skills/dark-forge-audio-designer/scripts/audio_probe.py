#!/usr/bin/env python3
"""Read-only, bounded integer PCM WAV measurements; not a listening/quality gate."""
from __future__ import annotations

import argparse
import hashlib
import json
import math
import os
from pathlib import Path
import stat
import struct
import sys

SCHEMA = "dark-forge.audio-probe.v1"
MAX_BYTES = 268435456
MAX_SAMPLES = 50000000


class ProbeError(Exception):
    def __init__(self, status: str, message: str):
        super().__init__(message)
        self.status = status


def fail(message: str, status: str = "INVALID_INPUT") -> None:
    raise ProbeError(status, message)


def db(value: float) -> float | None:
    return 20.0 * math.log10(value) if value > 0 else None


def pcm_header(stream, file_size: int) -> dict:
    header = stream.read(12)
    if len(header) < 12:
        fail("File is too short for a RIFF/WAVE header")
    if header[:4] != b"RIFF" or header[8:] != b"WAVE":
        fail("Only RIFF/WAVE integer PCM is supported", "UNSUPPORTED")
    end = struct.unpack_from("<I", header, 4)[0] + 8
    if end != file_size:
        fail("RIFF length does not match file size")
    fmt = None
    data = None
    missing_final_pad = False
    chunk_count = 0
    while stream.tell() < end:
        chunk_count += 1
        if chunk_count > 100000:
            fail("Too many RIFF chunks", "LIMIT_EXCEEDED")
        if end - stream.tell() < 8:
            fail("Truncated RIFF chunk header")
        chunk_id, length = struct.unpack("<4sI", stream.read(8))
        start = stream.tell()
        stop = start + length
        if stop > end:
            fail("RIFF chunk extends beyond file")
        if chunk_id == b"fmt ":
            if fmt is not None or length < 16:
                fail("Duplicate or incomplete fmt chunk")
            fmt = struct.unpack("<HHIIHH", stream.read(16))
        elif chunk_id == b"data":
            if data is not None:
                fail("Multiple data chunks are not supported", "UNSUPPORTED")
            data = (start, length)
        next_chunk = stop + length % 2
        # Some PCM writers omit only the terminal odd-byte pad. Do not skip
        # arbitrary interior bytes or accept a truncated audio payload.
        if next_chunk > end and stop == end:
            next_chunk = end
            missing_final_pad = True
        stream.seek(next_chunk)
    if fmt is None or data is None:
        fail("Missing fmt or data chunk")
    tag, channels, rate, byte_rate, alignment, bits = fmt
    if tag != 1:
        fail("Only format_tag=1 integer PCM is supported", "UNSUPPORTED")
    if channels < 1 or rate < 1:
        fail("Channel count and sample rate must be positive")
    if channels > 8 or bits not in (8, 16, 24, 32):
        fail("Supported PCM: 1-8 channels, 8/16/24/32 bit", "UNSUPPORTED")
    if alignment != channels * (bits // 8) or byte_rate != rate * alignment:
        fail("Inconsistent PCM block alignment or byte rate")
    if data[1] == 0 or data[1] % alignment:
        fail("Empty data or incomplete PCM frame")
    return dict(channels=channels, sample_rate_hz=rate, bits_per_sample=bits,
                frames=data[1] // alignment, data_offset=data[0],
                data_bytes=data[1], block_align=alignment,
                missing_final_pad=missing_final_pad)


def analyze(path: Path, *, max_bytes=MAX_BYTES, max_samples=MAX_SAMPLES,
            silence_dbfs=-60.0) -> dict:
    if (type(max_bytes) is not int or max_bytes < 1 or
            type(max_samples) is not int or max_samples < 1):
        fail("Resource limits must be positive integers")
    if (isinstance(silence_dbfs, bool) or not isinstance(silence_dbfs, (int, float))
            or not math.isfinite(silence_dbfs) or not -120 <= silence_dbfs <= 0):
        fail("silence_dbfs must be finite and between -120 and 0")
    path = Path(path)
    if not path.is_file():
        fail("Input must be an existing regular file")
    with path.open("rb") as stream:
        before = os.fstat(stream.fileno())
        if not stat.S_ISREG(before.st_mode):
            fail("Input must be a regular file")
        if before.st_size > max_bytes:
            fail("File exceeds max_bytes", "LIMIT_EXCEEDED")
        meta = pcm_header(stream, before.st_size)
        channels, frames = meta["channels"], meta["frames"]
        if frames * channels > max_samples:
            fail("PCM sample count exceeds max_samples", "LIMIT_EXCEEDED")
        bits = meta["bits_per_sample"]
        width, scale = bits // 8, 1 << (bits - 1)
        peak = [0] * channels
        sums = [0] * channels
        squares = [0] * channels
        rails = [0] * channels
        first = last = None
        mono_squares = 0.0
        leading = trailing = quiet_total = 0
        seen_signal = False
        silence_limit = (10.0 ** (silence_dbfs / 20.0)) * scale
        remaining = meta["data_bytes"]
        stream.seek(meta["data_offset"])
        while remaining:
            count = min(remaining, meta["block_align"] * 4096)
            raw = stream.read(count)
            if len(raw) != count:
                fail("Audio data changed or was truncated during analysis")
            remaining -= count
            for pos in range(0, count, meta["block_align"]):
                values = []
                for channel in range(channels):
                    offset = pos + channel * width
                    value = (raw[offset] - 128 if width == 1 else
                             int.from_bytes(raw[offset:offset + width], "little", signed=True))
                    values.append(value)
                    peak[channel] = max(peak[channel], abs(value))
                    sums[channel] += value
                    squares[channel] += value * value
                    rails[channel] += int(value == -scale or value == scale - 1)
                if first is None:
                    first = values
                last = values
                quiet = max(abs(v) for v in values) <= silence_limit
                quiet_total += int(quiet)
                if quiet:
                    trailing += 1
                    if not seen_signal:
                        leading += 1
                else:
                    trailing = 0
                    seen_signal = True
                if channels == 2:
                    mono_squares += ((values[0] + values[1]) / (2 * scale)) ** 2
        stream.seek(0)
        digest = hashlib.sha256()
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
        after = os.fstat(stream.fileno())
        if (before.st_size, before.st_mtime_ns, before.st_ctime_ns) != (
                after.st_size, after.st_mtime_ns, after.st_ctime_ns):
            fail("Input changed during analysis; retry on a stable copy")
    observations = []
    if meta["missing_final_pad"]:
        observations.append("MISSING_FINAL_PAD")
    if max(peak) == 0:
        observations.append("ZERO_SIGNAL")
    elif not seen_signal:
        observations.append("BELOW_SILENCE_THRESHOLD")
    if sum(rails):
        observations.append("FULL_SCALE_SAMPLES")
    results = []
    for channel in range(channels):
        rms = math.sqrt(squares[channel] / frames) / scale
        dc = sums[channel] / (frames * scale)
        results.append(dict(channel=channel + 1,
                            sample_peak_dbfs=db(peak[channel] / scale),
                            rms_dbfs=db(rms), dc_offset=dc,
                            full_scale_samples=rails[channel],
                            boundary_step_dbfs=db(abs(last[channel] - first[channel]) / scale)))
    if any(abs(item["dc_offset"]) > 0.01 for item in results):
        observations.append("POSSIBLE_DC_OFFSET")
    mono = None
    if channels == 2:
        rms_mono = math.sqrt(mono_squares / frames)
        rms_stereo = math.sqrt(sum(squares) / (frames * channels)) / scale
        ratio = rms_mono / rms_stereo if rms_stereo else None
        mono = dict(rms_dbfs=db(rms_mono),
                    rms_relative_to_stereo_db=db(ratio) if ratio is not None else None)
        if rms_stereo > 0 and ratio < 10 ** (-12 / 20):
            observations.append("STEREO_MONO_CANCELLATION")
    rate = meta["sample_rate_hz"]
    return dict(schema=SCHEMA, status="MEASURED", path=str(path.resolve()),
                sha256=digest.hexdigest(), file_bytes=before.st_size,
                format="RIFF_WAVE_INTEGER_PCM", channels=channels,
                sample_rate_hz=rate, bits_per_sample=bits, frames=frames,
                duration_s=frames / rate, channel_metrics=results,
                silence=dict(threshold_dbfs=silence_dbfs, quiet_frames=quiet_total,
                             leading_s=leading / rate, trailing_s=trailing / rate),
                stereo_to_mono=mono, observations=observations,
                not_measured=["LUFS", "true_peak", "perceptual_quality",
                              "loop_seamlessness", "engine_runtime"])


def positive_int(text: str) -> int:
    try:
        value = int(text)
    except ValueError as error:
        raise argparse.ArgumentTypeError("must be a positive integer") from error
    if value < 1:
        raise argparse.ArgumentTypeError("must be a positive integer")
    return value


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("path", type=Path)
    parser.add_argument("--max-bytes", type=positive_int, default=MAX_BYTES)
    parser.add_argument("--max-samples", type=positive_int, default=MAX_SAMPLES)
    parser.add_argument("--silence-dbfs", type=float, default=-60.0)
    args = parser.parse_args(argv)
    try:
        result = analyze(args.path, max_bytes=args.max_bytes,
                         max_samples=args.max_samples, silence_dbfs=args.silence_dbfs)
        code = 0
    except ProbeError as error:
        result = dict(schema=SCHEMA, status=error.status, error=str(error))
        code = 2 if error.status == "INVALID_INPUT" else 3
    except (OSError, ValueError, struct.error) as error:
        result = dict(schema=SCHEMA, status="INVALID_INPUT", error=str(error))
        code = 2
    print(json.dumps(result, ensure_ascii=False, allow_nan=False, indent=2))
    return code


if __name__ == "__main__":
    sys.exit(main())
