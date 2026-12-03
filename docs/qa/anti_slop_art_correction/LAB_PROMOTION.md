# Art Correction 8.1 — approved laboratory and Knight A/B options

2026-12-03 · parent `45644e82c0e1e3d795a863d823605936694aecac` · DARK FORGE Game Artist, Developer, QA and Anti-Slop source review; not independent QA.

## Scope

The user accepted the prior laboratory B ("все ок продолжай"). This is the visual selection of the previously staged asset, not a new native capture or distribution approval. The exact existing 1280×720 WebP is now the production texture only when the crypt arena and `defiled_laboratory` encounter are both selected. No bytes in the painting, EncounterData, battle formations, actor atlas, stage, floor geometry, hazard VFX, simulation, economy, audio or saves change. Shared cache uses the explicit texture path. If the override cannot decode, retain original crypt A. B is static, as in its original approved QA display; the crypt mask cannot be reused on different architecture. A and all other crypts retain the old profile. The original F6 comparison now invokes the production texture selection in both directions, preserving battle pause/finish and RunState, and restarts on B.

Historical 8.1 candidate checkpoint (A/A/B subsequently selected and live in [8.2](KNIGHT_PROMOTION.md)). AS-ART-06: six rendered Knight alternatives use D412/D413's established red armored identity, in the existing neutral setting. [Source board and receipt](../../../assets/source_archive/hero_development_identity_v3/README.md). Recommend A/A/B. D168: await choice, do not replace live cards. No export or runtime change for development art. The source directory is excluded from Godot imports via .gdignore.

## Results (Godot 4.7.2)

- Full GUT before final QA-only pause/end guard: **469/469**, 90 scripts, 102988 assertions, 19 warnings, exit 0. Initial targeted run identified three stale expectations for the lab's crypt living profile; corrected fixture to expect intentionally static B while preserving the real fixed-step simulation comparisons across all 25 encounter resources. Actual encounter-local texture bytes, absent B material, other crypts and A/B state are checked. After the final QA-only pause/end guard, targeted Art Correction regression **5/5, 152 assertions**, exit 0, including setup and G-toggle preservation of paused/finished flags.
- Full QA Hub routes before final QA-only pause/end guard: **1444/1444**, exit 0; 46 Act I live cards, 29 I Travel routes, 46 II offers/cards, 22 II layouts, 63 II films, eight direct screens. New checks confirm normal lab exact decoded B pixels and absence of QA comparison node, with G key A/B and identical campaign snapshot in dedicated route. Two ObjectDB teardown instances warned at exit; no new failure.
- Provenance inventory: **726/726** changed resources registered, 8 legacy-review warnings, 0 errors.
- Native visual capture: **NOT RUN**. The environment could not establish a usable local display in 8.0; these headless checks and source review do not validate the actual new rendered frame, acid contrast at full motion, or human quality. User approval recorded separately.
- No new playtest score, audio or balance claim. Release rights remain open.

## Reproduce

```sh
godot --headless --path . -s addons/gut/gut_cmdln.gd -gdir=res://tests/unit -gexit
godot --headless --path . -s scripts/dev/qa_hub_routes_smoke.gd
python scripts/dev/check_licenses.py --inventory
```

Native F6: normal «ОСКВЕРНЁННАЯ ЛАБОРАТОРИЯ» should show B. Search `art8` for the dedicated A/B QA scene; G switches, F9 repeats. Check duo/trio near acid warnings and unchanged floor contact at 1×. Verify original crypts remain original. Next: select Knight A/B panels; exact selected exports (versioned override with rollback), all three card surfaces at scale and targeted regression. Continue remaining AS-ART-07/05/09 and human F5 / dynamic Travel review separately.
