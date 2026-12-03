# Anti-Slop — Art Correction 8.0

2026-12-03 · baseline main `9ecdc104478560844029494a467e056142f325b2` · targeted regression of [Art 7.0](../anti_slop_art_consistency/README.md). Game Artist + Developer + QA + Anti-Slop Inspector; self-review, not independent/user acceptance.

> Historical 8.0 checkpoint. B was subsequently accepted and promoted in [Art Correction 8.1](LAB_PROMOTION.md); the ordinary lab now uses B and F6 still compares A/B. The results below describe the original 8.0 QA-only revision.

## Remediation

| Finding | Change | Status |
| --- | --- | --- |
| AS-ART-03 / Ash Rest recruitment | Three existing D342 scene details: lit camp, bedroll/equipment, horizon. Same event world rather than a collapsing bridge. | Implemented in live Act I; final distinct authored action art remains a potential improvement. |
| AS-ART-03 / Lost Purse greedy | D343 graded run-card crop of coins beneath corpse hand, rather than a bag on a bridge. | Implemented. |
| AS-ART-03 / Chained Prisoner abandonment | D345 prisoner behind bars, not a figure crossing the bridge. | Implemented. |
| AS-ART-03 / Wizard Tithe refusal | Existing Batch 02 refusal outcome, cropped to the overturned empty chalice and contract. | Implemented. |
| AS-ART-04 / Defiled Laboratory | Empty original project-origin candidate B: back-wall alchemy bench, vessels, copper tubes, quiet green accent and unobstructed stone ground. Reversible A/B in the real F6 battle, G toggles. | **QA candidate only; production retains crypt A.** Requires native rendered check and visual approval before promotion. |

[Before/after source contact sheet](choice_source_compare.jpg) compares the six original bridge cells with their corrected source windows; inspected at 384×160. Lost Purse sheet uses raw D343 source before the existing runtime grade; the actual engine texture retains that grade. Not native screenshots.

Six formerly misplaced bridge textures now use contextual sources. The bridge artwork is only accessible through its explicitly scoped getter, not the generic action vocabulary. The other bridge branch, original catalog textures, cost symbols, save state, rewards, event logic, actors and battle rules are unchanged. Exact source crop coordinates are in `ApprovedEventChoiceArt.CONTEXT_REGIONS`; AtlasTexture clips filtering to the intended region. Missing/unexpected source falls back to same-event context, not another event. The Ash Rest crops are a minimal contextual correction, not three newly authored action scenes; supply detail is small (216×90 original sample); text still conveys recruitment/loot/leave.

The actual lab encounter still has `arena_id = "crypt"`, same two formations, unit scale, navigation, hazard material, damage/telegraphs and sound. Candidate B is attached only by QA Hub post-launch `art8:lab_arena`, not a production resource or global arena mapping. It disables crypt's old animated mask on B because the architecture has changed; G restores original texture and living setting. Source prompt and unmodified generation: [receipt](../../../assets/source_archive/art_correction_8/README.md). Original A is untouched. Candidate has no painted actors, UI, tactical markers or acid pools; its art differs from crypt while retaining the floor/horizon line. This is visual source review, not evidence of painted floor contact under real motion.

## Checks

- Godot 4.7.2 import/parse: completed, no GDScript parse errors in import log.
- Targeted initial event regressions: 21/21, 3350 assertions (includes 4 new tests; before lab addition).
- Full final GUT (includes the five new tests): **469/469, 90 scripts, 102976 assertions**, exit 0. Act I QA route smoke **360/360**, including real hub post-launch and two G key toggles, state snapshot equality, 46 live cards and 29 Travel routes. The first full route run found a smoke count defect (candidate counted as 47th live card); the final smoke counts it separately and checks A/B. **Final full corrected route smoke 1442/1442**, 46 II offers, 46 II active cards, 22 II layouts, 63 II film outcomes, 8 direct screens; exit 0 with two existing-style ObjectDB teardown warnings. Catalog smoke: 429 F6 routes, all categories, paths and controls valid.
- `python scripts/dev/check_licenses.py --inventory`: PASS, 724 changed resources / 724 registered paths, 8 legacy-review warnings, 0 errors after fetching full baseline history. Candidate has generation/source/input/output evidence and exact registry SHA-256; commercial rights/export gate remains open.
- Native render: **NOT RUN** in this session. Xorg could not establish local listening sockets in the execution environment; headless scene checks and decoded/source crop inspection are not a framebuffer evaluation. New candidate not user-approved. No new total visual quality or commercial-readiness score.

## Manual verification / next action

1. F6 `scenes/dev/qa_hub.tscn`, Act I → «События» → «Пепельный привал» with only Knight or Mage and recruitment enabled; compare all three actions, read via F/right-click, verify no accidental selection. Then Lost Purse, Chained Prisoner (without Knight), Wizard Tithe. Inspect Rattling Bridge with and without Ranger to confirm original art.
2. Search `art8` or «ОСКВЕРНЁННАЯ ЛАБОРАТОРИЯ · ART 8.0 (QA)» → B. G toggles A/B with same encounter; F9 repeats. Use duo and trio; play both original formations, ensure geometry, unit scale, toxic warnings and skill effects are readable. Compare against ordinary «ОСКВЕРНЁННАЯ ЛАБОРАТОРИЯ» (production A). Only after visual review choose whether to promote B and trace a dedicated living mask.
3. Remaining queue: AS-ART-05 story-specific arena dressing, AS-ART-06 Knight development identity, AS-ART-07 legacy small sources, AS-ART-09 contextual action review. Human F5 and missing four Act I Travel routes + motion/audio review remain separate. Keep all previously approved assets and gameplay.

Targeted reproduction:
```sh
godot --headless --path . -s res://addons/gut/gut_cmdln.gd -gconfig= -gtest=res://tests/unit/test_art_correction_8.gd -gexit
godot --headless --path . --fixed-fps 120 --script res://scripts/dev/qa_hub_routes_smoke.gd -- --act1-only
```
