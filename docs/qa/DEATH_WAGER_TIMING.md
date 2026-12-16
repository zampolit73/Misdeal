# Death Wager · Two attacks 50 ms apart

16 December 2026 · [Earlier handoff](DEATH_WAGER_CONTACT.md) · [Replay pairs](wager_timed_pairs.csv) · [Measured hits](wager_timed_hits.csv)

## What to watch

Select the campaign presentation for death_wager, pack / Staged, seed 43. Watch the lower Thrall as the Ranger falls. At 60 Hz an arrow leaves the Ranger at 5 HP on tick 619. One Thrall finishes the Ranger on 621 and its partner hits the Knight on 624. At 120 Hz the archer finishes the Ranger on 1245 and the second Thrall hits on 1251. The two losses are 50 ms apart at both rates.

| Rate | Knight damage tick | Draw origins in px | Shared cells | Knight HP |
| --- | ---: | ---: | ---: | ---: |
| 60 Hz | 624 | 140.08 → 60.21 | 0 → 55 | 180 → 172 |
| 120 Hz | 1251 | 83.99 → 59.94 | 0 → 39 | 180 → 172 |

The two Thralls can take separate approaches when the Ranger is vulnerable, both attacks are imminent and the Knight is already in reach. The first recovers along a curve while the second reaches the shield. A nearby idle guard gives them space. For an early approach the stage checks whether a living archer is targeting the Ranger, in range and due to fire by the second swing. A Ranger already within one hit of falling can trigger preparation without the archer. Only actual damage and the current target authorize the handoff. The time limits, readiness checks and the existing 840 px/s cap apply in draw space.

An earlier candidate moved too soon in seed 29 at 60 Hz and 149 at 120 Hz. The distances on the Ranger hits at ticks 615 and 1249 rose from 64.2 to 84.4 px and 57.3 to 70.6 px. The final check restores the original positions in those fights. At 30 Hz seed 43 has a different attack sequence and retains the original presentation. The three previous contacts in 997, 713 and 113 at 60 Hz kept their original ticks, distances and mask counts.

## Verification against 7baac2b

| Godot 4.7.2 | Pairs | Live ticks per version | Events per version | Half-hidden ticks | Ranger half-hidden ticks | Shared cells on damage |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Linux GL Compatibility | 138 | 134,645 | 32,550 | 46 → 46 | 0 → 0 | 466 → 468 of 631 |
| Local headless | 24 | 26,995 | 5,807 | 5 → 5 | 0 → 0 | 96 → 96 of 114 |
| Total | 162 | 161,640 | 38,357 | 51 → 51 | 0 → 0 | 562 → 564 of 745 |

- The first 138 rows pair the [control captures](https://github.com/zampolit73/Misdeal/actions/runs/49763532395) with the [final replays](https://github.com/zampolit73/Misdeal/actions/runs/49767875598). Both QA revisions use 7baac2b as base. The first run restores its parent stage for the control. The [final driver and tests](https://github.com/zampolit73/Misdeal/tree/43fd66f6a5c295b4837bf8e95138db1475b173e4) use the same driver logic, Xvfb at 1280×720 and dummy audio. The two new contact clips match the earlier candidate across 63 recaptured frames. The last 24 rows use eight further pack / Staged seeds at 30, 60 and 120 Hz, locally without rendering or opening rewards.
- Per-tick simulation traces and event hashes match. Attacks, targets, damage, healing, audio requests, results and observed payouts agree. Only seed 43 at 60 and 120 Hz changed displayed positions. The guard moved by up to 37 px at 60 Hz. No pair gained a half-hidden tick. Total hidden samples went from 11,785,459 → 11,790,829. The 60 Hz fight trades a peak of 27.4% for 42.0% coverage of a living actor. In the 120 Hz fight the peak stays at 47.9%. Inspect the approach and recovery when reviewing contact.
- The mask comparison uses the [previous measurement](DEATH_WAGER_CONTACT.md) on living actors, excluding HUD, effects and fallen units. Shared cells show silhouette contact, an approximation of hand placement. The 745 recorded hits are positive Thrall damage to surviving Knights during live combat. A zero alone does not establish a visible miss.
- GUT passed 562 tests in 101 scripts with 114,065 assertions and 26 warnings. Four new tests cover order, interruption, recovery, the guard, shot readiness, range and target. No new art, audio, save fields or battle rules. Windows playback and device audio remain unreviewed.

## Follow-up · [30 Hz archer handoff resolved](DEATH_WAGER_TURN.md)

At 30 Hz in pack / Staged check seed 2026 ticks 318–331 and seed 1471 ticks 318–328. The second Thrall is already dead. An archer kills the Ranger one tick before the surviving Thrall hits the Knight. The vertical gap is about 96 px and there are no shared mask cells in the first four samples. Across the 30 Hz pack replays there are ten instances of a Thrall hitting a surviving Knight within six ticks of the Ranger falling to an archer. In all ten, the observed early masks stay separate. Four involve a single remaining Thrall (1471, 2026, 1723 and 4111). Keep the six two-enemy cases (17, 713, 3517, 653, 2791 and 83) as a separate comparison. Review rendered frames before classifying these hits.
