# Combat Diversity 2.1 — Weaver's Yard prepared combination

2026-12-07 · follow-up to [portfolio triage 2.0](COMBAT_DIVERSITY_2_0.md) and [Weaver 1.1](COMBAT_DIVERSITY_1_1.md). Exact base main `71e3858bc1865071204213b23d1f67240e9c3ceb`. **Real native linked attack now observed; pressure and native presentation gate OPEN.**

## F6 comparison

F6 → II / БОЙ → search `diversity22` for three actual routes:
- A original net (no linked cleaver).
- B original 1.1 link (cleaver starts following only after net).
- C staged combination, separate controller and scene. Retain A/B and all four actual formations, including III/IV screened. Same living human UnitData/placeholder art, exact positions and stats; no global AI, campaign, media, F5 or reward/save changes.

B previously had 12 link starts but zero native linked strikes across 32 actual battles. Both late redirection and the short native cooldown/range window mattered; a prior longer/faster net trial did not deliver natural attacks. C changes ordering and eligibility rather than adding HP or a damage bonus.

## C contract

- Wait at least 0.5s before first opportunity (then 3s native rest after each resolved net). Both living partners must be available (combat active, no strike animation or hit-stop); cleaver current native attack cooldown ≤0.8s. Select the closest viable human to cleaver, never Jack. Choose a fixed point up to 30 units ahead toward the cleaver, ≤360 units from trapper; stage goal 48 units away from point toward cleaver (or stay if already closer), clamped to actual floor and reachable at its current native speed within 1.3s. No target movement or homing after warning begins.
- During the same visible 1.3s warning, hold trapper in place and suspend both partners' native attack/movement flags. Cleaver travels physically toward the marked staging goal at its existing movement speed; no speed multiplier, teleport, early hit or forced overlap. At each step respect body radii, deck clamping, obstruction and hit-stop; a moving body can block staging. Other units remain native.
- Restore both original combat flags at release. Apply the exact old 48-unit circle and 0.55× movement factor for 1.6s to current living opposing occupants (including Jack), no direct net HP damage. Choose nearest caught human whose actual reach can plausibly be achieved within this window; only temporarily set cleaver native target. Native range, damage and cooldown remain authoritative; no manual attack call in gameplay. A first confirmed ordinary linked strike ends the target commitment, net remains until expiry. A miss cannot link; a dead target immediately releases commitment. Trapper/cleaver death or terminal exit immediately clears preparation, catch and commitment, restoring exact prior multipliers/flags. No late strikes or permanent status changes.
- QA shows locked net circle, actual staged route and destination ring during warning, actual linked target line after catch. Native actual staging uses existing walk frames, not an approved net/club animation. No new artwork and no art-choice inference.

## Evidence

Actual full checkout, Godot 4.7.2, fixed 60 FPS seed 713. 44 matched A/B/C triples (132 actual natural fights).
- Original 32 triples: bare Knight/Mage and actual recorded Act I victorious Ranger solo at Act II entry, wounded trio + Jack at Act II entry, and that trio's recorded VI HP; all four layouts and two actual plans (Assault or real explicit focus on trapper). Restore all original build/relic/scar/HP fields, not a fabricated campaign run.
- 12 additional triples: bare duo, wounded trio and mid trio on formations I/III, compact vs spread legal deployment at same x coordinates, with identical hold-3s → assault. Real starting actors/stats/HP/positions matched in triple.
- Additional controlled actual F6 boundaries: occupied route blocks stage, normal-speed step without early damage, fixed point, exact multiplier restore, true prior-target redirect, real in-range ordinary strike recorded once with actual loss, source death during catch, empty circle, partner death during warning, and actual terminal lethal last-human strike retaining diagnostic record without late damage/reward/save. Not included in natural rows. Original 64-case regression remains separate.

[132 actual rows](qa/combat_diversity_22/cases.json). `DIVERSITY22_RESULT {"cases":132,"checks":2216,"failures":0,"triples":44}`. Initial 2203/2203 run and expanded terminal/obstruction rerun produced identical 132 natural rows. Legacy 1.1 963/963 and all 64 rows exactly match the committed source; original-plan A/B cohort in new matrix identical too.

| Old 32-triple cohort | A | B | C |
| --- | ---: | ---: | ---: |
| Wins | 32/32 | 32/32 | 32/32 |
| Human HP loss | 920.7 | 902.0 | 704.6 |
| Warnings / resolves | 32 / 25 | 32 / 25 | 22 / 14 |
| Caught bodies | 23 | 23 | 16 |
| Link starts | 0 | 12 | 8 |
| Natural ordinary linked strikes | 0 | 0 | 6 |
| Actual linked damage | 0 | 0 | 98.6 |

| All 44 cases per mode | A | B | C |
| --- | ---: | ---: | ---: |
| Wins | 44/44 | 44/44 | 44/44 |
| Human HP loss | 1074.6 | 1055.9 | 827.9 |
| Human actors at 0 HP | 0 | 0 | 0 |
| Aggregate live seconds | 237.92 | 237.25 | 242.78 |
| Warnings / resolves | 45 / 35 | 45 / 35 | 30 / 14 |
| Caught bodies | 35 | 35 | 16 |
| Link starts | 0 | 15 | 8 |
| Linked strikes | 0 | 0 | 6 |

All six C linked strikes occur in **six distinct natural Assault battles** on layouts I/II: Mage twice (bare duo, 15.3 each), Knight four times (wounded and mid trio, 17 each). True actual in-range contact, exact HP loss, no bonus multiplier. No natural target redirection in C (same prior target), but real simultaneous team staging and follow-up now delivered. C 30 warnings, 16 cancelled/14 resolved, 2 resolved empty circles, 1625.51 total staging travel, 269 collision-blocked frame steps (not 269 distinct collisions). Zero source/cleaver flag leaks or early cleaver attacks observed.

Actual focus on trapper yields zero linked C strikes across 16 old focus cases vs 6/16 Assault, but higher aggregate human loss (445.9 vs 258.7); not a proven superior overall counter. C's 12 extra compact/spread hold cases have eight warnings, all cancelled before resolve; thus **spread effect NOT established**. All C wins and total HP loss ~21.6% below B across the 44 matched cases; sacrificing native time for preparation decreases aggregate danger despite real cooperation. **C recommended as a working cooperative QA mechanic, not a final pressure balance, guaranteed combo or production permission.** Next test viable staged opportunities in screened arrangements and wounded cohorts, preserve natural misses and ability to kill either partner. No blanket enemy HP/damage inflation.

F6 459 live routes; local editor import no parse errors. Previous 2.0 exact main Court 47701706659 passed; Diversity 47701706591 and broad smoke 47701706527 last observed in progress. New dedicated CI pending. No new media, prior release gate still separate.

## Next

Battery: establish true matched ordinary-vs-artillery control, use real inherited builds/wounds and compare actual warned lane decisions, retain owner-selected exact B plate. Then Chapel cadence/pressure (2× healthy human loss). Orchard/Ferry follow-up remains open, later Kennels/Armory and original role/arena/card art/D168/native 1×. Do not infer Kennels choice, preserve 12+XIII/F5/approved art/save/reward and separate 14.4 lane. No campaign insertion.
