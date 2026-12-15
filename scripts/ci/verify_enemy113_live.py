"""Permanent evidence-scoped recovery gate for the eleven accepted 11.3/11.4 routes."""
from collections import Counter
from verify_enemy103_live import fingerprint

ROLES = set(["ash_scrivener","bone_marionette","bone_shepherd","bone_warden","crypt_guard","lantern_archer","oil_acolyte","ossuary_lamb","pallbearer","plague_alchemist","road_spearman","unstable_homunculus","road_field_medic"])
EXPECTED = {
  "medic_solo": {
    "frames": 1115,
    "gameplay_sha256": "ba3e808676d9037364ce37c653939ae6ad0ec7b488cca91738920cff2dbf98c5",
    "forward": {"road_field_medic": 2}
  },
  "bone_shepherd": {
    "frames": 571,
    "gameplay_sha256": "fa6ced9d91099c92c967874456b5066a679f41cea29ca34ff5e77bdc09c50f10",
    "forward": {
      "ossuary_lamb": 10,
      "bone_shepherd": 5
    }
  },
  "bone_warden": {
    "frames": 1279,
    "gameplay_sha256": "7f2c128723a33819ca5c4019f11d37bd2a5b8ee819bc9f1a4cf1eb61cbc4e4d0",
    "forward": {
      "bone_warden": 27
    }
  },
  "broken_signpost": {
    "frames": 472,
    "gameplay_sha256": "fbd3ff4abdaae9ed67ea0d277f8a1297e8722bd9f0361d877ac13e222fa0abd7",
    "forward": {
      "road_spearman": 5
    }
  },
  "court_solo": {
    "frames": 949,
    "gameplay_sha256": "22060fcbfc34e8d23f12f9859af54e23e12121483f1cf5df02a35c39a5dded99",
    "forward": {
      "ash_scrivener": 5
    }
  },
  "crypt_guard": {
    "frames": 784,
    "gameplay_sha256": "a584fd2d044102a8ab5cc702421e214fff3a5c1ec615bf44872adc7c68794ff8",
    "forward": {
      "crypt_guard": 15
    }
  },
  "defiled_laboratory": {
    "frames": 644,
    "gameplay_sha256": "85c21aebcba0d603f9e487207a3ccacf0460438c3cc7e87e0d8a5f9e63ca71bd",
    "forward": {
      "unstable_homunculus": 20
    }
  },
  "funeral_procession": {
    "frames": 693,
    "gameplay_sha256": "78db7c57513f0578c72e985e00f5467024108af9e55a6a8484116deb05ba6958",
    "forward": {
      "pallbearer": 20
    }
  },
  "lab_solo": {
    "frames": 974,
    "gameplay_sha256": "7d9a469bfac70bb07aabe798d986e5d4b22931c13cd4322b5a66f474147f999e",
    "forward": {
      "unstable_homunculus": 5,
      "plague_alchemist": 10
    }
  },
  "lantern_solo": {
    "frames": 1036,
    "gameplay_sha256": "e47ab89673a854da2a8b5b0c6113628ceaca340cfbde7cf2300cdafcab20d758",
    "forward": {
      "oil_acolyte": 5,
      "lantern_archer": 5
    }
  },
  "threadbare_theatre": {
    "frames": 713,
    "gameplay_sha256": "87437ea9af51e7659dd69cdb14c2d7fc9b84e18f1af8011579005badc5d2077c",
    "forward": {
      "bone_marionette": 23
    }
  }
}


# Fixed 60 Hz, seed 713, upgraded trio. Durations include real hit-stop.
# Keep the retained contact frames and all 27 moving recovery checks.
WARDEN_LEADS = {
    # contact: (raise frames, overhead frames)
    499: (4, 4), 572: (11, 5), 644: (13, 5), 714: (13, 5), 784: (11, 5),
    854: (8, 8), 902: (10, 5), 951: (8, 5), 1061: (8, 5), 1111: (8, 9),
    1157: (8, 5),
}


def _verify_warden_leads(rows):
    attacks = [r["engine_frame"] for r in rows
               if r["type"] == "attack" and r["actor"]["role"] == "bone_warden"]
    assert attacks == list(WARDEN_LEADS), ("Warden contacts", attacks)
    expected = {}
    for frame, (raised, overhead) in WARDEN_LEADS.items():
        for i in range(frame - raised - overhead, frame):
            expected[i] = 0 if i < frame - overhead else 1
    observed = {}
    contacts = []
    for p in rows:
        if p["type"] != "pose" or p["role"] != "bone_warden":
            continue
        f = p["engine_frame"]
        if f in WARDEN_LEADS:
            assert (p["displayed_anim"], p["displayed_cel"]) == ("attack", 3), p
            contacts.append(f)
        if p["displayed_anim"] == "attack" and p["displayed_cel"] < 3:
            assert p["alive"] and p["visible"] and p["polished"] and p["combat_started"], p
            assert f in expected and expected[f] == p["displayed_cel"], ("unexpected Warden lead", p)
            observed[f] = p["displayed_cel"]
    assert contacts == attacks and observed == expected, ("missing Warden pose", expected.keys() - observed.keys())
    return expected


