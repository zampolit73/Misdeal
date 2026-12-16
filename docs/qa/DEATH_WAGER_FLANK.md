# Death Wager · Thralls flanking a moving Knight

16 December 2026 · [Previous review](DEATH_WAGER_TURN.md) · [Paired fights](wager_flank_pairs.csv) · [Damage frames](wager_flank_hits.csv)

## Reproduce

Use the campaign stage for death_wager with the Knight first and the Ranger second (line / Staged). At 60 Hz in seed 713, follow the lower Thrall as the Knight walks toward an archer. On tick 563 the Thrall was facing right with the Knight on its left. On tick 631 both Thralls were below the Knight and the lower one's attack stopped short. The other Thrall attacks five ticks later. In seed 997 they attack in the opposite order on ticks 629 and 635.

When both Thralls wait in reach of a passing Knight, the lower Thrall can now circle to his left, then step outward to let its partner pass. The upper one follows an arc below the Knight. They close at different heights. The approach survives a brief hit stop, uses the facing recorded on the real strike, and releases as the Knight moves past or the targets change. The shared limiter still caps the front line at 840 px/s. Only the presentation stage changed. No new assets, save fields or rules.

| Seed | Hz | Tick | Attacker | Draw distance in px | Shared samples | Knight HP |
| --- | ---: | ---: | --- | ---: | ---: | ---: |
| 713 | 60 | 563 | bone_thrall_6 | 86.71 → 61.13 | 0 → 12 | 225.0 → 217.8 |
| 713 | 60 | 569 | bone_thrall_5 | 68.87 → 68.87 | 40 → 40 | 217.8 → 210.6 |
| 713 | 60 | 631 | bone_thrall_6 | 98.87 → 62.65 | 0 → 23 | 168.3 → 161.1 |
| 713 | 60 | 636 | bone_thrall_5 | 64.09 → 68.73 | 19 → 47 | 161.1 → 153.9 |
| 997 | 60 | 629 | bone_thrall_5 | 83.77 → 68.73 | 0 → 42 | 168.3 → 161.1 |
| 997 | 60 | 635 | bone_thrall_6 | 98.63 → 62.65 | 0 → 23 | 161.1 → 153.9 |
| 4111 | 60 | 623 | bone_thrall_6 | 87.83 → 62.65 | 0 → 23 | 168.3 → 161.1 |
| 713 | 30 | 288 | bone_thrall_6 | 87.93 → 61.13 | 0 → 12 | 215.1 → 207.9 |
| 713 | 120 | 1262 | bone_thrall_6 | 90.42 → 62.65 | 0 → 25 | 168.3 → 161.1 |

The meter displays rounded damage. Each listed attack costs 7.2 HP. Distances use projected sprite origins. Shared samples count common cells on a 2 px opacity grid. They indicate silhouette contact, with no claim about exact hand placement. See [scope of measurement](DEATH_WAGER_CONTACT.md).

## Regression against e6b7069

| Set | Pairs | Changed paths | Live ticks per version | Events per version | Half-hidden ticks | Contacts on damage |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Line at 30 Hz | 26 | 24 | 11,409 | 5,852 | 3 → 2 | 139 → 188 of 234 |
| Line at 60 Hz | 26 | 21 | 21,987 | 5,825 | 2 → 0 | 138 → 183 of 234 |
| Line at 120 Hz | 26 | 20 | 44,071 | 5,552 | 5 → 1 | 151 → 194 of 234 |
| Other controls | 221 | 0 | 228,083 | 52,528 | 84 → 84 | 797 → 797 of 1,010 |
| Total | 299 | 65 | 305,550 | 69,757 | 94 → 87 | 1,225 → 1,362 of 1,712 |

- Local Godot 4.7.2 headless replays cover the previous 225 cases and 74 additional line cases. The line subset contains the same 26 seeds at each rate. Each pair uses a clean profile, fixed frame rate and dummy audio. Per-tick simulation hashes, target and damage logs, healing, sound requests and outcomes agree. The local replay ends before reward selection.
- Only Thrall draw positions changed. The other 221 control paths are identical. Among positive Thrall hits on surviving Knights, 137 more damage frames have shared samples and no previously touching hit lost contact. The 137 hits that gained contact averaged 86.11 → 62.24 px between draw origins. A separate hit in seed 509 at 30 Hz (tick 296) remains apart on the damage tick in both versions. Its first shared samples now arrive 100 ms later on tick 299. No individual replay gained a half-hidden tick. The line count fell from 10 to 3, a decrease of 7. Ranger half-hidden ticks were 0 → 0. Total covered samples 21,568,721 → 21,675,971, a 0.497% increase including closer hit poses. The overlap measure excludes fallen units, HUD and effects.
- An early approach made the Thralls cross each other while circling. A later version started a detour at the edge of reach in pack / Staged, adding a half-hidden tick in 3779 at 60 Hz. Requiring the lower Thrall to start inside its own attack range preserves the original paths in 2473 and 3779. Three new unit tests cover timing, range, hit stop, facing, spacing, release and retargeting.
- [Control recording](https://github.com/zampolit73/Misdeal/actions/runs/49777772144) and [paired recordings](https://github.com/zampolit73/Misdeal/actions/runs/49779357312) use the QA driver on e6b7069 and the candidate stage. [Final check](https://github.com/zampolit73/Misdeal/actions/runs/49779903038) on [c1676d4](https://github.com/zampolit73/Misdeal/tree/c1676d4e391fb15687764ceb2f7ec53413e4bf51) uses the final stage and unit tests. All 212 repeated line frames match the candidate byte for byte. The five line pairs include 305 rendered frames per version. The five line replays and two pack controls agree with the corresponding local draw and hit traces. Captures used Linux, GL Compatibility, 1280×720, Xvfb and dummy audio.
- Final GUT run passed 568 tests in 101 scripts, 114,109 assertions and 26 warnings. Windows playback and device audio remain unreviewed.

## Next review

Inspect the later pursuit in line / Staged, seed 17 at 60 Hz, ticks 776 and 849. The lower Thrall trails the Knight on a shallower angle. The measured silhouettes are separate at the damage tick. Review the rendered wind-up and recovery before deciding whether those swings need an adjustment.
