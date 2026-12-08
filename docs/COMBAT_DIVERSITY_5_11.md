# Combat Diversity 5.11 — live-deck integration candidate

2026-12-07 · Godot 4.7.2 · base `1bf5a9648b742cc62a8950a2d0e96b1b26628599`. **Candidate on `qa/kennels-live-deck`, not yet merged into main.**

5.10 registered route [47866187960](https://github.com/zampolit73/Misdeal/actions/runs/47866187960) native job 146793025195 completed successfully: 12 actual restart/choice/fight phases, 375 checks; headless job 146793025733 later passed all 12 phases/353 checks. Older 5.5 full headless/native 47866187616 now green after the evidence-only CSV folder import isolation. Prior 5.9 broad PR smoke 47863076899 green. Do not equate native automation with human visual/balance acceptance.

## Candidate policy

- Add exactly one `cursed_kennels` to `ACT1_CARD_IDS` (46 → 47). Same tier 0 and eligibility from III as registered 5.10. Existing shuffling, mandatory combat, wizard intervention, held-card handling, rejected history and XIII unchanged. No mandatory appearance, no alternative live card removed, no stat, resource, timing, artwork or save-schema change. Existing saves preserve their original deck without injection; only new runs use the enlarged pool.
- Direct canonical Battle, reward, save and archive unchanged from 5.10. F6 5.10 registered fixture accepts the enlarged deck without duplication. Legacy 5.5 fixture stays explicitly on its old pool. Existing old natural diagnostics (`kennels_campaign_trial_run`, `kennels_early_prefix_run`, `armory_campaign_trial_run`) freeze only the pre-5.11 46-card pool inside their guarded temporary QA driver, before the first genuine deal. Ordinary F5 driver never freezes the pool. Strict historical Kennels verifier verifies ordered pool and marker in each log, rather than silently treating changed RNG as the same cohort.
- Updated release test expectations of 47 distinct cards and 24 distinct Act I encounter resources (the new encounter already exists in 5.10); earlier content and art hash assertions remain. No historical evidence rewritten.

## Actual local evidence

[Cases](qa/combat_diversity_511/cases.txt) · [machine-readable verified results](qa/combat_diversity_511/results.json) · [headless/native branch CI](../.github/workflows/kennels-natural-deck.yml).

**Model-only** actual RunState deal APIs: 288 runs (96 seeds per protagonist), 12,594 checks. 138/288 (47.92%) see first Kennels offer (III 84, IV 54, 46 per hero), 150 no offer; 87 chosen, 51 rejected, 60 held and 60 returned (21 at Wizard intervention). No I/II offer, including pre/post Wizard intervention, duplicate ID or boss regression. Model completes choices to sample rules, not a combat win rate. Simulated pre-5.11 checkpoint validates and reloads exact 46-card deck/offer without adding Kennels.

**Genuine F5 flow**: bounded discovery seeds 1–5 for each hero, alternating baseline/recruit policy as recorded; second exact replay of all 15. Main → Intro → Class Select → actual Table → actual event and prior battles → ordinary chosen Kennels if present at III/IV → actual fight → actual saved Reward → Main Continue, claim reward → actual Table checkpoint → Main Continue. No QA mount, fabricated history, seed selection after the fact in replay, injected HP, changes to rewards, or forced appearance. 15/15 route outcomes on the frozen manifest; 6 actual target wins, 9 no target offer in first four deals; 133 checks. All three heroes, both slots, both formations, two solo and four duo, some wounded. Both actual Continue calls preserve carried build and exact single Fate record. Both lunge intercepts recorded; these six cases are integration evidence, not sufficient to infer balance or full campaign XIII win rates.

| Role / seed / policy | Slot / layout | Actual prior choices | Result |
| --- | --- | --- | --- |
| Knight 2 recruit | IV / 0 | lost_purse, bone_shepherd, ash_rest | win |
| Knight 4 recruit | III / 1 | ash_rest, debtor_bones | win |
| Ranger 2 recruit | IV / 0 | lost_purse, bone_shepherd, ash_rest | win |
| Ranger 4 recruit | III / 1 | ash_rest, debtor_bones | win |
| Mage 4 recruit | III / 1 | ash_rest, debtor_bones | win |
| Mage 5 baseline | IV / 0 | borrowed_boots, ash_rest, graveyard_ambush | win |

**Regressions:** 5.9 historical 27/27 terminal routes, 9 exact triples, all 27 pre-battle and attempt ledgers identical to checked-in 5.9 results (28.459/13.680/19.797% means). 18/18 exact pre-III actual 5.7 prefixes. Registered F6 12 phases/353 checks, legacy F6 10 phases/228 checks, Hub 508/508. Targeted GUT 22/22 (23,838 assertions, existing transparent idle-frame repair warning). Local renderer is headless; still known ObjectDB/resource teardown warnings. No art/provenance or licensing changes and no release clearance. Native 5.11 CI required; branch remains gated regardless of local pass.


## 5.11a — independent native cohort gate

Exact candidate `8ea2d7a3237970ce828f2afd40fe7136abf5eb81`, [workflow 47868931502](https://github.com/zampolit73/Misdeal/actions/runs/47868931502): **headless SUCCESS**, model gate 12,594 checks/288 runs and actual 15/15 with 6 genuine wins, 9 no-offer and 133 checks. **Native FAILURE** at the first preselected headless-pass case, before a Kennels offer. Independent download of native artifact 16080594238 verified ZIP SHA-256 `87be83352c09097e77bcdcbb6301d4973c64dc6e7818602f44d8057c1a34ee06` and actual log/revision. Knight 2 recruit chooses the same first two cards as headless. Slot III differs: headless offers ash_rest/bone_swarm, native candle_seller/cursed_armory. Slot IV headless offers cursed_kennels/whispering_well, native grave_crossfire/ash_rest. Native terminal marker is genuine NO_OFFER after four resolutions; shell expected five PNGs and exited 1. No target battle occurred; no native success, no demonstrated runtime battle failure. Cause of different offers not established; existing global RNG and timing/renderer differences remain a separate reproducibility question.

Repair QA only: same predeclared 15 input seeds in both modes; headless outcomes stay frozen. Native now runs all 15 rather than selecting six based on headless; classify each actual strict terminal marker, no forced offer, no retry/selection after results. Require all 15 logs, **at least six actual Kennels wins**, all three protagonists, both III/IV and both formations; five unique actual 1280×720 PNGs for each target pass, none for no-offer; exact offer/Fate/Continue/actual scene and lunge checks retained. No-offer cannot satisfy a win, early end/engine error/missing capture still fails. Allow a longer job deadline (90 min) for all 15 real graphical cases; unchanged per-process timeout. No gameplay or production RNG change.

Local verifier recheck of independently downloaded headless ZIP (artifact 16081764544, SHA-256 `82a386734c1e786ef64234a0de7b8ba82a678191358b14b65c93cc47253e2470`): same 15/6/9/133. Negative test replacing Knight 2 headless log with actual native no-offer fails frozen headless; native accepts its no-offer classification but rejects the next actual headless victory lacking native captures. No fabricated native PNG or claim of native completion. Revised CI remains required. Source-only Battery role proposals are separate review PR #163, not part of this QA repair.

## Next

Inspect revised 5.11a headless/native CI and actual screenshots; preserve genuine outcomes and repair any failure. After green and owner review, merge candidate into main, rerun main broad tests and record observed CI. Until then main remains the 46-card 5.10 registered build. For player review on main use F6 `diversity510`. Do not claim 47-card ordinary F5 available on main until merged. Continue via this branch rather than recreate 5.11.
