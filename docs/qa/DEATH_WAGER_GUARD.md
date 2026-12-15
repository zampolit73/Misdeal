# Death Wager · Jack and the Crypt Guard

16 December 2026 · [Godot replay](https://github.com/zampolit73/Misdeal/actions/runs/49657799565) · [Tested implementation and driver](https://github.com/zampolit73/Misdeal/tree/0017e33012d134ff02d2b772145acf65e55b1625) · [66 paired comparisons](jack_guard_visibility.csv)

## What changed in the campaign

The earlier [Death Wager pass](DEATH_WAGER_VISIBILITY.md) separated the two Bone Thralls. Under Assault the Mage and the guard still covered opposite ends of Jack at the same time. A separate crossing caused the Knight to disappear inside the guard during a close attack.

Give the guard a lateral clearance goal before applying the existing contact and travel bounds. Start yielding to the Knight before the last step. Jack needs more room when his silhouette falls behind the shield. Keep the previous side for nearly coincident positions and let the guard pass behind Jack when he crosses. The goal fades with vertical separation. No change to the pet's floor anchor, contour threshold, simulation positions, orders, damage, rewards, authored sheets or regular F6 control.

## Matched results

| Fixed Hz | Mode | Pairs | Samples | Any actor ≥50% hidden | Jack samples | Jack ≥50% hidden |
| ---: | --- | ---: | ---: | ---: | ---: | ---: |
| 60 | Native | 54 | 16,001 | 32 → 8 | 3,198 | 18 → 0 |
| 30 | Headless | 6 | 1,113 | 12 → 4 | 606 | 6 → 0 |
| 120 | Headless | 6 | 4,618 | 56 → 12 | 2,224 | 40 → 0 |

At 60 Hz the Ranger-led pack under Assault went from 20 affected samples out of 436 to zero. Jack's peak fell from 72.4% to 41.8%. The original 86.2% peak was the Knight at tick 624. On his attack at tick 623 the projected origins were 0.43 px apart before and 57.00 px apart after. These distances measure separation of the drawn actors, not collision geometry. Across all 54 fights the largest measured separation at a guard attack or melee attack on the guard was 96.88 px. The remaining eight affected samples involve Bone Thralls. No pair increased the affected sample count.

At each frequency the control and updated combat trace hashes matched within every pair. These include positions, HP, targets, survival, attack intervals, attack and support cooldowns and hit stop. Outcome, damage received, first hit, timing, gold, debt and Last Deal state matched. At 60 Hz the attack, damage, healing and sound request logs also matched on 12,043 events. Whenever both the guard and Jack were alive, Jack's projected coordinates matched in all 9,560 observations. The uploaded workflow opens the special reward after upgraded victories. It stops before accepting the offer.

The candidate passed 548/548 GUT tests in 101 scripts (113,960 assertions). There were 25 numeric comparison warnings and one test cleanup warning. The local stage suite passed 12/12 including the new close crossing test. It checks mirrored approaches, clearance release, and preservation of the vertical position.

## Method and limits

The campaign scene uses fresh profiles, seed 713 and the actual card. Compare the guard adjustment with the same stage in parent bd0b83f. Use the workflow on the linked revision with Linux, Godot 4.7.2, Xvfb, GL Compatibility, 1280×720, dummy audio and fixed 60 Hz. The pack / Assault replay records one frame every three ticks for 15.5 s and the measurements cover the whole fight. Workflow artifacts expire after 14 days.

Run Assault, Hunt and Staged for 18 parties. Begin with the [11 previous parties](DEATH_WAGER_VISIBILITY.md) and add seven with Jack. The additional lineups in order are Ranger/Knight (hound_knight), Ranger/Mage (hound_mage), Knight/Ranger (hound_line), Mage/Ranger (hound_scouts), Ranger/Mage/Knight (hound_order), Knight/Ranger/Mage (hound_trio) and Mage/Knight/Ranger (hound_last).

Local headless runs repeat 60 Hz, then vary the fixed rate to 30 and 120 Hz for pack, hound_knight and hound_order with Assault and Staged. Use the same battle driver without image capture and stop before opening rewards. The local 60 Hz comparison duplicates the native test matrix and is excluded from the total. The other two rates are stress checks, with different time steps. Compare versions at the same rate. Contact counts and maximum contact distances are reported only for 60 Hz.

Every third live tick, sample sprite masks with a two-pixel grid, alpha ≥ 0.5 and current draw depth. Count a sample once if any living actor has at least half its opaque pixels behind other living actors. The Jack columns use the same threshold on his living samples. The active columns count frames of the separate in-game contour while Jack and the guard both live. This measure excludes scenery, UI, effects and partial cover below the threshold. These one-seed preparations cannot establish campaign win rates or Windows playback quality.
