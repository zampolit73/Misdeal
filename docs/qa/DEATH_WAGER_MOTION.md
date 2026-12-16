# Death Wager · movement through contact

16 December 2026 · [Godot 4.7.2 run](https://github.com/zampolit73/Misdeal/actions/runs/49749164819) · [Tested code and driver](https://github.com/zampolit73/Misdeal/tree/69fe384344ec2d629526258091586f1b2fcdc821) · [Primary pairs](wager_motion.csv) · [Additional seeds](wager_motion_extra.csv)

## What changed

On the [previous pass](DEATH_WAGER_THRALLS.md) the final separation step preceded recoil. A retreat and the end of recoil could add up to a large visible jump. In pack / Staged at 30 Hz the Thrall moved 39.76 pixels at tick 462 as the Knight came toward it. The Knight hid 87.26% of the Thrall. At 60 Hz the largest step was 23.60 pixels, in hound_knight / Staged at tick 268.

Apply a final step limit to the drawn Crypt Guard and both Bone Thralls after reactions. Ease from 420 to 840 pixels per second over the first 0.24 seconds. Allow extra clearance when the guard engages a melee target and steer the next Thrall step around melee allies of the player. Keep Jack on his projected point and request a 108 px gap or less for the first 40 ms of his bite. The speed bound still applies. Retain the earlier attack, reach and reaction logic, simulation positions and regular F6 control. The change only runs on Death Wager with campaign impacts enabled.

An [earlier candidate](https://github.com/zampolit73/Misdeal/tree/1364327ea9a096eb3fa6dd635036a24074cfbf1f) applied separation to all heroes. A local Mage / Hunt replay showed four newly obscured ticks and one Thrall attack at 131.7 px. Discarded that approach. In the selected version the largest measured gap at an enemy front-line attack across 54 main 60 Hz fixtures remained 99.53 px. Jack's largest gap at a bite on a Thrall went from 111.58 to 111.92 px.

## Paired checks

Compare against 9432816 within each row. The two movement columns refer to the guard and Thralls. The coverage column includes every living actor.

| Seed | Hz | Pairs | Live ticks per version | Largest step, px | Abrupt changes | Ticks with ≥50% hidden |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 713 | 30 | 6 | 3,332 | 39.76 → 28 | 71 → 62 | 2 → 0 |
| 713 | 60 | 54 | 47,950 | 23.60 → 14 | 447 → 333 | 1 → 0 |
| 713 | 120 | 6 | 13,857 | 18.31 → 7 | 63 → 51 | 1 → 0 |
| 17, 509, 2026 | 30 | 6 | 3,272 | 36.71 → 28 | 101 → 95 | 7 → 1 |
| 17, 509, 2026 | 60 | 15 | 13,208 | 22.39 → 14 | 225 → 191 | 28 → 23 |
| 17, 509, 2026 | 120 | 3 | 6,741 | 14.52 → 7 | 73 → 59 | 20 → 21 |

On seed 713 the highest mask overlap for the Knight/Mage Staged pair dropped from 71.45% to 47.67%. For pack / Staged at 30 Hz it dropped from 87.26% to 46.29%. Smaller overlaps remain. Across this set, two pairs had larger individual maximum steps, both by less than 0.31 pixels. The largest single change in velocity at 60 Hz was unchanged.

The other seeds stress eight selected cases. Counts decreased in five pairs, stayed equal in 17 and increased in two. Both increases were Ranger/Knight/Jack with Staged at 120 Hz. Seed 17 went from 9 to 10 affected ticks, seed 2026 from 5 to 8. The worst covered fraction decreased in both, but the Ranger and Knight are sometimes more than half hidden by other actors. Seed 2026 also had a higher peak at 60 Hz, 83.57% → 89.09%. Total covered mask samples on the extra set rose 0.28%. The longest run of severe overlap across the extra set shortened from eight to five ticks. Inspect these crossings before changing spacing again.

## Evidence and reproduction

Use fresh profiles, the actual campaign card and the [existing rosters and orders](DEATH_WAGER_GUARD.md). The linked workflow uses Godot 4.7.2 with GL Compatibility on Linux/Xvfb, 1280×720 and dummy audio. Set DENSE=yes. Restore only scripts/battle/bone_ritual_stage.gd from parent 9432816 for the control. The workflow reads the 66 rows of wager_thrall_crossings.csv. The three synchronized captures begin at 407 (30 Hz pack), 179 (60 Hz hound_knight) and 508 (60 Hz duo), all Staged. Workflow artifacts expire in 14 days.

Local checks ran headless on Godot 4.8 with image capture disabled and stopped at the battle result. The 66 local repeats use seed 713 and are counted once alongside the matching native results. For the 24 extra headless pairs use the eight rows for each seed from the extra CSV and replace both seed calls in the linked driver with that seed. Windows playback, hardware audio and player response are unverified.

Within all 90 pairs compare the simulation trace and event hashes, starting units, actor positions and targets, outcome, first hit and first target, elapsed time, party HP loss, hit counts, gold, debt and Last Deal. All matched on 88,360 live ticks and 21,261 combat and sound events per version. Reward checks open the offer after upgraded victories without accepting it.

The three new tests exercise combined recoil and recovery at three frequencies, shield clearance and release of the bite adjustment. The local stage suite passed 16/16 with 313 assertions. The complete 4.7.2 GUT suite passed 552 tests in 101 scripts with 113,993 assertions. There were 25 float/integer comparison warnings and one test cleanup warning, as in the parent.

## Reading the CSV

- Each STEP records the displayed foot. max_front and max_all are the largest step lengths in pixels for the front line and for all actors. max_change is the largest length of the difference between consecutive front-line step vectors. Count each actor separately. abrupt_steps counts changes above 450 px/s after scaling that difference by fixed Hz. fast_steps counts movements above 845 px/s, allowing a 5 px/s margin. These are diagnostic thresholds for comparison.
- hidden counts live ticks where another living sprite or combination hides at least half of any living actor's opaque pixels. Sample every two pixels in draw order with alpha ≥ 0.5. covered totals hidden mask samples. Ignore scenery, labels, effects and fallen actors. peak_pct and jack_pct give the largest covered percentages for any actor and for Jack.
- Gap columns use the largest distance in pixels between projected origins at an attack observation (within 9 ms). At 120 Hz this can include the next tick. A zero means no such observation. Gaps describe drawing positions, not collision geometry.
