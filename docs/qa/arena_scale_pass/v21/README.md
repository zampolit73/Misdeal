# Act II · Road light V21 · 2026-12-17

F6 `res://scenes/dev/act2_light_v21.tscn`. Watch the first five seconds at normal speed. Both sides keep [V20](../v20/README.md) walking marks, pose shadows, wind and visual paths. The V17 clearing calculation is shared. The new shader works on the backdrop only, using combat time. A diagonal path of warm light breaks into patches on Pine Marks. A moving cloud cools the quarry edges on White Dust. Compare with the same party and look for lost dark silhouettes near the far shooter. No new imports, RNG, actor tint, combat or campaign changes.

[Code](https://github.com/zampolit73/Misdeal/commit/8c81cc6f7288b850b680ddc9eddf7546a72dd33b) · [CI](https://github.com/zampolit73/Misdeal/actions/runs/50003950148) · [Clips and stills](https://github.com/zampolit73/Misdeal/actions/runs/50003950148/artifacts/17093635549) (7 days). Archive sha256:f86ae4630df81e893b8ecf84e5ae4e77a0122859147be7be56a34165a1e6a15a.

Godot 4.7.2 Linux. Seed 283, formation 0, nine party orders per room. 54 headless pairs matched over 31771 ticks at [30](trace-30.log), [60](trace-60.log) and [120 Hz](trace-120.log). Checks include HP, slot targets, contacts, actions, positions and completion. Both F6 menus launch and return. See [1280](1280/capture.log) and [960](960/capture.log) for full party native replays. No Windows or hardware GPU performance verification.

[48 stills](frames.sha256) and [four lossless clips](clips.sha256) verified. Planning images match at both sizes. For each of 150 aligned frame pairs per room at 1280×720, min/max y include all RGB differences. Pixel totals count pixels with any channel difference above 8 out of 255. Peak is a zero-based frame index. Run [verification](verify21.py) with the extracted archive in light/.

```
pine_marks min_y 183 max_y 694 frames >8 143 peak 34 pixels 270876
white_dust min_y 182 max_y 696 frames >8 144 peak 131 pixels 437928
```

[Development inventory](inventory.log) records remaining legacy warnings.

Control RGB hashes match both V20 candidate recordings. The upper 182 rows remained identical throughout. Review the fading −9 at tick 138 on White Dust at 960×540 before adoption. Its final low-alpha phase has little contrast against the sunlit road. The V20 label timings remain unchanged.
