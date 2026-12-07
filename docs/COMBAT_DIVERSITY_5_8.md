# Combat Diversity 5.8 — isolated Kennels one-axis pressure

2026-12-07 · Godot 4.7.2 · base `dfe62c3fd64229cf8dffc66bfbe9133bd09d4b87`. Diagnostic, not production approval.

## Contract and playable QA variants

Keep the exact selected living B, original hound/handler roles, two formations, fixed lunge mechanic, normal damage, speed, attack intervals, range, body sizes and all shared resources unchanged. Inheriting the existing isolated B scene, two QA-only F6 entries increase **only both hounds' instance max/current HP** after native spawn and before battle readiness; update the original HP bar max/value. Keep the actual UnitData identity (controller detects the original resource path). No change to shared UnitData, persistent campaign trial, deck, F5 or save schema.

- F6 → Акт I → БОЙ → search `diversity58`: **ПСАРНЯ · ГОНЧИЕ +25% HP · QA** / **+50% HP**. Select either formation and squad. F9 replays; F10 returns.
- Original unmodified QA B: `diversity52`. Actual campaign/manual save/reward trial stays unmodified under `diversity55`.
- Real 5.7 pre-III 27 profiles (12 solo/15 duo; seven naturally wounded; no invented trio), both layouts. Six matched contexts per layout/profile: original, +25%, +50%, each with two plans. All other mounted stats/positions and seed 713 fixed.
- **Default:** original Assault / Nearest.
- **Staged:** default positions and other hero's Assault / Nearest. One hero (Mage if present, else Ranger, else solo Knight) first Assault / Nearest until personal kill or 5s timeout, then explicit Hunt target = handler. A solo tests the same plan and does not gain a fictitious ally. Actual order journal records assigned target and transition cause. This is one specific policy, not all possible staged plans.

[Source profiles from 5.7](qa/combat_diversity_57/profiles.json) · [compact results](qa/combat_diversity_58/results.json) · [audit](../scripts/dev/kennels_pressure_tuning_audit.gd) · [verifier](../scripts/ci/verify_kennels_pressure_tuning.py) · [CI](../.github/workflows/kennels-pressure-tuning.yml).

## Measured actual outcomes

| Variant | Policy | Wins | Mean loss of carried human HP | Max loss | Mean fight (s) | Warnings / contacts | Downs |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| B | Default | 54/54 | 12.738% | 19.636% | 6.189 | 76 / 51 | 0 |
| B | Staged | 54/54 | 23.296% | 69.697% | 6.799 | 76 / 56 | 0 |
| +25% | Default | 54/54 | 14.722% | 24.831% | 6.474 | 76 / 58 | 0 |
| +25% | Staged | 54/54 | 25.047% | 69.697% | 7.059 | 76 / 62 | 0 |
| +50% | Default | 54/54 | 17.138% | 41.818% | 6.826 | 76 / 60 | 0 |
| +50% | Staged | 54/54 | 27.462% | 97.576% | 7.268 | 76 / 72 | 0 |

**+50% HP is the recommended next campaign QA candidate, not a released balance decision.** Under default, +4.400 percentage points vs B, 35/54 more loss, 19/54 equal, none lower; 24/24 solo and 30/30 duo win (mean 20.582% and 14.383%), 14/14 wounded wins (17.504%). No downs. Still much lighter than the III natural ordinary reference mean 28.459% in 5.6 (different distribution; compare those exact paired routes before concluding). No new warnings introduced; longer hound survival converts some warnings into contacts. Mean fight length rises by 0.637 s; 60/60 launched lines connect. Avoid making hounds HP-sponges solely to hit a target mean.

**Staged Hunt is not the recommended default.** All 324 fights win, but on +50% the solo staged mean loss is 42.379%, duo 15.528%, wounded 28.412%; one real 66-HP solo Mage finishes with 1.6 HP (97.576% loss). Across boosts no staged case reduces damage relative to same-boost default; 54 stage switches per boost, 54/51/44 via personal kill and 0/3/10 via timeout. No handler-death warning cancellation in staged cases, zero misses across the entire matrix. The 5.7 immediate all-hero Hunt had 11 human downs and 2 defeats; delayed Hunt removes those losses on B but is still inferior to eliminating the threat up front. Preserve freedom to choose it. 5.7 deliberate knight screen remains the proven redirect policy, not a requirement.

## Tests and limits

- Local 324/324 actual fights, 10,257/10,257 runtime checks, 1,668/1,668 enemy damage events on original correct contact cels, 815,305 caption-rect observations with zero body/ownership errors. Independent verifier matches all 54 revived B/default damage ledgers exactly with 5.7; confirms only both hounds' max/current HP change between versions; verifies actual switch journals, path/contact and lunge damage. The first discarded implementation duplicated UnitData and lost the resource-path identity, preventing special behavior; fixed before the valid matrix, no discarded outcomes included.
- Local real same-session route smoke 54/54: B → +50% → actual F9 replay → +25% → B, both formations, no shared stat bleed, correct current/max and visible health bar range/value, native planner editable, no save mutation. Local F6 Hub 503 live routes; all three pressure entries distinct (the original B remains via separate search). Local Godot import completed without parser/script errors; negative test altered one hound's mounted HP by +1 and verifier rejected the exact row.
- Exact 5.7 revision CI: `47853719269` pre-III tactics green, `47853718870` actual pre-slot pressure green, `47853718886` manual native/headless green (corrected short hint), Armory manual `47853719136` and slot `47853718960` green. 5.6 actual progression replay `47853718842` green; the prior dummy renderer error did not recur in that run. Separate Armory wounded natural pressure `47853719054` and campaign progression `47853718877` fail verifiers ("wrong actual battle" / "not actual campaign Battle"); independent issues, no guard weakened. New 5.8 CI pending, actual local native visual inspection not run. No commercial/release sign-off.

## Next gate 5.9

Do **not** alter the F5 pool yet. Use exact ordinary III paired campaign routes to compare the original B against +50% (and actual original ordinary fight if possible), preserving real selected card, source builds and reward/restart/Last Deal flow. Prefer a bounded check with owner manual review rather than another open-ended isolated tuning sweep. If acceptable, propose final independent Kennels production unit/encounter/card identity and eligibility in III–IV window; no mandatory slot or stats promotion before evidence/owner approval. Preserve owner-selected art and 12+XIII campaign structure.
