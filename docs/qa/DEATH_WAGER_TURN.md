# Death Wager · Reaching the Knight after an archer finishes the Ranger

16 December 2026 · [Earlier handoff](DEATH_WAGER_TIMING.md) · [Replay pairs](wager_turn_pairs.csv) · [Measured hits](wager_turn_hits.csv)

## Reproduce

Use the campaign presentation for death_wager with pack / Staged. At 30 Hz in seed 2026 the Ranger falls on tick 327. Watch the upper Thrall and the Knight on 328. In 713 the second Thrall stays near the Ranger. In 17 a second arrow hits the Knight for 11 on 328, then the Thrall deals 8 on 330.

The upper Thrall stands slightly left of its next target in combat coordinates. The projected lane could leave its sprite underneath or to the right of the Knight, facing away from him on impact. At 30 Hz all ten control captures showed a visible gap. The stage now starts a short pass below the Knight when the Ranger is vulnerable, an archer is ready and the approach is open. The actual lethal arrow opens the final step. Only the upper Thrall moves. Its strike direction stays fixed through recovery even if the Knight walks past. Automatic targeting, attack clocks, damage, artwork, audio and saves are unchanged.

## Damage frames at 30 Hz

| Seed | Living Thralls | Tick | Draw origin distance in px | Shared cells | Knight HP |
| --- | ---: | ---: | ---: | ---: | ---: |
| 2026 | 1 | 328 | 98.0 → 58.42 | 0 → 49 | 180 → 172 |
| 1471 | 1 | 325 | 98.0 → 58.42 | 0 → 44 | 180 → 172 |
| 1723 | 1 | 330 | 87.24 → 58.42 | 0 → 46 | 180 → 172 |
| 4111 | 1 | 329 | 89.17 → 58.42 | 0 → 49 | 180 → 172 |
| 17 | 2 | 330 | 85.02 → 58.42 | 0 → 44 | 169 → 161 |
| 713 | 2 | 328 | 85.46 → 58.42 | 0 → 49 | 180 → 172 |
| 2791 | 2 | 330 | 89.24 → 58.42 | 0 → 49 | 169 → 161 |
| 3517 | 2 | 330 | 84.53 → 58.42 | 0 → 49 | 169 → 161 |
| 83 | 2 | 327 | 86.09 → 58.42 | 0 → 49 | 180 → 172 |
| 653 | 2 | 329 | 84.67 → 58.42 | 0 → 49 | 180 → 172 |

Average distance on the ten damage ticks fell from 88.74 to 58.42 px. All ten have shared silhouette cells on impact. Four previously untested seeds (4309, 4441, 4561 and 5897) also gained contact at 30 Hz. Their evidence is headless. The mask samples sprite opacity every 2 px. Shared cells show where silhouettes meet. They cannot establish exact hand placement. See [measurement scope](DEATH_WAGER_CONTACT.md).

## Regression against b593d09

| Godot 4.7.2 | Pairs | Live ticks per version | Events per version | Half-hidden ticks | Ranger half-hidden ticks | Mask contacts on damage |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Prior scenarios | 162 | 161,640 | 38,357 | 51 → 51 | 0 → 0 | 564 → 574 of 745 |
| Additional seeds | 63 | 69,837 | 15,071 | 33 → 33 | 0 → 0 | 240 → 244 of 301 |
| Total | 225 | 231,477 | 53,428 | 84 → 84 | 0 → 0 | 804 → 818 of 1046 |

- [Final native check and GUT](https://github.com/zampolit73/Misdeal/actions/runs/49772942091) on [cdfbdc3](https://github.com/zampolit73/Misdeal/tree/cdfbdc311c484114b20ccdec43fb496aeca98e48) uses the combat stage and tests from this change, on top of 44c529e. It records all ten hits plus seed 431. All 150 recaptured frames in the ten clips match [the longer recordings](https://github.com/zampolit73/Misdeal/actions/runs/49771670422) byte for byte. All ten full Thrall trajectories match as well. [Control captures](https://github.com/zampolit73/Misdeal/actions/runs/49769710977) match [a second recording](https://github.com/zampolit73/Misdeal/actions/runs/49770011599) across 492 frames. Captures use 1280×720, Xvfb and dummy audio.
- The paired CSV compares the final stage in local headless replays to 162 Linux GL Compatibility controls and 63 additional local headless controls. For the first group we reuse the 138 [previous replays](https://github.com/zampolit73/Misdeal/actions/runs/49767875598) with the same stage as b593d09 plus 24 restored parent replays from the longer recording run. The additional group covers 21 new seeds at 30, 60 and 120 Hz. Local replays stop before opening rewards. An earlier full native run checked observed payouts before the last timing safeguard.
- All paired simulation traces, targets, attack and damage records, healing, sound requests, and outcomes agree. Only Thrall drawing positions changed, in 14 pairs at 30 Hz. All 134 pairs at 60 Hz and 44 at 120 Hz kept their original paths. No pair gained a half-hidden tick. Covered silhouette samples changed from 17,227,238 to 17,234,890. The increase of 0.044% includes the new contact poses. The existing speed cap of 840 px/s holds. Contact poses for 997, 713 and 113 at 60 Hz and 43 at 60 and 120 Hz retain the same damage ticks, distances and shared cells.
- An intermediate implementation reread the side during recovery and introduced a second step of up to 19.09 px in the 60/120 Hz local set. The final revision records the horizontal direction at the actual strike. Seed 431 also exposed a one-frame detour when the archer alone was frozen for 26 ms. Comparing cooldowns including hit stop restores the original path through the entire fight. Tests cover the approach, lethal hit, interruption, alternate targets, side crossing and release.
- GUT passed 565 tests in 101 scripts with 114,084 assertions and 26 warnings. The check covers the branch battle scripts. Windows and device audio were not reviewed.

## Follow-up · [Line formation reviewed](DEATH_WAGER_FLANK.md)

Check line / Staged, seed 713 at 60 Hz, ticks 563 and 631 (86.71 and 98.87 px). A Thrall reaches the Knight from a different angle while another prepares its own swing. The recorded initial poses stay separate across the first eight samples at both hits. Verify rendered frames before changing this separate formation.
