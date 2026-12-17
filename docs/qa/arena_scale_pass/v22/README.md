# Act II · White Dust damage V22 · 2026-12-17

F6 `res://scenes/dev/act2_damage_v22.tscn`. [V21](../v21/README.md) identified the fading −9 on chalk at 2.30 s. Compare tick 138 from the full party run. Only negative readouts in White Dust receive the revised local alpha after the stage pass. The original anchor tween retains its rise, lane release at 0.12 and end. The new curve holds full opacity down to 0.36 then blends back into the original tail. No new imports, combat or campaign changes.

[Code](https://github.com/zampolit73/Misdeal/commit/b2a70f4664614e349ca31868fb1ab46055f96329) · [CI](https://github.com/zampolit73/Misdeal/actions/runs/50018552788) · [Clips and stills](https://github.com/zampolit73/Misdeal/actions/runs/50018552788/artifacts/17099518536) (7 days). Archive sha256:717eb5da92e931010f58b32585297fa97a72e01da1d60f066e427879f80ae196.

Godot 4.7.2 Linux. Seed 283, formation 0, nine party orders per room. 54 headless pairs matched over 31771 ticks at [30](trace-30.log), [60](trace-60.log) and [120 Hz](trace-120.log). Checks include HP, slot targets, contacts, actions, positions, completion and the text, position, size and lane offsets of floating labels. Both F6 menus launch and return. See [1280](1280/capture.log) and [960](960/capture.log) for full party native replays. No Windows verification.

[48 stills](frames.sha256) and [four lossless clips](clips.sha256) verified. Planning images match at both sizes. All 150 Pine Marks control frames match exactly. Min/max y are bounds of RGB differences (720/0 means none). Counts use any channel difference above 8 out of 255. Peak is a zero-based frame index. Tick 138 brightness percentiles compare the same small region around −9 before then after, using weighted RGB in 8-bit display space. Run [verification](verify22.py) with the extracted archive in damage/.

```
pine_marks min_y 720 max_y 0 frames >8 0 peak 0 pixels 0
white_dust min_y 236 max_y 401 frames >8 67 peak 55 pixels 299
960 changed box 459 240 471 250
960 dark edge p05, median, p95 [112.9  169.74 189.86]
960 dark edge p05, median, p95 [ 96.72 169.71 189.86]
1280 changed box 612 318 629 333
1280 dark edge p05, median, p95 [103.23 170.25 189.51]
1280 dark edge p05, median, p95 [ 79.11 170.31 189.51]
```

[Development inventory](inventory.log) records remaining legacy warnings.

At 2.30 s the −9 anchor alpha stays 0.365079. Combined label opacity rises from 0.634 to 1.000. All differences in this frame fit inside x459–471, y240–250 at 960 and x612–629, y318–333 at 1280. The final fade is deliberately shorter. Assess at normal speed before adoption.
