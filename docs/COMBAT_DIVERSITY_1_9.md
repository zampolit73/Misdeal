# Combat Diversity 1.9 — Caravan Camp (Act II)

2026-12-07 · seventh of eight [planned encounters](COMBAT_DIVERSITY_1_0.md). **Isolated mechanical candidate; mounted animation, arena/card art, native visual readability and final pressure gates OPEN.**

## Playable F6 comparison

F6 → II / БОЙ → search `diversity19`:
- КАРАВАННАЯ СТОЯНКА · A · обычные атаки.
- КАРАВАННАЯ СТОЯНКА · B · сквозной конный налёт.

Same living Act II units: existing royal deserter shield (human-sized, explicitly named mounted-raider stand-in), road spearman and road scout. Same original stats/positions, two mirror-depth layouts, temporary Golden Harvest floor/plate. Actual floor Rect2(110,310,1060,132); legal deployment Rect2(140,310,395,132); rider initially at (1020,342) or (1020,410). No undead, horse-size human, separate horse/fake dismount or actual mounted animation. A is native ordinary combat only. Both F6 routes use real deployment, tactical orders, actual fight and isolated return. No campaign routing, F5, reward, save, approved media or global unit changes.

## Candidate B contract

- The first marked corridor is visible in preparation. When the living raider is available (not attacking or in hit stop), commit a single horizontal segment from its actual position to the opposite legal floor edge, accounting for rider body radius. The source stays in place for at least 1.2s of warning. No homing, re-aiming at a marked target or teleportation.
- Travel at 480 world units/s. Unlike Kennels it traverses the **whole** segment (unless interrupted), rather than stopping for a native ordinary attack at the first body. Swept circles use the current actual body centers and rider radius + victim radius + 3; ordered by physical entry distance. Intersections include living opposing Jack. Each body may receive damage only once per pass; re-evaluate candidate contact after earlier synchronous effects. A step with no targets continues normally. No friendly fire, knockback or damage beyond the corridor.
- At contact use actual rider's existing compensated damage (1×) and BattleUnit's real damage/mitigation/death pipeline, not an additional ordinary attack or artificial HP modifier. The rider's native AI/attacks are suspended during warning, travel and 1.35s recovery; release original combat flag with native cooldown, then wait 0.55s before next eligible warning. Guards keep ordinary combat. The next direction comes from the rider's then-current position, not a target or forced reset.
- Death before launch cancels warning, death mid-sweep interrupts, terminal result stops synchronously (including earlier lethal contact in the same step). One provisional actor: rider/horse share the same combat lifetime; no post-death rider, no production dismount mechanics.
- The provisional corridor line/arrow, end marker and recovery ring are actual floor cues, with phase HUD. Existing human walk pose is an explicit temporary proxy; this is not a ready cavalry gait. New original rider/horse silhouette, windup, gait, hit/death and chosen presentation remain mandatory.

## Evidence

Exact baseline main `c3434ede0cf7c31daf993a6791b62d5dab846c3f`. Actual full checkout, Godot 4.7.2, fixed 60 FPS, seed 713. [Natural fights](qa/combat_diversity_19/cases.json), 40 matched A/B pairs: 8 party profiles, two real enemy layouts, two legal initial deployment sides (warned corridor vs opposite) with identical hold-3s → assault, plus 8 pairs (three solos and trio on both layouts) with explicit real Hunt target. Natural rows contain no fixture manipulation or synthetic damage.

Separate actual F6 controlled fixtures check full warning, no early motion/hit, speed/clamp, physical multi-body order, no duplicate contact during overlap, no knockback/friendly fire, safe flank, whole pass/miss/reverse, full recovery/cooldown, warning cancellation on death, flight interruption on death, and actual lethal last human stopping before Jack within the same step. First audit exposed a fixture timing error (a large step completed travel before the subsequent recovery check); corrected the fixture step, not the combat mechanic. Controlled rows are not natural telemetry.

`DIVERSITY19_RESULT {"cases":80,"checks":1464,"failures":0,"pairs":40}`. All 80 natural rows match exactly across initial and final reruns, despite the corrected separate fixture timing.

| Measured | A | B |
| --- | ---: | ---: |
| Wins | 40/40 | 36/40 |
| Human HP loss, aggregate | 2301.2 | 4898.2 |
| Rider ordinary hits | 87 | 0 |
| Warnings / launches | 0 | 190 |
| Completed passes | 0 | 150 |
| Completed misses | 0 | 13 |
| Warning cancellations | 0 | 0 |
| Interrupted passes | 0 | 40 |
| Actual body contacts | 0 | 260 |
| Multi-body passes | 0 | 65 |
| HP lost to charge, incl. Jack | 0 | 3020.2 |
| Aggregate live seconds | 353.88 | 860.30 |

All 40 B cases contain launches in both directions; all 40 matched A/B outcomes differ in time, distributed HP or winner. Contact roles Knight 85, Mage 79, Ranger 69, Jack 27. No naturally observed warning cancellation (covered by separate controlled fixture); all interruption/damage counts reconciled to physical paths and true HP loss. A/B initial stats/positions exactly match; no native rider strikes during ownership, and none outside ownership observed in this matrix.

**Natural tactical signal:** same hold→assault plan from the opposite legal side reduces first-pass actual HP loss (including Jack) in 15/16 matched B opening pairs, ties in 1 (Ranger+Jack, layout 0). Aggregate first-pass HP damage 356.2 → 33.8; whole-fight human loss 1664.8 → 1338.4, lower 15/16 and tied 1. There are 13 completed misses in the safe cohort. This does not promise later safety: actual actors move and the source chooses later corridors from its own position. All four defeats occur with the explicit real Hunt order on solo Knight and Mage (both formations); 36/40 B wins vs 40/40 A and >2× human HP loss, longer battles and no ordinary rider hits mean **pressure/cadence/balance remain open**. No final difficulty target or campaign promotion. No stat tuning applied to force success.

F6 hub smoke 455 live routes; editor import no script/parse errors. Prior exact 1.8 main Combat Diversity 47697486263 and Court 47697486291 passed; broad smoke last observed pending. New 1.9 dedicated CI pending at commit. No new media or rights clearance; prior development inventory 790/790 and strict release block remain separate (not rerun for new source-only pilot).

## Next

Complete the eighth pilot Chain Ferry (Act II). Then verify native 1× mounted path cue, D168 original caravan arena/card A/B/C and actual rider/horse animation and lifetime (single actor contract; no new dismount phase without decision), tune cadence/pressure on inherited builds and wounds, and re-evaluate encounter differentiation. Retain owner-selected Battery B and Orchard B, unresolved Kennels A/B/C, D168, 12+XIII/F5 and separate 14.4 lifetime/rights lane. Do not promote any QA prototype to production until its gates pass.
