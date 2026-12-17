# Act II · Sole contact V20 · 2026-12-17

F6 `res://scenes/dev/act2_sole_v20.tscn`. Compare the Knight moving past the party and the shooters backing away. Both sides keep [V19](../v19/README.md) lighting, pose shadows, wind and visual paths. V19 emits marks every 38 displayed pixels. V20 samples the widest lower silhouette near the authored sole line and the opposite half-cycle, checks the actual displayed walk texture, and places a fading scuff near its leading edge. This is a heuristic, not hand-authored foot markers. Review boots, loose hems and retreating poses before adoption. No new imports, RNG, combat or campaign changes.

[Code](https://github.com/zampolit73/Misdeal/commit/c3666c26e428b08988c2cd1167a4ca79c56b4a5a) · [CI](https://github.com/zampolit73/Misdeal/actions/runs/50000583990) · [Clips and stills](https://github.com/zampolit73/Misdeal/actions/runs/50000583990/artifacts/17090069764) (7 days). Archive sha256:e9be3d08bca7e5986a1ae9a7d6b29724a27ae21bc937023919100a20593fc104.

Godot 4.7.2 Linux. Seed 283, formation 0, nine party orders per room. 54 headless pairs matched over 31771 ticks at [30](trace-30.log), [60](trace-60.log) and [120 Hz](trace-120.log). Checks include HP, slot targets, contacts, actions, positions and completion. Both F6 menus launch and return. See [1280](1280/capture.log) and [960](960/capture.log) for full party native replays. No Windows verification.

| Log | Candidate fights | Marks | Held samples skipped | Reversal samples skipped |
|---|---:|---:|---:|---:|
| trace-30.log | 18 | 695 | 1121 | 6 |
| trace-60.log | 18 | 715 | 2231 | 2 |
| trace-120.log | 18 | 705 | 4637 | 3 |

Skipped counts measure actor ticks with a walk state but insufficient motion or a direction reversal. They do not count unique footsteps. Compare only within the same fixed rate.

[48 stills](frames.sha256) and [four lossless clips](clips.sha256) verified. Planning images match at both sizes. For each of 150 aligned frame pairs per room at 1280×720, min/max y include all RGB differences. Pixel totals count pixels with any channel difference above 8 out of 255. Peak is a zero-based frame index. Run [verification](verify20.py) with the extracted archive in sole/.

```
pine_marks min_y 319 max_y 540 frames >8 148 peak 25 pixels 702
white_dust min_y 319 max_y 551 frames >8 148 peak 21 pixels 1424
```

[Development inventory](inventory.log) records remaining legacy warnings.
