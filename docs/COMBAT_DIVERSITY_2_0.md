# Combat Diversity 2.0 — evidence triage and Caravan cadence

2026-12-07 · first balance iteration after the [eight isolated mechanic pilots](COMBAT_DIVERSITY_1_0.md). Baseline main `7fd67f1d4e5d414449ebd0bae78ae67e4ace63b0`. No production promotion, new slot, HP/damage changes, approved-media/reward/save/campaign changes.

## Portfolio review

The following uses the committed natural rows, not synthetic boundary fixtures or duplicated art comparisons. 502 natural records (248 matched pairs for seven pilots plus six unpaired Battery cases). Different party/build/plan cohorts mean totals are **within each individual comparison only**, not a cross-encounter difficulty ranking. A/B denotes mechanical controls, not art selection; in Weaver A already has the net but no linked cleaver. Battery has no real ordinary A/B baseline yet; art A/B/C is NOT mechanical comparison.

| Pilot / evidence | Actual fights | Wins A / B | Human HP lost A → B | Real distinctive behaviour | Priority / gate |
| --- | ---: | --- | --- | --- | --- |
| Act I · [Kennels 1.6](COMBAT_DIVERSITY_1_6.md) | 80 | 40/40 · 40/40 | 1679.32 → 1274.02 | 34 contact strikes, 9 interceptions, 1 miss | P2 cadence/interception & role art; lower pressure |
| Act I · [Armory 1.2](COMBAT_DIVERSITY_1_2.md) | 48 | 24/24 · 24/24 | 2389.24 → 2139.02 | 40 sweep contacts, 4 multi-body sweeps | P2 distinguish recovery from other lanes, inherited wounds |
| Act I · [Chapel 1.8](COMBAT_DIVERSITY_1_8.md) | 80 | 40/40 · 40/40 | 973.88 → 2021.76 | 275 contacts, first-band shade better 16/16 | P1 pressure; strong counterplay, >2× human loss |
| Act I · [Battery 1.0](COMBAT_DIVERSITY_1_0.md) | 6 | no A · 4/6 | not recorded | 19 real bolt contacts, both duo Hunt cases lost | P1 matched ordinary control/inherited health; selected art B |
| Act II · [Weaver 1.1](COMBAT_DIVERSITY_1_1.md) | 64 | 32/32 · 32/32 | 920.70 → 902.00 | 23 catches, 12 links, 0 actual linked strikes | P1 mechanic redesign: delivered follow-up missing |
| Act II · [Orchard 1.4](COMBAT_DIVERSITY_1_4.md) | 64 | 32/32 · 32/32 | 845.30 → 803.10 | 9 focuses, 6 redirects, 4 marked hits; no paired/redirected strikes | P1 meaningful flank pressure; selected art B |
| Act II · [Caravan 1.9](COMBAT_DIVERSITY_1_9.md) | 80 | 40/40 · 36/40 | 2301.20 → 4898.20 | 260 contacts, 65 multi-body passes, 13 misses | **P0 cadence/solo viability, tackled below** |
| Act II · [Ferry 1.10](COMBAT_DIVERSITY_1_10.md) | 80 | 40/40 · 40/40 | 1005.40 → 899.40 | 10 full pulls, 6 intercepts; 0 native guard hits during/after pull | P1 follow-up pressure missing |

Source records: [10](qa/combat_diversity_10/cases.json), [11](qa/combat_diversity_11/cases.json), [12](qa/combat_diversity_12/cases.json), [14](qa/combat_diversity_14/cases.json), [16](qa/combat_diversity_16/cases.json), [18](qa/combat_diversity_18/cases.json), [19](qa/combat_diversity_19/cases.json), [20](qa/combat_diversity_20/cases.json). Existing art comparisons 13/15/17 are separate exact mechanical checks; not double-counted. All eight have unfinished role/animation/native/card and balance gates. No approval inferred from QA success.

## Caravan: preserve the unique charge, give time to fight

F6 → II / БОЙ → search `diversity21` (all three exact routes):
- A normal native AI (unchanged).
- B original 1.9 frequent full sweeps (unchanged).
- C reduced cadence: same initial actual committed 1.2s warning, 480/s across entire fixed horizontal corridor, same one-hit-per-body actual damage pipeline, 1.35s recovery, same roster/actual stats/floor and terminal cleanup. **Only subsequent rest extended from 0.55s to 5.0s of actual native AI.** Rider may move and attack normally in that window. Not a damage nerf, extra invulnerability or forced cooldown on the player. Later path computed from actual new position; release timestamps prove no new path before full rest. Both original A/B preserved; C is a reversible QA hypothesis.

Why: B had four healthy solo Hunt defeats (Knight/Mage both formations), zero ordinary rider strikes in 40 tests, aggregate 860.3s vs A353.88s, repeated edge-to-edge travel prolonging native pursuit. The goal is to reduce repetitive chase while retaining the distinct initial lane decision. No final difficulty target or guarantee of wounded survival.

