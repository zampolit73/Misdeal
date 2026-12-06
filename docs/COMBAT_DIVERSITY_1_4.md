# Combat Diversity 1.4 — Abandoned Apple Orchard (Act II)

2026-12-06 · fourth of the eight proposed isolated encounters. Continuation of [Combat Diversity 1.0](COMBAT_DIVERSITY_1_0.md) and [1.3](COMBAT_DIVERSITY_1_3.md). **Real two-sided deployment and functional target-focus experiment; pressure gate OPEN.**

## F6

II · БОЙ or all acts, search `diversity14`:
- **ЗАБРОШЕННЫЙ ЯБЛОНЕВЫЙ САД · A · обычные цели** – same flank geometry, ordinary AI.
- **ЗАБРОШЕННЫЙ ЯБЛОНЕВЫЙ САД · B · совместная засада** – same exact UnitData, stats, position and AI, with reversible target coordination.

Choose one of two opposed layouts: slinger right/ambusher left, or slinger left/ambusher right. The spearman remains on the right. All three are visible in preparation; no teleport, hidden spawning, impassable fake scenery, or pre-combat hits. Shared combat bounds (110,310,1060,132), genuine central deployment (240,310,295,118) shown by existing floor markers and used for dragging. Native x start 140 or 685 for the two flank roles, right screen at 805. Use actual individual battle plans, F9 repeat and F10 return. Original same-act `act2_golden_harvest` plate and stand-ins `road_scout`, `road_cutthroat`, `road_spearman` are explicitly temporary; no undead, new role art, cards, campaign pool, save, loot or F5 changes.

## B rules (hypotheses)

- A living, active slinger and ambusher choose the nearest isolated Ranger/Mage within 560 floor units of the slinger. This means the targeted hero has at least one other living human hero, and no human hero within 135 floor units. Jack is not a human companion for this test; still attacks and can be attacked normally. Solo and solo + Jack never trigger this focus.
- An amber marked target and actual source-to-target indicators warn for 0.85 s. Existing ordinary attacks are NOT frozen. No forced target or new damage during warning.
- If still isolated, focus for up to 4.2 s. Assign the marked living hero as target through existing movement, attack range, minimum range and cooldown; no stat modifier, bonus hit, melee teleport or extra attack. Only the existing normal attack function can deal damage. The original cutthroat Knight interception at 100 units remains authoritative: a real Knight in that radius different from the marked hero releases the ambusher to native AI. A living companion within 135, death of mark or partner, terminal battle, or exit releases focus; death signals handle synchronous cancellation. 1.2 s rest, otherwise 0.6 s no-mark retry. The warning/focus indicators follow the actual selected actor.
- Focus releases targets and resets refresh, not timers or HP. Draw cues are QA geometry only, not production VFX; clear on cancellation or scene exit. No new global AI or combat data changes.

## Evidence

Exact rows and rejected-trial aggregates: [cases.json](qa/combat_diversity_14/cases.json). Local Godot 4.7.2 relevant-source snapshot matched main `f3ebc848295e2cc5ca0895db930ab8842dba0479` (not full fresh clone), fixed 60 fps and seed 713. Actual QA hub session, actual Battle and planner, two mirrored layouts, eight party profiles (three solos, Ranger+Jack, Knight/Mage, Ranger/Mage, trio and trio+Jack), two combined opening policies: packed Assault vs exposed last human holding three seconds then Assault. Positions/ordinary stats matched per A/B pair. All full-health QA starts, no inherited act-II build. Controlled tests verify warning/no early redirect, real rejoin, actual two legal-range native attacks and exact HP loss, Knight interception, correct release and source death. Controlled strikes are NOT counted in natural cases.

| Natural cases | Wins | Warnings | Focuses | Actual redirects | Ordinary hits while marked | Same-focus paired hits | Hero HP lost (excluding Jack) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| A packed | 16/16 | 0 | 0 | 0 | 0 | 0 | 433.7 |
| B packed | 16/16 | 2 | 1 | 1 | 0 | 0 | 433.7 |
| A spread | 16/16 | 0 | 0 | 0 | 0 | 0 | 411.6 |
| B spread | 16/16 | 8 | 8 | 5 | 4 | 0 | 369.4 |

**939/939 checks, 64 natural fights, 32 matched pairs.** B ordinary mark damage = 21.6 slinger (3 hits) and 9 ambusher (1 hit); **zero hits by actually redirected attacker during its marked cycle, zero same-cycle paired hits**. Controlled fixture demonstrates both ordinary redirected hits but does not establish natural pressure. Four A/B pairs differ in elapsed time, actual damage, or hero HP; 16 solo/solo+Jack pairs have exactly equal outcomes, timers, HP and ordinary damage. All 64 won; B total hero HP loss 803.1 vs A 845.3. No proof that B improves difficulty or that packed is the better player counter; no blanket enemy HP/damage increase. **Preserve actual flank placement as the distinctive encounter direction; retain A/B for further target-policy and inherited-build review, not production.**

Rejected trial 1: all actors on right, greatest separation of any human, 3.4 s focus, 48 natural rows; no redirects and equal loss. Two controlled interception assertions failed because test Knight was outside the real 100-unit range; corrected fixture, not concealed. Trial 2: all actors on right, nearest isolated Ranger/Mage, 4.2 s; 64 natural rows with four redirects and one same-focus paired ordinary hit, but no redirect in that actual pair, B lower aggregate hero loss. Adopted opposite-side geometry and altered opening positions; trial totals are not a single-variable experiment. Final strict telemetry distinguishes actual redirect from fresh assignment and counts real hit by redirected attacker separately.

Prior pilot regression 148/148; F6 catalog 443 live routes, import clean. Dedicated Combat Diversity CI extended; exact new revision pending. Native/human readability, actual orchard plate/card alternatives and distinct art/role animations, inherited build/slot odds/save-resume and balance remain open. Previous Battery B remains owner-selected; no approved art changed. Preserve 12+XIII and 14.4 lifetime/rights lane.
