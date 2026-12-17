# Act II · Grain roads V23 · 2026-12-17

F6 `res://scenes/dev/act2_grain_v23.tscn`. Both controls use the [approved V7 plates](../grain_v7.md) directly from the road deck. Their original SHA-256 values still match main at 9ce6a603922b5126f82d2f91232be1e9a6f8a27a. No new assets. V23 uses a backdrop material and draw commands driven by the combat clock. Sack under Canvas has diagonal rain, cool reflected skylight on the mud and rings along the existing wheel rut. Sealed Granary has light from the threshold, chaff and a moving break in the clouds. The isolated review does not change the campaign or import other encounters’ visual lanes.

[Code](https://github.com/zampolit73/Misdeal/commit/3a18186bdd6516ddfdf6a425bde13cb67876dcc0) · [CI](https://github.com/zampolit73/Misdeal/actions/runs/50020566848) · [Clips and stills](https://github.com/zampolit73/Misdeal/actions/runs/50020566848/artifacts/17100272545) (7 days). Archive sha256:9b0b4c9b21857b68c8e4d0e8e7d04ad491bfc5c425941370bbbc3e5a0db055ee.

Godot 4.7.2 Linux. Seed 283, formation 0, nine party orders per room. 54 headless pairs matched over 33556 ticks at [30](trace-30.log), [60](trace-60.log) and [120 Hz](trace-120.log). Checks include HP, slot targets, contacts, actions, positions, completion and the text, position, size and lane offsets of floating labels. The F6 menu opens both cards and returns. See [1280](1280/capture.log) and [960](960/capture.log) for full party native replays. No Windows verification.

[48 stills](frames.sha256) and [four lossless clips](clips.sha256) verified. Planning images match at both sizes. The first 108 frame pairs per encounter cover 3.6 seconds at 30 fps. Min/max y are bounds of RGB differences (720/0 means none). Counts use any channel difference above 8 out of 255. Peak is a zero-based frame index. Run [verification](verify23.py) with the extracted archive in grain/.

```
sack_under_canvas min_y 178 max_y 719 frames >8 104 peak 37 pixels 330517
sealed_granary min_y 180 max_y 693 frames >8 105 peak 97 pixels 426921
```

[Development inventory](inventory.log) records remaining legacy warnings.

## Next staging check

At 960×540 tick 120 (2.0 seconds) compare act2_sealed_granary_before_120.png and act2_sealed_granary_after_120.png. The field medic caption runs into the crossbowman's foot ring. The weather pass preserves that geometry. Start with this frame and measure medic label vs. crossbowman explicitly. The inherited ROOM columns for identical shooters do not measure this pair. Different-role enemy and ally sprite intersection counts match before and after at every tested rate.
