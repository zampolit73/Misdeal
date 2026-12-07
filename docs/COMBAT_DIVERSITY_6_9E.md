# Combat Diversity 6.9e — front hold and actual Knight pressure (2026-12-08)

Status: **REJECTED for live use**. QA-only experiment on `art/battery-role-concepts`, stacked draft PR #163; no merge or new registration. Continue from 6.9d and the 0780e486 checkpoint. Existing original B lane/discharge, factor 1.35, owner-selected A operator/sentry art, slot VI/VII eligibility, ordinary F5, 46-card main, unit stats, battle geometry and save policy are unchanged.

## Verify the previous revision before changing tactics

- 6.9b [47918089185](https://github.com/zampolit73/Misdeal/actions/runs/47918089185) succeeded. 6.9d [47918089311](https://github.com/zampolit73/Misdeal/actions/runs/47918089311) at 3661b3e: actual downloaded headless archive 16106920597, SHA256 `004c5feb8fb7c3a2807fef9d280b311e66cbc409d20bd3498aad709b96a90c6f`. Reverified using unchanged 6.9d gate: 24 matched, 0 replay/coverage rejects, 18,249 checks; four new Knight downs and short-hold contact gate remain red. Native archive 16104758737 SHA256 `dc130fe6a77ed705148f803de7ba8b3c083f1dd268fd833c98478d236af8cec0` contains three refusals before campaign mount: unsafe environment. The setter and factor getter in SceneTransition accepted headless only; the CI driver uses X11.
- 6.9c [47918089225](https://github.com/zampolit73/Misdeal/actions/runs/47918089225) still failed at the 29215 Ranger probe on one DummyTexture RID allocation leaked at exit, not a campaign outcome mismatch. Downloaded 16104007746 and repeated the precise input. All four probe/RNG/pre/attempt marker streams are identical; the leak did not recur. Exact SHA256 and a clear unresolved status in [retry receipt](qa/combat_diversity_69e/rid_exit_retry.json). Do not mark it fixed or waive any runtime-error gate. Native 6.9c job subsequently lacked a results.json because of the upstream failure.
- Actual headless gate smoke in disposable and rejected profiles: 14+14 checks; focused GUT: 5/5, 906 asserts, including 16 predicate cases and existing SVG lifetime/relic crop tests. Native resolver opt-in requires debug, disposable normalized path, X11, explicit env flag and the exact single native QA script; no unrelated script, ordinary game/F5, release or normal profile. Existing headless contract and accepted factors unchanged. Native runner now also executes a strict wrong-script negative control. Real local X11 could not run (Xvfb absent, dummy Xorg could not create sockets). Fresh Actions and actual rendered PNGs still required; do not treat headless input as native evidence.
- Earlier full gameplay RNG and mounted checkpoint gate retained; Reward save.phase timing divergence from 6.9d remains separately open.

## Controlled intervention and selection

Only the healthy front Knight's first DEFEND duration changes from 2 to 4 seconds. Rear 4s DEFEND/next plan, coordinates, lane, stats, fixed FPS, offer policy and unhealthy/solo fallback remain exact. `battery_campaign_front_hold_run.gd` is a separate QA driver. No production tactical change. The strict verifier requires immutable pre-target probes, actual natural mounted HP/build/draw, delivery receipts, six terminal arms (default/spread/guard2/guard2-resumed/front4/front4-resumed), exact real Table Continue and complete gameplay RNG trajectory for both guard variants, and no new individual human down versus **each** baseline. Mean <= spread +5pp, no increase vs guard2, strict contact reduction, no missing role/layout/wounded/slot coverage. Never select by target result or skip fatalities.

Frozen [previous 24 groups](qa/combat_diversity_69e/review_inputs.txt) and [60 new seeds](qa/combat_diversity_69e/inputs.txt), Knight 29501–29560 alternating VI/VII, natural counterpart preference, no HP/offer injection. All eligible healthy Knight+Mage groups selected before target. Actual prior ZIP supplied 96 control paths (default/spread/guarded/guarded-resumed) and prior probe receipts; 48 new front4 review paths and 108 independent paths fresh locally. CI reruns all paths and probes on exact revision and uploads full logs even when gate is red. Local full artifact compacted into results with raw-log hashes; full new workflow artifact required for remote evidence.

## Actual ordinary attack pressure vs bolt damage

Separate read-only diagnostic driver subscribes to actual ordinary attack `diagnostic_damage` and human `damage_received` signals; independently replays seven frozen pairs. 14/14 matched, 0 rejects; exact preparation, target, checkpoint, results, RNG and Continue markers, total received = ordinary + actual bolt, per role including rear. Ordinary means actual enemy melee AND ordinary ranged (skeleton and bone_archer), not a residual attributed blindly to melee. First-battle Knight:

| Seed | Starting HP | Guard2 ordinary + bolt | Front4 ordinary + bolt | End HP 2→4 |
|---|---:|---:|---:|---:|
| 29210 | 190 | 108 + 40.095 | 86.4 + 26.73 | 41.905 → 76.87 |
| 29402 | 149.5 | 122 + 27.5 | 104.95 + 44.55 | 0 → 0 |
| 29419 | 124 | 94.3 + 29.7 | 94.3 + 29.7 | 0 → 0 |
| 29421 | 160 | 107 + 44.55 | 107 + 44.55 | 8.45 → 8.45 |
| 29424 | 138.4 | 96 + 42.4 | 93.85 + 44.55 | 0 → 0 |
| 29426 | 172 | 120 + 44.55 | 96 + 44.55 | 7.45 → 31.45 |
| 29433 | 154 | 122 + 32 | 109.45 + 44.55 | 0 → 0 |

[Per-hit actual source/role/cycle receipts](qa/combat_diversity_69e/pressure_results.json). 29402 takes an additional bolt contact; full health 29419 and 29424 still die. Longer initial defending is insufficient against repeated mixed damage. An absolute-HP budget is useful to diagnose, not a casualty exemption or post-hoc selection.

## Final local gate — 42 matched / 0 replay rejects / 32,544 checks

60 fresh probes: 53 offers, 7 no-offer. All 18 naturally eligible healthy Knight+Mage selected (layout 0/1 = 11/7, seven wounded rear including two in layout 1). Combined 42 groups (40 healthy, one wounded spacing, one solo), 252 terminal routes, 84 exact actual Continue pairs, 3,957 full gameplay RNG receipts, 16 wounded groups. All coverage checks pass, no replay rejection. First-battle results, not a claim of 42 XIII completions:

| Cohort | Policy | Wins | Human downs | Mean carried HP loss % | Actual bolt contacts |
|---|---|---:|---:|---:|---:|
| all 42 | default | 42 | 37 | 44.535 | 159 |
| all 42 | spread | 42 | 16 | 52.339 | 235 |
| all 42 | guard2 | 42 | 10 | 49.996 | 179 |
| all 42 | front4 | 42 | 9 | 46.582 | 175 |
| review 24 | default | 24 | 20 | 44.763 | 90 |
| review 24 | spread | 24 | 6 | 50.355 | 124 |
| review 24 | guard2 | 24 | 4 | 48.692 | 98 |
| review 24 | front4 | 24 | 4 | 45.775 | 98 |
| fresh 18 | default | 18 | 17 | 44.231 | 69 |
| fresh 18 | spread | 18 | 10 | 54.985 | 111 |
| fresh 18 | guard2 | 18 | 6 | 51.736 | 81 |
| fresh 18 | front4 | 18 | 5 | 47.657 | 77 |

Four prior Knight deaths remain; five new holdout Knight deaths vs default (29507/29526/29531/29555/29559), 29526 also vs spread. Ten strict casualty violations across nine cases. 17 nonfatal >5pp loss comparisons recorded, including 29208 vs guard2. Aggregate healthy contact reduction 174→170 passes, but layout 1 contacts actually increase 64→70; wounded groups have 68→71 contacts despite zero downs vs guard2's one. Lower overall loss/downs does not justify individual sacrifice. `verify_battery_campaign_front_hold.py` returns 1 intentionally. No old gate changed, no role substitution, no native evidence asserted. Compact [full comparative receipts](qa/combat_diversity_69e/results.json) and [actual pressure](qa/combat_diversity_69e/pressure_results.json) retain source hashes and outcomes.

## Next: 6.9f, isolate rear longitudinal depth

Keep the 2s original guard as control and test a single rear x-depth contrast (65→40 px behind Knight **only if legal and outside the horizontal bolt lane**). Keep lateral separation unchanged, 4s rear hold, stats, damage, targeting, RNG, art and natural carried HP fixed. Aim to shorten exposure to ordinary attackers without an extra retreat/sacrifice. Verify nonoverlap and legal formation in both layouts first; if geometry fails, report rather than force a placement. Review all 42 groups including nine failures; freeze separate independent natural seeds before target. Capture actual ordinary/bolt loss and attacker/cycle ledger for the nine failures and near-downs. Check no new human down versus every control, aggregate mean/contact gate, ranged role coverage, wounded and exact Continue; no post-hoc HP-based exemptions. If it fails, retain QA-only. Never expand F5/deck/save or merge #162/#163 before their independent native/owner, campaign save and registration gates. Check fresh exact-revision Actions and the native negative/actual frames before claiming repair complete.

## Exact revision remote handoff

Code/evidence commit [0036da6](https://github.com/zampolit73/Misdeal/commit/0036da6fb2cc07cb2756c3fd2d8a5f0485f00014). At observation all fresh push workflows were still running/queued: [6.9e](https://github.com/zampolit73/Misdeal/actions/runs/47926687922), [6.9d with native negative and X11 actual capture](https://github.com/zampolit73/Misdeal/actions/runs/47926687771), [6.9c](https://github.com/zampolit73/Misdeal/actions/runs/47926687535), [6.9b](https://github.com/zampolit73/Misdeal/actions/runs/47926687614), [6.9 RNG](https://github.com/zampolit73/Misdeal/actions/runs/47926688630). Recheck exact revision and ZIPs before further native claims; the experimental casualty gate should be red if reproduced. PR #163 remains open draft, unmerged, base #162 (43dacb1). PR #162 remains open draft, unmerged, base main 1bf5a96; exact [47871182447](https://github.com/zampolit73/Misdeal/actions/runs/47871182447) headless job succeeded, native job failed in genuine F5 routes. No merge or main update.
