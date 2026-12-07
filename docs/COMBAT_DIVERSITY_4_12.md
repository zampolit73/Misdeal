# Combat Diversity 4.12a — Cursed Armory registered route

Date: 2026-12-07. Owner selected A in 4.11.1; prior arena B and directional sweep 110° remain the approved presentation/design. 4.12a separates the production identity and tests the route prior to enabling natural deals.

## Scope
- New independent card and encounter `cursed_armory`, tier 0; eligible from deal III. No alteration to `bone_swarm`, other cards, existing save schema or F5 deck membership in this stage.
- New Resources `armory_plate`, `armory_armorer`, `armory_watchman`; exact existing accepted stats, animation packs, scaling, layout and sector mechanics. Base visual roles deliberately retain known-compatible scale/animation initialization; battle and archive portraits use the selected Armory-specific packs. Archive records distinct resource IDs; existing original enemy achievement threshold is unchanged.
- Canonical Battle scene routing checks active registered card, exact encounter path and protagonist; then uses the dedicated Armory scene with exact living forge B. Canonical save checkpoints still use the ordinary battle scene path. The old QA resolver remains restricted to the legacy trial.
- F6, search `diversity412`: new III fixture with two selectable cards (Armory and Bone Shepherd), center/lower line, full health or 1 HP stress. Resume opens the real Main Continue. Synthetic history of first two cards, target-slot wizard interventions suppressed for fixture only; separate save/memory/archive at `user://qa_hub/armory_registered_v1/slot_3`. F9 resets only that staged fixture; F10 returns to hub. Direct card launch also available via F6. No natural run claim.

## Validation
Dedicated GitHub Actions `armory-registered.yml` uses real F6 card selection and controls, exact approved art + RMB reader, both formations, canonical checkpoint save, restart before selection/reward/after reward, natural loss, Last Deal payment, reload and second loss. Headless and native 1280×720 jobs; screenshot artifacts. Personal saves protected by sentinels. Earlier historical trial preserved. Results pending at commit; no full local project available here.

## Release gate
Once both jobs are green and owner can check III, add the new ID to normal Act I deck, evaluate natural deal cohorts and existing save compatibility, then verify F5 no early deals, held-card behavior, rejection history, reward and subsequent table. Do not claim release or strict QA green yet. Prior known strict blockers remain separate.

## 4.12b — observed CI results

Revision `ddb56e29d2759d898dae2de1bca5999e2606bd49`: [registered campaign integration](https://github.com/zampolit73/Misdeal/actions/runs/47831379511) headless and native both passed, including real F6 III offer, reward, restart and Last Deal. Unified Card System native, D260 released route, actual Act I slot pressure and actual campaign progression also passed. Legacy player-reviewable campaign trial native job passed; its headless job failed during **Import** (not the exercise step), and exact log diagnosis unavailable. Do not claim global CI green; rerun on 4.13.
