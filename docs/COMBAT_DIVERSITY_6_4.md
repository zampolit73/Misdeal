# Combat Diversity 6.4 — actual pre-slot Last Battery pressure

2026-12-07. Review branch `art/battery-role-concepts`, PR #163, base `1b6979d3f241faef9ab79d5c5d323924a873414a`. No live card, stats, timing, arena, art, campaign policy, saves or F5 changes. Main remains the 46-card pool; separate Kennels candidate PR #162 is not promoted (strict independent native gate previously 5/10 wins, minimum 6).

## Previous gate: 6.3 native verified

[Run 47879046388](https://github.com/zampolit73/Misdeal/actions/runs/47879046388) exact revision succeeded: 60,461 headless checks (32 fights/16 identical tick pairs); 19,461 native checks (8 fights/4 identical pairs), 7,186 native ticks, 21 operator contacts and 21 release marks, 20 sentry contacts, 12 bolt resolves, 936 warning samples and zero caption errors. Downloaded artifact 16084999776; ZIP SHA-256 `967c52d35879167dd1230674b2fd340e5542a126f8b099e1fa03cc5e4aae646f` matched GitHub digest; CRC, revision, 56 actual 1280×720 PNGs and all listed frame hashes verified. Reviewed a montage of the original trio+Jack preparation, movement, contacts, warning, discharge and result. The operator death capture coincides with the modal result, so not an unobstructed death-pose review. Still screenshots and telemetry do not replace owner normal-speed review.

## Authentic input and actual battle method

- Same 15 pre-slot profiles from 12 real Act I campaign routes as 4.7/5.3: II–III (4), VI–VII (5), IX–XI (6). The source cohort has six solos, six duos, three trios; three profiles include Jack. The source lines are independently hashed and matched to their original CONTROL record. One late table checkpoint has no fabricated native encounter.
- Use the existing recorded-build restorer, protagonist/recruitment order, exact carried HP, effective hero stats, artifacts, upgrades, scars, debt, marks, starting style, oath, fates and Jack. QA-local gold 200. No active card, save or persistent progress. Each fight starts independently with seed 713 at 60Hz.
- 60 paired A/B cases: 15 profiles × two actual enemy formations × two legal opening positions. A = actual F6 `diversity23:battery_a` ordinary-only control, B = actual F6 `diversity63:battery_original_b` selected A-role art on gallery B, unchanged additional fixed-lane bolt. Exact start snapshot, roster and stats across each pair. A uses stand-ins; 6.3 already proved exact old/new B mechanics. Packed = centre line, spread = alternate top/bottom lanes; both use Defense / nearest for four seconds then Assault. Only initial placement changes; no manual dodging during autobattle.
- 28 ordinary native-context fights from 14 actual battle-start records, both policies, original encounter resource and actual native battle scene; equivalent relative legal placements in each arena, wave-two Assault as required. They are contextual comparisons, not identical enemy or terrain pairings.
- Record actual human net HP loss before rewards / incoming human HP, wins, human downs, Jack downs separately, contacts, warnings/resolves/cancellations, lane geometry, ordinary ledger, role contact cels and caption rectangles. Keep every result including defeats. Wounded means at least one entering hero below current effective maximum, not merely a low max caused by a scar. Independent verifier checks source hashes, complete Cartesian product, actual mounted stats, pair starts, native contexts, lane contacts and timing.

## Observed local results (Godot 4.7.2)

[Compact actual cases](qa/combat_diversity_64/cases.json) (120 battery + 28 native contexts, raw digest and source/script digests) and [independently verified summary](qa/combat_diversity_64/summary.json). **3,729 checks, zero failures; 356 actual original ordinary enemy contacts, 207,361 caption rectangles, zero body intersections/owner errors.** B: 133 warnings, 109 resolves, 24 cancellations, 147 contacts. Both A and B won 60/60. Human downs (instances, not distinct battles): A 8, B 14; Jack downs 4 each. B took 9.238s mean vs A 8.732s.

| Cohort | Pairs | A mean loss | B mean loss | B−A (pp) |
|---|---:|---:|---:|---:|
| All | 60 | 21.868% | 38.674% | +16.806 |
| Early II–III | 16 | 34.598% | 52.141% | +17.544 |
| Middle VI–VII | 20 | 22.698% | 36.382% | +13.684 |
| Late IX–XI | 24 | 12.689% | 31.604% | +18.915 |
| Solo | 24 | 30.030% | 43.163% | +13.133 |
| Duo | 24 | 16.745% | 31.057% | +14.312 |
| Trio | 12 | 15.787% | 44.928% | +29.141 |
| Wounded entering | 8 | 25.307% | 58.530% | +33.223 |

B costlier in all 60 matched pairs. B packed 40.677% vs spread 36.670%, improvement 4.007 points on average (17/30 better, 4 worse, 9 equal); downs unchanged, not a universal counter. Wounded B: 7 human downs across eight cases; highest individual recorded loss 86.192% on late_mage_trio. Early Ranger solo mean loss 63.508%; early Knight solo 52.719%; all still won. Native context layout-0 comparison (28): native 26/28 wins, B 28/28; loss 31.660% vs 41.279%. Early 24.883% vs 54.217%; middle 28.397% vs 35.964%; late 40.344% vs 36.243%. Native source encounters differ, so use these only for placement context.

## Decision and next gate

Do not enforce an early III/IV slot or blindly reduce stats, do not register B yet. Provisional VI–VII candidate for an isolated actual campaign replacement/continuation trial; IX–XI is a separate late fallback, not an approved slot. A higher-level party is not automatically safer: wounded and trio costs remain substantial. First run a one-axis tactical counterplay probe on recorded pre-VI/VII profiles (same B and only planner order/position changes, protect solo/wounded; if needed separate cadence/strength candidate against unchanged B). Assess reward/continuation across XIII before promotion and preserve owner art A/gallery B. No assertion of final difficulty or player preference from these samples.

## Reproduce

```sh
XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --editor --import --quit
XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --fixed-fps 60 \\
  --script res://scripts/dev/battery_slot_pressure_audit.gd -- /tmp/battery64-cases.json
python3 scripts/ci/verify_battery_slot_pressure.py /tmp/battery64-cases.json /tmp/battery64-summary.json
```

[Exact-revision CI workflow](../.github/workflows/battery-slot-pressure.yml) uploads raw ledger, revision and complete log. Local import and runner passed; new remote execution pending. The 6.3 native verdict is independent and already verified.

## 6.5 follow-up — physical deployment qualification

Exact-revision [CI 47881426008](https://github.com/zampolit73/Misdeal/actions/runs/47881426008) succeeded, reproducing 3,729 checks / 148 fights. 6.5 added the actual drag-release friendly-overlap assertion which 6.4 did not perform: one historical spread deployment among the 11 selected profiles (late Mage/Ranger/Jack, formation 0) overlaps Mage and Jack. Therefore “legal” in 6.4 means clamped and editable, not a fully proved drag-release-legal cohort. Historical records are intentionally frozen; the [6.5 counterplay audit](COMBAT_DIVERSITY_6_5.md) repositions the affected hero only, reruns all four paired plans, and preserves unaffected baselines. Do not generalize full UI legality to 6.4.
