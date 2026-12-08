# Combat Diversity 6.9g — existing rear finishing priority and native pointer (2026-12-08)

QA-only, `art/battery-role-concepts`, draft #163 stacked on #162; main still 46 cards. Tested code/CI [c5886ed](https://github.com/zampolit73/Misdeal/commit/c5886ede28f5d9f3728c8da61303000557ccaa5e). No production combat, card, artwork, F5, RNG/save schema or registration change. Approved A operator/sentries, B lane and 1.35 factor unchanged.

## One-axis experiment

Use the real existing `weakest` priority (absolute remaining HP, distance tie-break, retains a valid current target) only for Mage/Ranger first DEFEND in healthy Knight guard. Depth40 legal geometry, y, Jack, front2/rear4 timing, Knight nearest, subsequent ASSAULT nearest and existing solo/spacing fallback unchanged. Real mounted planner and actual stage journal validated; all subsequent real reward/Continue and terminal outcomes, every game RNG receipt and full mounted preparation/journal checked on candidate resume. Add passive actual damage signal receipts for the candidate and 12 matched depth diagnostic runs. A final winning damage signal can arrive after synchronous death finished the executor, hence the kill validation accepts an absent journal entry ONLY for the last actual lethal hit at the exact winning result stage/time, not arbitrary missing kill rows. Four falsified protocols rejected (rear priority, first-stage label, missing nonterminal kill, fake terminal hit time). [Negative controls](qa/combat_diversity_69g/negative_controls.json).

Preserve all 52 6.9f cases, all prior eight terminal arms plus the two finishing arms; independent fixed [29701–29760](qa/combat_diversity_69g/inputs.txt), alternating VI/VII; select every healthy Knight+Mage from genuine pretarget offer, not outcomes. All 60 probes completed: 47 eligible, 13 no-offer, all 14 qualifying selected, 7 layout 0 and 7 layout 1, only one naturally wounded rear (layout 0). The frozen new layout 1 wounded coverage gate is blocked; no post-outcome seed substitution or relaxation. [Probe receipts](qa/combat_diversity_69g/probes.json).

## Completed review (all 52 prior cases)

All 52 first fights win, 0 replay rejects. All exact prior first-fight metrics remain unchanged; compare the 52 identical starts:

| Mode | Mean carried HP loss % | Human downs | Bolt contacts |
| --- | ---: | ---: | ---: |
| default | 43.539 | 47 | 198 |
| spread | 52.295 | 19 | 301 |
| guard2 | 49.813 | 12 | 228 |
| front4 | 46.568 | 10 | 223 |
| depth40 | 44.058 | 8 | 219 |
| finishing | 44.058 | 8 | 219 |

Eight previous individual Knight downs vs default (29402/29419/29424/29433/29507/29531/29555/29559) remain. Candidate does not improve any aggregate over depth40. One changed first-stage target in 29532 Ranger (at 3.783s, sentinel 2 → operator, instead of sentinel 2); same exact first-battle HP, casualties and contacts, not a protective mechanism. Existing target retention and limited DEFEND eligible radius explain why this policy usually cannot change next acquisition; measured target events, not a claim that all alternative priorities are ineffective. In the 52-case review, the actual first stage-2 nearest acquisition by the 88 guarded ranged instances was sentinel 2 in 86 (47 Ranger/39 Mage) and sentinel 1 in two Mage instances. Candidate fired 191 stage-1 and 269 stage-2 ranged hits. Stage transition is therefore the next credible, existing decision point to isolate.

12/12 pressure diagnostic pairs exact; Knight ordinary loss 1085.25→1085.25, bolt 489.795→489.795, ranged first-stage attack contacts 46→46. Actual damage/kill and hazard cycle ledger [pressure_results.json](qa/combat_diversity_69g/pressure_results.json). GUT 6/6, 1206 assertions incl 30 default-crypt mount → alternate static encounter → living graveyard → teardown cycles, no observed RID errors. Known preexisting exit resource/ObjectDB warnings and unrelated QA WebP import remain; no global clean-engine claim.

## Complete local strict gate (66/66)

**66 exact matched, 0 replay rejects, 92,005 checks, 660 terminal arms** (408 unchanged controls reused from actual remote 6.9f ZIP, 252 fresh processes incl 8 whole-group retry arms, 104 candidate/Continue old-profile arms and 140 independent arms). 264 actual Continue pairs / 12,649 identical full gameplay RNG receipts. All 14 newly selected profiles completed all ten arms, process exit 0 and exact terminal evidence. All 66 first fights won in every arm. No pending local group.

| Cohort | Mode | Mean carried HP loss % | Human downs | Bolt contacts |
|---|---|---:|---:|---:|
| all 66 | default | 44.003 | 59 | 259 |
| all 66 | spread | 52.329 | 24 | 384 |
| all 66 | guard2 | 50.197 | 18 | 291 |
| all 66 | front4 | 46.676 | 15 | 285 |
| all 66 | depth40 | 44.245 | 13 | 278 |
| all 66 | finishing | 44.245 | 13 | 278 |
| new 14 | default | 45.725 | 12 | 61 |
| new 14 | spread | 52.453 | 5 | 83 |
| new 14 | guard2 | 51.623 | 6 | 63 |
| new 14 | front4 | 47.078 | 5 | 62 |
| new 14 | depth40 | 44.937 | 5 | 59 |
| new 14 | finishing | 44.937 | 5 | 59 |

