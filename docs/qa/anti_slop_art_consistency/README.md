# Anti-Slop — Art & Visual Consistency 7.0

2026-12-03 · baseline main `24d6ad12af545dc394d22aca5a58b341db5a1a10` · Godot 4.7.2, native desktop renderer via Xorg/llvmpipe, 1280×720. This is a catalog and native still audit, not a new-art pass or full release acceptance. Compare with [Design System](../../DESIGN_SYSTEM.md), [Travel review](../TRAVEL_I_II_NATIVE_REVIEW.md), approved card C 1.7, D412 hero/actor art, Act I final-five and Act II authored event choices. Dark, illustrated medieval fantasy, authored palettes, material copper/paper/card frame, stronger Act I candle/occult contrast vs Act II human autumnal rural world. Do not homogenize acts or infer generation methods from appearance.

## Coverage and evidence

Artifacts of this run are supplied separately as the illustrated PDF and evidence archive (original native selected captures, sheets, manifests and SHA-256 of decoded art). Relative evidence paths below refer to that archive; the audit does not add duplicate original assets to Git.

| Population | Checked | Evidence / limitation |
|---|---:|---|
| Run cards | 46/46 I; 46/46 II | All 92 decoded using actual registered catalogs. 92 distinct RGBA hashes across acts. `sheets/cards_I_*.jpg`, `cards_II_*.jpg` |
| Act II decisions | 63/63 | catalog and native instantiated ChoiceArt textures, all 63 distinct exact hashes and 63/63 native textures equal to the corresponding catalog texture; `choices_II_*.jpg` and native manifests |
| Act I decisions | 169 displays across triad/solo Ranger routes + 3 solo Knight recruitment displays | 55 unique images in initial 169; repeats across party state, disabled choices, and semantic templates; denominator of possible conditional choices is not established; `live_choices_I_*.jpg`, `actors/screens/card__ash_rest_solo.jpg` |
| Relic art | 25/25 | decoded live catalog, all unique, inspect/receipt flows not exhaustive, `relics_*.jpg` |
| Development cards | 9/9 | decoded actual hero upgrades, all unique, `upgrades_01.jpg` |
| Reward illustrations | 6/6 | catalog, five reward fixtures before/after, including deliberately exhausted relic stock |
| Native F6 event and combat routes | 125 initial routes, 73 follow-up | 24 events/act and two I party variants in initial sweep; all 44 battle routes across both passes; Warden intro then arena; actors pass has 44 arena records, 24 II choices, four table/modal routes, one solo Knight event. These are captured authored checkpoints, not 198 distinct scenes or natural runs. |
| Battle roles / pose cels | 39 × 25 = 975 | 36 roles instantiated in captured battles plus Gart, Jack, road_firepot from active animation library. Idle 4 / walk 6 / attack 6 / hit 3 / death 6, `actors_01..20.jpg`. Static frame inventory, not animation validation. Gart first wave only in this sweep; earlier dynamic exercise separate. |
| Travel stills | 20/24 I, 24/24 II | Actual first configured choice for each captured route, one captured instant after entering travel. Four I event locations/outcomes not reached by this harness, all alternative branches, transitions, pacing and movement not exhaustively assessed. `travel_I_*.jpg`, `travel_II_*.jpg`. |
| Menu/interface | main, class select, opening comic first panel, table, squad, archive, card reader, five rewards | 1280×720 fixtures only. Earlier 6.0 verified full gateway and actual Continue. Not all archive entries, pauses, settings, controller/localization/window sizes. |

Capture scripts `capture_catalog.gd`, `capture_actors.gd`, `capture_travel.gd`, `capture_reward.gd`, `capture_extra.gd` use the real QA Hub session, with intentionally staged rosters and profile, and export both Viewport stills and decoded Texture2D separately. The initial reward/catalog renders predate the extraction fix; follow-up actors pass includes notice fix. No movement, timing, physical contact or mix rating is inferred from sheets. Previous native motion/audio evidence and limits: [2.0](../anti_slop_combat_motion/README.md), [3.0](../anti_slop_combat_impact/README.md), [4.0](../anti_slop_combat_physicality/README.md), [5.0](../anti_slop_combat_audio/README.md), [6.0](../anti_slop_demo_readiness/README.md).

## Findings and remediation queue

P0 = blocker; P1 = high visible narrative/quality impact; P2 = local or recurring quality issue; P3 = polish. No P0 observed within this scope; not proof of no blockers elsewhere.

