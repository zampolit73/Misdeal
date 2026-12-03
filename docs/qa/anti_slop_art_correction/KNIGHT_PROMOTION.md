# Art Correction 8.2 — canonical Knight development art

2026-12-03 · parent `c67f1fefba931e72d23b5a6793b5119d89f8f924` · DARK FORGE Artist / Developer / QA / Anti-Slop Inspector (self-review).

User accepted recommended A/A/B ("давай") from the actual 8.1 six-panel comparison. [Exact source board, coordinates and output hashes](../../../assets/source_archive/hero_development_identity_v3/README.md).

## Visual and technical results

[Before/after source comparison](knight_v3_compare.jpg), 304×194 windows (scaled source, not engine screenshots). AS-ART-06: old blue open-faced Knight differs from live D412 sprites and D413 dossier. The selected A shield contact, A overhead strike and B wider two-foe sweep are distinguishable and retain dark metal, red cape, visor and shield. The background is neutral atmospheric rather than identifiable to one chapter. Only non-warping source fit excluding dividers and lossless encoding; image dimensions and exact decoded RGB verified. Original board and V2 files unchanged. Source art still partially crops foes at the edges by composition; no new full-game visual rating.

`CardUnificationV1.UPGRADES_V3` precedes V2, limited to three Knight IDs. Exactly-selected image data reaches the shared catalog, major and bonus development panels, shop and Well fallback. The normal camp training action has its own approved generic illustration and text; it is not a skill-specific art consumer. No change to other six skill pictures, upgrade resources, selection mechanics, prices, limits, animation, class portraits, codex/dossier or saves. V2 fallback tested by simulating a failed V3 cache result, without deleting originals. All three Godot import sidecars generated using 4.7.2.

## Verification

- Godot 4.7.2 editor import: 3 new WebPs imported, no parse errors found.
- Targeted GUT `test_unified_card_system_v1.gd`: **16/16**, 433 assertions; 3 new tests, all nine unique exact catalog textures; V3 SHA-256 / V2 fallback, both reward modes (all three real cards), actual Gravedigger/Whispering Well fallback offers through all three Knight progression IDs. Presentation does not grant upgrades. Existing physical card geometry and input tests pass.
- Full GUT: **472/472** in 90 scripts, 103045 assertions, 19 warnings, exit 0. Full QA Hub route smoke **1444/1444**, including 46 Act I cards, 29 Travel routes, 46 Act II offers/cards, 22 battle layouts, 63 film outcomes and eight direct screens; two ObjectDB teardown warnings, exit 0.
- License inventory: **730/730** registered changed resources, 8 pre-existing legacy review warnings, 0 errors. Release gate remains open.
- Native render not run locally; Xorg environment lacked listening sockets in prior session. Image source inspection and headless checks are not framebuffer validation. User's art selection is recorded, not a native campaign acceptance.
- AS-ART-07 source triage: current tree and exact-name full Git history do not contain D331 original `d330_bone_crush_option2.webp` / `d329_blood_ledger_scribe.webp` named in the registry; only thumbnail-derived runtime illustrations. Retain final approved compositions. Compact legacy choice sheet remains separate; use exact approved higher-resolution sources only or seek D168 selection for replacement. AS-ART-05/09 and native motion remain open. AS-ART-09 first compare context against Batch 02 `debtor_bones/outcomes/break/final.png` (shattered dice), `broken_crown/outcomes/break/final.png` (crown fragments; use selected small-prop lineage where appropriate), Batch 03 `scene_09_moon_seal/outcomes/{keep,sell,burn}.png` and `scene_10_echo_crypt/outcomes/*` (kept/plain conditional branches). Do not preview random-success gold as guaranteed; preserve actual relic and specific offered-upgrade icons. Nine Batch 02 outcome stills were inspected as source thumbnails; no new mapping or native judgment yet.

## Reproduction

```sh
godot --headless --editor --path . --import
godot --headless --path . -s addons/gut/gut_cmdln.gd -gconfig= -gtest=res://tests/unit/test_unified_card_system_v1.gd -gexit
godot --headless --path . -s addons/gut/gut_cmdln.gd -gdir=res://tests/unit -gexit
godot --headless --path . -s scripts/dev/qa_hub_routes_smoke.gd
python scripts/dev/check_licenses.py --inventory
```

F6 QA Hub → interface «Награда — настоящее развитие героя» with solo Knight, no pre-applied upgrades. All three skill images should show closed helmet and red cloak; use F/right-click to verify text. Act I Gravedigger Shop: actual next Knight skill. Well: when Mage cannot join and Knight is least developed, the gift shows the real Knight skill. Test chapter I and continuation II cards at normal window size; unchanged game logic. No new native capture in this local environment.
