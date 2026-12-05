"""Gate the opt-in Firepot footprint against independent 12.3 native recordings."""
import hashlib
import json
import math
import sys
from pathlib import Path
from verify_enemy103_live import fingerprint

EXPECTED = {'firepot_duo_front_pair': {'contacts': 1,
                            'frames': 670,
                            'full_trace_sha256': '53c40640f529ca2bbfd003f6cf3c9d56a58131521428c0fdbb8ae89cdc6d6af4',
                            'gameplay_sha256': 'dff2c12997e06a3ca43c1a553525f316aed418aadcfbb83d6784a9122e670eb2'},
 'firepot_duo_stagger': {'contacts': 1,
                         'frames': 708,
                         'full_trace_sha256': '64a0e05a96f7a1c560b8bb24a25b21bfacec59df4d93f9bdbc213bafc01575a5',
                         'gameplay_sha256': '3a4dae8a029dd006f85ef554792cafee505777f98da726de835f69a2b48376e6'},
 'firepot_trio_front_knight': {'contacts': 2,
                               'frames': 790,
                               'full_trace_sha256': '96c27ec82f2d9dbf4d4e39a25c8e240cd15e3fd2f19e2d5e353185ea87c4b022',
                               'gameplay_sha256': '24d9618c25a91de57cf0c834f7185bae612a80d5f0b4fc11181eb32640881896'}}

def digest(value):
    return hashlib.sha256(json.dumps(value, sort_keys=True, separators=(",", ":")).encode()).hexdigest()


def full_trace(rows):
    ids = {}
    def normalize(value):
        if isinstance(value, list):
            return [normalize(v) for v in value]
        if not isinstance(value, dict):
            return value
        return {k: (ids.setdefault(v, len(ids)+1) if v else 0)
                if k in ("id", "target_id", "rush_target_id", "marked_id") else normalize(v)
                for k, v in value.items()}
    return [normalize(r) for r in rows if r["type"] not in ("cue", "firepot_boundary_proof")]


def contacts(rows):
    result = {}
    for r in rows:
        if r["type"] != "attack" or r["actor"]["role"] != "road_firepot":
            continue
        f = r["engine_frame"]
        damage = [d for d in rows if d["type"] == "damage" and
                  d["engine_frame"] == f and d["actor"]["id"] == r["actor"]["id"] and d["amount"] > 0]
        if not any(d["victim"]["id"] == r["victim"]["id"] for d in damage):
            continue
        assert f not in result, "unexpected simultaneous Firepot contacts"
        x, y = r["victim"]["p"]
        result[f] = {"center": [x, y+36.0], "victims": sorted(d["victim"]["role"] for d in damage)}
    return result


def evidence(rows, candidate):
    hit = contacts(rows)
    assert hit
    proof = [r for r in rows if r["type"] == "firepot_boundary_proof"]
    samples = {r["engine_frame"]: r["marks"] for r in proof}
    frames = {r["engine_frame"] for r in rows if r["type"] == "special" and r["kind"] == "road"}
    assert samples and len(samples) == len(proof) and samples.keys() == frames, "missing postdraw evidence"
    observed = {f: [] for f in hit}
    for frame, marks in samples.items():
        assert not marks or candidate
        assert len(marks) <= 1  # these selected contacts are well separated
        for mark in marks:
            near = [f for f,c in hit.items() if 0 <= frame-f <= 21 and math.dist(mark["center"], c["center"]) < 0.05]
            assert len(near) == 1, ("false origin/timing", frame, mark)
            assert abs(mark["rmin"]-72.0) < 0.01 and abs(mark["rmax"]-72.0) < 0.01, mark
            assert mark["points"] == 48 and mark["closed"] and mark["inner_matches"], mark
            assert mark["scale"] == [1.0, 1.0] and mark["z"] == 0 and mark["relative"] and mark["actors_above"], mark
            assert 0.0 <= mark["alpha"] <= 1.0
            observed[near[0]].append((frame, mark["alpha"]))
    results = []
    for f, c in hit.items():
        values = observed[f]
        if candidate:
            assert 18 <= len(values) <= 22, (f, values)
            assert [v[0] for v in values] == list(range(f, f+len(values))), (f, values)
            assert all(a[1] >= b[1]-0.0001 for a,b in zip(values, values[1:])), values
            assert values[0][1] >= 0.90 and values[-1][1] <= 0.12, values
            assert f+len(values) in samples and not samples[f+len(values)], "no observed cleanup"
        else:
            assert not values
        results.append(dict(frame=f, **c, boundary_frames=len(values), final_frame=values[-1][0] if values else None))
    return results


def compare(a, b, route):
    expected = EXPECTED[route]
    base, cand = full_trace(a), full_trace(b)
    assert fingerprint(a) == fingerprint(b) == expected["gameplay_sha256"], "authoritative gameplay drift"
    assert base == cand and digest(base) == expected["full_trace_sha256"], "retained original telemetry drift"
    assert contacts(a) == contacts(b)
    before, after = evidence(a, False), evidence(b, True)
    assert len(before) == len(after) == expected["contacts"]
    return {"route": route, "gameplay_sha256": fingerprint(a), "full_trace_sha256": digest(base),
            "original_rows_per_side": len(base), "baseline": before, "candidate": after}


def main():
    root, route = Path(sys.argv[1]), sys.argv[2]
    dirs = [root/"baseline", root/"candidate"]
    rows = [[json.loads(s) for s in (d/"events.jsonl").read_text().splitlines()] for d in dirs]
    result = compare(*rows, route)
    reports = [json.loads((d/"report.json").read_text()) for d in dirs]
    assert reports[0]["native"] == reports[1]["native"]
    assert int(reports[0]["native"]["frames"]) == EXPECTED[route]["frames"]
    pcm = [hashlib.sha256((d/"mixer.wav").read_bytes()).hexdigest() for d in dirs]
    assert pcm[0] == pcm[1], ("mixer PCM changed", pcm)
    result.update(native=reports[0]["native"], pcm_sha256=pcm[0])
    (root/"comparison.json").write_text(json.dumps(result, indent=2)+"\n")
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