## Actual matrix

Godot 4.7.2, 60 FPS, seed 713. 58 matched triples (174 natural battles), actual F6 routes/planner:
- 40 bare triples: eight party profiles, both layouts, identical hold-3s → assault in warned vs opposite lanes and eight explicitly targeted Hunt triples (all solos + trio).
- 18 inherited triples: actual previously recorded victorious Act I Ranger solo at II entry, actual wounded trio with Jack at II entry, and same trio at position VI HP (each two layouts × three plans). [Original inherited fixture](qa/act2_pressure_2026-12-02/inherited_profiles.json), build arrays, relics, wounds, event outcomes and starting style restored before spawning; not a fabricated build or claim of running the full campaign anew. Matched initial actual actor stats, HP, positions, artifacts and upgrades in each triple. No external save used.

C controlled fixture confirms full first pass, no early repeated warning, real native recovery release and full 5s gap. Old A/B boundary tests retain original coverage, separate from natural rows.

[174 actual rows](qa/combat_diversity_21/cases.json). `DIVERSITY21_RESULT {"cases":174,"checks":3198,"failures":0,"triples":58}`. Legacy 1.9 audit rerun 1464/1464, 80 natural rows **exactly equal** to committed 1.9; all bare A/B rows in the new matrix also exactly equal on all historical fields. Initial B/C first-pass damage is identical in all 58 triples.

### Bare 40 matched triples

| Measured | A | B | C |
| --- | ---: | ---: | ---: |
| Wins | 40/40 | 36/40 | 40/40 |
| Human HP loss | 2301.20 | 4898.20 | 2442.20 |
| Human actors reduced to 0 HP | 0 | 6 | 0 |
| Aggregate live seconds | 353.88 | 860.30 | 479.43 |
| Actual charge launches | 0 | 190 | 53 |
| Actual charge contacts | 0 | 260 | 72 |
| Complete misses | 0 | 13 | 13 |
| Multi-body passes | 0 | 65 | 20 |
| Ordinary rider hits | 87 | 0 | 21 |

All four previously lost solo Hunt battles now win; Knight loss drops from 330 to 102.40 per formation, Mage 176 to 87.20; Ranger from 164 to 87.20. C bare aggregate HP loss 50.1% lower than B, 6.1% above A; total time 44.3% lower than B but still 35.5% above A. Same first-pass safe-lane pressure (356.2 → 33.8 including Jack, 15 improve/1 tie). No claim that C beats A on every opener; recovery gap reduces repetition rather than removing the lane mechanic.

### Inherited 18 matched triples

| Recorded profile | Wins A/B/C | Human loss A/B/C | Aggregate seconds A/B/C |
| --- | --- | --- | --- |
| Ranger at II entry | 6/6 each | 70.4 / 153.6 / 104.0 | 25.73 / 38.45 / 35.40 |
| Wounded trio + Jack at II entry | 6/6 each | 133 / 351 / 291 | 39.70 / 54.78 / 56.03 |
| Trio + Jack at recorded VI HP | 6/6 each | 156 / 320 / 294 | 34.30 / 56.98 / 48.67 |
| Total | 18/18 each | 359.4 / 824.6 / 689.0 | 99.73 / 150.22 / 140.10 |

Inherited zero-HP humans A2/B4/C4. C avoids any new defeat but still 91.7% more aggregate human loss than A in injured/inherited cohort, including four downed humans. Wounded trio live duration actually *increases* vs B. No proof that every inherited build or solo setup can safely survive. Actor HP at 0 is battle evidence only, not a recorded permanent campaign loss. Do not assume production healing or recruitment.

Across all 58 cases per candidate: wins A58/B54/C58; human loss A2660.6/B5722.8/C3131.2; B216 launches, C71; C100 contacts and 28 multi-body passes with 19 full misses. **Recommend C for further QA instead of B, not owner approval / production readiness.** Prior 1.10 exact CI Combat Diversity 47700483189 and Court 47700483213 succeeded; broad smoke 47700483199 in progress when checked. Local import no parse errors, F6 458 live routes. New CI pending at commit. No new media; separate prior licensing release block remains.

## Next

1. Weaver: design a mature linked action with actual ordinary strikes (retire/revise if still ineffective), test real acquired builds/wounds.
2. Battery/Chapel: create or extend matched control/inherited matrix and pressure tune; no nerf without preserving tactical signals.
3. Orchard/Ferry: require delivered natural follow-up before promotion, not controlled-only hit or blanket stat inflation.
4. All: check slot odds/encounter tier and actual native 1× readability, unique sprites and animations, D168 original arena/card alternatives (Battery B and Orchard B retained; Kennels A/B/C no selection), 12+XIII and F5 regression/save-reward continuity. No new mandatory battles. Separate 14.4 lifecycle/rights lane.
