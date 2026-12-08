# Combat Diversity 6.5 — actual Last Battery counterplay

2026-12-07. Review branch `art/battery-role-concepts` / PR #163, base `587042b9ea65271e7fc7bf4f2ec062959443d76c`. Previous 6.4 [CI 47881426008](https://github.com/zampolit73/Misdeal/actions/runs/47881426008) succeeded: exact 3,729 checks / 148 fights, zero caption errors. Main `1bf5a9648` stays 46 cards; PR #162 Kennels separate draft with incomplete release gate, no merge.

## Question and method

Can a player use the existing preparation to evade the first 1.8s + 1.3s fixed-lane shot or eliminate the operator sooner, without raising incoming ordinary damage and casualties? No rule, art, arena, unit stat, damage, cadence, save, card or live deck changes. All cases run the actual `diversity63:battery_original_b` F6 scene with owner A roles / arena B / unchanged original additional bolt B. Each battle is independent at seed 713, fixed 60Hz, and restores exact authentic carried HP, hero and companion roster, effective stats and build from `docs/qa/combat_diversity_47/profiles.json`.

Predeclared cohort of 11 of the 15 historical profiles: all five at VI–VII (two solos, two duos, one trio), three early solos (stress tests only), two genuinely wounded late profiles (solo Knight and mage-led trio), one late duo with Jack. Six solos total. Four variants × two real enemy formations × 11 profiles = 88 fights, 22 exact four-way start groups. Not an unbiased representative sample of all draws.

All use the same legal alternating-edge spread positions (one repaired historical position; see below) and the same two real orders: Defense/nearest, followed by Assault/nearest (until the end). Factors are **first order duration** (4 vs 2 seconds, legal UI timeouts) and **second order explicit target** (none vs actual selectable operator; candidate may fall back to nearest if dead). Four actual plans:

| ID | First order | Second order |
|---|---|---|
| spread | Defense 4s | Assault, nearest |
| quick | Defense 2s | Assault, nearest |
| focus | Defense 4s | Assault, operator |
| quick_focus | Defense 2s | Assault, operator |

Prepare the very same weak reference and first-wave spawn slot used by the native input handler; not a fake target role or direct mutation of AI targets. The test applies plan data directly rather than simulating clicks. No changes after start; actual executor journal records entry, timing, targets, kills, deaths, outcome. No mandatory manual dodging in autobattle or QA-forced damage. Compare each variant to the same spread baseline, and each factor within both levels of the other factor. Independently verify 21 unmodified spread replays against 6.4 stored compact rows; one explicitly repaired group, source hashes, full cohort and identical starts, actual planner order/journal, cycle timing/contact geometry, art contacts, all failures/defeats and no progress/save mutation.

## Rejected first gate and corrected input

The first full run completed 88 fights but returned nonzero: 4 of 3,626 checks failed the newly added native drag-release overlap rule, one for each policy in the same historical profile/layout. Mage (512,327) and the automatically positioned Jack (516,320) are less than a body diameter apart. The old clamping-only check missed this. Do not report that run as green or change the frozen 6.4 ledger. The new QA-only deployment uses the exact original position unless the native predicate rejects it; then try 16px steps backwards along the same lane until the clamp and overlap predicates pass. Companion, enemy, all stats and order data are unchanged. Re-run the complete matrix, require identical corrected starts for all four policies and assert exactly four corrected rows. All other 21 spread baselines must match the historical ledger exactly.

## Reproduce

```sh
XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --editor --import --quit
XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --fixed-fps 60 \
  --script res://scripts/dev/battery_tactical_audit.gd -- /tmp/battery65-cases.json
python3 scripts/ci/verify_battery_tactical.py /tmp/battery65-cases.json /tmp/battery65-summary.json
```

[Exact-revision workflow](../.github/workflows/battery-tactical.yml) uploads raw ledgers, logs, revision and summary. Automated observations are not independent playtesting, player acceptance or live promotion.

## Observed corrected local result

Godot 4.7.2, [compact actual cases, rejected-run digest and provenance](qa/combat_diversity_65/cases.json), [independent verified summary](qa/combat_diversity_65/summary.json). **88/88 battles completed; 3,631 runtime checks, 0 failures, 825 actual original enemy contacts, 313,414 caption rectangles, zero intersections/owner errors.** Confirmed 21/21 unchanged spread baselines exactly match 6.4 compact records; corrected Mage (464,327) instead of (512,327), Jack untouched. 84/84 full raw rows from unaffected cases reproduced the rejected first run exactly (excluding the added adjustments field). No casualty/defeat hidden.

Rates below use incoming human carried HP as denominator, exclude Jack HP, count human down instances (not necessarily distinct fights). All four policies share the same 22 groups.

| Plan | Wins | Mean HP loss | Human downs | Bolt contacts | Bolt resolves |
|---|---:|---:|---:|---:|---:|
| Spread / defense 4s | 22/22 | 41.575% | 7 | 44 | 40 |
| Quick / defense 2s | 22/22 | 40.874% | 6 | 45 | 39 |
| Focus second order | 20/22 | 54.019% | 12 | 35 | 34 |
| Quick + focus | 14/22 | 80.298% | 22 | 34 | 32 |

- Shorten defense only: mean -0.701pp, improves 3 groups, worsens 4, ties 15. VI–VII +1.361pp (34.423→35.783%), all 10/10 wins each. Wounded subgroup 4/4 wins each, 55.316→48.199%, only two paired improvements, two ties. Not a universal counter; first-bolt human contacts remained 26 across both.
- Explicit assignment after 4s: +12.444pp, 19/22 worse, two better, one tie; two wounded late Mage-trio losses. VI–VII 44.835%, higher than baseline in all 10 pairs, still 10/10 wins. Actual second-order targets: 32/32; target assignment really executed. Fewer bolt contacts (44→35) but worse total cost.
- Combining earlier transition and target: +38.723pp, 21/22 worse, eight defeats including both formations of early Ranger and Mage, mid Mage-trio, wounded late Mage-trio twice and late Mage/Ranger/Jack. All 22 matched groups more costly than quick only. VI–VII 77.082%, 9/10 wins; all four wounded cases costlier vs spread, two won. Actual second-order targets 36/36; first-bolt human contacts 24 (vs 26), total bolt contacts 34 (vs 44), but whole-fight loss outweighs this improvement. Fewer shots are not by themselves proof of safer counterplay.

## Decision: next step 6.6

Do not recommend blanket direct operator focus or claim that rushing/dodging solves the fixed horizontal lane. Keep the existing spread + 4s nearest baseline for placement comparison; the 2s alternative remains a situational tool. The fact that the selected B mechanic adds damage over uncapped native attacks and carries particular risk for early solos/wounded is still material. VI–VII remains provisional only. Before a real isolated VI/VII campaign continuation, test one factor — supplemental bolt damage coefficient (frozen actual B 1.70× source damage, diagnostic 1.35× and 1.15×), unchanged ordinary stats/attacks and all timing, geometry, roster, visuals. Compare both neutral planned openings and wounded/solo risk; do not implement a different B or change live policy without evidence. These candidate coefficients are hypotheses, not approved changes. Any subsequent campaign trial must preserve authentic VI/VII prefixes, rewards, saves/Continue and progression through XIII. No promotion of either draft branch and no mandatory slot.

New exact-revision CI pending; this is local headless evidence, not independent native UI input/playtesting.
