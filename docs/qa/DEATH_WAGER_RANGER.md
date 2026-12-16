# Death Wager · Ranger crossings

16 December 2026 · [Godot run](https://github.com/zampolit73/Misdeal/actions/runs/49754427700) · [Candidate and replay driver](https://github.com/zampolit73/Misdeal/tree/c2058c407467706de5ed700c3d0363560d390712) · [Native pairs](wager_ranger_native.csv) · [Fresh seeds](wager_ranger_hold.csv)

## The crossing

In [the previous layout](DEATH_WAGER_MOTION.md), a Thrall pursuing the Knight could pass directly in front of the Ranger. At 120 Hz and seed 2026 the feet were just 12 pixels apart horizontally at tick 668. The Thrall and Knight together obscured 60.9% of the Ranger. In Hunt, the Crypt Guard's shield could cause similar cover at a wider horizontal gap.

Let the Ranger yield a short step to the left after the front line settles. Measure from the current projected foot and use the largest request from the guard and thralls. The shield gets a wider margin. Ease out at 270 px/s and return at 120 px/s, with 28 px maximum displacement and the existing left floor limit. Keep height, draw depth, contacts, AI, authored poses and F6 control unchanged. This adjustment is limited to the Death Wager campaign presentation. No new assets or save state.

## Measurements

Each pair replays the same fixture on parent a3065d0 and the candidate. Count a tick when another living actor or combination covers at least half the visible sprite mask. The last column measures the highest percentage of the Ranger hidden by other actors.

| Set | Pairs | With Ranger | Live ticks per version | Ranger ticks ≥50% | Any actor ticks ≥50% | Ranger peak (%) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Original seed 713 | 66 | 57 | 65,139 | 0 → 0 | 0 → 0 | 29.93 → 29.93 |
| Seeds 17, 509 and 2026 | 24 | 18 | 23,221 | 12 → 0 | 45 → 31 | 60.87 → 38.87 |
| Five fresh seeds at 60 Hz | 30 | 30 | 26,081 | 2 → 0 | 13 → 11 | 63.99 → 32.37 |

The adjustment moved the Ranger in 59 cases. The largest absolute change to any other living actor's projected foot was 2.370 px. The maximum Ranger step in the 30 fresh pairs grew from 10.05 to 10.49 px. The maximum separation at a recorded guard or Thrall attack on the Ranger was 97.46 → 97.5 px in the native runs and 97.68 → 97.62 px in the fresh set. These distances measure sprite origins at attack observation. They do not establish that the painted poses touch.

### Clips to inspect

- Seed 2026, hound_knight / Staged at 120 Hz, ticks 548–787. Peak Ranger cover in the fight was 60.87 → 27.96%. Compare the crossing at tick 668.
- Seed 17, hound_line / Hunt at 60 Hz, ticks 221–400. Peak cover was 59.53 → 38.87%. The shield crosses the bow at tick 311.
- Seed 509, hound_knight / Staged at 60 Hz, ticks 249–428. Peak cover was 51.55 → 34.46%. Compare the first step at tick 339 and the return afterwards.

## Checks and scope

The linked workflow replays all 90 rows of the previous review with Godot 4.7.2 on Linux under Xvfb, GL Compatibility, 1280×720 and dummy audio. It reads each fixed frequency and sets the seed twice, once before party setup and once before battle. Restore only the stage from a3065d0 for the control. Image artifacts expire after 14 days. The 30 extra checks use the same driver locally on Godot 4.8 headless, skip screenshots and stop at the battle result. Cross seeds 29, 113, 353, 997 and 3137 with the six party and plan combinations recorded in the fresh CSV. Use the [party mapping](DEATH_WAGER_GUARD.md).

All 120 combat and event hashes matched within pairs, spanning 114,441 live ticks and 28,203 attack, damage, healing and sound requests per version. Checked starting units, positions, targets, survival, HP, cooldowns, hit stop, first target, attack counts, timing, outcome, gold, debt, Last Deal and any opened reward offers. Windows, device audio and human playtesting remain unverified.

The focused suite passed 19/19 with 335 assertions locally. The full suite passed 555 tests in 101 scripts with 114,015 assertions in Godot 4.7.2. There were 25 float/integer comparison warnings and one test cleanup warning.

Sample every live tick with a 2 px grid, alpha ≥ 0.5 and projected depth, excluding effects, scenery, labels and fallen actors. The CSV counts each affected tick once in all_before and all_after. The ranger columns isolate that hero. Ranger peaks are blank when the mask never exceeded 10% or the party had no Ranger. STEP tracking starts at the second live tick. Distance columns use pixels. A gap of zero means no matching attack observation. Check within a fixed rate. Results cover prepared encounters only.

## Remaining review

Other silhouettes can still overlap. Check the two Thralls after a target change in the fresh seed 997, pack / Staged at 60 Hz. The lower Thrall's projected distance to the Knight is 130.92 px at tick 625, then about 93 px at tick 627 in both versions. Inspect the contact pose and damage timing before changing reach. Retain the existing motion and Ranger comparisons as controls.
