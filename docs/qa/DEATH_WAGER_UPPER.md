# Death Wager · Upper Bone Thrall contact

16 December 2026 · [Previous crossing review](DEATH_WAGER_CROSSING.md) · [Paired fights](wager_upper/wager_upper_pairs.csv) · [Damage frames](wager_upper/wager_upper_hits.csv)

## Watch the upper lane

Use the campaign battle scene, death_wager, Staged, Knight leading the Ranger. In seed 17 at 30 Hz, the Knight heads for a Bone Archer while both Thralls pursue him from behind. The upper attacker used to reach him three ticks after he lost 7.2 HP at tick 401. At 60 Hz in the same seed the approach runs diagonally down the screen. Check seed 113 at both 60 and 120 Hz for a crowded second swing.

The upper Thrall now steps up to 12 px toward the Knight along the existing swing. The approach takes up to 180 ms of cooldown and uses the existing release after impact. It needs a previous or current strike on the same Knight, clear space above the partner and a forward approach. Active recoil takes precedence. The lower actor retains the original lead time. Three tests exercise entry, release, target changes, facing, space, recoil and the diagonal approach.

The first prototype could move the drawn goal by 20 px. A capped version with the original 230 ms lead still shifted the upper path by 1.27 px before the Knight turned in pack / Staged, seed 2473 at 120 Hz. With the shorter lead, 2473 and 3779 at 120 Hz reproduce their entire baseline paths.

## All twelve delayed swings

| Seed | Hz | Damage tick | Distance in px | Shared samples | Delay in ticks | Delay in ms |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 17 | 30 | 401 | 81.44 → 71.15 | 0 → 17 | 3 → 0 | 100.0 → 0 |
| 521 | 30 | 405 | 81.09 → 71.11 | 0 → 26 | 3 → 0 | 100.0 → 0 |
| 113 | 120 | 1552 | 81.59 → 71.17 | 0 → 23 | 10 → 0 | 83.3 → 0 |
| 1723 | 60 | 774 | 80.15 → 71.1 | 0 → 21 | 5 → 0 | 83.3 → 0 |
| 5897 | 60 | 771 | 82.31 → 71.33 | 0 → 23 | 5 → 0 | 83.3 → 0 |
| 113 | 60 | 776 | 81.94 → 71.23 | 0 → 23 | 4 → 0 | 66.7 → 0 |
| 5923 | 30 | 404 | 78.89 → 71.24 | 0 → 17 | 2 → 0 | 66.7 → 0 |
| 713 | 30 | 402 | 79.25 → 71.19 | 0 → 23 | 2 → 0 | 66.7 → 0 |
| 83 | 30 | 406 | 79.9 → 71.12 | 0 → 26 | 1 → 0 | 33.3 → 0 |
| 17 | 60 | 699 | 83.41 → 71.79 | 0 → 36 | 1 → 0 | 16.7 → 0 |
| 5897 | 60 | 698 | 81.52 → 71.16 | 0 → 36 | 1 → 0 | 16.7 → 0 |
| 2791 | 120 | 1571 | 78.9 → 71.24 | 0 → 19 | 1 → 0 | 8.3 → 0 |

Distance is measured between displayed sprite origins. Contact means both live silhouettes occupy a shared 2 px grid cell with sampled opacity of at least 50%. The test includes positive Bone Thrall hits on surviving Knights. It measures whole sprites, including clothing. It cannot establish exact hand placement. Delay uses the first contact at or after HP loss within the 120 ms attack observation window.

## Paired regression against f95086c

| Set | Pairs | Paths changed | Live ticks per build | Events per build | Half-hidden ticks | Contacts on damage |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Line / Staged · 30 Hz | 26 | 26 | 11,409 | 5,852 | 2 → 2 | 229 → 234 of 234 |
| Line / Staged · 60 Hz | 26 | 26 | 21,987 | 5,825 | 0 → 0 | 229 → 234 of 234 |
| Line / Staged · 120 Hz | 26 | 26 | 44,071 | 5,552 | 1 → 1 | 232 → 234 of 234 |
| Other controls | 221 | 39 | 228,083 | 52,528 | 84 → 84 | 852 → 852 of 1,010 |
| All | 299 | 117 | 305,550 | 69,757 | 87 → 87 | 1,542 → 1,554 of 1,712 |

- In 78 line / Staged fights, the upper attacker went from 378 to 390 contacts out of 390. The lower attacker retained all 312 and its paths matched on every recorded tick. No contact disappeared in any formation.
- Covered silhouette samples increased from 21,923,925 to 22,031,129 (+0.489% overall and +2.14% in line / Staged). The count includes deliberate contact. No pair gained a tick with at least half of any living sprite hidden in draw order. The Ranger had zero such ticks. For the Knight, Ranger, Thralls and Jack, actor and tick sets also agree at 40% and 45% coverage. This measure excludes fallen actors, labels and effects.
- Only Thrall display positions changed. The Guard and Thralls stayed within 28, 14 and 7 px per tick at 30, 60 and 120 Hz. Simulation coordinates, HP, damage, cooldowns, hit stops, targets, healing, sound requests, elapsed battle time and outcomes matched in every pair. The control reproduced the previous review's simulation and event hashes, mask counts and covered totals. The local replay stops before reward selection.
- Godot 4.7.2 on Linux. [Before](https://github.com/zampolit73/Misdeal/actions/runs/49879473927) and [after](https://github.com/zampolit73/Misdeal/actions/runs/49881879977) used the [same replay driver](https://github.com/zampolit73/Misdeal/blob/a10e2524e4c5fcf21d6bafe3f84f5f60926bcc88/scripts/dev/act1_formation_run.gd) with Xvfb, GL Compatibility, 1280×720 and dummy audio. Each build supplied 462 frames across eleven replay windows. All 924 images decoded. Movement, hits, contact samples, HP losses and summaries match their headless runs. No Windows or device audio check.
- [QA revision](https://github.com/zampolit73/Misdeal/tree/a10e2524e4c5fcf21d6bafe3f84f5f60926bcc88) passed 584 unit tests across 101 scripts with 114,326 assertions and 26 warnings. The temporary driver and workflow remain on QA branches.

## Next review

Check pack / Staged with Ranger, Knight, Mage and Jack. This group accounts for 56 of the 158 remaining separated hits. Four of the 56 have no contact in the first 120 ms. Start with seed 773 at 120 Hz, tick 1342, and seed 2837 at 60 Hz, tick 671. In both cases the upper attacker is 16–17 px to the left of the Knight in simulation, but drawn 31–34 px to his right and 71–73 px below. Neither pair shares a sample in the first 120 ms. Check facing and the space below the Knight before changing the approach. Recheck the pair in 2473 and 3779 at 120 Hz.
