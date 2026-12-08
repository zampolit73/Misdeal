# Combat Diversity 6.9i — support-target interruption diagnostic

**Status: REJECTED in matched tactical diagnostic; engine-exit hygiene BLOCKED; no gameplay approval.**

## Hypothesis and fixture boundary

The frozen Last Battery target battle runs the synthetic encounter `qa_diversity_last_battery`, not the production Threadbare Theatre or Court of the Mute encounter resources. Its actual test roster is melee skeleton sentinels plus ranged bone archers. The candidate changes only the rear Mage/Ranger second **ASSAULT** priority from weakest to the existing support priority, which should select the ranged bone archer (the in-game name in this fixture is "Расчётчик") ahead of melee sentinels.

The fixture does not instantiate Threadbare's tether controller or the Court verdict controller. Their telemetry presence must therefore be recorded as false; this pilot makes no claim about those special encounter mechanics. Existing depth40 deployment, Knight-first DEFEND nearest, 2s/4s hold timing, legal placement solver, hero stats, enemy stats and RNG implementation remain unchanged; actual per-route RNG receipts are checked.

## Diagnostic scope

- Five frozen diagnostic campaigns: 29402, 29419, 29706, 29525 and 29602.
- All prior controls, including the rejected 6.9h weakest-finishing candidate.
- Actual campaign routes, target battle, reward checkpoint and Continue.
- Exact gameplay RNG receipts and plan journals.
- Read-only enemy attack telemetry: combat time, attacker, actual target, distance, attack interval/range, target HP, active hero plan stage, Court verdict mark/phase and Threadbare tether state.
- Nine previously selected natural holdouts from the earlier 60-profile blind cohort. Their selection is reused exactly; their target fights are not run in this diagnostic pilot.

## Rejection rules

Reject immediately if the candidate introduces any new hero down against any previous control, loses a previously won battle, changes geometry or any non-target plan field, changes Continue/RNG receipts, or produces an unclassified incoming-damage event. A loss regression above five percentage points is also a diagnostic risk.

This five-case pilot can only reject or remain incomplete. Even a clean pilot cannot promote the tactic. Promotion requires the full historical 66-case matrix plus all nine untouched natural holdouts, wounded-role/layout coverage, strict individual no-new-down, mean-loss/contact, replay/Continue, native and player-review gates.

## Production boundary

No changes to production battle AI, enemy resources, card/deck registration, stats, arena art, F5 campaign RNG or reward rules. The candidate is opt-in in the QA driver only.

## Frozen holdout and remote-run caveat

The nine selected natural holdouts are reused from the earlier 60-profile blind selection and are not reselected based on 6.9i outcomes. The 6.9h remote rerun encountered a separate, unselected seed 29851 with 106 ObjectDB instances and 3 resources still in use at exit; the strict verifier correctly rejected that probe run. 6.9i validates only the nine frozen selected probe profiles and does not waive the 29851 resource-exit issue.


## First CI attempt — technical verifier dispatch failure

[Action 47996834165](https://github.com/zampolit73/Misdeal/actions/runs/47996834165) completed the import, targeted GUT, all 45 route processes and all nine frozen holdout probes. The replay verifier's hard-coded special-receipt allowlist omitted the new mode and its resumed variant, so the generic preparation verifier rejected the valid support plan as "wrong legal preparation orders" before the tactical comparison. The negative gate also accepted some of these early failures as mutation rejection; it is strengthened to require the exact expected assertion for each tamper case. This run is **not** a tactical pass or rejection.

Raw-log inspection only (not an acceptance result): support priority selected the ranged bone archer. It reproduced the same two Knight deaths in 29402 and 29706 and the 0.15-HP Knight survival in 29419 as the weakest late-finishing candidate. It worsened the wounded layout-1 Ranger case 29525 (in-battle Knight HP 24.3→11.3; Ranger 38→23.15 versus late finishing), while improving the wounded Mage case 29602 (Knight 64.3→77.15; Mage 28.35→43.2). In the three critical cases, the selected ranged target and outcome were effectively the same as weakest; rear heroes' first stage-2 hits were late, while enemy attacks began before or near the rear hold boundary. The strict replay/Continue/attack-timeline checks must be rerun after fixing dispatch; no promotion.

## Exact rerun and independently verified evidence (2026-12-08)

[Action 47999840941](https://github.com/zampolit73/Misdeal/actions/runs/47999840941), head `3c4173b5b2bb0e5ee3f48f1c0d82c36c273ef952`, completed 45 routes, five pilot probes and nine frozen independent probes; import and GUT 7/7 (1,211 assertions) passed. The Python verifier then raised NameError (missing math import) and the negative gate expected the inherited rather than the new mounted-plan assertion. Downloaded artifact 16140848545, SHA-256 `e1b045bd53746601a8d02b3ede2079a327d5469f2d8afe63ab2553e89ec19090`, independently rechecked against exact revision sources with these fixes. The clean negative baseline now runs before tampering; exact assertion matching and two fixture/controller mutations added.

Offline verification of the original CI raw logs: 5 matched, 0 replay rejects, 5,076 assertions, 232 RNG receipts per arm across five exact Continue pairs, 7/7 intended negative rejects. Timing, ordinary damage reconciliation, actual mounted coordinates/plan journals, and synthetic encounter/controller absence are verified. Nine previously frozen holdouts remain probe-only. Full result remains exit 1 by design; no new runtime run is claimed.

| Mode | Wins | Mean loss % | Human downs | Bolt contacts |
|---|---:|---:|---:|---:|
| Default | 5/5 | 48.847 | 5 | 20 |
| Depth40 | 5/5 | 48.254 | 3 | 21 |
| Late weakest | 5/5 | 46.299 | 2 | 14 |
| Late support | 5/5 | 46.941 | 2 | 13 |

Support is **REJECTED**: two new individual Knight downs vs default (29402/29706); 29419 remains at 0.15 HP, Ranger 29525 worsens by 10.795pp loss vs late weakest, Mage 29602 improves. All actual first ordinary enemy attacks occur at 2.80–2.95s, before the rear 4s hold ends. The first bolt warning resolves around 3.1s. Late target priority does not prevent initial pressure. Do not promote the candidate or retune production stats.

**Separate engine-exit gate BLOCKED:** all 45 terminal route and 14 probe logs contain ObjectDB exit warnings; 27 also contain resource-in-use errors. The inherited route/probe readers historically permit that specific teardown line while interpreting gameplay receipts. The new explicit hygiene ledger reports every affected log and its digest rather than conflating matched gameplay with clean runtime. Do not waive this blocker. [Compact evidence](qa/combat_diversity_69i/remote_review.json). Next isolate and resolve QA teardown (including 29851, repeated 29402, 29525) with exact receipt comparison before further policy sweeps; then test an earlier rear hold release as a single-axis diagnostic, not a default recommendation. Full 66+9, native pointer, live RNG/F5, old saves, owner review and both draft gates remain mandatory.
