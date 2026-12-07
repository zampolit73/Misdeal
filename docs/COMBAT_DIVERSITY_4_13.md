# Combat Diversity 4.13 — live Act I deck

Date: 2026-12-07. Prerequisite: [4.12b registered route](COMBAT_DIVERSITY_4_12.md#412b--observed-ci-results) passed both headless and native on `ddb56e29`. Owner approved exact A card and selected living forge, sector 110°; no art/roster/stat alterations in this promotion.

## Live change

- Add exactly one `cursed_armory` entry to `ACT1_CARD_IDS`. Tier 0, earliest III; ordinary shuffling, mandatory fight windows, wizard interventions and history decide whether it actually appears. It may also appear via existing later-tier fallback or Fate Hold return; no guaranteed offer or forced encounter. Bone Swarm and all other cards retained.
- Existing in-progress v3/v4 checkpoint decks are kept verbatim. No insertion into a saved remaining deck; new runs receive the new ID. Canonical save scene identifiers and schema unchanged.
- Protect the card delivered by Fate Hold against the Wizard's immediate replacement on the same offer. This preserves the existing promised return (no card silently lost when it is no longer in the remaining deck). Wizard may replace the other eligible card; all ordinary meddling, wager and mark paths unchanged.
- Existing F6 registered and historical trials are maintained. Registered fixture appends only when absent to avoid duplication now that reset creates the live deck.

## Evidence gates

New workflow `armory-natural-deck.yml`:
1. 96 seeded runs per protagonist, 288 total model-only cohorts using actual RunState offer/choice/meld/hold APIs; measure first actual offers by slot/hero, verify no I/II offer, ordinary rejected history, held return even at an intervention slot, same deployment on retry, no duplicated ID, sealed XIII, and exact restoration of a pre-promotion v3 deck. Model-only resolution deliberately does not test prior battles or events.
2. Independently search normal generated III offer with a quiet Wizard state; no synthetic offer or F6 session. Prior two choices use model-only resolution. Real Table and card A, actual ordinary Battle routing, sole Knight combat and award, archive of three distinct enemies, save and subsequent IV Table. Headless plus native 1280×720 capture. Temporary user-data directory guard before opening normal filenames.
3. Re-run registered/historical trial and broader project smoke on this commit. Exact result remains pending until CI completes. Known strict release blockers predate this stage; publication not authorized.

Player check: pull main, F5 new run (Armory may be dealt from III, not guaranteed); F6 search `diversity412` for deterministic full encounter review. Existing save continues with its previous deck.

## 4.13b — verified policy and repair of the normal-route fixture

[4.13 Actions run 47833340525](https://github.com/zampolit73/Misdeal/actions/runs/47833340525), revision `e2f7bf6` headless log: **ARMORY_DECK_PASS**, 12,398 checks, 288 runs (96 seeds for each hero), 171 runs with first offer (59.375%). Slot III 99 / IV 72; knight 57, ranger 57, mage 57. 117 chosen, 54 rejected, 60 held and 60 returned (3 due at meddling slot). No I/II offer, duplicates, older deck injection or XIII regression in this model cohort.

Both separate normal-profile jobs failed during **seed selection**, before opening Table: the fixture forbade both a mark at III and a pending memory line from a mark at II. The Wizard always schedules the mark at II or III, so that filter was internally contradictory. The updated test admits a legitimate memory line, which the real Table consumes using its existing behavior; it still excludes pending modal interventions and an active mark damage modifier. This is a test-fixture correction, not a gameplay, deck, art or balance change. Separate diagnostics print selected seed/offer/memory (and search count if not found). Retry pending; do not claim real normal route green yet.

Independent import failures on 4.12a legacy Armory headless job 146670870725 and 4.13 D260 job 146677679301 both contained native Godot `double free or corruption (!prev)`, process exit 134, during editor reimport, not parser/test assertion errors. A retry of D260 was requested; no engine fix inferred. Registered route 4.13 headless passed at this check; native and full project CI pending.

## 4.13b — observed normal-flow retry

[Actions run 47834516662](https://github.com/zampolit73/Misdeal/actions/runs/47834516662) on `5b180db`: both jobs succeeded. Headless cohort repeated 12,398/12,398 checks, 288 runs, same 171 offers, 117 chosen/54 rejected/60 held and 60 returned. Real normal-profile Table to Battle to Reward to IV: seed 3, rejected `ash_rest`, 3 resolved; headless 14/14 and native 18/18. No QA routing or artificial offer at target; prior two resolutions model-only as specified above. Import emits known legacy documentation/concept image errors, but both tests executed and passed. No additional gameplay modification.
