# Armory combat 1.1 · staging review

2026-12-15 · F6 only on `qa/armory-combat-1`. [Combat 1.0](ARMORY_COMBAT_1.md) remains available. B and C use the same interruptible swing. The earlier A/B comparison tested the rules, whereas B/C tests the presentation.

## Play

Run `scenes/dev/qa_hub.tscn` in Godot 4.7.2 with F6. Search `combat11`. Use «Все герои — trio», no upgrades, «Центр». Launch B, press T to replace the draft with the sample orders, then start. Press F8 to switch to C, use T again and start. Keep the heroes in their initial positions. F9 repeats and F10 returns to the hub. To compare «Нижняя линия», select that variant separately on each route.

Watch the Ranger at the interruption (3.32 s) and while the Knight passes (around 4.35 s). Check that the held armor never plays a strike on cancellation. Inspect the Mage's recovery and the Knight's last two contacts at normal speed.

## Design and isolation

- The view opens gradually as the ranks close. One transform projects actor roots, the clipped danger sector at sole height, the link and health anchors. The source drawings remain upright and at their existing scale. Draw depth follows the projected feet. The rendering callback disconnects on scene exit.
- Existing Ranger and Mage cels carry the draw, release and recovery. Position accents on contact and recoil use real attack and damage signals. The Armorer chooses the existing directional pose in the projected view. No additional strike, stop, delay or sound is scheduled.
- The projected view is confined to C. The existing Jack contour accepts an optional view with an identity default. No new sprites, audio, dependencies, save format or campaign encounter changes.
- The original renderer stays in B. The live F5 campaign has neither this view nor the experimental interrupt.

## Verification

