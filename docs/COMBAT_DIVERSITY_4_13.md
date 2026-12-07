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
