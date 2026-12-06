# Combat Diversity 1.1 — paired Weaver's Yard audit

2026-12-06. Continuation of [1.0](COMBAT_DIVERSITY_1_0.md).
**Functional candidate passes; tactical pressure gate remains OPEN.**
No campaign promotion, new art, new final enemy identity, or production stat changes.

## Review route

F6 → II · БОЙ (or all acts) → search `diversity11`:
- **ТКАЦКИЙ ДВОР · A · механика QA** (baseline net).
- **ТКАЦКИЙ ДВОР · B · СЕТЬ И РУБАКА** (linked net candidate).

Both have four selectable enemy arrangements. I/II are unchanged 1.0 positions;
III/IV move the spearman ahead of trapper and cleaver, with upper/lower
alternatives. All retain the exact same three human UnitData and net parameters.
Use same party, formation and actual plan. F9 repeats the route, F10 returns.

Candidate B: when the visible net resolves and genuinely catches an alive hero,
choose the caught hero nearest the live cleaver (exclude Jack from target
selection). Temporarily redirect cleaver and multiply its previous movement
multiplier by 1.35. It must reach ordinary attack range and use its actual
attack interval and damage. No auto-hit, forced damage, new production AI,
or HP change. Restore exact multipliers and release forced target on net
expiry, dead source/cleaver/target, terminal result or exit. QA line shows
actual active link; old placeholders and warning geometry are not final art.

## Matched evidence

Local Godot 4.7.2, relevant runtime/catalog source matched to main
`bad4d687688334bc214b8796dee8b303b218abb0`, not a fresh full checkout.
Actual F6 launch/planner/normal battle processing, new isolated user directory.
32 pairs / 64 natural fights (seed 713): bare Knight/Mage, recorded Act I
victorious Ranger solo entering II, recorded wounded inherited trio at II
entry and same trio at recorded position VI HP; restored recorded build
fields and hero HP, include actual Jack if active. Four enemy arrangements,
two plans: Assault/nearest vs all heroes explicitly targeting trapper with
the real planner. Compare only matched starting roster/HP/damage/interval/
speed/position. Controlled actual BattleUnit fixture separately tests
warning, victim vs miss, actual target redirection, no early/bonus damage,
one ordinary in-range attack registered with real HP delta, cleanup.

| Variant | Natural wins | Caught units | Link starts | Redirects | Cleaver hits while caught | Total hero HP lost |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| A, I/II | 16/16 | 15 | 0 | 0 | 0 | 484.0 |
| B, I/II | 16/16 | 15 | 4 | 0 | 0 | 484.0 |
| A, III/IV | 16/16 | 8 | 0 | 0 | 0 | 436.7 |
| B, III/IV | 16/16 | 8 | 8 | 0 | 0 | 418.0 |

All 963 checks passed; 148/148 prior pilot checks and 436 QA Hub routes
passed too. No campaign rewards/save/progression. Existing 1.0 main CI
[Combat Diversity](https://github.com/zampolit73/Misdeal/actions/runs/47677038211)
and [Godot smoke](https://github.com/zampolit73/Misdeal/actions/runs/47677038308)
passed. 1.1 exact-commit CI pending. [Full case rows and alternate timing](qa/combat_diversity_11/cases.json).

Controlled strike is NOT counted as natural evidence. No natural redirected
target, no cleaver strike inside catch window, all wins (including Ranger solo
with zero aggregate loss). Screened arrangements help keep cleaver alive
for link onset, but B does not increase aggregate hero HP loss (902.0 vs
920.7). Focus trapper costs more aggregate HP than Assault here; not a
validated counter. Earlier launch (0.8 s vs 1.8) plus longer catch (2.6 s
vs 1.6) only in III/IV was tested symmetrically with the same 64-case matrix;
caught units fell from 8 to 2 per variant and still no natural linked strikes.
Reverted timing. Do not infer good balance from 963 checks, nor use a forced
diagnostic strike to claim useful pressure.

## Next gate

Retain this QA comparator for mechanics iteration; do not promote Weaver's
Yard on these data. Prototype a distinct target/space decision (e.g. ranged
slinger and ambusher in Abandoned Orchard, or telegraphed armor sweep in
Cursed Armory) rather than repeatedly inflate enemy HP/damage or conceal
the weak net. Battery remains the stronger first candidate, with two
natural defeats in 1.0. For selected mechanics, obtain 2–3 genuinely distinct
original art alternatives under D168, real role animation and native 1×
review, then campaign slot/odds and save/resume checks. Preserve 12+XIII,
F5, no undead Act II, approved assets and separate 14.4 teardown/release lane.
