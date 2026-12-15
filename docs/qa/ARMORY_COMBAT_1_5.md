# Armory combat 1.5 · hero choreography

2026-12-15 · F6 only · Godot 4.7.2 · `qa/armory-combat-1` · [Initial comparison 0065faed](https://github.com/zampolit73/Misdeal/commit/0065faed9d507a12a8638bfe5985afb9f62eceb1) · [Aligned D412 release 9a2b3093](https://github.com/zampolit73/Misdeal/commit/9a2b3093556bf324fd1161b08c2beabe92922814) · [Previous comparison](ARMORY_COMBAT_1_4.md)

## Replay

In the editor, open `scenes/dev/qa_hub.tscn` and run it with F6. Search `combat15`. Select the center formation and open F. F8 moves to G, F7 goes back, F9 restarts, F10 returns to the hub and F11 toggles the QA overlay. Reapply the same orders in each fresh scene. The paired recordings use seed 713, default deployment, no upgrades and 60 fixed simulation steps per second.

| Setup | What to compare |
|---|---|
| All three heroes, center, T before each start | Watch the first Mage pulse at 1.35 s and the longer preparation before the second at 2.65 s. The Ranger interrupts the sweep at 3.32 s. Watch the next shot and recovery at 4.13 s. |
| Knight alone, center, «Натиск», no T or B | Follow the shield, weight shift, contact and recovery at 7.07 and 7.90 s. |
| Ranger alone, center, «Натиск», no T | At 6.77–8.67 s, watch the draw, recoil, backward step and return between shots. |
| Knight alone, lower formation, «Натиск», B before each start | Confirm the partial guard and immediate counter. B only equips the trial Iron Rosary until the next reload. |
| Party 5 in the audit, hunt, both formations | Jack passes the Mage near 3.32 s on the lower line and the Knight near 5.08 s in the center. |

## Presentation

G extends the isolated F scene and reuses the approved six attack cels. An in-range cooldown or time to reach a living target supplies an estimate for anticipation. The estimate is recomputed every frame. Losing the target, an incoming hit or a death takes priority. The new follow-through requires positive HP loss on the primary victim at the recorded attack time. Splash damage cannot trigger extra pulses.

- **Knight.** The 0.40 s load uses up to 12 px of horizontal weight shift. F still supplies the impact cel and reach. A short steel edge and low grit accompany the plant. The weight settles by 0.43 s.
- **Ranger.** The bow rises over up to 0.32 s. The shot is followed by a brief recoil and a step of up to 21 px, returning by 0.40 s. The step carries the shadow and captions. It is suppressed on the active warning and impact. The shot still lands on the same simulation tick.
- **Mage.** Five small fragments converge on the painted crystal during a preparation of up to 0.59 s. A 0.23 s pulse starts on confirmed contact. The staff lowers through the original follow-through cels. Primary release marks use the projected crystal or bow location captured on the release frame.
- **Companion.** Heroes can lean up to 8 px away from Jack while crossing outside their load, hit reaction and first 0.28 s of contact. This leaves Jack's ground anchor, target, health, and any sweep unchanged.

The effect coordinates are authored for the approved D412 sprites as loaded by Godot. Actors on fallback atlases keep F’s poses and effects. Recheck the tip, grip and crystal if the attack art changes. No assets, encounter resources, saves, progression, combat statistics, sound cues or F5 routes changed.

## Reproduce the checks

Use a disposable Godot profile. From the repository root, run the following commands after import.

```bash
export XDG_DATA_HOME=$(mktemp -d)
godot --headless --path . --fixed-fps 60 --script res://scripts/dev/armory_choreography_audit.gd -- heroes extended
godot --headless --path . --fixed-fps 60 --script res://scripts/dev/armory_choreography_audit.gd -- heroes 0 1 guard
godot --headless --path . --fixed-fps 60 --script res://scripts/dev/armory_hero_anchor_audit.gd -- heroes 4 0 focus
godot --headless --path . --fixed-fps 60 --script res://scripts/dev/qa_hub_smoke.gd
```

The extended comparison ran 3,434 checks with zero failures. The six party presets used both formations for Assault and T. Parties 0, 3, 4 and 5 also used defense, hunt and staged orders in both formations. Each of 48 pairs matched on initial state, tick history, ordered events and result. That covers 25,049 corresponding ticks and 4,663 attack, HP-loss and requested-audio events. There were 137 Knight, 133 Ranger and 162 Mage attack requests on each side. The style counters sample only live presentation ticks, excluding the terminal frame. All 128,637 actor samples per side passed the lane and hazard checks.

| Measurement at 1280×720 | F | G |
|---|---:|---:|
| Living costume samples covered by another costume | 1.251% | 1.232% |
| Worst single overlap | 52.04% | 49.32% |
| Actor ticks at least half hidden | 8 | 0 |
| Worst overlap in the four-member center hunt | 52.04% | 42.76% |
| Worst overlap in the four-member lower hunt | 49.51% | 41.69% |
| Melee contacts sampled | 290 | 290 |
| Median contact gap | 1.09 px | 1.09 px |
| Contact gaps over 12 px | 44 | 44 |

Coverage samples opaque costume pixels in 2×2 blocks in projected draw order at every live tick. It excludes readouts, effects, fallen units and Jack's contour. The first G draft added two over-half samples on the lower line. The companion adjustment cleared those and all eight prior samples in the center. The contact check uses F's marked tip and the nearest opaque point of a surviving victim. All 290 distances matched at the audit precision. The maximum remains 66.66 px for a steep approach. The effect and timing changes do not solve those gaps.

The lower-line guard replay passed 71 checks with one reduced hit and ten glint ticks on each side. The F6 smoke test found 516 routes. A local input probe passed 22 checks including T, B, F7–F10, plan lock and a controlled loss and reacquisition of the Mage's target. No release occurred during the forced loss.

The development license inventory still reports three pre-existing errors in this branch. The mill shader hash differs and the Travel local motion and well mist shaders are unregistered. No art or shader was added by this comparison. Do not use the QA branch as a release build.

## Fixed-rate spot checks

With the trio, center and T, F and G matched at each tested rate. At fixed 30 Hz the pair ran 208 ticks in 6.93 s with 95 events. At 60 Hz it ran 404 ticks in 6.73 s with 95 events. At 120 Hz it ran 799 ticks in 6.66 s with 94 events. Each side won with 31.8 total hero HP lost. Cross-rate timing and event counts vary already in F. Do not compare captures recorded at different rates as if they shared one clock.

## Release alignment

The first native pass exposed a displaced flash. The game uses the D412 frames in preference to the archived D401 and D406 atlases. The fix uses the painted crystal center for each preparation cel, the bow grip, full draw and the forward steel edge. The Mage pulse now has a maximum 27 px radius and stays where the crystal was at release.

The anchor audit runs the actual center trio in the hub. It measures to the nearest qualifying opaque texture pixel in screen coordinates. It uses violet for the crystal and the outer painted edge for the bow and sword. It checks that all six pose categories appear. The 159 positions stayed within 1.62 px against a 3 px limit. All 238 checks passed. As a negative control, substituting the initial release coordinates in a local test produced eight failures. Peak distances on the Mage and Ranger releases were 9.84 and 12.29 px with those old coordinates, and 1.35 and 0.84 px with the corrected ones. This test checks the release origin, not every departing spark.

## Native evidence

The [A–F recording suite](https://github.com/zampolit73/Misdeal/actions/runs/49463101790) passed on the shared audit revision 0065faed. The [initial F/G recording](https://github.com/zampolit73/Misdeal/actions/runs/49463101806) is superseded for the hero effects. The 48-pair extended trace on 9a2b3093 matched the earlier full trace byte for byte. The trace records gameplay, poses and coverage. It does not contain rendered effects.

[Final F/G native recording](https://github.com/zampolit73/Misdeal/actions/runs/49464062674) · revision 9a2b3093 · artifact 16844900661. All 1,777 checks passed and 21/21 checksums verified for six recordings, twelve stills and three traces. The GUT plugin's version lookup encountered an API rate limit during import. Import and the Godot recordings completed. Each side has 202 frames for the trio, 294 for the Knight and 280 for the Ranger. Native resolution was 1280×720 at 30 captured frames per second. The corrected flash was reviewed on the crystal in consecutive native frames.

The 24 s review video shows matched crops of F and G at normal and half speed, then the complete G trio at 17.27 s. Normal-speed sections use a separate G audio capture of the same fixtures. All 192 F/G cue requests matched in the audio replays. The mix was aligned by the requested cues, with a maximum residual of 39 ms on the non-step cues. Half-speed sections are silent. The H.264/AAC review was decoded end to end, 720 frames at 1280×800. SHA-256 of `Misdeal_Armory_15_FG.mp4` is `badb139d9c7f199d05f990bcba9bcc70c6cc2ed6b7728badadc2009f5c2281d4`.

The owner has not approved a campaign rollout. Compare the side step, flash size and weight transfer at game scale first. Keep the unresolved steep melee approaches separate from the hero animation decision.