| ID / priority / state | Actual source / scene | Visual proof and player impact | Remedy / acceptance |
|---|---|---|---|
| AS-ART-01 / P1 / fixed | `scripts/ui/card_art_catalog.gd`, `assets/pixel/ui/approved_card_art/ui_hd.bin`, `scripts/reward/reward.gd`, reward scene | `reward_before/reward_empty.png` shows treasure pile and contradictory relic copy despite only gold; `reward_after/reward_empty.png` shows empty chest and truthful gold. Legacy bottom row irregular; development fallback also clipped into neighbor. | Author exact existing regions, clip filtering, accurate copy. Keep overrides first. No art, gold amount, RNG or reward mechanics change. Test exact regions and actual exhausted-stock fixture. |
| AS-ART-02 / P2 / fixed | `scripts/ui/achievement_notice.gd`, `scenes/event/act_choice.tscn`, embedded `scenes/dev/qa_hub_act2_preview.tscn`, production shared road controller | `native/screens/road_card__act2_southern_ruts.jpg` and `native/screens/road__squad.jpg` show queued achievement banner covering cards/header; matching `actors/screens/` captures clean. QA seeded profile, not a claim about frequency in natural F5. | Pause notice on event, embedded road phase card and table modal; retain queue, then resume on safe scene. Targeted coverage. |
| AS-ART-03 / P1 / open | `scripts/event/act_choice.gd::_apply_approved_choice_art`, `scripts/ui/approved_event_choice_art.gd::get_action_texture`; `assets/pixel/event/choice/rattling_bridge_hd/part_00.txt`, `part_01.txt` | `actors/screens/card__ash_rest_solo.jpg`: invite to fire, take supplies, leave before dawn all depict damaged bridge. `native/screens/card__lost_purse.jpg` (reach deeper), `card__chained_prisoner_solo.jpg` (leave in chains), `card__wizard_tithe.jpg` (refuse), similar semantic mismatch. Decisions cease to look like actions in their world. | Use contextual approved imagery if present, otherwise art brief per action; preserve explicit gold/blood symbols when they actually describe cost. Validate Knight and other recruitment contexts visually. |
| AS-ART-04 / P1 / open | `resources/encounters/defiled_laboratory.tres` uses `arena_id="crypt"`; `assets/pixel/card_unification_v1/run/defiled_laboratory_scene_v2.webp.b64` | `native/screens/card__defiled_laboratory.jpg` vs `card__bone_patrol.jpg`, `card__crypt_guard.jpg` and catalog laboratory card. Green laboratory promise and alchemist/experiment roles, generic crypt floor/walls instead of laboratory setting. | Dedicated approved laboratory dressing/plate with meaningful vessels/shelves, preserve placement, horizon and navigation. Do not swap randomly to another arena. |
| AS-ART-05 / P2 / Grave Bell candidate review 8.4 | `resources/encounters/{bone_shepherd,graveyard_ambush,funeral_procession,grave_bell}.tres` → `graveyard` | `native/screens/card__graveyard_ambush.jpg`, `card__funeral_procession.jpg`, `card__grave_bell.jpg` share exact background. Reuse itself legitimate, but repeated encounters communicate little location progression. Act II foreground staging also shares broad dirt strips (Broken Signpost, Convoy in Ditch), with distinct plates. | Only differentiate high-value story encounters with local dressing/silhouettes; maintain readable tactical floor. Do not regenerate all arenas. 8.4 B/C QA-only, pending user choice. [Evidence](../anti_slop_art_correction/GRAVE_BELL_ARENA.md). |
| AS-ART-06 / P2 / corrected 8.2 | `assets/pixel/card_unification_v1/upgrade_v2/knight_{iron_oath,executioner,cleaver}.webp` vs `assets/pixel/units/hero_c3_d412_polish/knight.webp.b64`, `assets/pixel/ui/squad_dossier_d413/knight.webp` | `sheets/upgrades_01.jpg`, `actors_*.jpg`, `actors/screens/road__squad.jpg`: development pictures show different blue cloak/open face vs recognizable red-cloaked closed helmet in combat/portrait. Role progression is readable but character identity drifts. | Confirm character reference and selective correction to existing approved composition. 8.2 user-approved A/A/B live as exact V3 crops, V2 fallback retained. [Source comparison and regression](../anti_slop_art_correction/KNIGHT_PROMOTION.md); native new render still open. |
| AS-ART-07 / P2 / art review | `assets/pixel/card_unification_v1/run/bone_crush_d331_approved_option2.webp`, `blood_ledger_d331_approved_scribe.webp`; `assets/pixel/event/choice/approved_choice_sheet_v2/part_*.txt` (192×80 → 384×160) | `cards_I_*.jpg`, `live_choices_I_*.jpg`: local soft rendering/indistinct details relative to neighboring same-size cards; legacy small blood/choice cells are weaker than II authored choices. | Replace only with approved higher-resolution same composition if available, verify in live physical card at native size. No blanket sharpening. |
| AS-ART-08 / P3 / monitor | `assets/pixel/events/act2/choices/{act2_fisher_smokehouse/pass,act2_grain_ledger/leave,act2_river_healer/leave,act2_last_lodging/pass}.webp` (actual file refs in manifest) | `choices_II_*.jpg`: repeated departure/walking-away motif; 63 unique images, thematically reasonable, risk of predictable composition during a long journey. | Selectively emphasize specific consequence/site, retain existing palettes. Low priority; no exact duplicate or AI-origin claim. |
| AS-ART-09 / P2 / four sampled events corrected 8.3 | `scripts/ui/approved_event_choice_art.gd` and `scripts/event/act_choice.gd` | `native/screens/card__moon_seal.jpg`, `card__debtor_bones.jpg`, `card__echo_crypt.jpg`, `card__broken_crown.jpg`: cost/occult symbols repeated as action art despite explicit different verbs. Text mitigates but illustration is less narratively useful. | 8.3 uses actual Travel-source relief/objects and conditional states for these four events; keeps neutral dice and actual relic/skill icons. [Comparison, source manifest and QA](../anti_slop_art_correction/CONTEXTUAL_CHOICES.md). Other contexts and native visual review remain open. |

