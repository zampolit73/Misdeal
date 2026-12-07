# Combat Diversity 6.9b — healthy Knight guard, exact natural holdout

2026-12-08 · draft PR #163 · base `f31614e5588952ebbb1504a33bb69d8d863b8e2a` · QA only.
Main remains 46 cards; #162 Kennels remains independently blocked (native 5 < 6 and PR smoke GUT). No merge or production registration. Selected A role art, B horizontal locked-lane/telegraph and isolated factor 1.35 stay unchanged. [6.9](COMBAT_DIVERSITY_6_9.md) rejected generic screening despite exact replay.

## Implementation and frozen policy

`battery_campaign_guarded_run.gd` extends the exact 6.9 campaign driver. It uses actual mounted carried HP and native placements / CombatPlan orders, never grants HP, forces an offer or edits a resource. Solo: unchanged default. Group without a Knight at least 75% of effective max HP: exact 6.8 spread (4s Defense / Nearest → Assault / Nearest). Group with a healthy Knight: Knight on actual operator source side, nearer the source and ahead; other heroes behind and more than 46px away vertically from the predicted horizontal lane, 65px longitudinal spacing where legal. Guard holds 2s (warning locks at 1.8s), ranged holds 4s (first impact 3.1s); both then Assault. Native collision/clamp, Jack unchanged. This is an experiment in legal preparation, not a new shield/interception mechanic, enemy AI, or mandatory player automation. The threshold, orders and holdout inputs were chosen before holdout outcomes.

`verify_battery_campaign_guarded.py` checks exact natural prefix, offer, actual mounted roles/HP/build, complete save and gameplay RNG checkpoint, actual plan and positions/journal, genuine target reward and Main Continue, native collision, no new individual downs or first defeats vs **both** controls, healthy guard mean loss no more than spread +5pp. Solo / spacing must exactly reproduce the corresponding control battle ledger, plan and reward checkpoint. Independent holdout must include at least two distinct healthy-guard seeds, two distinct wounded seeds, VI and VII; all selected entries must match, not just successful ones. For every selected holdout entry: separate real Table → Main → Continue route, exact return receipt, complete RNG state receipt sequence and terminal downstream result. Old 6.9 verifier retains identical criteria (13 matched, 3,407 checks, zero pairing errors, three rejected screen cases, exit 1).

## Local Godot 4.7.2 results

- 19 exact three-way groups (17 eligible, two no-offer), 57 terminal routes; 51/51 first target wins and authentic reward/Continue, zero pairing or strict risk errors, **5,197 checks, exit 0**. 26 control logs and 33 probes reused verbatim from 6.9, 13 fresh guarded runs. Independent holdout: 18 new natural probes, 14 eligible and four no-offer; all six satisfying healthy guard or any hero below 75% threshold selected before battle. 18 fresh terminal routes on selected inputs plus six additional real resumed routes, all matched; 293 matching gameplay RNG receipts across resumes. Thus 37 new final terminal routes, 18 new probes. Fresh full control rerun in Actions, not yet observed complete.
- Harness issue: a local wrapper was edited while its earlier batch was executing, yielding failed shell invocation logs. Three whole groups (all arms and resumed) repeated; all original logs retained locally and their SHA256/error summaries in committed evidence. No failed tactical result dropped. Import passed with no parse/script errors; existing teardown warnings remain. Four deliberately falsified receipts (branch, source, unmounted coordinate, order) rejected.

Percentages are mean first battle loss relative to **carried human HP**, not final campaign win rate. Downs are actual individual heroes reduced to zero.

| Subset | N | Default HP loss / downs | Spread HP loss / downs | Guarded HP loss / downs | Bolt contacts D/S/G |
|---|---:|---:|---:|---:|---:|
| All eligible | 17 | 38.312% / 6 | 34.052% / 0 | 32.952% / 0 | 40 / 43 / 37 |
| Healthy-guard branch | 4 | 41.153% / 3 | 44.865% / 0 | 40.025% / 0 | 14 / 19 / 13 |
| Wounded (any human below 75%) | 8 | 48.481% / 5 | 38.116% / 0 | 36.389% / 0 | 19 / 21 / 17 |
| Independent holdout | 6 | 39.612% / 4 | 42.993% / 0 | 40.455% / 0 | 17 / 24 / 18 |

All six default downs were fragile Mage/Ranger roles; zero after either spread or guarded. 4 solo, 9 spacing, 4 healthy-guard. Among healthy-guard runs, loss lower than spread in all four, no new downs. Independent six: four distinct seeds (29101, 29102, 29103, 29107); the two VI/VII pairs with same seed have identical pre-profile and combat, not six statistically independent profiles. Healthy guard has actual trio and duo in two independent holdout seeds and one old diagnostic, all layout **0**. The fixed holdout had no eligible selected Ranger start; no substitution. Wounded spacing in 29101 has higher nonfatal loss than default (33.43→49.95% in both slots); independent overall 40.455% vs 39.612% default, not uniformly better. Overall final XIII/terminal win counts default/spread/guarded 12/11/11 including no-offers; these different downstream action sequences are not causal evidence about XIII. No claims of guaranteed damage avoidance or universal optimal tactic.

Evidence: [predeclared inputs](qa/combat_diversity_69b/holdout_inputs.txt), [compact paired ledgers and rejected issue evidence](qa/combat_diversity_69b/results.json). Raw full logs and results generated by `bash scripts/ci/run_battery_campaign_guarded.sh /tmp/battery69b-ci` after Godot import; workflow `.github/workflows/battery-campaign-guarded.yml` exports raw artifacts even on fail. Full local RNG resume trajectory equality via 293 receipts.

## Decision / remaining gates

Local bounded 6.9b gate passes, replacing rejected 6.9 screen as the preferred **QA candidate** only. No live controls, deck, arena/art, hero/enemy stats, save schema or F5 changes in this step. 6.9 exact workflow [47908072637](https://github.com/zampolit73/Misdeal/actions/runs/47908072637) passed import and exact RNG checkpoint/isolation; full campaign gate still running at observation. Do not reinterpret a red historical rejection as passing.

Next 6.9c: freeze an additional natural cohort before outcomes, require actual healthy Knight guard on the other layout (1) across distinct seeds and both ranged roles, including wounded rear and nonfatal loss regressions; preserve 6.9b evidence and no-new-down rule. Add native actual preview/readability and real input/reward/Continue verification; review before suggesting a production tactic. Production deterministic save/RNG migration remains separate (including existing saves / ordinary F5 isolation); independent card registration and live-draw gate remain later. #162 must separately meet its native and smoke acceptance. Do not merge either draft.
