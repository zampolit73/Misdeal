# Death Wager · Closing the gap during a pursuit

16 December 2026 · [Previous review](DEATH_WAGER_FLANK.md) · [Paired fights](wager_pursuit/wager_pursuit_pairs.csv) · [Damage frames](wager_pursuit/wager_pursuit_hits.csv)

## Replay

Start death_wager with the Knight first and the Ranger second, using line / Staged. In seed 17 the Knight pursues an archer, then turns to the Guard. The lower Bone Thrall used to swing below the Knight. In seed 509 the other Thrall was moving under the Knight during its swing.

| Seed | Hz | Tick | Thrall | Distance in px | Shared samples | Delay in ticks | Knight HP |
| ---: | ---: | ---: | --- | ---: | ---: | ---: | ---: |
| 17 | 60 | 776 | Lower | 77.49 → 63.84 | 0 → 24 | 5 → 0 | 94.5 → 87.3 |
| 17 | 60 | 849 | Lower | 77.34 → 63.85 | 0 → 24 | 5 → 0 | 37.8 → 30.6 |
| 509 | 30 | 296 | Upper | 66.06 → 60.31 | 0 → 31 | 3 → 0 | 198.0 → 190.8 |
| 713 | 60 | 784 | Lower | 67.43 → 64.14 | 13 → 21 | 0 → 0 | 87.3 → 80.1 |
| 713 | 120 | 1573 | Lower | 65.89 → 65.89 | 30 → 30 | 0 → 0 | 74.7 → 67.5 |

Each listed hit costs 7.2 HP. Delay runs from damage to the first shared sample for that attacker and target. Distances use sprite origins. The [opacity grid](DEATH_WAGER_CONTACT.md) samples visible silhouettes every 2 px. It measures contact between sprites and cannot distinguish a hand from a cloak. Only positive Thrall hits on a surviving Knight while both units and combat are live count here.

## Drawing rule

When both Thralls trail the Knight and the lower one is near attack range, ease the lower approach up toward the Knight during the final 230 ms of the cooldown. Hold through the first 65 ms after impact and release by 240 ms. The recorded facing guards recovery. For the upper Thrall approaching from the other side, limit the downward drift while keeping the existing turn. The shared 840 px/s movement cap still applies.

An early version pulled the upper Thrall into the Guard. A fixed horizontal target for the lower Thrall also added six half-hidden ticks in hound_line / Hunt, seed 509 at 60 Hz. Keeping the existing horizontal spacing within 47–55 px reduced the hidden fraction on tick 995 from 54.1% in that trial to 40.8%. The final fight has one half-hidden tick, matching the original. Three unit tests cover preparation, impact, crowded spacing, release, facing, range, hit reaction and target changes.

## Regression against 8d51e6c

| Set | Pairs | Paths changed | Live ticks per build | Events per build | Half-hidden ticks | Contacts on damage |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Line / Staged at 30 Hz | 26 | 26 | 11,409 | 5,852 | 2 → 2 | 188 → 225 of 234 |
| Line / Staged at 60 Hz | 26 | 26 | 21,987 | 5,825 | 0 → 0 | 183 → 219 of 234 |
| Line / Staged at 120 Hz | 26 | 26 | 44,071 | 5,552 | 1 → 1 | 194 → 220 of 234 |
| Other controls | 221 | 93 | 228,083 | 52,528 | 84 → 84 | 797 → 851 of 1,010 |
| All | 299 | 171 | 305,550 | 69,757 | 87 → 87 | 1,362 → 1,515 of 1,712 |

- Local Godot 4.7.2 headless replays used separate profiles, fixed frame rates and dummy audio. All 299 baseline traces, event hashes and covered totals reproduce the previous review. The new runs agree on simulation positions, targets, cooldowns, hit stops, damage, healing, sound requests, combat time and outcome. The local check ends before selecting rewards.
- Only Thrall draw positions changed. The CSV step maxima cover Guard and Thralls and peak distances cover the listed Thrall hits on surviving Knights. There are 153 additional contacts and zero lost contacts. No pair gained a half-hidden tick. Ranger half-hidden ticks remain zero. Covered samples increased from 21,675,971 to 21,886,653 (+0.972%) across living units, including the closer impact poses. The metric excludes HUD, effects and fallen actors.
- [Baseline capture](https://github.com/zampolit73/Misdeal/actions/runs/49787343796) and [final capture and GUT](https://github.com/zampolit73/Misdeal/actions/runs/49788951925) use the same replay driver. [QA revision](https://github.com/zampolit73/Misdeal/tree/9afe98bfee06022adae0b07bc49e3af27e861a22) contains the submitted stage and tests. Four Linux GL Compatibility runs per version recorded 272 frames per build at 1280×720 using Xvfb. Position, hit, contact and summary logs match the corresponding local runs. GUT passed 571 tests in 101 scripts with 114,128 assertions and 26 warnings. The virtual display reported unavailable V-Sync. Import also reported a duplicate UID in previously generated wager_contact_extra translations. The new CSV directory has a .gdignore file to keep these data out of the translation importer. Windows and device audio remain unchecked.

## Next review

Inspect the earlier lower swing in line / Staged, seed 4309 at 30 Hz on tick 318 and seed 1471 at 60 Hz on tick 618. Both remain separated by over 88 px when Knight HP falls to 161.1. Check the approach on rendered frames and keep the new pursuit and previous flanking cases as controls.
