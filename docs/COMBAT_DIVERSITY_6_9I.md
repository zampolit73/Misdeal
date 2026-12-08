# Combat Diversity 6.9i — support-target interruption diagnostic

**Status: pre-registered QA-only candidate; no gameplay approval.**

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
