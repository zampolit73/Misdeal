# Act II · Road wind V18 · 2026-12-17

F6 `res://scenes/dev/act2_wind_v18.tscn`. Watch the first five seconds below the party. Leaves turn and cast shadows on Pine Marks. Chalk drifts from the right across the foreground of White Dust. Each effect runs on combat time in a child of the backdrop. No new art imports or simulation RNG. [V17](../v17/README.md) supplies both plates and identical staging. The comparison uses wind disabled vs enabled. No campaign hookup.

[Code](https://github.com/zampolit73/Misdeal/commit/9d24386f1e6bab2b8a4dcf5b54837a4267ae0507) · [CI](https://github.com/zampolit73/Misdeal/actions/runs/49954454500) · [Lossless clips and stills](https://github.com/zampolit73/Misdeal/actions/runs/49954454500/artifacts/17071825299) (7 days). Archive sha256:5f4db73a6987e22531984c857a61596f0797a62aba6d940db07360017173a304.

Godot 4.7.2 Linux. Fixed seed 283, formation 0, nine party orders per room. 54 headless pairs matched over 31771 ticks at [30](trace-30.log), [60](trace-60.log) and [120 Hz](trace-120.log). The V17 state comparison includes HP, slot targets, contacts, actions, positions and completion. Both F6 menus launch and return. See [1280](1280/capture.log) and [960](960/capture.log) for full party native replays. No Windows verification.

[48 PNGs](frames.sha256) and [four clips](clips.sha256) verified. Planning images match at both sizes. For each of 150 aligned frame pairs per room at 1280×720, min/max y include all RGB differences. Pixel totals use a maximum channel change above 8 on an 8-bit scale. Peak is a zero-based frame number. See [verification script](verify.py) with the extracted archive in wind/.

```
pine_marks min_y 555 max_y 682 frames >8 149 peak 139 pixels 831
white_dust min_y 556 max_y 689 frames >8 145 peak 116 pixels 51199
```

Review whether the foreground motion reads at normal speed before adoption. [Development inventory](inventory.log) records remaining legacy warnings.
