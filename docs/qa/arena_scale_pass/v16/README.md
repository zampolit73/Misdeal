# Southern Road · Broken Signpost V16

Open `res://scenes/dev/act2_crossing_v16.tscn` with F6. Pick Broken Signpost and the full party. Watch the two enemies around 2.30–3.50 s. Compare the [V15 baseline](../v15/README.md) with the same wind, field and textures. The forest option remains a control. No campaign selection or new art.

The far unit walks into a deeper lane. Its label sits above the bar. The pursuing Knight cuts inside, and the near guard shortens the apparent reach during that chase. The existing draw stage handles submission, depth, contact effects and fading bodies. A separate side position for rear damage keeps amber text off the wheat. Presentation offsets are excluded from AI, collision, targeting, hit resolution, reward and save data.

## Native and headless evidence · 2026-12-16

[Godot 4.7.2 job](https://github.com/zampolit73/Misdeal/actions/runs/49865842692) on [code 1932b188](https://github.com/zampolit73/Misdeal/commit/1932b18897f2db4c45bfd463ec7fd99797fbdadc). [Source captures](https://github.com/zampolit73/Misdeal/actions/runs/49865842692/artifacts/17031077150), ZIP SHA-256 `b2876931abc07546babc0f30a08947601adcdb733676ec8d61b43c9973335ebc`. Check [stills](frames.sha256), [tracks](clips.sha256) and [raw decoded RGB24](motion.sha256). Native [1280 × 720](1280/capture.log) and [960 × 540](960/capture.log) use 60 Hz simulation. Tick 999 labels deployment. Only 1280 includes continuous tracks, four seconds each sampled at 30 fps.

Seed 283, default formation. Each rate covers nine signpost parties and one trail control, each replayed twice. Compare simulation clock, backdrop time, phases, unit positions, HP, targeting, cooldown, pose state, facing, attack events and original damage anchors on each tick. The two sides use independent runs after a startup warmup. The first prototype had an initial clock mismatch at 30 Hz. Both clocks remain in the final assertions.

| Rate | Compared ticks | Both enemies alive | Sprite overlap | HP over other sprite | Name over other sprite |
|---|---:|---:|---:|---:|---:|
| 30 Hz | 1917 | 1083 | 415 → 0 | 295 → 0 | 325 → 0 |
| 60 Hz | 3788 | 2143 | 814 → 0 | 570 → 0 | 615 → 0 |
| 120 Hz | 7620 | 4274 | 1615 → 0 | 1140 → 0 | 1202 → 0 |

See the [30 Hz](trace-30.log), [60 Hz](trace-60.log) and [120 Hz](trace-120.log) logs. Each count is a simulation tick with at least one intersection between the two living signpost enemies in the 1280 × 720 layout. Sample texture alpha ≥ 0.5 at pixel centres through the sprite transforms, horizontal flip and draw offset. Health includes the badge. UI tests use rectangles, not glyph outlines. These are geometric diagnostics for this pair only. They do not measure other actors, contact quality, or frame rate on Windows.

Verified all 24 PNG and two MKV checksums and both decoded RGB digests. The five timed 1280 × 720 stills from each version match the corresponding video frames. Deployment remains pixel-identical across versions at both sizes. All changes in the 120 full-size frame pairs lie within x 424–1129 and y 239–552. The 960 × 540 sample at 2.30 s places −29 beside the rear unit on the road. The DEV inventory reports 931 registered paths, eight prior warnings and zero errors.

Keep the layout separate from the V13 art decision. For promotion, port only the selected encounter presentation to the current deck, recheck both approved and candidate backgrounds and run a campaign check. Do not merge this QA branch wholesale.
