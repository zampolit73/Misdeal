# Act II · Southern Road Arenas 1.4 — stone road & convoy

The player's continuation instruction after the forest review was treated as acceptance to integrate the exact #17/18/19 plates and standard boot band. No explicit native visual test claim is made. The ordinary deck now has 12/22 individual arenas (3 native + 9 accepted); three new candidates #22/24/31 remain only in `scenes/dev/act2_arena_stone_road_pilot.tscn` (batch 4). Existing formations, heroes and enemy atlases, combat rules, reward, persistence and card art are unchanged. #24 retains real second wave (one shield first, crossbow + shield second); #31 retains 9-second intercept of authored enemy index 1.

## Scale and origin

Original OpenAI ImageGen plates, 2026-11-30, from the exact internal approved card images below, the accepted camera/style reference `assets/pixel/battle/arenas/act2_southern_road/broken_signpost.webp` (blob `b7be05430ced301dfc92a54bfadf4cf55ce7f955`), and measured native idle cells (Knight D412 polish blob `91b6d9c8a8184b2ae89218ab0f3e22dade50c43d`, human shield bearer blob `70ae7d9631c1dd6961f3ce66ab35a6fe8dbf36fb`). Scale reference only: human visible sprite height ~95–115 px, actual local Rect2(110,310,1060,132) projects to screen contact Rect2(130,442,1060,132). Design each floor to its own natural material, retain the entire boot band unobstructed, put stone ledges/blocks, wagon, ditch and props behind the band. No baked actors or text, no external art. Original PNG RGB downsample to 1280×720 (LANCZOS), WebP Q92 method 6. Commercial release audit outstanding.

### 22A · white_dust

Natural white limestone escarpment, direct ascent, shadowed lower bypass, pale chalk floor.

- Card `assets/pixel/act2_southern_road/cards/act2_white_dust.webp` blob `ba59176ed2c9cea4974636a34762e175aed4d2aa`.
- ImageGen `exec-cefb6d4d-058f-4051-be58-0a02b645221c.png` PNG SHA256 `b271ab7d0f01c7fe40dba73e8b8e996c2bc49c2a757f0e32e7b9271d63d2bea7`.
- Runtime `assets/pixel/battle/arenas/act2_southern_road/white_dust.webp` SHA256 `04c66a661df79e0b1c6c9cd9ab9b89fb415f41d017b0a588e031279e48171a8d`.

### 24B · three_stone_knocks

Tool-cut limestone quarry, compact rear hoist, stacked blocks, side lane for original second wave, level gravel/flagstone floor.

- Card `assets/pixel/act2_southern_road/cards/act2_three_stone_knocks.webp` blob `c00c98cde4084d4699c12b28b87088cdef40bdfe`.
- ImageGen `exec-5bec90b1-c41f-4dea-8204-cacf1890f586.png` PNG SHA256 `ed4d5f590d23f78c0c8972dab9398c72e5050c43b310e6fae7c0b94c6a20e4f3`.
- Runtime `assets/pixel/battle/arenas/act2_southern_road/three_stone_knocks.webp` SHA256 `6eaa1bcf5e05c98b346401d1accf13eb10ef39db7485a36185a193f657076e82`.

### 31A · convoy_in_ditch

Overturned wagon with grain sacks on the far verge, winding road to walled Free Fair city, rutted firm ground. First draft rejected for oversized wagon and sacks; new plate recomposed with smaller, more distant props.

- Card `assets/pixel/act2_southern_road/cards/act2_convoy_in_ditch.webp` blob `732a138d5effd88c8ff6497db307beca54907988`.
- ImageGen `exec-664a4535-248b-4c68-9a9c-b9af83f80fc4.png` PNG SHA256 `95ae58b256f3846c92ee5442b14b82003c790c05a0a7cbecaad893b975fe461f`.
- Runtime `assets/pixel/battle/arenas/act2_southern_road/convoy_in_ditch.webp` SHA256 `2ac257cd8ef66c9fec06b7e8cc0587c2747cafe02720f227e1bbdecd9cdbd0e8`.

## Verification

Godot 4.7.2 headless: **1176/1176 checks** across all four batches, 36 actual native Battle setups (solo/duo/trio), 12 natural trio victories; actual second waves #15 and #24 and successful original intercepts #8/#17/#31. Exact encounters/rosters, floor and deployment, visible sprite ink height and sole contact, live actor contact and return to selector/persistence checked. Candidate IDs excluded from ordinary deck. `godot --headless --path . --script res://scripts/dev/act2_arena_pilot_smoke.gd`.

Full ordinary deck: **3046/3046**, nine direct ordinary Battle plate, floor, roster and applicable objective fixtures in addition to existing seeded route. `godot --headless --path . --script res://scripts/dev/act2_southern_road_deck_smoke.gd`.

Static visual composites use exact imported plates and actual native idle sprite texture, flip, scale and screen positions. Verified distinct ground materials, human scale and clear contiguous boot strip across all three. No new native window visual approval claimed. On player acceptance migrate exact profiles; next candidates #33/35/38.

License inventory: 268 changed resources, 268 registered paths, zero errors; 8 unchanged legacy release warnings.

## Acceptance

The player approved the batch and requested continuation. The exact three plates and native floor profile are now integrated in the ordinary F6 deck (15/22 distinct arenas); deck smoke 3073/3073. [Next batch](../act2_arena_free_fair_pilot/README.md).
