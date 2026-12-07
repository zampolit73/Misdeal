# Combat Diversity 5.9 — natural III Kennels one-axis campaign pressure

2026-12-07 · Godot 4.7.2 · implementation/test branch revision `95ee61197946fc28accaa00f966d848e1dc20b23` based on `6d41da00dea6b4d3a6cf95fa828dbd4aa2322841`. **QA candidate, not production registration.**

## Contract

Re-run **all nine** predeclared eligible slot III cases from 5.6, three branches per case:
ordinary real combat (control), exact selected living Kennels B, and B with **only both spawned hounds' max/current HP +50%**. Five solo, four duo, one naturally wounded profile, all three protagonists, default normal battle orders, both layouts (8/1 — sparse alternate). Same real prior two cards, actual offered card selection, save/build, human and pet stats, formation draw, role identities, positions and enemy non-HP combat stats for B versus +50. The original card identity, reward, checkpoint and later draws remain real. No injected starting health, rewards or result. The driver rejects +50 for IV.

SceneTransition's existing isolated, debug/headless-only `/tmp/misdeal-control-*` natural resolver now accepts only 0 or 50. The value is process-local, returns 0 unless the selected-card callback is active, and is never serialized. Native spawn uses original UnitData and adjusts only the two hound instances and their existing HP bars. The manual F6 campaign `diversity55` and baseline `diversity52` remain unchanged; `diversity58` +25/+50 still support independent player review. No F5, art, roster, core tactical rules, shared stats, pool, schema or registration change. No mandatory slot.

[Exact cases](qa/combat_diversity_59/cases.txt) · [Local verified ledger](qa/combat_diversity_59/results.json) · [driver](../scripts/dev/kennels_campaign_trial_run.gd) · [three-way verifier](../scripts/ci/verify_kennels_campaign_pressure.py) · [CI replay](../.github/workflows/kennels-campaign-pressure.yml).

## Actual results (local headless)

27/27 terminal routes, 9/9 exact matched triples. All target wins, all 27 real Main Continue → validated Reward → checkpoint resolving the actual card once. Original control and B match all 18 historical 5.6 pre-battle actor/build and actual fight attempt records exactly. Actual initial human HP agrees with carried run HP. All 18 matched hound HP/bar comparisons are exactly +50%; handler unchanged. No human downs.

Loss below is relative to the human party's carried HP (before reward, Jack excluded); net carry after actual reward includes healing/build effects. Equal-weight means per case.

| Metric | Ordinary III | Original B | B +50% hound HP |
| --- | ---: | ---: | ---: |
| First fight wins | 9/9 | 9/9 | 9/9 |
| Mean battle HP loss | 28.459% | 13.680% | 19.797% |
| Range | 3.822–41.903% | 8.174–17.182% | 11.649–41.818% |
| Mean net HP loss after reward | 16.352% | 8.107% | 8.376% |
| Mean battle seconds | 7.181 | 6.157 | 6.713 |
| Warnings / launches / contacts | — | 13 / 9 / 8 | 13 / 11 / 10 |
| Lunge interceptions | — | 0 | 1 |
| XIII reached / won | 8 / 4 | 7 / 2 | 7 / 1 |
| Paid downstream Last Deals | 6 | 7 | 8 |

+50 spends +6.117 percentage points more carried HP than B, higher in 5/9, equal in 4/9, lower in 0. Mean remains 8.662 pp below ordinary III; maximum is the real 66 HP solo Mage (38.4 HP remaining), compared with 18.121% ordinary loss for that case. All five solo and all four duo win, one naturally wounded solo Ranger wins with 151.76 HP left. Seven of nine +50 cases cost less than their specific ordinary reference, two cost more. The longer survival creates two additional launches/contact hits and one natural intercept; not a new attack rule. The net after reward increases only +0.269 pp vs B. Avoid increasing damage or making HP a sponge merely to match average ordinary loss. 5.8 wider cohort (12 solo/15 duo, 7 wounded, both layouts) remains supporting evidence, not part of these nine matched routes.

Later selected-card sequences diverge (0/9 ordinary vs B, 2/9 +50 vs B identical). The XIII outcomes and 21 paid same-card downstream Last Deals are observed route results, not causal estimates of boss difficulty; do not compare end win rates as if future offers/rewards were held constant.

## Regression and limitations

- Local fresh editor import Godot 4.7.2 exits 0, no GDScript parser/script errors; existing non-runtime WebP/JPG evidence/concept import failures and GUT network version check are visible, not edited here. Actual 27 route logs have no unexpected engine/runtime error; teardown ObjectDB warnings 27/27 and resource-in-use warnings 8/27, not release-clean. Negative verifier mutation: +1 HP on one boosted hound rejected the precise row.
- Local same-session `diversity58` replay/HP bars 54/54; underlying shared helper retains original resource identity. Local 5.5 manual campaign 10/10 phases, 228/228 checks including real Continue/reward/defeat/paid Last Deal/restart. No new native/manual visual inspection in 5.9.
- Prior exact 5.8 CI `47855718423` pressure, `47855717948` paired progression, `47855717864` manual headless/native, `47855717851` tactics all green. Broad PR smoke `47855718265` failed because Court release observer still expected 45 cards; current live catalog exactly 46 unique IDs including Cursed Armory. Narrow test expectation corrected, not a deck change; local genuine Court offered card → original Battle → victory → Reward → Table succeeds (D273 marker). Full broad replay not yet confirmed on corrected revision.
- Branch CI `47861211589`: import and all 27 process exits PASS, strict verifier FAIL on unexpected engine error in `mage-29003-baseline-3-kennels50.log`; artifact [16077143980](https://github.com/zampolit73/Misdeal/actions/runs/47861211589/artifacts/16077143980) exists, download currently 503. Do not infer cause or exempt it. Improved strict failure output to expose actual engine error lines, retained rejection, new full main replay pending. Local exact ledger is not CI evidence. Prior separate Armory wounded/progression red gates remain open until their exact replay is confirmed.

## Decision / next gate

**Recommend original +50% hound HP candidate for owner review** (not an approval or F5 insertion). Test F6 Act I/БОЙ `diversity58` +50 and compare original `diversity52`, optionally solo Mage and alternate formation. Player review and successful strict CI remain required before independent production Kennels registration. If accepted, implement separate Kennels units/encounter/card and art bindings, natural III–IV eligibility with ordinary pool draw and full save/route/Last Deal regression; no forced III/IV or extra stats increase. Preserve 12+XIII, all approved B art and fixed-path tactics.
