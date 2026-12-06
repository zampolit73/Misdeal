# Combat Diversity 1.10 — Chain Ferry (Act II)

2026-12-07 · eighth of eight [planned encounters](COMBAT_DIVERSITY_1_0.md). **Isolated short-pull candidate, not final pressure or visual approval.**

## Playable F6 comparison

F6 → II / БОЙ → search `diversity20`:
- ЦЕПНАЯ ПЕРЕПРАВА · A · обычные атаки.
- ЦЕПНАЯ ПЕРЕПРАВА · B · крюк и притягивание.

Same live Act II roster and stats: original road trapper (explicit hook-brigand stand-in), spearman and cleaver. Two actual mirror-depth layouts with hook carrier at (735,342) or (735,410). The existing approved **Water Gate** plate is reused by reference as a temporary QA floor only, not a new or re-approved ferry image; no inherited living mask or storm controller. Actual walkable rectangle (110,310,1060,132), deployment (140,310,395,132), exactly the existing Water Gate floor. F6 real preparation, individual orders, combat and isolated return. No new production cards, campaign routing, F5, rewards, saves, stats or approved media changes. No undead.

## Candidate B contract

- A normal native source. B first warns in a fixed horizontal leftward direction from the carrier's actual position (preview in preparation), regardless of occupants. Later warns only when a human hero is at distance 185–325 and the raw reserve point lies on the floor, choosing the farthest eligible hero's direction once. Never tracks during warning. Warn for at least 1.05s with marked catch corridor and reserve ring.
- At cast, collect living team-0 combatants including Jack whose current foot centers project 185–325 units along the locked ray and lateral distance ≤ 7 + actual body radius. Choose the **first** by projection, not everyone. Jack may physically intercept but is never deliberately aimed at. Store intended human (farthest in current corridor at warning) only for telemetry; count interception only when the intended human is still eligible at release and another first body begins a pull. Empty corridor is a miss.
- Raw reserved landing is 165 units from source along the ray. Clamp for the actual victim's body radius; no pull if landing would reverse the pull direction or any living body obstructs the actual segment. One continuous pull at 360 units/s; recheck each step against current living bodies and clamp to actual deck. Interruption when path becomes occupied. No direct damage, team-wide push, slowdown, magic stun, water death or teleport. All other combatants continue native AI.
- Carrier native movement/attack suspended through warning, pull and 1s recovery; restore preceding flag with native cooldown, then 0.8s rest. Temporarily suspend only the caught body's native movement/attacks while pulled, restore its original flag and refresh target on landing/interruption. No permanent stat/status effect; source death cancels/interrupts and releases living victim. Victim death or terminal result stops immediately. Guard ordinary strikes during pull and on the landed victim during that recovery tracked separately; temporal association is not proof of causation.
- Provisional fixed floor line/arrow-equivalent start and end, marked landing cross/ring, actual connecting chain during displacement, recovery ring and Russian phase HUD. Visual ray clipped to floor; actual goal may be radius-clamped close to edges. Actual actor art/motion and native 1× contrast remain unapproved. No fake chain weapon atlas.

## Evidence

Exact baseline main `0460a395056650541ef424d977d88c04c235ac6e`, actual full checkout Godot 4.7.2, fixed 60 FPS, seed 713. [80 actual natural fights](qa/combat_diversity_20/cases.json), 40 A/B pairs: 8 party profiles, 2 actual formations, two legal initial upper/lower deployment choices with identical hold-3s → assault, plus 8 explicit actual Hunt pairs (3 solos + trio on both formations). No fixture manipulation or generated damage in natural rows.

Separate controlled actual F6 fixtures: full warning and no early movement, exact intended target and first-body interception, one living human only, bounded continuous pull and exact landing, zero special HP loss, other humans/pet untouched, full recovery and native cooldown, dodge after warning, cancel before release on carrier death, occupied landing, moving obstruction interrupt, carrier death mid-pull restores living victim, actual last-human defeat and no late pet displacement or reward/save. Controlled fixtures excluded from natural evidence. Initial actual matrix 1465/1465; rerun adds post-landing guard telemetry, fixed-warning anchor assertion and floor-clipped warning presentation without changing natural rules.

`DIVERSITY20_RESULT {"cases":80,"checks":1465,"failures":0,"pairs":40}`. All common natural row fields, including exact positions/times/cast records, matched the initial run.

| Measured | A | B |
| --- | ---: | ---: |
| Wins | 40/40 | 40/40 |
| Human HP loss, aggregate | 1005.4 | 899.4 |
| Carrier native hits | 12 | 8 |
| Warnings | 0 | 46 |
| Casts | 0 | 36 |
| Successful pull starts | 0 | 11 |
| Completed pulls | 0 | 10 |
| Empty casts | 0 | 23 |
| Blocked before movement | 0 | 2 |
| Interrupted after capture | 0 | 1 |
| Cancelled warnings | 0 | 10 |
| Actual intercepts incl. pet | 0 | 6 |
| Actual total pull distance | 0 | 549.79 |
| Guard hits on victim during pull / recovery after landing | 0 / 0 | 0 / 0 |
| Aggregate live seconds | 204.23 | 190.43 |

Contact roles among 11 pull starts: Ranger 6, Knight 4, Jack 1. 33/40 A/B natural outcomes differ in elapsed/bodily HP/winner. Both A/B initial stats and positions exactly matched, actual ownership, fixed geometry, clamped landing, no duplicate body pull, timing, loss accounting and no isolated progression checked.

**Natural tactical signal:** opposite initial legal lane reduces first-pull travel from 398.22 to 24.00 units across 16 matched openings (8 improve, 7 tie, 1 worsens). 15/16 safe openings have no first tug; sole exception is Jack on Ranger+Jack, layout 1, naturally in the corridor despite safe human deployment. The 16 warned-lane openings yield 8 pulls, opposite lane only 1, and the 8 Hunt cases 2. 17 misses in the safe cohort vs 2 in lane cohort. Whole-battle human HP loss does not improve predictably (360.0 → 363.0). All 80 wins; B lower total loss than A. No guard hit on the pulled victim during tug or immediately following 1s recovery observed. Thus **counterplay/geometry demonstrated, actual guard follow-up pressure NOT demonstrated**, no final balance. Keep as isolated candidate for tested follow-up coordination, not stat inflation or forced additional damage.

Local F6 hub smoke 457 routes. Editor import no script/parse errors. Previous 1.9 exact main CI Combat Diversity 47699407026 and Court 47699406996 success, broad smoke 47699406966 last observed in progress. New 1.10 dedicated CI pending at commit. No new media, existing exact Water Gate provenance reused; prior inventory 790/790 and strict distribution gate remain separate (not rerun for source-only extension).

## Next — eight mechanic pilots now present

Before inserting any new encounter into production, review the eight as a set: their actual tactical decisions, failed/weak natural pressure and inherited build/HP matrix. Most urgent design weaknesses include Weaver linked natural hits not demonstrated, Orchard follow-up pressure not demonstrated, Ferry guard follow-up not demonstrated, Caravan excess pressure and solo Hunt defeats. Review actual slot alternatives (not 8 additional required resolutions), distinct original role sprite/animation, D168 arena/card choice and native 1× review. Keep previously user-selected Battery B and Orchard B; Kennels A/B/C remains unresolved. Do not infer owner art choices from "continue". Preserve 12+XIII, F5/campaign, save/rewards and separate 14.4 lifecycle/rights lane. Eight **QA prototypes** are not eight production-ready encounters.
