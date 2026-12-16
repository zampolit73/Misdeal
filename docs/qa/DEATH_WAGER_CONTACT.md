# Death Wager · Thralls changing targets

16 December 2026 · [Native replays and unit tests](https://github.com/zampolit73/Misdeal/actions/runs/49758869254) · [Candidate with driver](https://github.com/zampolit73/Misdeal/tree/e0bc92b852a32353755b8ea3e5b342f9d66f32bd) · [Previous review](DEATH_WAGER_RANGER.md)

## The hit

Replay the campaign presentation with pack / Staged, seed 997, at 60 Hz. An upper Bone Thrall leaves the Ranger at 8 HP on tick 614. An archer kills the Ranger on 623. On 625 the lower Thrall retargets the Knight and deals 8 damage synchronously, taking the Knight from 180 to 172 HP. Before the change the attack and hit poses played 130.92 px apart. Even two ticks later the silhouettes still had a visible gap.

When one Thrall leaves the Ranger alive with no more HP than the loss just dealt, its attack record marks a short opportunity to make room. On recovery, let the next ready Thrall step into the space between the heroes if the Knight is already in melee range. Keep the second Thrall close to the living Ranger. After the Ranger falls, bring the second Thrall toward the Knight's open right side and ease back after contact. The existing front-line speed limit still applies. The mark expires on the next attack or after 420 ms. Only the campaign Death Wager stage uses the adjustment. No simulation coordinates, targets, timings, art, sounds or save fields changed.

Three recordings at 60 Hz show a positive hit on the same tick in both versions. In each case the Knight loses 8 HP.

| Seed | Damage tick | Attacker | Origin distance in px | Shared mask cells |
| --- | ---: | --- | ---: | ---: |
| 997 | 625 | bone_thrall_8 | 130.92 → 60.48 | 0 → 46 |
| 713 | 631 | bone_thrall_7 | 77.76 → 59.5 | 0 → 48 |
| 113 | 631 | bone_thrall_7 | 70.88 → 59.59 | 0 → 46 |

## Evidence and limits

| Runtime | Pairs | Live ticks per version | Events per version | Any unit ≥50% hidden, ticks | Ranger ≥50% hidden, ticks | Overlap on damage |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Godot 4.7.2 GL Compatibility | 120 | 114,441 | 28,203 | 42 → 42 | 0 → 0 | 386 → 389 of 542 |
| Godot 4.7.2 headless | 18 | 20,204 | 4,347 | 4 → 4 | 0 → 0 | 76 → 77 of 89 |
| Total | 138 | 134,645 | 32,550 | 46 → 46 | 0 → 0 | 462 → 466 of 631 |

[Native pairs](wager_contact.csv) · [Extra pairs](wager_contact_extra.csv) · [Recorded hits](wager_contact_hits.csv)

The workflow runs both versions of all 120 prior fixtures against 078016b. It imports the project on Linux, uses Xvfb at 1280×720 with dummy audio and replaces only the stage for the control. The same Godot version ran six fresh seeds 43, 149, 431, 569, 1471 and 3517 in pack / Staged at 30, 60 and 120 Hz locally without rendering. The local replay stops after the result without opening rewards. Local early-exit resource warnings were cleared by allowing the harness to finish scene cleanup. Native replays include the reward check for eligible wins. Captures expire after 14 days.

All paired combat traces, attack and damage records, healing and sound requests, outcomes, elapsed time and any opened rewards matched. The largest change in other living units' displayed positions was 0.000 px. All guard and Thrall steps stayed within 840 px/s. Individual contacts bring costumes closer together and the total covered sample count changed from 9,567,813 to 9,586,597. No pair gained a tick at or above the half-hidden threshold.

Count overlap on the actual positive-damage tick only for Bone Thrall attacks on a surviving Knight while both units are alive and the battle remains live. Sample alpha ≥ 0.5 at 2 px spacing on the displayed sprite masks. Shared cells measure silhouette overlap, not exact hand placement. Check the recorded images for pose quality. The separate half-hidden measure includes all living units in draw order and excludes labels, VFX and fallen actors. CSV peak gaps cover all observed guard or Thrall attacks. Use the hit rows for this specific pair. Windows and device sound were not reviewed.

Godot 4.7.2 passed 558 tests in 101 scripts, 114,043 assertions, 26 warnings (25 numeric comparisons and one test cleanup). Three new tests cover the timed approach, release, target preservation and guard conditions.

## Follow-up · [Resolved in the paired replay](DEATH_WAGER_TIMING.md)

In the extra set, seed 43 at 60 Hz plays a different sequence. An archer leaves 5 HP on tick 619, the upper Thrall kills the Ranger on 621 and the lower Thrall hits the Knight on 624. Its 140.08 px gap is unchanged. At 120 Hz the archer finishes the Ranger. The gap on tick 1251 falls from 132.06 to 83.99 px, but the masks first overlap two ticks later. A separate experiment that started both enemies earlier hid 94% of one Thrall at tick 626 in the 60 Hz case. That version was discarded. Keep this case separate and preserve the three matched contacts above when evaluating a new two-lane approach.
