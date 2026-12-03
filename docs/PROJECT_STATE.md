# Misdeal — project state

Runtime baseline on 3 December 2026: [`a4f77f33`](https://github.com/zampolit73/Misdeal/commit/a4f77f33b24d7dc3ca558b34d3953daa42a7ea4c). Playable Godot 4.7.x / GDScript prototype. Start [F5 or F6](../README.md#run-locally). [Handoff](HANDOFF.md) is the next-session entry point.

## Campaign and persistence

- **Act I:** 45 ordinary registered cards plus Bone Warden XIII. The run resolves 12 cards before XIII. The ordinary pool has context gates, including Ranger for Jack. Cinematic Travel V5 covers 24 Act I event locations with approved sources and configured fallback.
- **Act II:** Southern Road has 45 ordinary cards plus Gart XIII, 22 battle encounters including XIII, and 24 Travel locations with 63 outcomes. It uses the common campaign UI with act-specific content and rules. The player provisionally accepted the overall Travel presentation. Jack carries through state, comic and battle, with II Travel representation still open. [Act II catalog and design](ACT2_SOUTHERN_ROAD.md) · [Travel review](qa/TRAVEL_I_II_NATIVE_REVIEW.md).
- **F5 I → II and Continue are live.** A legitimate completed I retains the v3 slot until confirmed landing. v4 uses one run UID, the exact source checkpoint and current road RNG/route. Party, absolute HP, gold, build and run-wide one-use flags carry over. The same Last Deal limit applies across both acts. [Save contract](RUN_SAVE_SYSTEM.md) · [Production smoke and natural route](qa/act2_gateway_handoff/CAMPAIGN_SAVE_V4.md).

## Combat and builds

- Current hero compensation: solo HP ×2.20, damage ×1.90, attack interval ×0.80 and movement ×1.10. Duo HP ×1.50 and damage ×1.45. Trio HP/damage ×1.20. Enemy HP/damage scale to 82%/80% solo, 92%/90% duo, and 100% trio before applicable risk modifiers. [Recruitment evidence](qa/recruitment_incentive_2026-12-02/README.md).
- Last Bell has an authored counterplay hint. Bone Warden XIII has targeted counterplay tuning. Act II pressure changes cover White Dust, Sealed Granary and Guard Change. Human validation remains open. [Last Bell](qa/combat_counterplay_2026-12-02/README.md) · [Warden](qa/warden_balance_2026-12-02/README.md) · [Act II](qa/act2_pressure_2026-12-02/README.md).
- **25 relics**, including original 13 IDs and achievement condition. Existing stats and relics carry into II. Relic inspect and receipts use the actual build and committed reward. Usurer's Key retains VIII stock and owned effects, with ordinary acquisition closed on IX onward. [Expansion](qa/relic_expansion_v1/README.md) · [Build audit and key boundary](qa/relic_build_audit_2026-12-03/README.md).

## Presentation and readiness

- Card material C 1.7, common UI in both acts and selected art direction are live. Approved ranged feedback is live in both acts. F6 retains A/B and melee readability variants. Closing Market background motion is a separate F6 pilot. [Design system](DESIGN_SYSTEM.md) · [Combat feedback](qa/combat_readability_pilot/README.md) · [Market](qa/closing_market_motion/README.md).
- The [F6 QA Hub](QA_HUB.md) isolates checkpoints from the player slot. Anti-Slop Technical Polish 1.0 now resolves all 63 Act II Travel outcomes through the actual event choice, removes overlapping choice/reward hover tooltips in favor of explicit card readers, separates battle HP readouts and gives teams distinct marker forms, defers achievement notices in blocking scenes, and improves Travel title contrast. Full GUT recorded 452/452 (before the final wrapper-only notice guard); final targeted regression 2/2; F6 route smoke 1434/1434. [Technical polish evidence and limitations](qa/anti_slop_technical/README.md). The manual Visual run reproduced the legacy Travel Batch 03 capture failure. Combat & Boss Polish 2.0 aligns walking with actual displacement and locks strike facing to the real victim, preserves legacy travel cadence, clarifies both bosses’ true enrage threshold and HUD phase cues. Four same-seed native battle captures: 100/2964 reversed horizontal walking samples to 0/2964; 6316 paired actor-state rows match position, HP and phase. Final full GUT 454/454; Combat Readability smoke 233/233 on the initial motion code. [Evidence and reproduction](qa/anti_slop_combat_motion/README.md). Human F5, broader motion/contact and audio review and release rights remain open. See the [CI baseline](CI_AUTOMATION.md), [Roadmap](ROADMAP.md) and [archive](archive/README.md).

## Developer tools and CI

The 33 workflows are mapped by purpose. Twenty-one share the checksum-verified Godot installer. Smart QA skips the false Release escalation caused by Travel or arena Markdown filenames, retains its runtime gates, and leaves F6 QA Hub and campaign code intact. See the [baseline, comparison and remaining candidates](CI_AUTOMATION.md).
