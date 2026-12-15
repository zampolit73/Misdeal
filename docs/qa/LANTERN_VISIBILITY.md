# Black Lantern Road · visibility and moving light

16 December 2026 · [Isolated campaign battles and unit tests](https://github.com/zampolit73/Misdeal/actions/runs/49647482737) · [Per-pair data](lantern_visibility.csv)

## What changed

Campaign only. Spread the Lantern Bearer and Road Sentinel along opposite approaches and leave a third approach for the Oil Acolyte. Use the existing 2.5 stage to separate heroes and keep readouts and contact effects aligned. The regular F6 card keeps the prior layout. The approved five V3 sheets, combat rules, formation data, controller, save format and rewards are unchanged.

Light changes enemy attack speed according to the simulation foot point. A display offset must preserve whether the enemy is inside the union of the two pools. For equal radii, distance to the nearest center minus radius is a signed function that changes by at most the distance moved. Within a pool, limit total travel to the nearest center’s remaining radius. Outside both pools, allow extra lateral travel while limiting the displacement toward each center to the gap from that pool. Both constraints reserve half a pixel. Apply them after recoil. Ease the constraint in over the last 0.42 s of warning and release it during the first 0.43 s after the light goes dark. At the boundary, rebuilding the offset from the simulation origin avoids rounding drift. This constraint can leave overlap at the edge. It does not require a unit to remain in the same individual circle where the pools overlap.

## Matched results

| Enemy formation | Plan | Samples | Prior | Updated |
| --- | --- | ---: | ---: | ---: |
| Lantern March | Assault | 1878 | 491 (26.14%) | 10 (0.53%) |
| Lantern March | Hunt | 2506 | 1679 (67.00%) | 49 (1.96%) |
| Crossroads of Shadows | Assault | 1933 | 134 (6.93%) | 27 (1.40%) |
| Crossroads of Shadows | Hunt | 2579 | 1092 (42.34%) | 118 (4.58%) |
| Both | Both | 8896 | 3396 (38.17%) | 204 (2.29%) |

Every third live tick, approximate coverage using the current sprite masks (alpha ≥ 0.5, step 2 pixels) in display order. Count once when at least one living actor is at least half covered by other living actors. Totals weight longer fights more. These are silhouette samples, excluding captions, effects and terrain.

- 34 pairs improved, 2 tied and 0 increased. The original high-overlap case (Crossroads of Shadows, Knight/Ranger/Mage, Hunt) went from 225 to 38 affected samples out of 384. The longest streak went from 185 to 23 samples. Per-role counts in the CSV can include several hidden actors on one tick.
- All 36 pairs matched on initial units, outcomes, duration, incoming damage, first hit, damage counts, tick traces and 4,786 recorded events. Traces include unit position, HP, live state, target, hit stop, attack interval, cooldowns, light clock, centers and buff count. Event hashes include attack, damage, healing and sound requests. Audio used the dummy driver.
- Across 49,033 live enemy observations in active light phases, 19,060 had reduced intervals. There were 0 mismatches between displayed and simulation foot membership. The baseline and updated versions each had 0 differences between interval state and geometric membership at sampling time.
- GUT passed 547/547 tests in 101 scripts with 26 warnings. Added campaign mount, hero pose, edge and exact float regression checks.
- A separate Godot 4.7.2 geometry check used 101 interpolated light center pairs and 5,000 synthetic points each, including 2,000 close to the boundary. The first correction had 7 rounding discrepancies. The revised calculation had zero. These cases are separate from the combat counts.

## Reproduction and limits

Use the candidate workflow and driver at [dade0a0a](https://github.com/zampolit73/Misdeal/tree/dade0a0a11919ae977d9f333cc54af1f1717ab84), comparing against the baseline fixtures in the [matched control run](https://github.com/zampolit73/Misdeal/actions/runs/49645339446). That run restores both battle scripts from the same parent 1fff8515 for the base cases. The final replay reuses those controls. Use a fresh profile per test, seed 713, Godot 4.7.2 on Linux, Xvfb, GL compatibility, 1280×720, fixed 60 Hz. Select each authored enemy formation in turn. Compare Assault and Hunt for three individual heroes, Knight and Mage (duo), Ranger and Mage (scouts), Knight and Ranger (line), Knight leading all three (trio), Ranger and Jack (pet), and Ranger leading the trio plus Jack (pack). The two trio Hunt replays capture every third tick for up to 20 seconds. Workflow artifacts expire after 14 days.

These prepared encounters do not cover every player placement, build or frame rate. No Windows or human playtest was performed. The highest residual rate is 16.85% in Crossroads of Shadows with a full party including Jack and Hunt, down from 58.97%. The long contact in trio Hunt lasts up to 23 sampled ticks (about 1.15 s). A separate Bone Thrall pose change landed after the comparison on 468a13e. That role is absent from this encounter.
