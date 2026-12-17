# Act II · Field medic V24 · 2026-12-17

F6 `res://scenes/dev/act2_granary_v24.tscn`. Use the full party on Sealed Granary. Compare tick 120 at 960×540 with [V23](../v23/README.md). From formation through combat, the medic name and HP bar share the existing joined caption allocator. Reserve the living fighters' painted bounds and foot rings only during this placement. Other readouts can move to clear the resulting block. No changes to weather, team positions, portraits, imported assets or campaign.

[Code](https://github.com/zampolit73/Misdeal/commit/47539e992378056e4696248448b3fd34b2fbe3e4) · [CI](https://github.com/zampolit73/Misdeal/actions/runs/50024540746) · [Clips and stills](https://github.com/zampolit73/Misdeal/actions/runs/50024540746/artifacts/17101983499) (7 days). Archive sha256:6dcc14339707c026ec312d5e8cdbd5d415db074652bfb4f6aa820932cf61d25a.

Godot 4.7.2 Linux. Seed 283, formation 0, nine party orders per room. 54 headless pairs matched over 33556 ticks at [30](trace-30.log), [60](trace-60.log) and [120 Hz](trace-120.log). Checks include HP, slot targets, contacts, actions, positions, completion and floating text, its anchor and fade clock. Caption lane offsets can change. The F6 menu opens both cards and returns. See [1280](1280/capture.log) and [960](960/capture.log) for full party native replays. No Windows verification.

[48 stills](frames.sha256) and [four lossless clips](clips.sha256) verified. The formation comparison checks that Sealed Granary already uses the new layout at both sizes. Sack under Canvas is unchanged at both sizes and across all 108 clip frames. The first 108 frame pairs per encounter cover 3.6 seconds at 30 fps. Min/max y are bounds of RGB differences (720/0 means none). Counts use any channel difference above 8 out of 255. Peak is a zero-based frame index. Run [verification](verify24.py) with the extracted archive in granary/.

```
sack_under_canvas min_y 720 max_y 0 frames >8 0 peak 0 pixels 0
sealed_granary min_y 349 max_y 553 frames >8 108 peak 52 pixels 3420
```

[Development inventory](inventory.log) records remaining legacy warnings.

## Medic checks

[The first pass](https://github.com/zampolit73/Misdeal/actions/runs/50022816598) joined the two controls only in combat. It left one name vs. body or ring collision sample per party. The second pass reserves the same block during deployment.

| Hz | Medic visible | Both alive | Name vs. crossbow ring | Name vs. other body or ring | HP vs. other body | Block vs. other name or HP |
|---|---:|---:|---:|---:|---:|---:|
| 30 | 1834 → 1834 | 1834 → 1834 | 1030 → 0 | 1141 → 0 | 95 → 0 | 0 → 0 |
| 60 | 3580 → 3580 | 3580 → 3580 | 2031 → 0 | 2224 → 0 | 171 → 0 | 0 → 0 |
| 120 | 7120 → 7120 | 7120 → 7120 | 4054 → 0 | 4431 → 0 | 338 → 0 | 0 → 0 |

Each pair compares V23 with V24 over nine party orders using formation 0. Each column counts ticks with a hit once, irrespective of how many actors intersect. The ring test checks the label rectangle against a filled ellipse including the stroke. Body tests sample transformed sprite alpha at 0.5. HP includes the badge. These figures measure the medic only. Other actors may still overlap each other.
