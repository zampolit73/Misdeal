# Combat Diversity 4.9 — player-reviewable Cursed Armory campaign trial

## Status and boundaries

Selected B forge remains the living QA candidate (4.7.2). This step exposes a real campaign sequence to player review, not promotion into the Act I F5 pool. No changes to production encounter resources, balance, save schema, combat rules, original art, or the selected background/hazard. The target card has a QA-specific title, description, and temporary crop of the selected B backdrop; it is not final card artwork.

## Manual steps (debug Godot, F6)

Find `diversity49` under Act I / Combat. Four entries: ОРУЖЕЙНАЯ · III/IV · НОВЫЙ QA-ЗАБЕГ and ОРУЖЕЙНАЯ · III/IV · ПРОДОЛЖИТЬ QA.
- Select roster, gold, upgrades and seed in the existing Hub. Normal variants: centre or lower line, full health. Stress variants: the same formations with all selected heroes at 1 HP. Deliberate failure fixture, not proposed encounter tuning.
- Start opens the actual table with one identifiable **ПРОКЛЯТАЯ ОРУЖЕЙНАЯ** card. Pick it and use the ordinary planner/Start battle. Win → real reward → next table. Loss → normal Last Deal if eligible; declining or a second defeat ends the trial.
- ESC → Main → Continue, or reopen Godot, F6 and choose the same position's ПРОДОЛЖИТЬ QA route, then Continue. F9 repeats a new-start entry, resetting only that position. F10 returns to Hub and restores ordinary QA services. Completed trials cannot Continue.
- III and IV have independent debug-only persistent directories `user://qa_hub/armory_campaign_v1/slot_3` and `slot_4`. New start resets that directory's save/memory/archive only. QA terminal button returns to Hub. Regular F5 and player profile remain unchanged.

## Implementation

Explicit debug profile guard matches shared service instances, exact save/memory/archive paths, registered card ID, encounter path, and target slot. Reuses existing registered `bone_swarm` ID / encounter for v3 save validation and existing formation cache; temporary alias/art only while the dedicated profile owns those services. Alias battle routing stops after the target position. Synthetic pre-target history lost_purse, bone_patrol (and candle_seller for IV) is documented; it is not a claimed naturally played prefix. Future wizard schedules and Fate milestones remain active. Only the target offer is constrained to one card. All battle outcomes, reward resolution, Last Deal prices and Continue application use actual game paths.

## Evidence

[Local machine-readable results](qa/combat_diversity_49/results.json), Godot 4.7.2: eight separate processes, **147/147 checks**, two actual wins (III centre, IV lower line), pending Reward restart, independent III/IV table restarts, actual IV lower-line loss (solo Knight 1 HP), pending Last Deal restart, real 15 max-HP payment, paid retry checkpoint restart, natural second defeat with no second deal. Every process checks the three normal-profile sentinel files remain byte-identical. Native capture/owner play pending, new CI workflow runs the same phases headless and in virtual native windows. Local runs had no script/parse errors; immediate scene shutdown did emit Godot ObjectDB/resource-at-exit warnings (not a leak investigation). Full F6 hub smoke: 488 routes; preceding 4.8 alternate forge route and ordinary Act I knight run retested. Prior 4.8 paired CI 47817122666 and F5 native 47817122511 succeeded.

No natural wounded-party pressure comparison for target defeat, target relic-payment trial, or manual owner approval is claimed. Next 4.10: owner-visible readability and pressure review, compare natural III/IV candidate entries, decide candidate-specific original card illustration, then decide whether/where to promote; preserve F5 12+XIII and all other approved art/QA boundaries.
