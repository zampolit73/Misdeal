# Death Wager · Early attacks around the Knight

16 December 2026 · [Previous review](DEATH_WAGER_PURSUIT.md) · [Paired fights](wager_crossing/wager_crossing_pairs.csv) · [Damage frames](wager_crossing/wager_crossing_hits.csv)

## Reproduce

Run death_wager in the campaign battle scene with Knight first and Ranger second, line / Staged. Follow the lower Bone Thrall as the Knight heads for an archer. In 1471 the Knight is still to its left at the first strike and has passed by the second. In 4309 the Knight crosses just before the first hit. The previous projection kept the Thrall on the wrong side of that hit.

| Seed | Hz | Tick | Distance in px | Shared samples | Knight HP |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1471 | 60 | 551 | 81.18 → 61.40 | 0 → 20 | 225.0 → 217.8 |
| 1471 | 60 | 618 | 88.49 → 62.65 | 0 → 23 | 168.3 → 161.1 |
| 4309 | 30 | 282 | 82.42 → 61.13 | 0 → 16 | 225.0 → 217.8 |
| 4309 | 30 | 318 | 88.80 → 62.65 | 0 → 20 | 168.3 → 161.1 |
| 9973 | 120 | 1243 | 88.70 → 62.65 | 0 → 23 | 168.3 → 161.1 |
| 713 | 60 | 631 | 62.65 → 62.65 | 23 → 23 | 168.3 → 161.1 |

Distances use displayed sprite origins. A shared sample records contact between two silhouettes on the [2 px opacity grid](DEATH_WAGER_CONTACT.md). The mask cannot identify a hand or distinguish it from clothing. Count only live positive Thrall hits on surviving Knights. Each listed attack costs 7.2 HP.

## Drawing changes

- The lower Thrall steps in from the near side if the Knight stays in front. If he has passed, the Thrall uses the space behind him. The projected crossing considers a closer call near the end of the wind-up. The actual attack still locks the facing. The approach uses the existing reach and release curve and the 840 px/s front movement cap.
- In an earlier trial two Thralls moving together could start a short detour while still walking. In pack / Staged, 2473 and 3779 at 60 Hz, the peak differences from baseline reached 39.48 and 35.15 px. Waiting until the lower actor plants its feet and the two have lateral clearance restores both full paths exactly.
- In hound_knight / Hunt, seed 713 at 60 Hz, Jack hits the lower Thrall on tick 312. The Thralls hit on ticks 317 and 321. Blending a new approach into recoil raised coverage of the upper Thrall to 50.7% at tick 328. Retaining the active reaction restores the baseline path.
- Five new tests cover reach, the late crossing, a predicted turn cancelled by actual facing, recovery, retargeting, active recoil and crowded approaches.

## Regression against 8370326

| Set | Pairs | Paths changed | Live ticks per build | Events per build | Half-hidden ticks | Contacts on damage |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Line / Staged at 30 Hz | 26 | 4 | 11,409 | 5,852 | 2 → 2 | 225 → 229 of 234 |
| Line / Staged at 60 Hz | 26 | 7 | 21,987 | 5,825 | 0 → 0 | 219 → 229 of 234 |
| Line / Staged at 120 Hz | 26 | 8 | 44,071 | 5,552 | 1 → 1 | 220 → 232 of 234 |
| Other controls | 221 | 7 | 228,083 | 52,528 | 84 → 84 | 851 → 852 of 1,010 |
| All | 299 | 26 | 305,550 | 69,757 | 87 → 87 | 1,515 → 1,542 of 1,712 |

- In 78 line / Staged fights the lower Thrall made contact on 286 → 312 of 312 hits. Its draw position disagreed with the direction locked at attack time on 5 → 0 hits. The other Thrall retained 378 of 390 contacts. Across all 299 pairs there were 27 additional contacts and zero lost contacts.
- Only Thrall draw positions changed. The half-hidden measure counts ticks where at least one living actor has half or more of its silhouette covered in draw order. It excludes labels, fallen actors and effects. No pair gained a half-hidden tick. Ranger half-hidden ticks remained zero. Covered samples changed from 21,886,653 to 21,923,925 (+0.170%), including contact poses. The CSV lists the peak step for the Guard and Thralls and the largest distance among recorded Thrall hits on surviving Knights.
- Godot 4.7.2 headless pairs used fixed rates and separate profiles. The 299 baseline simulation and event hashes, contact samples and covered totals reproduce the previous review. Positions in the simulation, targets, cooldowns, HP, hit stops, damage, healing, sound requests, elapsed combat time and outcomes agree across versions. The local check ends before reward selection.
- [Control](https://github.com/zampolit73/Misdeal/actions/runs/49863558689) and [trial](https://github.com/zampolit73/Misdeal/actions/runs/49864673898) captured four line replays each on Linux with GL Compatibility, Xvfb, 1280×720 and dummy audio. [Final stage on the original baseline](https://github.com/zampolit73/Misdeal/actions/runs/49866833411) and [integration check](https://github.com/zampolit73/Misdeal/actions/runs/49867078954) on [d9fce69](https://github.com/zampolit73/Misdeal/tree/d9fce69640bca94a4cd7d40b0dce41faf286727d) reproduced all 349 trial frames byte for byte. The latter includes the concurrent table and card changes from ed3bd1f. Both checked two pack controls and the hound_knight counterattack. The captured position, contact, hit and summary records agree with their local runs.
- Integration GUT passed 581 tests across 101 scripts with 114,303 assertions and 26 warnings. Windows playback and device audio remain unchecked.

## Next review

The remaining 12 separated hits in line / Staged belong to the upper Thrall. The silhouettes first touch 8.3–100 ms after damage. Start with seeds 17 and 521 at 30 Hz, then check 113 at 60 and 120 Hz. Preserve the earlier crossings and both pack controls. Delay is the observed tick difference to the first shared sample of that pair within 120 ms of the same attack.

| Seed | Hz | Damage tick | Distance in px | Delay before, ticks | Delay after, ticks | Delay after, ms |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 17 | 30 | 401 | 81.44 | 3 | 3 | 100.0 |
| 521 | 30 | 405 | 81.09 | 3 | 3 | 100.0 |
| 113 | 120 | 1552 | 81.59 | 10 | 10 | 83.3 |
| 1723 | 60 | 774 | 80.15 | 5 | 5 | 83.3 |
| 5897 | 60 | 771 | 82.31 | 5 | 5 | 83.3 |
| 113 | 60 | 776 | 81.94 | 4 | 4 | 66.7 |
| 5923 | 30 | 404 | 78.89 | 2 | 2 | 66.7 |
| 713 | 30 | 402 | 79.25 | 2 | 2 | 66.7 |
| 83 | 30 | 406 | 79.9 | 1 | 1 | 33.3 |
| 17 | 60 | 699 | 83.41 | 1 | 1 | 16.7 |
| 5897 | 60 | 698 | 81.52 | 1 | 1 | 16.7 |
| 2791 | 120 | 1571 | 78.9 | 1 | 1 | 8.3 |