def _verify_marionette_attacks(rows):
    # Seed 713 at 60 Hz. Two different actors strike the Mage. Bind the
    # preparation and contact to the actual attacker, never its sibling.
    attacks = [r for r in rows if r["type"] == "attack" and r["actor"]["role"] == "bone_marionette"]
    assert [r["engine_frame"] for r in attacks] == [279, 406], attacks
    assert len({r["actor"]["id"] for r in attacks}) == 2, attacks
    expected = {}
    for attack, holds in zip(attacks, ((5, 3, 7, 4), (3, 3, 4, 7))):
        assert attack["victim"]["role"] == "mage", attack
        frame = attack["engine_frame"] - sum(holds[:3])
        for cel, duration in zip((1, 2, 4, 5), holds):
            for _ in range(duration):
                expected[attack["actor"]["id"], frame] = cel
                frame += 1
    seen = set()
    for pose in rows:
        if pose["type"] != "pose" or pose["role"] != "bone_marionette" or pose["displayed_anim"] != "attack":
            continue
        key = pose["id"], pose["engine_frame"]
        assert pose["alive"] and pose["visible"] and pose["polished"] and pose["combat_started"], pose
        assert key not in seen and expected.get(key) == pose["displayed_cel"], ("unexpected puppet pose", pose)
        seen.add(key)
    assert seen == expected.keys(), ("missing puppet pose", expected.keys() - seen)


def _verify_priest_lift(rows):
    # Recorded Procession at 60 Hz. The Ranger hits during the lift.
    casts = [r for r in rows if r["type"] == "attack" and r["actor"]["role"] == "funeral_priest"]
    assert len(casts) == 1 and casts[0]["engine_frame"] == 443 and casts[0]["victim"]["role"] == "mage"
    uid = casts[0]["actor"]["id"]
    assert any(r["type"] == "attack" and r["engine_frame"] == 441 and r["actor"]["role"] == "ranger"
               and r["victim"]["id"] == uid for r in rows)
    poses = [p for p in rows if p["type"] == "pose" and p["id"] == uid]
    expected = {f: cel for start, end, cel in [(429, 435, 1), (435, 443, 2), (443, 449, 3), (449, 454, 4)]
                for f in range(start, end)}
    displayed = [p for p in poses if p["displayed_anim"] == "attack"]
    assert len(displayed) == len(expected)
    for p in displayed:
        frame = p["engine_frame"]
        assert p["visible"] and p["alive"] and p["polished"] and p["combat_started"], p
        assert expected.pop(frame, None) == p["displayed_cel"], ("unexpected censer pose", p)
        if frame in (441, 442):
            assert p["anim"] == "hit", ("lost incoming hit", p)
    assert not expected, ("missing censer pose", expected)


def verify_enemy113_live(rows, route, native):
    if route not in EXPECTED:
        return {}
    expected = EXPECTED[route]
    assert int(native["frames"]) == expected["frames"], (route, native)
    assert fingerprint(rows) == expected["gameplay_sha256"], (route, "retained gameplay drift")
    if route == "threadbare_theatre":
        _verify_marionette_attacks(rows)
    elif route == "funeral_procession":
        _verify_priest_lift(rows)
    leads = _verify_warden_leads(rows) if route == "bone_warden" else {}
    counts, latch = Counter(), {}
    for p in rows:
        if p["type"] != "pose" or p["team"] != 1 or p["role"] not in ROLES:
            continue
        uid = p["id"]
        if not p["alive"] or p["anim"] != "hit":
            latch.pop(uid, None)
            continue
        elapsed = p["state_elapsed"]
        if uid in latch and elapsed < latch[uid]:
            latch.pop(uid)
        forward = (p["polished"] and p["visible"] and p["combat_started"] and p["moving"]
                   and not p["attacking"] and elapsed >= 0.1849 and abs(p["dx"]) > 0.65
                   and abs(p["dx"]) > abs(p["dy"]) * 0.55
                   and p["facing_left"] == (p["dx"] < 0))
        # Only a verified Warden preparation may replace recovery. In the
        # final approach this covers 1150–1154, never a contact or a recoil.
        lead = leads.get(p["engine_frame"]) if p["role"] == "bone_warden" else None
        recovery = ("attack", lead) if lead is not None else ("walk", 0)
        if forward:
            assert (p["displayed_anim"], p["displayed_cel"]) == recovery, (route, p)
            counts[p["role"]] += 1
            latch[uid] = elapsed
        if uid in latch:
            assert (p["displayed_anim"], p["displayed_cel"]) in (recovery, ("idle", 0)), (route, "replayed recoil", p)
            latch[uid] = elapsed
    assert dict(counts) == expected["forward"], (route, counts)
    return {"moving_recovery_samples": dict(counts), "recoil_replays": 0, "gameplay_sha256": expected["gameplay_sha256"]}
