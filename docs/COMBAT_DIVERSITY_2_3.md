# Combat Diversity 2.3 — Shattered Chapel cadence

2026-12-07. Continuation of [1.8](COMBAT_DIVERSITY_1_8.md) and [2.2](COMBAT_DIVERSITY_2_2.md). **QA candidate, pressure and native/player/art/production gates OPEN.** Preserve A/B and exact temporary crypt stand-ins. No campaign, F5, save, reward, art or ordinary stats changes.

## F6 review

I / БОЙ, search `diversity24` or `diversity18`:
- A ordinary native attacks only.
- B original alternating light: 0.35s initial delay, 1.05s warning, three 1× current-occupant pulses separated by at least 0.55s, 0.8s recovery, 0.45s native rest.
- C same warning, geometry, pulses, damage, held source, recovery and death/result cleanup; **only native rest extends 0.45→3.0s after actual recovery release**. No artificial extra hit or stat change. Preview, alternating bands, actual actor footprints and Jack remain. Native target/cooldown restored through the existing release path. Next warning cannot begin before the time has elapsed (or if source is busy/dead).

The alternative trial used 5.0s rest, with all other values unchanged. That trial was not promoted to another F6 route.

## Evidence

Godot 4.7.2, fresh full checkout of base `d62dd45d8dd5d22dc80b0bd41a32d9f2ec1ec1ed` plus this patch, fixed 60 FPS, seed 713. Final [156 natural rows](qa/combat_diversity_24/cases.json) (52 matched A/B/C triples), **3489/3489**, controlled fixtures excluded. Original 40 healthy pairs: eight party profiles (including Jack), two layouts, same lit/shadow legal deployment, 3s hold→Assault and explicit Hunt on servant. Added 12 actual recorded late-Act-I triples using two completed Act I builds with their exact HP, artifacts, upgrades, flags and real Jack from [recorded profiles](qa/act2_pressure_2026-12-02/inherited_profiles.json). These are post-Bone-Warden stress checks, NOT authentic pre-Chapel slot saves.

| Metric | A | B (0.45s) | C (3s) | 5s trial |
|---|---:|---:|---:|---:|
| Wins / 52 | 52 | 51 | 52 | 52 |
| Human HP loss total | 1061.24 | 2487.30 | 1938.22 | 1792.98 |
| Human bodies at 0 HP | 0 | 3 | 1 | 2 |
| Bare HP loss | 973.88 | 2021.76 | 1620.08 | 1459.84 |
| Late Act I wins / 12 | 12 | 11 | 12 | 12 |
| Late Act I HP loss | 87.36 | 465.54 | 318.14 | 333.14 |
| Warnings / completed / cancelled / interrupted | 0/0/0/0 | 132/98/14/20 | 93/60/23/10 | 71/50/3/18 |
| Pulses / contacts / empty / multi | 0/0/0/0 | 328/356/131/103 | 200/222/81/67 | 174/187/72/54 |
| Light HP loss incl Jack | 0 | 1664 | 1045 | 876 |
| Jack contacts | 0 | 48 | 27 | 24 |
| Actual ordinary hits by servant | 36 | 0 | 0 | 0 |

C preserves the **exact first series** of B in all 52 triples (actual pulse timing, victims, safe feet, HP loss, cancellation). For 20 paired lit/shadow openings per B/C, the first-series loss including Jack falls **544→38**; all 20 improve. C total human loss on first lit/shadow opening couples: 744.84→396.84, B 929.84→698.84. C reduces aggregate human loss by 22.1% relative to B but still exceeds ordinary A; in late-Act-I wounded trio's formation 1 Hunt, B defeats all three humans, C wins with Ranger down and Mage 7.2 HP, 5s wins with both Ranger/Mage down. C recommended as reversible QA cadence candidate; 5s reduces overall pressure further but increases harm to the tested vulnerable group versus 3s. No blanket difficulty or slot approval.

The original 3s trial 3488 checks/1 failed, 5s trial 3489 checks/1 failed; both ran 156 natural fights, sole unsuccessful additional hypothesis was natural ordinary servant strike after special. **No actual ordinary strike in either prototype observed**, though native control returns and positioning changes. Final audit distinguishes behavior from that balance hypothesis: tests actual recovery, native cooldown/flag, minimum next-warning interval, 3483.59 summed net native displacement between release and next warning over 39/52 fights (not total path length), opposite-band natural pulses in 18/52 C fights, death/cancellation and no same-pulse late damage. [5s trial C rows](qa/combat_diversity_24/trial_5s.json) preserved; initial 3s natural results reproduced exactly on original fields, and 5s trial A/B rows also match the final data. Pilot does not establish alternating native strikes or human readability.

## Regression and continuation

- Original 1.8 separate A/B regression: 1464/1464, 80/80 historical natural rows exact; final 40 bare A/B pairs reproduce same rows after omitting new metadata. Actual F6 catalog 463 routes; import no script errors. Dedicated CI step; new revision CI pending.
- Exact preceding 2.2 main [Diversity 47703957002](https://github.com/zampolit73/Misdeal/actions/runs/47703957002), [Court 47703956986](https://github.com/zampolit73/Misdeal/actions/runs/47703956986) and [broad smoke 47703957091](https://github.com/zampolit73/Misdeal/actions/runs/47703957091) all green.
- Native 1× rendering, distinct blind servant/guard art and role animation, D168 original card/arena, actual slot/odds, campaign save/resume and player validation still open; no distribution approval.
- Next **Orchard coordinated isolation pressure / genuine redirected native follow-up**, then Chain Ferry guard follow-up, Kennels/Armory and remaining pressure/native/art/slot gates. Retain Battery/Orchard exact B, undecided Kennels, 12+XIII/F5/save/rewards and separate 14.4 lifetime/rights lane.
