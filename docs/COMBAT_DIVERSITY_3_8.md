# Combat Diversity 3.8 — Cursed Armory original role concept families

2026-12-07 · exact base `f89a77495d8c2030f8915bf92b1bd5cacba74019` · status **original concepts only / D168 selection open**.

**Later owner selection (3.9, 2026-12-07):** exact visual family B selected for all three roles; A/C retained. This historical concept review predates that choice. [3.9 candidate and animation gate](COMBAT_DIVERSITY_3_9.md).

## Current problem and untouched baseline

Cursed Armory has three mechanically existing roles using old visual-role stand-ins: hollow plate (`crypt_guard`), armorer (`bone_bailiff`), watchman (`bone_thrall`). F6 routes `diversity12` A/B and `diversity28` C remain unchanged. The Armory 2.7 matched audit (CI 47765947320, 1,395/1,395, 108 natural fights/36 triples) established the sector variant, not meaningful natural counterplay: all 36 cases per variant won. B's fixed 110-degree sector and C's 70-degree sector, 110 trigger / 138 radius, 1.1 s warning, 2.1x damage, 1.6 s recovery and 1.25x vulnerability remain exactly as authored. No stat, floor, animation, role cache, roster or combat change in this revision.

## Three authored families

[Exact concept master](../assets/source_archive/combat_diversity_armory_roles/abc_concepts.webp) · [source receipt and prompt](../assets/source_archive/combat_diversity_armory_roles/README.md).

| Family | Hollow plate (top) | Armorer (middle) | Watchman (bottom) |
|---|---|---|---|
| A | Heavy empty dark armor / long sword | Two-handed heavy hammer, apron | Mail and short sword |
| B — recommended, not selected | Riveted hollow dark plate / crescent poleaxe | Black leather apron, one hammer, free hand | Kettle helmet, shorter curved sword |
| C | Antique ornate empty armor / hooked weapon | Head wrap, hammer, apron | Short axe, light protection |

Artist reviewed the same sheet at a nearest-neighbor reduced sprite-scale contact composition. The three B roles retain recognizable silhouette and equipment distinctions; A plate reads more like the existing crypt guard, C hooked blade may be less readable at 1x. B is a *candidate*, not owner approval. Hollow silhouette must stay truly empty, not reveal a skeleton or eyes, and broad poleaxe head/shaft must remain intact throughout animation and avoid clipping. No scale-preview composition described as native gameplay.

## Next gate

Follow D168 and D238: continue B in an isolated candidate lane (unless owner selects another exact family). Author all 25 distinct full-body poses per role (idle 4/walk 6/attack 6/hit 3/death 6); no proxy body motion or fake sliced frames. Keep full weapon, hand grip, silhouette, fixed scale/pivot/grounding, matched facing and real combat contact. Review native 1x / 3x gallery then actual matched mechanical battles and sector contact/warning/recovery with native footage. Long polearm may require explicit per-role atlas/cell packing rather than cropping to a legacy cell. No changes to existing role definitions, movement/radius/reach/damage to accommodate artwork. Owner art/mechanical/arena promotion remains open. Preserve F5, 12+XIII, saves/rewards, approved Battery/Orchard B, Kennels alternatives and strict 14.4 rights lane.

## Previous UI/native evidence

- Exact prior 3.7 SHA native pointer [CI 47781193438](https://github.com/zampolit73/Misdeal/actions/runs/47781193438) SUCCESS: `QA_BATTLE_INPUT_RESULT checks=388 failures=0 native=true` on Godot 4.7.2 Mesa llvmpipe. Independent pointer artifact 16042701552 (27,193,100 bytes, SHA-256 `b76c0856b5e66ddd3b7b7f0a2ccc7d98b8fe95f70fae376bf4fb3c87c86ef75f`), CRC, 19 PNG hashes and all 1280×720 decodes verified. Observed native B overview with restored Start button, C actual picker with independent name/HP blocks; no owner acceptance implied.
- Exact 3.7 Court native contract 47781192790, fixed QA hub 47781192749 and DS3 UI 47781192757 SUCCESS; mechanics, paired battle, continuous motion and broad smoke were still running/queued at review.
- Prior 3.6 motion run 47779785470 now lists all six native clips and the headless artifact; three clips independently verified in 3.7 (b0-solo, b1-trio, c1-solo). Remaining b1-ranger, c0-trio, c1-ranger still require independent file/normal-speed review. Kennels B/C arena/art/mechanics remain unselected.
- This revision adds source-only material and docs. No new Godot runtime or input modifications. Local license validator with exact HEAD substituted only for changed-path scope (immutable registry baseline absent in shallow checkout): 3 changed resources, 806 registered paths, 8 pre-existing legacy warnings, 0 errors. Full-history license CI remains required; registry baseline unchanged, strict release audit not resolved.
