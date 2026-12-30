# Encounter checks after the Act I arena pass · 2026-12-30

The arena art stays unchanged. These are checks for the current orders and
patrol stats. The archived data still describes the original runs.

## Armory 4.7

[Godot 4.7.2 replay](https://github.com/zampolit73/Misdeal/actions/runs/52689188268)
at 75c6407c, the parent of [#171](https://github.com/zampolit73/Misdeal/pull/171),
reproduced both archived matrices exactly (180 cases and 16 controls).
The same matrices on [55774250](https://github.com/zampolit73/Misdeal/actions/runs/52495050051)
and [daaf87b3](https://github.com/zampolit73/Misdeal/actions/runs/52596695310)
agree with each other. Only spread_hunt changes. All 196 initial snapshots,
120 other Armory results and eight other controls are identical.

[Hunt outcomes](combat_diversity_47/hunt171.json) are the changed fields only,
keyed by profile/formation/candidate for the 60 Armory cases and by profile
for the eight native controls. The verifier compares complete rows including
the motion and damage ledgers. It still requires zero caption intersections
and ownership errors. Different fight lengths result in 570422 measured
caption rectangles and 387062 checks. Armory winners are unchanged.

Three native controls now win where they lost. Keep these visible for the
next balance review. These are fixed scenarios, not a campaign win rate.

| Profile | Encounter |
|---|---|
| mid_knight_solo | threadbare_theatre |
| mid_mage_trio | last_bell |
| late_knight_solo | death_wager |

## Act II · firepot_solo

[Replay of b43d7f37](https://github.com/zampolit73/Misdeal/actions/runs/52689188268)
reproduced the 10.2 hash. Projecting the [2.84 patrol](travel_road_v5/normal.md)
onto that trace accounts for all 3235 normalized records in both
[55774250](https://github.com/zampolit73/Misdeal/actions/runs/52495050290)
and [daaf87b3](https://github.com/zampolit73/Misdeal/actions/runs/52596695515).

The late shield starts at 82.82 HP (101 × 0.82) instead of 69.7, takes 34.2
twice and loses its remaining 14.42 HP on frame 390. Its two strikes now
deal 10.4 each (13 × 0.8) on frames 296 and 371. The firepot strike still
deals 9.6 on frame 497. Knight ends at 299.6 HP. Positions, timings, targets,
special events and cues match. The check accepts only the current full hash
on this route. The six other routes still use the archived hashes.

## Court 13.3

[26 legal starts](https://github.com/zampolit73/Misdeal/actions/runs/52689023581)
isolated the change in the Hunt case. At x=458.595 the Knight now draws
both guards. At x=444 and x=436 the Mage remains marked. Use 80% of the
legal horizontal span (442.8) for the negative F6 entry only. Require both
living guards to have the same living Mage target on both sides of the
warning-to-verdict transition. Preserve the positive Assault entry at
x=458.595, two live redirects, both wins and F9/F10.

## Guard Kennels 1.6

Keep the 40 original pairs. The Hunt trio can finish before its previous
second lunge. [Legal opening study](https://github.com/zampolit73/Misdeal/actions/runs/52689552727)
found a first-lunge miss with Knight hunting hound 1 and Mage hunting hound
0 on formation 0 for all six tested Knight starts from x=490 to 513.
Pair 41 uses (500,406) and (440,383). Require legal separated starts, equal
A/B preparations and hound 0 missing a living Knight on the first path.
A cancellation or interruption cannot count as a miss. There are 82 natural
battles and 1500 checks including the separate boundary tests.

The [first rerun](https://github.com/zampolit73/Misdeal/actions/runs/52690297254)
passed the 82 fights and exposed the same coverage gap in the next art check.
Guard Kennels 1.7 reuses the 1.6 opening for the original 16 trio cases
and four additional split Hunt cases. The [second rerun](https://github.com/zampolit73/Misdeal/actions/runs/52691149352)
matched all 15 comparisons but the trio no longer intercepted a lunge.
Replay the existing 1.6 spread duo on formation 1 as well. Knight intercepts
the charge aimed at Mage. Compare the complete mechanical records including
path traces for all 24 fights (six controls and 18 art comparisons).

Guard Kennels 2.7 uses the same forty historical openings and the additional
control in all three variants. The individual cooldown starts only after
the first lunge. Both variants with lunges must miss on that first path.
The expanded totals cover 41 triples (123 battles).