All 21 wounded profiles zero depth/finishing downs, but independent formation 1 has no wounded rear, so the coverage gate stays blocked. **REJECTED** (strict exit 1): 13 new individual Knight deaths vs default, including five first-seen profiles 29706/29711/29718/29743/29756 (all also die with depth40). No new casualty relative to depth40/spread/front4/guard2. 26 nonfatal >5pp comparisons. Among 112 guarded ranged-role instances the first-stage target journal changed once; 243 actual first-stage ranged hits; only 29532 first-attempt receipt changed and no change in its HP/casualties/contacts. No benefit over depth40. [Complete compact receipts](qa/combat_diversity_69g/results.json), including all routes' raw SHA, mounted coordinates and plans, terminal and RNG digests; full logs emitted by fresh CI even on rejection. This is a local complete gate, not native or release approval.

## Remote 6.9f and prior CI, actual downloaded archives

[6.9f run 47971425812](https://github.com/zampolit73/Misdeal/actions/runs/47971425812) failed both jobs. Headless archive 16130643633 sha256 6523f5a56f73b5a75bca1b7f064255089c1d05974f2a9f5e00d18238019785f8 reverified with original strict depth verifier: 51 matched, 1 runtime reject, 55,275 checks. 29211 front4 had two `Resource file not found:  (expected type: unknown)` errors at teardown. All eight original arms and probe rerun locally, exact matching gameplay/RNG/mount/plan journals; three raw `resume_leave.save.phase` differences explicitly retained (spread, front4, depth40-resumed), never rewrite original remote artifacts. No recurrence of that resource error; no fix claim. Other 408 reviewed control routes are exact archive inputs reused, not freshly run.

Native archive 16128442057 sha256 612cd63e9a69258d655bcada9a019139864a8faf1e071182ab57032305c1babb: all three actual X11 preparations show successful drag roundtrip and first preparation PNG, all then fail real Start Button signal. The battlefield unit's `_input` reads **physical mouse position** before GUI dispatch; following the roundtrip it is still on the hero. New native QA driver warps to button center, waits at least three frames, validates exact pointer within 1 px, requires actual pressed signal; bounded failure instead of direct callback. Strict native verifier additionally requires physical-pointer correspondence to all actual target buttons. No synthetic-headless-as-native waiver. New independent job [47988831138](https://github.com/zampolit73/Misdeal/actions/runs/47988831138), does not depend on finishing headless pass. Actual native closure pending; local Xvfb unavailable.

All seven previous workflows inspected; ten ZIP archives downloaded and SHA verified. 6.8 exact 47971425080 green 33 routes/2181 checks, 2 selected wounded vs earlier 3; no unresolved triplets in this run, not proof of live RNG migration. 6.9 13/3407 exact, screen candidate rejected. 6.9d 24/18249, strict casualty/contact red, native same start-button failures. New unrelated headless DummyTexture `t is null` error stacks in 6.9b 29011 (`authored_backdrop._get_runtime_texture`), 29010 (`reward._set_upgrade_card`), 6.9c 29228 (`act_choice._apply_choice_texture_set`), 6.9e 29503 (`approved_event_choice_art._get_rattling_bridge_texture`). Exact local natural probes for all four replay without unexpected errors; no common root cause proven, no production repair claimed. See [remote_review.json](qa/combat_diversity_69g/remote_review.json) and [rid_retries.json](qa/combat_diversity_69g/rid_retries.json).

## Save phase diagnosis and next gate

Battle writes `RUN_SAVE.REWARD` with implicit empty phase in `battle.gd:1964`. Actual `RunMenu._process` has a 0.5s periodic autosave, `checkpoint()` uses current Reward `reward_mode` if safe, whereas QA `act1_control_run` can act after 25 frames (0.417s at 60Hz) and transition completion. `battery_campaign_trial_run._control_scene_action` currently reads any valid Reward-scene checkpoint then leaves. This explains the observed differing saved phase without divergent gameplay RNG. Next isolate a real stable Reward-phase save gate: wait for authentic autosave of actual reward_mode/offer IDs/HP with bounded failure; separately compare explicit Pause Save+Main Continue and immediate Battle checkpoint, bonus/major/normal/elite and old-save semantics. Do not alter ongoing 6.9g raw protocol or weaken historic replay. Keep live RNG migration separate (normal F5 randomness, save version/backward compatibility, reward and ordinary isolation gates).

No generic guard policy can be promoted. If further tactical test warranted, use existing weakest on rear second ASSAULT only (front and first defense/geometry unchanged) where all living enemies are eligible, rather than further tuning first DEFEND or lowering HP/stat/bolt. New independent cohort must include wounded layout1 before promotion, exact no-new-down vs all controls. Revisit real target acquisition/kill order and damage. Never merge #162 or #163 before full gates and owner review.
