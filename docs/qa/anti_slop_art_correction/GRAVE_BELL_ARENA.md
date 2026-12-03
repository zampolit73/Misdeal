# Art Correction 8.4 — Grave Bell story arena

2026-12-03 · parent `59dfb9f07a099279c8deb64c49d961e1391cff11` · DARK FORGE Art / Developer / Technical Artist / QA / Anti-Slop Inspector; self-review, not independent artistic acceptance.

AS-ART-05 P2: `grave_bell`, `graveyard_ambush`, `bone_shepherd` and `funeral_procession` share the same graveyard plate. The approved D354 card shows a visibly cracked bronze bell and its ruined stone tower. The actual A arena depicts a chapel and tree with no bell, so it loses the encounter's distinctive identity. The separate Last Bell arena features an open terrace at sunset; do not substitute that asset.

[Source comparison A/B/C and approved card](grave_bell_abc.jpg) (640×360 samples of exact runtime plates; card shown at 448×274). Two original candidates, not redraws of the approved card. Both preserve the broad stone floor, shallow frontal stage, moderate dark values, side/rear props and absence of painted actors. They differ in architecture, silhouette and ambient motif; no new active hazard or marker painted into the arena.

| Choice | Visual review (source only) | Status |
| --- | --- | --- |
| A | Existing shared cemetery; moon, chapel and tree. No bell. | Immutable shared original; F6 comparison fallback |
| B | Cracked hanging bell on right, replaces large tree; retains moon, chapel, courtyard and red mark. Strong continuity with the approved Grave Bell card. | **User-selected 2026-12-03; exact export promoted for `grave_bell` only** |
| C | Cracked hanging bell on center-right within broken funeral abbey arcades; quieter floor without the central red mark, different site silhouette. | QA-only alternative; not selected |

Neither candidate borrows Last Bell's sunset valley. Both retain the rough rear floor line, but the painted rear wall, paving and lighting differ and scale/feet on screen still require native review. B's structural overlap with A is intentional; C's architecture remains a distinct alternative. The user selected B after the A/B/C comparison. B is now the static production plate for `grave_bell` only; the encounter keeps arena ID `graveyard`, but does not inherit the original A living mask. The shared original A and its mask remain for all other graveyard encounters. No new global visual quality score or motion claim; a B-specific motion treatment is not included.

[Source receipt, full prompts and reference hashes](../../../assets/source_archive/art_correction_84/README.md). Two 1672×941 raw PNGs and two 1280×720 WebP Q91 exports; original source/approved art/normal arena selection untouched, indexed exact SHA-256. The promotion adds one encounter-local branch to the production backdrop selector; no encounter resource or combat rules change. Real battle keeps arena_id `graveyard`, base combat bounds (90,284,1080,158), actor positions, authored formations, HP, objective, timings and sound. The selected plate is static, with no mismatched original living mask. QA post-launch mounts one node only on the new route, checks exact encounter/arena and both source sizes before changing A, uses G cycle, restores A original mask, preserves pause/finished/enabled flags; visual clock restarts on switch. No new save fields or player-slot change. F9 starts the variant selected in the hub (not the last G switch).

**Later 8.5:** user selected a distinct Funeral Procession B plate, now encounter-local; Grave Bell B and its own QA alternatives are unchanged. Shared graveyard A remains for Bone Shepherd and Graveyard Ambush. [Funeral Procession evidence](FUNERAL_PROCESSION_ARENA.md).

## Verification

- Godot 4.7.2 editor import completed; candidate texture dimensions and source comparison inspected.
- Final targeted regression: **13/13, 1620 assertions**, no errors/warnings; includes exact candidate pixels, A restore and original four shared graveyard cases, combat bounds/positions/HP/objective/state invariant, pause/finish flags, and isolated QA hub profile. Initial target attempt had a test-only type-inference parse error, corrected and rerun.
- Act I actual route smoke: **377/377**, 46 ordinary live cards, 29 Travel routes; actual G inputs cycle A→B→C→A, original routine remains A. Two teardown warnings consistent with earlier route baseline.
- Full final GUT: **478/478**, 103283 assertions across 90 scripts, 20 framework warnings, exit 0. Full QA Hub routes **1459/1459**, including 46 II offers, 46 II active cards, 22 II battle layouts, 63 II film outcomes and eight direct screens; 2 ObjectDB teardown warnings. Catalog smoke **430 routes**, all category/paths/controls valid.
- License preflight **752/752** registered paths, zero errors, eight existing legacy-review warnings.
- Native rendering was NOT RUN for the candidate review; the user selected B from the source comparison. This does not establish native framebuffer readability/scale. Post-promotion [Actions run 47191638141](https://github.com/zampolit73/Misdeal/actions/runs/47191638141) on `6770f58` passed full GUT 478/478 (103293 assertions), including Living Arenas' identical battle results check, and other gates through Jack. It failed on the separate-process native save capture's autoload compile cycle, unrelated to the selected artwork. The QA harness fix passed local headless write/read/new-game; native save capture step 23 passed in [Actions run 47196234735](https://github.com/zampolit73/Misdeal/actions/runs/47196234735) on `2467bca`. The remaining Release status was still open at that check; the user accepted the 8.4 checkpoint without supplying new render evidence.

## Manual QA

F6 → Акт I → БОЙ → **МОГИЛЬНЫЙ ЗВОН · A/B/C (QA)** (search `art84`). In «Оформление арены (QA)» choose B/C/A initial state; press G to cycle, F9 to replay with chosen initial state, F10 to return to hub. Inspect solo and trio, initial and alternate formation, positioning, name/HP readability, bell identity, actual gameplay at 1×. Compare ordinary **МОГИЛЬНЫЙ ЗВОН** (now B) with F6 A/B/C (A restores the shared original, C remains QA-only) and **ПОСЛЕДНИЙ КОЛОКОЛ** (separate unchanged arena). Inspect solo and trio, both formations, 1× scale, feet/floor contact, HUD overlap, name/HP readability and the bell silhouette. No blanket replacement of shared graveyard. Commercial rights gate remains open.

```sh
godot --headless --editor --path . --import
godot --headless --path . -s addons/gut/gut_cmdln.gd -gconfig= -gtest=res://tests/unit/test_art_correction_8.gd,res://tests/unit/test_qa_hub.gd -gexit
godot --headless --path . --fixed-fps 120 --script res://scripts/dev/qa_hub_routes_smoke.gd -- --act1-only
godot --headless --path . --fixed-fps 120 --script res://scripts/dev/qa_hub_routes_smoke.gd
python scripts/dev/check_licenses.py --inventory
```
