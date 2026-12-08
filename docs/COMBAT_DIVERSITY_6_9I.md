# Combat Diversity 6.9i — support-target interruption diagnostic

**Status: pre-registered QA-only candidate; no gameplay approval.**

## Hypothesis

The two recurring Act I pressure patterns have authored support dependencies:

- **Threadbare Theatre:** the puppeteer maintains protective threads on its marionettes. It is a ranged target and qualifies for the existing support priority.
- **Court of the Mute:** the Ash Scrivener starts the verdict cycle; the bailiffs temporarily focus the marked hero. The scrivener is a ranged target and qualifies for the same existing priority.

The candidate changes only the second **ASSAULT** priority of rear Mage/Ranger from weakest to support. Existing depth40 deployment, Knight-first DEFEND nearest, 2s/4s hold timing, legal placement solver, hero stats, enemy stats, encounter rules and RNG implementation remain unchanged; actual per-route RNG receipts are checked.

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
