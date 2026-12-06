# Combat Diversity 1.8 — Shattered Chapel (Act I)

2026-12-07 · sixth of eight [planned encounters](COMBAT_DIVERSITY_1_0.md). **Distinct alternating light-zone decisions demonstrated in natural battles; pressure/counterplay measured, production balance and native visual gates OPEN.**

## Playable F6 comparison

F6 → I / БОЙ → search `diversity18`:
- ЧАСОВНЯ РАЗБИТОГО ВИТРАЖА · A · обычные атаки.
- ЧАСОВНЯ РАЗБИТОГО ВИТРАЖА · B · чередующийся свет.

The same existing funeral priest (explicitly labelled blind servant stand-in) and two bone bailiffs, temporary crypt plate, identical authored stats and two formations. The original Last Rite does not mount (isolated encounter ID), no corpse/revival. Both formation layouts use the same floor; formation 0 activates upper band first, 1 lower first. A ordinary native combat only. F6 live preparation, party/individual orders and Start Fight, F9/F10 standard isolated route. No new production cards, campaign routing, F5, rewards, saves, stats or approved media.

## Candidate B contract

- Divide actual combat floor Rect2(90,284,1080,158) into two adjacent 79-unit horizontal bands. Foot position determines occupancy; same half-open rectangle for visual and actual query, no tracking a marked hero. Preview the deterministic first band during actual preparation. Other band is safe from this particular light (ordinary enemies may attack there). The first warning begins after 0.35s of live combat when servant is available (alive, not in attack/hit stop).
- Lock the band; hold the servant in place (no native movement/attack) and warn for at least 1.05s. Three distinct pulses follow: at end of warning, then after at least 0.55s each. Each pulse deals 1× the servant's actual compensated ordinary damage using live BattleUnit damage/mitigation pipeline to living team-0 occupants only, including Jack. No persistent target, friendly fire, damage between pulses or extra ordinary attack while held. No new stat bonuses, permanent modifier, forced movement, resurrection or Last Rite. Empty pulses still consume their scheduled opportunity.
- After final pulse, 0.18s impact flash remains visible then 0.8s recovery; restore exact preceding combat flag for a living source, clear target and ensure native cooldown; 0.45s rest, then warn opposite band. One transition per update (no catch-up burst after a stalled frame). Keep ordinary guards active. Never apply next pulse after servant death or terminal result; cancel warning / interrupt active series synchronously and clear light/ownership. Last human dying mid-pulse stops before following occupants, including Jack.
- Provisional low-alpha floor fill, outlined/hatched lane and phase/side HUD text. Math and actual contact checked headlessly; no finalized cast sprites, card illustration, native warning contrast, motion or bespoke sound.

## Evidence

Exact base main `5db87a7319e0750fb3d519cf0bcd06a90af2dd67`, full checked out code, Godot 4.7.2 fixed 60 FPS seed 713. [80 real natural fights](qa/combat_diversity_18/cases.json), 40 matched A/B pairs: 8 party profiles (all solos, Knight/Mage, Ranger/Mage, Ranger+Jack, trio, trio+Jack), 2 formations, actual legal lit-side versus shade-side deployment with identical hold-3s → assault plan, plus 8 matched Hunt pairs (three solos + trio, two formations, exact real target servant). No forced movements or synthetic damage in natural rows.

`DIVERSITY18_RESULT {"cases":80,"checks":1464,"failures":0,"pairs":40}`.

| Measured | A | B |
| --- | ---: | ---: |
| Wins | 40/40 | 40/40 |
| Human HP lost, aggregate | 973.88 | 2021.76 |
| Normal servant strikes | 36 | 0 |
| Warnings | 0 | 109 |
| Completed light cycles | 0 | 83 |
| Warning cancellations | 0 | 13 |
| Active interruptions | 0 | 13 |
| Actual pulses | 0 | 274 |
| Occupant contacts | 0 | 275 |
| Empty pulses | 0 | 115 |
| Multi-occupant pulses | 0 | 82 |
| HP loss from light, incl. Jack | 0 | 1269 |

All 40 B cases reach a pulse in both bands. Contact roles: Knight 77, Ranger 84, Mage 84, Jack 30. All 40 paired natural outcomes differ in elapsed time, distributed HP or winner (no defeats). A/B starts exactly matched; true pulse geometry, minimum 1.05s warning and 0.55s spacing, counts, source ownership, actual HP, absence of save/reward, and F6 return checked.

**Tactical signal:** across 16 matched B party/formation pairs the same hold→assault plan on the opposite legal initial band reduced first-cycle damage in **16/16** (aggregate 415 → 23 HP inc. Jack). Whole-battle human loss 795.84 → 620.84; no worsening in any of these 16 measured pairs. A ordinary-control totals for both sides identical (278.84 each). B actual time totals of the two hold plans equal (137.9s each). The warning is meaningful, but does not guarantee safety across later cycles or prove final difficulty; B aggregate human loss ~2.08× A, all 80 wins with these healthy base fixtures. No human/inherited build/wounds/slot acceptance.

Separate controlled actual F6 boundary fixtures: non-overlapping exact bands, no early pulse, current occupants swap between pulses, empty third pulse, pet actual contact and no friendly fire, full timing, final flash, cooldown, real alternating band, cancel source death before hit, interrupt in-flight series on source death. Actual last-human lethal contact stops synchronously before next same-pulse occupant, no pet follow-up, no late damage or reward/save. Controlled fixture excluded from natural evidence. First 80-run before timing/terminal expansion had 1452/1452; final rerun 1464/1464, same natural counts.

F6 hub smoke 453 live routes. Prior 1.7 exact main CI Combat Diversity 47696314141 and Court 47696314144 passed; broad Godot 47696314146 still in progress at last check. 1.7 regression rerun local 235/235 16 bouts, 12 exact matches. Development inventory 790/790, 0 errors, no new media; distribution workflow failed on prior release gate (47696314215), remains blocked; no publication. New dedicated 1.8 CI pending.

## Next

Original chapel arena and card 2–3 visual options under D168; actual blind servant/guard art and motion, native 1× floor cue and timing, tested inherited builds/HP and player acceptance. Mechanic pilots Caravan Camp and Chain Ferry remain (Act II, no undead). Keep selected Orchard B/Battery B, unresolved Kennels A/B/C, 12+XIII, production campaign/save/reward untouched and separate 14.4 lifetime/rights lane.
