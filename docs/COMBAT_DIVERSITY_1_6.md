# Combat Diversity 1.6 — Guard Kennels (Act I)

2026-12-06 · fifth of eight planned isolated encounter identities ([backlog 1.0](COMBAT_DIVERSITY_1_0.md)). **Real fixed-path lunge with actual first-body contact and natural differentiated outcomes. Pressure, native readability and original art gates OPEN.**

## Playable review

F6 → I / БОЙ → search `diversity16`:
- КАРАУЛЬНАЯ ПСАРНЯ · A · обычные атаки (control).
- КАРАУЛЬНАЯ ПСАРНЯ · B · поочерёдные броски (candidate).

Both use the actual Battle and editable hero plans, identical existing two `bone_raider.tres` and one `bone_bailiff.tres` UnitData, with explicit temporary names Пёс I/II (макет), Псарь (макет). They are humanoid Act I stand-ins, NOT new hound sprites or approved creature art. Existing crypt plate is temporary. The first hound is on the upper or lower edge in the two authored formations; same central combat floor and legal left deployment, handler on the rear right. No change to BattleUnit, global AI, Shepherd whistle, assets, F5, campaign registries, cards, encounters outside F6, rewards or saves.

## Candidate B — tactical contract

- While the handler is alive, choose one available living hound (alternate opportunities; skip dead/ineligible hounds). Source may not be in an existing attack animation or hit stop. Any living human hero 95–330 floor units away is eligible; prefer an exposed Ranger/Mage when the nearest other living human is farther than 110 units, otherwise nearest eligible human. A solo hero can be lunged at normally; Jack is not chosen as the mark but is a genuine potential interceptor. No simultaneous special.
- Freeze source native combat movement/attacks and show fixed origin/endpoint and current marked hero for 1.15 s; no early motion/hit. Endpoint clamped to legal source-body bounds. No retarget or steering after lock; actor movement during the warning does not change the path.
- Advance source itself along the locked segment at up to 360 units/s, not a teleport. Swept segment-vs-circle calculation selects the first living opposing body (source radius + victim radius + 3 units contact margin), not the nearest centre or a special marked victim. Check actual movement and contact within native range. First contact calls existing BattleUnit ordinary attack exactly once (native damage, mitigation, audio and impact feedback); empty endpoint means a miss. No bonus damage, splash, stat inflation, force push or global speed change. No second attack while special owns the attacker.
- 0.75 s recovery then restore prior combat flag (only living source), clear target and ensure at least one ordinary attack cooldown before the next hit. Global 0.45 s rest, then consider next eligible hound. Other opponents continue native combat.
- Handler death cancels warning or interrupts in-flight movement immediately, permanently disabling special. Source death cancels current path but permits its surviving partner later. Marked hero death during warning cancels, not retargets; during a launched path the fixed ground remains the commitment. Terminal result/exit clears state and restores living source before normal result handling.
- Placeholder native walk frames and attack feedback used; warning and recovery drawn at actual floor positions. Lane band represents source footprint, actual body-contact radius includes victim size. Dedicated four-legged movement, bite contact and production VFX/audio are NOT done. Native framebuffer and motion readability not available in the headless environment.

## Evidence

Local Godot 4.7.2 exact relevant main-file hashes checked against `bea304c2dc67b2c6cc4729fb9297b81acdb2d2bf`; existing local project snapshot, not a fresh entire checkout. Clean import, fixed 60 FPS, seed 713. [80 natural runtime records](qa/combat_diversity_16/cases.json); 40 matched A/B pairs. Eight party profiles including every solo class, Knight/Mage, Ranger/Mage, Ranger+Jack, trio and trio+Jack; two layouts × packed assault and spread hold-3s/assault. Eight additional matched pairs (three solos + trio, two layouts) use a **real Hunt order explicitly targeting the other hound**, starting from the opposite legal edge of the placement zone. No forced movement in natural cases.

`DIVERSITY16_RESULT {"cases":80,"checks":1461,"failures":0,"pairs":40}`.

| Measured | A | B |
|---|---:|---:|
| Wins | 40/40 | 40/40 |
| Human HP loss (aggregate) | 1679.32 | 1274.02 |
| Ordinary hound hits outside special | 161 | 83 |
| Warnings | 0 | 53 |
| Launched | 0 | 37 |
| First-contact native strikes | 0 | 34 |
| Misses | 0 | 1 |
| Warning cancellations | 0 | 16 |
| Interrupted launched paths | 0 | 2 |
| Intercepted by different body | 0 | 9 |
| Actual special HP loss (incl Jack) | 0 | 299 |

B observed seven fights with both hounds warning, 18 Knight/9 Ranger/5 Mage/2 Jack contacts; actual intercepts 4 Knight/2 Ranger/1 Mage/2 Jack. Natural complete miss: trio, formation 0, flank Hunt, second locked path missed while first struck Knight. 36/40 pairs differ by elapsed time/distributed loss/win, but **all win and B loses ~24% less human HP**. This is functional variety and mechanical evidence, not a difficulty or reliable dodge/counterplay acceptance. Interception can shift damage to another hero/pet; no claim of automatic mitigation.

Separate controlled actual-F6 boundaries: exposed target marked; no early motion/damage; bounded swept travel and actual standard strike to screening Knight instead of Mage; no second hit during recovery; release cooldown; other hound opportunity; empty locked lane miss after target move; actual pet interception; handler death during warning; source death (no resurrection) and surviving partner; marked death before launch, no retarget; handler death interrupts actual in-flight motion and no late damage. These do not count as natural cases. Natural rows also assert ownership, geometry, contact reach, accounting and cleanup, identical initial stats and actual placement, no active card/progress/save/reward and return to F6.

Earlier tuning superseded: 0.85 s warning, hounds x735/780, 64 natural fights, 33 special hits/11 interceptions but no natural miss; failed only the natural-escape assertion. Initial exploratory flank positions were also clamped for some party radii, so discarded as invalid comparison. Final x650/705 and 1.15 s warning, legal edge-based Hunt opening. Do not claim the final natural miss rate establishes balance.

F6 smoke 448 live routes, all categories/paths/controls valid. Existing Orchard B selection CI: Combat Diversity 47693410876 and Court/F6 47693410872 succeeded; Godot smoke 47693410919 was still running during this work. Prior 1.5 exact development rights inventory 782/782, 0 errors; strict distribution gate still open. No external intake/new media in 1.6. CI extended with exact 1.6 audit; new revision CI pending at delivery.

## Next

D143/D167/D168: original distinct bone hound and undead handler art/animation and 2–3 original arena/card compositions; approve exact candidate before further rollout. Re-evaluate real warning/foot-contact/readability, diverse inherited builds/health, reliable tactical counterplay and pressure (not global HP inflation). All five pilots remain isolated, no production promotion. Continue Chapel, Caravan and Chain Ferry as scoped experiments, preserve selected Battery B and Orchard B, 12+XIII/F5 and separate 14.4 lifetime/rights lane.