[Staging and caption revision](https://github.com/zampolit73/Misdeal/commit/220189b4426daa219218db7d9eae4a2559f11a72) on top of 10e81165. The hub lists 512 routes. A separate input check sent T, F8, F9 and F10 through the viewport and passed 11 assertions. The original living forge replay still matched all four reference cases (9,868 checks).

The headless audit at 60 fps matched all 24 pairs (six rosters, two enemy layouts, two plans). It checked positions, targets, HP, attack cooldowns, hit stop, hazard state and timing at 11,286 corresponding steps. All 2,164 attack, HP-loss and audio-request events matched in order and time. There were 966 passing checks. A matching result at a given cadence does not establish identical outcomes across frame rates. The previous frame-rate dependency remains open.

### Native replay and caption correction

In the [first recording with the revised angle](https://github.com/zampolit73/Misdeal/actions/runs/49410373665), the Mage name jumped above the enemies near 4.92–5.53 s. Its position cleared every silhouette but could point at the wrong character. The previous layout kept names above y = 556 even when boots were below that line. C now measures the lower painted edge and searches for a free slot nearby, including the open floor down to y = 638. The original preparation layout remains in use while the floor transform is identity.

A local before/after check of the center trio measured the largest distance from the center of the Mage name to the foot anchor as 326 px before and 26 px after, rounded to whole pixels. These are sampled distances, which can vary slightly with pose. The native test checks that the distance stays under 65 px in this captured scenario.

[Final native capture 49411613399](https://github.com/zampolit73/Misdeal/actions/runs/49411613399) passed on 220189b4. The A/B control passed 453 checks. The B/C pair passed 451 checks, with 404 corresponding steps, 95 matching events and 408 captures including the four preparation and result stills. Both clips contain 202 combat frames at 1280×720 and 30 fps, recorded at fixed 60 simulation frames per second. The interruption occurred at 3.317 s in both. Both won in 6.733 s with 31.8 hero HP lost. All 14 control and 15 staging hashes verified. The renderer reported no V-Sync support. There were no exit resource warnings.

The recorded maximum Mage name distance was 15.5 px. Frame 166 shows the corrected name below the Mage. The Ranger name can still move farther when the Knight passes (maximum 125.6 px). Check those two labels during a real-time playtest. The owner review clip presents B, C and a synchronized half-speed detail starting at 13.47 s, without audio. The audio comparison measures requests only.

### How much of the actors is covered

The table below uses the standard Knight, Ranger, Mage lineup. These samples use Godot textures, the displayed pose, scale, flip and projected depth, sampled every second simulation frame. A point per 2×2 block with alpha ≥ 0.5 counts as painted. The fraction counts points covered by a nearer living actor divided by all painted points across the fight. Peak is the largest hidden fraction for one actor in one sample. This estimate excludes captions, effects, fading corpses and arena detail.

| Enemy layout | Plan | Samples per version | B covered | C covered | B peak | C peak |
|---|---|---:|---:|---:|---:|---:|
| Center | T | 202 | 11.02% | 1.61% | 72.31% | 48.09% |
| Center | Assault | 200 | 7.84% | 0.91% | 71.72% | 25.57% |
| Lower | T | 210 | 9.35% | 1.84% | 67.15% | 41.48% |
| Lower | Assault | 200 | 9.89% | 2.22% | 53.19% | 55.36% |

With T in the center, the Ranger went from 28.52% covered on average to 7.05%. At least half of the Ranger was hidden in 49 of 202 samples in B and none in C. The [first pass](https://github.com/zampolit73/Misdeal/actions/runs/49408299087) reduced overall overlap to 3.27% but still obscured 72.73% of one sprite at its peak. The revised angle reduced that peak to 48.09%. The per-role figures use the same point test, with totals grouped by visual role.

On the lower line with ordinary assault, the mean improves but the worst single overlap briefly increases. Check `bone_thrall` near 3.28 s. At least half of that actor was covered in two samples in C. This is the only case over 50% in these four C fights.

### Visibility across all 24 pairs

Using the same sampler on all six lineups at a fixed 60 fps produced 5,637 samples per version on seed 713. The covered fraction fell in every pair. Across all points it fell from 2,231,596 / 26,874,704 (8.30%) to 434,741 / 26,921,720 (1.61%). The mean of the 24 individual percentages fell from 7.86% to 1.52%. Peak overlap improved in 21 of 24 pairs. The three exceptions were solo Knight with T, solo Ranger with Assault, and the trio with Assault, all on the lower line.

Number of samples in which at least half of a living actor was occluded, summed across the runs where that actor appeared. One sample can include more than one actor.

| Role | B | C |
|---|---:|---:|
| Knight | 25 | 0 |
| Ranger | 71 | 0 |
| Mage | 19 | 1 |
| Jack | 269 | 0 |
| `bone_bailiff` | 13 | 0 |
| `crypt_guard` | 226 | 8 |
| `bone_thrall` | 160 | 109 |

Inspect solo Knight on the lower line with Assault at 4.25 s first. The `bone_thrall` is 97.23% occluded at that instant in C. The projection improves the aggregate significantly but can still hide an enemy. The sample counts above are a diagnostic of silhouette overlap, not a player readability score.

## Reproduce

```bash
XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --fixed-fps 60 --script res://scripts/dev/armory_choreography_audit.gd
XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --fixed-fps 60 --script res://scripts/dev/armory_choreography_audit.gd -- 4 0 focus
```

The last three arguments select roster index (0–5 in `PARTIES` order), formation (0 or 1) and plan (`focus` or `assault`). Repeat the second command over these combinations to collect all 24 pairs of STAGE_COVERAGE lines. The first command runs the entire matrix without the per-pixel sampling cost. The second also prints STAGE_DETAIL. Sum the covered and painted counts across rows before dividing to reproduce the weighted fraction. For the hero names, name_distance is the maximum sampled distance in pixels in C. The native job records both 1.0 and 1.1 with their real combat clocks, using a dummy audio driver.

### Fast shutdown

A local full run and some frame-rate checks intermittently reported WAV resources in use after a successful audit. Verbose output identified AudioStreamWAV and AudioStreamPlaybackWAV. [Test-only cleanup](https://github.com/zampolit73/Misdeal/commit/50f9bcf1162af938f860624b5a393774ca3da512) allows the Dummy mixer 16 more frames with a 10 ms real-time wait each, once after the final return to the hub. This runs outside the recordings and all measured steps. The full A/B audit (582 checks), full B/C audit (966) and four B/C focus checks at 30 and 144 fps across both layouts (42 each) then exited without the resource warning. The B/C matrix log matched the earlier clean run byte for byte.

## Remaining work

The license inventory output is unchanged from 1.0, including three existing shader issues. No distribution was attempted. Next check normal-speed readability with a player, the lower-line overlap, camera movement and back-row attack facing before considering any live integration. The main branch handoff remains separate.
