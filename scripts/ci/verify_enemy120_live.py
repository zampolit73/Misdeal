"""Preserve native-proven stop poses without changing the logical gait clock."""
from collections import Counter
from math import hypot

from verify_enemy103_live import fingerprint

ROLES = {"road_deserter_crossbow", "royal_deserter_shield", "road_firepot"}
# Native pair 47538379215: exact retained frame spans (inclusive).
EXPECTED = {
    "medic_solo": (1115, "ba3e808676d9037364ce37c653939ae6ad0ec7b488cca91738920cff2dbf98c5", "road_deserter_crossbow", 914, 922),
    "two_uniforms": (912, "0a61dcf55c634cc783cb69251dd068a3c6aeaf56f5327de8c15ca09aeb77b55d", "road_deserter_crossbow", 762, 770),
    "gart": (1421, "3d5c2ba8e970f7af87070caed78c38c0d52f81fac309b69ad02cf73e1f9e95b1", "road_deserter_crossbow", 1223, 1228),
    "scout_solo": (861, "ec451f812c395f11ccf68c9669979cd14e5e3b6e4e37b450d0a9248a61ca7605", "royal_deserter_shield", 642, 650),
    "firepot_trio": (922, "e481c4824adc29dc1b91322cc33f2e9f8d3875c93d189690552a5fd07ba4a69b", "road_firepot", 786, 794),
}


def verify_enemy120_live(rows, route, native):
    if route not in EXPECTED:
        return {}
    frames, gameplay_hash, role, first, last = EXPECTED[route]
    assert int(native["frames"]) == frames, (route, native)
    assert fingerprint(rows) == gameplay_hash, (route, "retained gameplay drift")
    stationary = Counter()
    settled = []
    for p in rows:
        if p["type"] != "pose" or p["team"] != 1 or p["role"] not in ROLES:
            continue
        uid = p["id"]
        eligible = (p["alive"] and p["visible"] and p["combat_started"] and p["polished"]
                    and p["anim"] == "walk" and not p["moving"] and not p["attacking"]
                    and hypot(p["dx"], p["dy"]) < 0.20)
        stationary[uid] = stationary[uid] + 1 if eligible else 0
        if not eligible:
            continue
        if stationary[uid] < 3:
            assert p["displayed_anim"] != "idle", (route, "premature settle", p)
            continue
        if p["displayed_anim"] == "walk":
            assert p["displayed_cel"] == 0, (route, "frozen extended walk", p)
        elif p["displayed_anim"] == "idle":
            assert p["displayed_cel"] == 0, (route, "incorrect settled pose", p)
            settled.append((p["role"], p["engine_frame"]))
        # Authored wind-up (attack) is deliberately not replaced.
    assert settled == [(role, frame) for frame in range(first, last + 1)], (route, settled)
    return {"settled_role": role, "settled_samples": len(settled),
            "first_engine_frame": first, "last_engine_frame": last,
            "gameplay_sha256": gameplay_hash}
