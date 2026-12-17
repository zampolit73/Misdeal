# Act II · Knight clearance V26 · 2026-12-17

F6 **res://scenes/dev/act2_clearance_v26.tscn**. Compare both grain road fights with [V25](../v25/README.md). The Knight keeps a curved route until both his current and intended horizontal positions clear the ranged heroes. The shield can follow depth during mutual targeting. A shared block centers the Knight name on his HP bar during combat. Only isolated review scenes changed.

| Hz | Road V25 | Road V26 | Granary V25 | Granary V26 | Drift V25 | Drift V26 |
|---|---:|---:|---:|---:|---:|---:|
| 30 | 34 | 0 | 258 | 0 | 1270 | 0 |
| 60 | 60 | 0 | 489 | 0 | 2430 | 0 |
| 120 | 128 | 0 | 987 | 0 | 4628 | 0 |

Each shared opaque sample (alpha at least 0.5) counts once per living hero pair per tick. First three ROOM columns split Knight/Ranger, Knight/Mage and Ranger/Mage. Last three track medic label against rings or bodies, bar against bodies and block against captions. CAPTION counts visible Knight ticks where name and HP centers differ horizontally by over eight project pixels. CONTACT lines are distances between origins, not weapon tips.

All three medic checks are clean. At each rate 46 Knight strikes were recorded. Maximum drawn center distances are 86.8, 89.1 and 86.3 px respectively vs 80.8 px in V25. Opponents now step toward the Knight for close attacks. Check weapon tips and the new medic placement in Windows F6 before adoption. Campaign unchanged.

[Code](https://github.com/zampolit73/Misdeal/commit/ab2d875bb13b4d04b6cae574a187a5fb74b6ca2d) · [CI](https://github.com/zampolit73/Misdeal/actions/runs/50037461136) · [Archive](https://github.com/zampolit73/Misdeal/actions/runs/50037461136/artifacts/17106314465) (7 days). sha256:f06fb2c0a2a2f469d9caaaa11ec61d1952fb0efb713296c3c5bcba567ec19f04.

Godot 4.7.2 Linux, seed 283, formation 0. Nine party orders per room. 54 headless pairs matched over 33556 ticks at [30](trace-30.log), [60](trace-60.log) and [120 Hz](trace-120.log). Native replays use the full party at [1280](1280/capture.log) and [960](960/capture.log). Windows and campaign not tested.

[48 stills](frames.sha256) and [four clips](clips.sha256). Replay [verification](verify26.py) with V25 extracted in flank/ and V26 in clearance/. Checks RGB hashes, the 108-frame V25 prefix, formation parity and stills. Clips cover 141 frames each at 30 fps. Peak is zero-based. RGB deltas above 8 count as visible changes.

    sack_under_canvas min_y 195 max_y 514 frames >8 140 peak 140 pixels 19088
    sealed_granary min_y 177 max_y 553 frames >8 140 peak 133 pixels 24653
