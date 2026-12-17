# Act II · Ground contact V19 · 2026-12-17

F6 `res://scenes/dev/act2_ground_v19.tscn`. Watch the Knight cross the road and the crossbows retreat. Both sides keep [V18](../v18/README.md) gusts and staging. The new pass anchors projected poses at the same contact height as the team rings and uses the stage display coordinates. The forest light casts shorter shadows to the left, the quarry opening casts longer ones to the right. Fading scuffs use 38 px of displayed walking distance, independent of exact boot animation events. No new imports, RNG or campaign changes.

[Code](https://github.com/zampolit73/Misdeal/commit/1d92c053ceccc6d7f292e488d694d58a988ef030) · [CI](https://github.com/zampolit73/Misdeal/actions/runs/49957552508) · [Clips and stills](https://github.com/zampolit73/Misdeal/actions/runs/49957552508/artifacts/17073440626) (7 days). Archive sha256:b1c869bb754bdf0c0aecda99a2116226be5acc144678748a89eb518ad438add7.

Godot 4.7.2 Linux. Seed 283, formation 0, nine party orders per room. 54 headless pairs matched over 31771 ticks at [30](trace-30.log), [60](trace-60.log) and [120 Hz](trace-120.log). V17 checks include HP, slot targets, contacts, actions, positions and completion. Both F6 menus launch and return. See [1280](1280/capture.log) and [960](960/capture.log) for full party native replays. No Windows verification.

[48 stills](frames.sha256) and [four lossless clips](clips.sha256) verified. Planning images match at both sizes. For each of 150 aligned frame pairs per room at 1280×720, min/max y include all RGB differences. Pixel totals count channel differences above 8 out of 255. Peak is a zero-based frame index. Run [verification](verify19.py) with the extracted archive in ground/.

```
pine_marks min_y 319 max_y 548 frames >8 149 peak 18 pixels 2737
white_dust min_y 319 max_y 550 frames >8 149 peak 30 pixels 4991
```

Review contrast in motion before adoption. [Development inventory](inventory.log) records remaining legacy warnings.

Decoded RGB hashes of both control clips match the [V18](../v18/README.md) wind-on captures.
