# Southern Road · Living paths V15

Isolated F6 test of two proposals. Open `res://scenes/dev/act2_living_paths_v15.tscn` in Godot 4.7.2 and choose a party and either arena. No campaign selection change.

The [V13 signpost](https://github.com/zampolit73/Misdeal/tree/aa65629cf2162fa62b3b260a258b2085a29a3ff1/docs/qa/arena_scale_pass/v13) is reused byte for byte. The V13 forest, V6 dust and V10 horn are read from the [V14 QA set](../v14/README.md). The asset inventory records SHA-256. All other additions are drawn at runtime. No external art.

The paired view uses the same plate in both frames. A disables the presentation study. B adds distant mist and leaves with a brighter V14 trap arc, or field light, grain and torn ribbons. The additional small-window checks keep V14 damage and scout cues. Wind follows the existing backdrop clock. No UV displacement, gameplay RNG or edits to the unit layer.

The capture job uses tick 999 as the planning image label. Other suffixes are simulation ticks at 60 Hz. Each 1280 track stores every other tick for four seconds. The 960 pass saves paired stills only.

## Native results · 2026-12-16

[Godot 4.7.2 run 49850953542](https://github.com/zampolit73/Misdeal/actions/runs/49850953542) passed on [b1edeb6d](https://github.com/zampolit73/Misdeal/commit/b1edeb6d5b75a5b2aae39c1b32935561a81510ea). [Original capture archive](https://github.com/zampolit73/Misdeal/actions/runs/49850953542/artifacts/17025466051), SHA-256 `347e44e30ea0512c3f2fa0af6f18b38305ce05352100e272604e814489d28fbf`. All [60 PNGs](frames.sha256), [4 lossless tracks](clips.sha256) and their [decoded RGB24 hashes](motion.sha256) verified. Still samples inside the four tracks agree with corresponding PNG pixels. The DEV inventory check reports 931 registered paths, eight existing warnings and zero errors.

[Simulation log](trace.log) uses seed 283 and formation 0. Six party permutations in each of four rooms matched the baseline deck on every one of 12,429 compared ticks in 24 pairs, including positions, HP, trap, wave and objective state. Both launches from the isolated preview and return to its menu passed. No Windows performance test or player approval is implied.

| Test | Observation |
|---|---|
| Snare, 1280 × 720 | At 1.30 s the armed arc measures 5.28 with V15 and 3.51 without the study on the same ground. The V14 reading was 4.58. The earlier campaign ground measured 4.89. |
| Wind, 1280 × 720 | Across 120 paired frames per arena, all pixel changes at y ≥ 295 are confined to the snare and slow indicator at x 582–727, y 478–535. The signpost battle has zero changes below the field. |
| White Dust, 960 × 540 | Four damage samples improved. At tick 104 the 95th to 5th percentile luminance ratio of the changed bounding box (582–606, 218–231) went from 2.51 to 5.72. |
| Signal Horn, 960 × 540 | The three countdown samples contain 303, 296 and 203 changed pixels. At tick 210 both frames are identical after the scout is gone. |

For the arc, compare the exposed right half every 3° from −90° to 90°. Take the floor of each coordinate for ellipses centred at (665,507) with radii (60,26) and (66,32). The median is over 61 ratios of brighter to darker linear sRGB relative luminance, adding 0.05 to both values. Damage uses that same luminance conversion on its own crop. These local diagnostics describe specific rendered samples.

Review the two scenes independently. The signpost crossbowman and spearman still partially overlap at tick 138. Keep that separate from the wind study. No change to the approved campaign backgrounds. On selection, transfer only chosen effects and art to the current production backdrop and deck, then recheck F5 and F6. Do not merge this entire QA branch.
