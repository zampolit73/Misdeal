# Combat Diversity 1.2 — Cursed Armory

2026-12-06 · follows [1.1](COMBAT_DIVERSITY_1_1.md).
**Isolated playable mechanic candidate; natural activation and multi-target gate
observed, balance/native art acceptance still OPEN.** User asked for more
varied combat, not more mandatory resolutions. No F5 or campaign promotion.

## F6 route and player decision

Search `diversity12` in Act I / БОЙ:
- **ПРОКЛЯТАЯ ОРУЖЕЙНАЯ · A · обычные атаки** — same roster with ordinary single-target attacks.
- **ПРОКЛЯТАЯ ОРУЖЕЙНАЯ · B · замах и уязвимость** — armor replaces ordinary attacks with a fixed frontal swing.
Both use real Battle preparation and plans; two authored enemy deployments
(center/lower line). F9 repeats the route, F10 returns. No normal rewards,
save, archive or resolution. The existing Iron Wall plate and approved
crypt-guard, bailiff and thrall actors are **temporary same-act stand-ins**.
No new/replacement illustration accepted and no new final animation.

## Mechanic contract — B only

The armor approaches normally. When an actual living team-0 combatant
(including Jack) enters 110 px of the armor, lock floor origin and direction
toward the closest. Hold the armor in place for 1.1 s of visible warning.
The wedge has 110° total angle, 138 px radius, 32 arc segments, clipped
to the actual walkable floor; the exact rendered polygon is the hit test.
Resolve once against current alive occupants' feet, not the originally
targeted actor. Each hit uses 2.1× actual compensated armor damage through
BattleUnit.take_damage (armor, relic/guard and death handling retained).
No friendly fire. No damage on warning if source dies. No extra ordinary
attack while a swing is active (B uses replacement attacks).
For 1.6 s after resolution the armor remains still and targetable; received
damage multiplier is 1.25× its previous value. Then restore its previous
state; if a combatant is still in range, begin a new visible windup, else
allow ordinary pursuit. Death, terminal result or exit cancels/cleans the
state, and never reactivates a dead source. A 0.18 s impact footprint and
then a recovery ring, with textual phase cue, are QA geometry only.
UnitData is identical in A and B, based on existing crypt sentinel with
ordinary splash removed: 215 HP, 18 damage, 1.15 s interval, 62 range/speed,
27 body radius and 1.08 visual scale before standard party compensation.

## Evidence

Local Godot 4.7.2, actual F6/planner/normal battle, source SHA matched relevant
main files to 21b1b26756677d4d0efae0953466ab43898d959f (working project,
not a freshly cloned full checkout). One seed (713). 24 matched A/B pairs:
Knight, Ranger and Mage solo, Knight/Mage duo, trio, and Ranger-led trio
with the real Jack event state restored before scene mount; exact start
HP/roster/stats/positions checked. Two enemy formations and two opening
policies:
- **packed:** legal forward placement, ordinary Assault for all;
- **screened:** Knight forward, ranged farther back with actual 4 s hold,
  then Assault. Jack receives unchanged pet spawning/behaviour.
These are composite policies; do not attribute differences solely to the
arrangement or hold order. Actual hero HP loss excludes Jack; pet loss
is recorded separately. All roles remain viable in this limited matrix.

Controlled fixture separately verifies just-before-resolve no damage,
sector/floor/rear/range, switched occupants, two actual in-sector hits,
friendly exclusion, actual recovery amplification, correct restoration,
and cancellation on real enemy death. Natural assertions verify hold/anchor,
zero ordinary armor hits in B, cleanup and isolated save/progression;
natural multi-occupant hits and natural recovery damage specifically gated
instead of using only a forced strike.

| Variant / policy | Natural wins | Resolved swings | Occupants hit | Multi-hit swings | Actual recovery damage | Total hero HP lost |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| A / packed | 12/12 | 0 | 0 | 0 | 0 | 914.56 |
| A / screened | 12/12 | 0 | 0 | 0 | 0 | 1474.68 |
| B / packed | 12/12 | 12 | 12 | 0 | 1098.30 | 728.54 |
| B / screened | 12/12 | 24 | 28 | 4 | 1197.60 | 1410.48 |

639/639 assertions, 48 natural fights. In B: 45 warnings, 36 resolves,
40 occupants hit (28 Knight, 4 Ranger, 4 Mage, 4 Jack), 1329.84
actual sweep damage and 2295.90 damage to armor during recovery.
No normal armor hits in B (86 in A). In both screened trio+Jack cases,
two natural swings struck multiple occupants; actual pet health lost 45/45
each, Knight lost 180/180, while A lost Knight too but Jack survived.
This documents distinct threat and trade-off; not a balance claim.
All 48 battles won; total hero loss B 2139.02 vs A 2389.24. The long
hold opener is worse for this matrix, not a recommended counter.
Neither the net result nor the new armor proves that campaign difficulty
or fun is solved. Legacy 148/148, QA Hub 438 paths and controls.

[Exact rows](qa/combat_diversity_12/cases.json). Previous 1.1 main CI
passed [mechanics](https://github.com/zampolit73/Misdeal/actions/runs/47679554420),
[smoke](https://github.com/zampolit73/Misdeal/actions/runs/47679554349)
and [Court/F6](https://github.com/zampolit73/Misdeal/actions/runs/47679554422).
Current 1.2 exact-head CI pending.

## Next gates

Native/manual gameplay and art not approved. Separate source-specific
animation (empty, non-skeleton plate silhouette; a credible long sweep,
readable locked windup, impact and recovery) from QA geometry. Original
armorer/guards and original weapon-rack/forge arena and card options
(D143/D167/D168) must be authored and reviewed at actual 1×.
Keep Battery as stronger first balance candidate; prepare its original
visual choices, then Abandoned Orchard (different positioning threat,
live slinger and ambusher only). Do not promote this encounter because
of a test pass: tune opener/role-specific danger in native review,
then registry/slot odds and save/resume. Preserve I–XII/XIII, bosses,
other approved art and separate 14.4 teardown/rights lane.
