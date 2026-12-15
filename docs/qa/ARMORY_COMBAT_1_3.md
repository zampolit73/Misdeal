# Armory combat 1.3 · visible approaches

2026-12-15 · [Implementation afdf0977](https://github.com/zampolit73/Misdeal/commit/afdf09770b19e9a4008648bab20bff44dfbc0c59) on `qa/armory-combat-1` · Godot 4.7.2 · F6 only. Builds on [Combat 1.2](ARMORY_COMBAT_1_2.md). The live campaign still uses its existing encounter and orders.

## Compare the movements

Run `scenes/dev/qa_hub.tscn` with F6. Search `combat13`. Pick D, play the fight, and press F8 to try E. F7 returns to D, F9 reloads and F10 returns to the hub. Use the same roles, formation, default positions and no upgrades. Reapply T in each version only where indicated. Times below come from seed 713 at fixed 60 fps.

| Party | Formation | Plan | Watch |
|---|---|---|---|
| Knight | Нижняя линия | Натиск, no T | Follow the short watchman at 3.25–4.75 s. In D the suit hides him at 4.25 s. In E he passes in front, then closes on the Knight. |
| Knight, Mage | Нижняя линия | T | The watchman takes the far side to approach the Mage while the Knight crosses in front at 4.3–5.1 s. |
| Knight, Ranger, Mage | Центр | T | The Ranger cancels the first sweep at 3.32 s. Watch the Knight pass the Ranger and the two deaths at 5.60 s. |

## Scope

E inherits D’s animation, camera, hazard and input. The watchman chooses the near or far side once on approach, using the projected target and the Knight’s position. The Armorer can take a small step away when the first link no longer fixes his feet. The Knight passes through the foreground during recovery and returns to the shared floor before the next warning. Drawing offsets ease at up to 180 px/s. Actors keep their offsets on death so that the existing slide starts where the hit was seen. The same placement drives shadows, depth, health, names, damage numbers and contact feedback. The shared Jack contour reads an optional offset table for projected blockers. Ordinary campaign views never enter that branch.

No changes to simulation positions, targeting, turn timing, hit geometry, stats, imported sprites, sound assets, saves or rewards. This change addresses what a spectator can see. Do not use the projected distance between actors as a combat range.

## Paired checks

The D/E matrix covered six parties, both formations and two plans on seed 713. All 1,374 checks passed. All 11,286 corresponding combat steps and 2,164 ordered attack, loss and audio events matched. Across 54,804 actor steps the maximum extra drawing movement was 3.01 px or less per 60 Hz step and the maximum accumulated offset was 137.59 px. No hazard-anchor violations. Older B/C and C/D controls passed 1,062 and 1,206 checks. The hub listed 514 routes and the keyboard/start/reset/return check passed 12 checks.

The existing sampler counts one opaque pixel per 2×2 block of the scaled sprite, sorted by drawing depth. The regular run sampled even ticks (5,637). A separate local repeat used the complementary odd ticks (5,649) with the same outcomes. Together they cover 11,286 simulation steps per variant. A half-hidden observation means a single living actor at one sampled step. These counts exclude fallen units, effects, UI, labels and the pet contour. They estimate silhouette overlap, not player perception.

| Metric | D · 1.2 | E · 1.3 |
|---|---:|---:|
| Covered samples out of 53,947,650 | 874,190 | 531,474 |
| Weighted covered share | 1.620% | 0.985% |
| Actor observations at least 50% covered | 251 | 0 |
| Largest covered share of one actor | 97.23% | 46.54% |
| Worst actor · solo Knight, lower, Assault | 97.23% | 10.78% |
| Worst actor · solo Ranger, lower, Assault | 89.95% | 9.86% |
| Worst actor · Knight and Mage, lower, T | 75.93% | 28.22% |
| Worst actor · center trio, T | 47.58% | 28.74% |

The weighted share decreased in all 24 pairs. The solo Knight on center focus still briefly covers the suit. Jack remains up to 45.87% covered in the lower four-member party. Name placement can still drift during close approaches. An early version of the near arc put the watchman too far from the Mage at contact. Routing the watchman behind the suit on that approach brought the second contact back to 59 px between projected centers. Check apparent reach and foot sliding during player review.

A supplemental headless probe submitted the drawing transforms and tested 1,041 detached line origins, 410 floating numbers and 218 contact marks. Of these, 108, 54 and 48 respectively used offsets greater than 5 px. At 36 hero observations during a sweep resolution the displayed anchor and hazard membership matched the floor. This probe checked coordinates, not rendered colors.

The center and lower trio with T also passed paired checks at 30 and 144 fps. The existing frame-rate dependency persists. Both variants lost 91.4 HP at 30 fps and 16.0 at 144 fps on the lower line. Treat simulation timing as a separate issue. No balance or rollout decision was made here.

## Additional plans

A second local check used the real planner presets `defense`, `hunt` and `staged` in the same F6 harness. The supplemental script replaced the assault preset argument with the selected preset. It ran parties 0, 3, 4 and 5 in both formations, again on seed 713. The 24 additional pairs passed 1,340 checks and matched on 13,763 steps and 2,499 ordered events. The complementary parity run reproduced the outcomes.

Across these additional pairs the half-hidden count fell from 178 to 8. All eight remaining observations were Jack in the center hunt with Ranger, Knight and Mage (52.04% peak in both versions). He keeps his original position and conditional contour. The average covered share improved in 22 of these 24 pairs. The lower solo Knight with defense went from 1.94% to 2.32% average coverage while peak coverage dropped from 80.87% to 25.44%. The same party with staged orders went from 1.37% to 1.75% and from 70.74% to 23.96% respectively. Review these two longer shallow overlaps separately.

Combined across the two matrices, 48 pairs matched on 25,049 steps and 4,663 events. Half-hidden actor observations went from 429 to 8. These are deterministic fixed-rate samples of one encounter, not a campaign-wide rate. No claim that every possible deployment stays clear.

## Native replay

[GitHub Actions 49444566001](https://github.com/zampolit73/Misdeal/actions/runs/49444566001) passed on afdf0977. [Artifact 16835521325](https://github.com/zampolit73/Misdeal/actions/runs/49444566001/artifacts/16835521325) contains seven pairs. All 64 checksums verified. Rendering used Godot 4.7.2, 1280×720, 60 fixed ticks per second and video at 30 fps. The A/B, B/C, C/D trio and C/D Knight controls passed 453, 455, 462 and 640 checks respectively.

| D/E comparison | Checks | Combat frames per side | Loss of hero HP | Time |
|---|---:|---:|---:|---:|
| Lower line, Knight, Assault | 657 | 299 | 74.56 | 9.95 s |
| Lower line, Knight and Mage, T | 497 | 217 | 89.46 | 7.23 s |
| Center, trio, T | 469 | 202 | 31.80 | 6.73 s |

The review video starts with the Knight alone. At 4.40 s the close replay makes the watchman easy to track against the suit. At 8.13 s the Knight and Mage approach, followed by the center comparison at 15.37 s and E with the full HUD at 19.10 s. The watchman stays visible during the first crossing. Some health leaders still run between actors and the Knight's and Mage's names move apart during the second crossing.

The normal-speed sound comes from the E Master bus recorded in separate Godot replays of the same orders and seed. D/E audio requests matched in sequence (62, 52 and 59). The replay outcomes, impacts and covered sample counts matched the native captures. The native sampler counted 12 additional opaque samples for the watchman in the second fight and 10 for the Armorer in the third, in both versions. Those small denominator differences did not affect the comparisons. The reported full-rate metrics use the headless runs. Audio is trimmed and gain-adjusted, with up to 40 ms residual for non-footstep cues. Half-speed replays are silent.

## Reproduce

```bash
XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --fixed-fps 60 --script res://scripts/dev/armory_choreography_audit.gd -- footwork coverage
XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --fixed-fps 60 --script res://scripts/dev/armory_choreography_audit.gd -- footwork 0 1 assault
XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --fixed-fps 60 --script res://scripts/dev/armory_choreography_audit.gd -- footwork 3 1 focus
XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --fixed-fps 60 --script res://scripts/dev/armory_choreography_audit.gd -- footwork 4 0 focus
```

The main command reports even ticks. The complementary check used the same audit in a scratch copy with the parity predicate changed from `ticks.size()%2 == 0` to `ticks.size()%2 == 1`. The native workflow runs `scripts/ci/capture_armory_impact.sh`. Its comparison gates use the normal even-tick sampler only.

License inventory matched the previous report byte for byte. The existing mill hash and two unregistered Travel shader issues remain. No distribution or packaging attempted. Next review the three native passes with the owner. Keep this comparison isolated from the campaign until approved.
