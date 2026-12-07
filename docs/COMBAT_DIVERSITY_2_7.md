# Combat Diversity 2.7 — Cursed Armory sector experiment

2026-12-07. QA-only candidate, runtime unverified. Base `4f80a6955929793e0f5eb8af68a304ac12bbf1a7`.

## Motivation

Original 1.2: 48 actual natural fights, all won, four multi-occupant swings in B; total human HP loss A 2389.24/B 2139.02. Screened openings (spread deployment plus four-second hold) had higher loss than packed, so this is not a demonstrated defensive counter. Distinguish deployment from the hold order and test a narrower visible frontal threat.

F6 I / БОЙ search `diversity28`: A ordinary attacks, B original 110° sweep, C 70° sweep. Same Iron Wall temporary plate, roster, compensated stats, trigger radius 110, sweep radius 138, fixed origin/direction, 1.1s warning, 2.1× damage through native pipeline and 1.6s recovery with 1.25× vulnerability. Only angle differs in C; same floor-clipped actual rendered and hit-tested polygon. No extra ordinary hit, target tracking, force movement or global changes. Original routes retained. No new art.

## Verification plan

108 planned natural fights/36 matched triples: original six party profiles including Jack, two layouts, original packed and screened policies, added spread-assault policy (same positions as screened, all Assault, no four-second hold). Compare spread-assault vs screened for order effects; packed vs spread-assault for deployment effects. Godot headless fixed 60 fps seed 713, actual QA routes and planner, start snapshots equal per triple. Old A/B test unchanged; separate controlled B/C fixture holds one hero at 65 units in front, second at 100 units/45° from the locked direction. Check sector membership and actual HP loss, no early damage, exact contact count and restoration. Natural cases measure wins, actual human loss, multi-hits, recovery loss and ordinary attack exclusion. A technical pass is not evidence of effective counterplay or final balance. No local runtime or measured new result in this session; CI added but not yet confirmed.

All eight Combat Diversity 2.x candidate implementations are now present. Do not promote them en bloc. First verify pending exact CI and save actual case rows (including unsuccessful hypotheses), review pressure/inherited builds and native motion/readability, then role art/animations, D168 arena/card approval and actual slot alternatives/save/resume before production. Preserve 12+XIII/F5/save/rewards, selected Battery/Orchard B, undecided Kennels art and separate 14.4 rights lane.
