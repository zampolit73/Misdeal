# Combat Diversity 2.2 — Last Battery mechanical comparison

2026-12-07. Continuation of [portfolio triage](COMBAT_DIVERSITY_2_0.md) and [selected arena](COMBAT_DIVERSITY_1_3.md). **Technical PASS; tactical opening evidence; final difficulty OPEN.** A/B in this document mean mechanics, not visual alternatives.

## Actual F6 routes

Act I / БОЙ, search `diversity23`. All three scenes inherit the exact owner-selected B Artillery Gallery plate (no inherited living mask), same actual bowman and two sentries, two existing formations, data, floor and native planner.

- **A — ordinary attacks**. No artillery.
- **B — original artillery**. The 1.0 fixed horizontal lane (23-unit half-width, clipped to floor) locks on the nearest living human at warning. 1.8s initial delay, 1.3s warning, 1.7× source damage via real BattleUnit pipeline to each current living opposing occupant, including Jack; 0.2s impact and 3s rest. Crew continues its ordinary attacks.
- **C — owned artillery**. Same lock, timing, geometry and damage; temporarily suspends only crew native movement/attacks during warning/impact. Crew remains a living target; release restores its previous combat flag and imposes at least its normal attack cooldown after bolt. Death / terminal / exit cancel and release safely. No new stats, force hit, tracking or relocation.

C isolates the overlapping attack hypothesis. It is a diagnostic, not automatic replacement for B: holding the crew can change its movement, target range, survival and pressure. Existing 1.0 and three 1.3 visual routes remain exactly as before. No campaign changes, production cards, art edits, rewards, saves or global AI changes.

## Local evidence

Full checkout of base `41a336f716238a63382f553275335c9c602f2b26`, plus this scoped patch; Godot 4.7.2, headless fixed 60, seed 713. [168 natural rows](qa/combat_diversity_23/cases.json), **2784/2784, 56 matched triples**. Actual F6 entry and actual plan, not a synthetic simulator: 44 bare triples (eight party profiles with solos, duos, trio and Jack, two formations, packed/spread 4s Defense → Assault, plus Hunt/Assault controls) and 12 recorded late-Act-I triples (authentic post-Bone-Warden ranger and wounded trio+Jack builds/HP, two formations and three policies). These are late-game stress checks, not actual pre-Battery slot saves. Roster, HP, native unit stats, starting positions, upgrades, artifacts and seed match within triples. All three use the same selected texture. Controlled multi-hit/safe-lane, crew-death and terminal-lethal/Jack fixtures are excluded from natural rows. No overlapping C native attacks observed. Actual cycle records include fixed lane, timestamps, resolved/cancelled status, safe occupants and actual HP deltas.

| Measure | A | B | C |
|---|---:|---:|---:|
| Wins / 56 | 53 | 51 | 49 |
| Total human HP lost | 5584.60 | 8235.22 | 6699.20 |
| Final zero-HP human bodies | 15 | 22 | 18 |
| Bare wins / 44 | 42 | 40 | 38 |
| Recorded late Act I wins / 12 | 11 | 11 | 11 |
| Late Act I human HP lost | 412.70 | 743.36 | 610.94 |
| Crew native hits | 223 | 225 | 52 |
| Warnings / resolves / cancels | 0/0/0 | 129/118/11 | 124/111/13 |
| Bolt contacts / empty / multi resolves | 0/0/0 | 179/7/47 | 162/5/41 |
| Actual bolt HP loss (incl Jack) | 0 | 3059.26 | 2770.68 |
| Jack bolt contacts | 0 | 12 | 8 |

All 20 packed, 20 spread and 4 Assault cases per variant win; failures concentrated in Hunt (A9/B7/C5 wins in 12 each). C loses **both** bare solo Ranger Hunt fights that A/B win. B/C first bolt loss equal 54/56 triples (same physics/geometry but C can change positions). C reduces accumulated human loss by 18.7% from B; this is not a uniform difficulty improvement. No blanket stat adjustment. Hunt was already risky even in the ordinary control.

**Actual preparation counterplay:** in 10 multi-human packed/spread pairs per B and C (8 bare + 2 recorded wounded trio), first bolt damage including pet falls 508.64 → 310.42, all ten improve, no tie/worse. Total human HP loss packed→spread A850.2→857.2, B1809.2→1625.26, C1417.8→1080.06. For each such opening the aim is selected at warning, not a pre-set safe lane; spreading reduces co-occupancy but cannot ensure every body dodges. Silent headless data do not establish player readability.

## Regression and recommendation

- Godot import: no script/parse errors. Original 1.0 smoke 148/148, original 1.1 Weaver 963/963, original 1.3 art 84/84 (six exact matches). All historical 12+64+8 rows reproduced exactly, including elapsed time. New B matches all six historical 1.0 Battery rows on win/warnings/resolves/contacts/cancellations/time, and both selected B art Assault rows on human ending HP and these counters. F6 catalog 462 valid routes. Dedicated CI step runs all 168 fights, checks exact completion and script errors.
- Exact preceding 2.1 main Court [47702847279](https://github.com/zampolit73/Misdeal/actions/runs/47702847279) and Diversity [47702847402](https://github.com/zampolit73/Misdeal/actions/runs/47702847402) passed; broad smoke [47702847249](https://github.com/zampolit73/Misdeal/actions/runs/47702847249) in progress at check. New revision CI pending.
- Keep B as validated reference for preparation counterplay, C as reversible diagnostic only; no pressure acceptance for either. For C follow-up consider independently testing longer native rest and/or fixed crew deployment (not increasing base HP/damage), especially solo Ranger Hunt. Do not use fewer losses alone to select C. Native 1×/warning feedback, distinct crew and sentry animation, card art, actual slot/odds and save/resume still OPEN. User selected arena B is unaffected.

Next scoped pressure task is Shattered Chapel cadence with authentic Act I profiles. After that Orchard/Ferry follow-up, Kennels/Armory and remaining production gates. Keep exact Battery/Orchard B, unresolved Kennels selection, 12+XIII, F5 and separate 14.4 lifetime/rights gate. No release clearance.