Do not diagnose motion from fixed pose order. In Travel, repeated trio placement and broad same-depth paths are visible in 44 stills; consistent route language, not on their own a defect. The I/II color contrast preserves distinct narrative intent. Need motion recordings for ground contact, actual exits/entrances, NPC interaction and parallax.

## Scoped inspector scoring

Inspector scale 0–4 (0 broken, 1 poor, 2 mixed, 3 good with defects, 4 strong/no material issue observed in checked scope). 100-point equivalents multiply by 25. As observed on baseline, except explicit fixed findings. Judgment, not automated QA score.

| Dimension | Weight | Rating | Points and scope |
|---|---:|---:|---|
| Style coherence | 20 | 3/4 | 15 — I/II coherent contrast; I contextual action and character mismatch |
| Graphic cleanliness | 15 | 3/4 | 11.25 — generally intentional, old small sources and legacy crop |
| Anatomy, perspective, scale | 15 | 3/4 conditional | 11.25 — static pose shapes and 44 battle staging stills only; no movement implication |
| Animation and physicality | 15 | not graded here | earlier native samples only; no complete dynamic actor/Travel matrix |
| UI / readability | 15 | 3/4 conditional | 11.25 — checked native screens, obstruction fixed; adaptive inputs/browser etc not evaluated |
| VFX / combat feedback | 10 | not graded here | prior 2–5 targeted native improvements, no full matrix |
| Individuality | 10 | 3/4 | 7.5 — unique card images, intentional motifs but repeated misplaced art |
| **Scoped** | **75 of 100 weight** | | **56.25/75 = 75/100 in inspected portions** |

Category art scores (separate descriptive slices, not additional weights): I run cards 75; II run cards 75; I choice art 50; II choice art 75; relic art 100 (static source only); development 75; characters/sprites 75 static; arenas 75 static; HUD/menus 75 at 1280×720; Travel 75 for 44 stills; individuality 75. Audio and commercial quality as a whole: insufficient evidence for a new score; retain earlier native recordings as partial evidence. Do not normalize these incomplete checks into a claim of overall game 75/100 or commercial readiness. 100 means no observed material defect within defined slice, not proven perfection.

## Regression and reproduction

Final GUT 464/464, 89 scripts, 102840 asserts, 20 warnings (full run, no claim of zero warnings); targeted visual polish 10/10 and technical 19/19. Added exact atlas region and exhausted relic fixture checks, plus notification blocker regression. No new image/audio assets, combat math, rewards or game rules changed.

Use a separate disposable profile, never a player slot. With Godot 4.7.x imported and actual display (not `--headless`), working directory project root. Each output folder is an absolute path, separate profile per script. Example:

```bash
XDG_DATA_HOME=/tmp/misdeal-art-catalog godot --path . --resolution 1280x720 \
  --script res://docs/qa/anti_slop_art_consistency/capture_catalog.gd -- /tmp/misdeal-art/catalog
```

Repeat with `capture_actors.gd`, `capture_reward.gd`, `capture_travel.gd`, `capture_extra.gd` and independent profile/output. Catalog harness original capture uses baseline; rerun current main for the fixed state. Travel harness has 20 I routes actually reached; do not treat absent routes as passed. Menu/class/intro are furnished by extra harness. GUT command as repository QA instructions. Verify F6 Ash Rest with Knight missing Ranger, reward exhausted relic pool, two Act II decisions and squad/inspect while an achievement is queued; no art replacement required to verify these.

## Next planned work

1. **P1** contextual Act I decision art: match existing approved context first; resolve recruitment and action mismatch before general polish. P1 lab arena: look for existing approved compatible dressing; seek approval for new visuals if none.
2. **P2** narrow style gap in hero development, low-resolution legacy choice sources and high-value reused encounters, preserving the approved game art.
3. **Evidence gap:** complete missing four Act I Travel routes, all outcome branches, normal-speed actor/weapon/footfall and boss contact, crowded encounter cue association, spatial audio/human listening. Add native window-size and actual F5 playtests; no new final game score until coverage supports it.
4. **Release:** rights / export inventory, actual player review and distribution gates remain separate.
