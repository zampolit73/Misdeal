# Act II · Southern Road Arenas 1.3 — Red Sails forest district

**Integrated:** the player requested continuation after the review. Exact profiles now in the ordinary deck. [Next batch and integration QA](../act2_arena_stone_road_pilot/README.md). Historical candidate evidence below.

Player accepted the exact mill scale-v2 backgrounds 12/13/15 on 2026-11-30. They now route through the ordinary deck Battle, with the same approved floor, placement and assets. The six prior and native arenas remain unchanged. Total accepted/native: 9/22. New forest #17/18/19 are only in the isolated F6 scene `scenes/dev/act2_arena_red_sails_pilot.tscn` (review_batch=3). No new enemy art, rules, rewards, or save routes. #17 retains its original 8-second intercept; #18 trap is only background storytelling, not a new hazard.

## Scale and origin

New original OpenAI ImageGen plates dated 2026-11-30, using the exact registered source cards below, accepted camera/style reference `assets/pixel/battle/arenas/act2_southern_road/sack_under_canvas.webp` (blob `8c921b28ad9a43c87250e89e001d0ff7e9c72358`), and a scale diagram from original native idle cells (`hero_c3_d412_polish/knight.webp.b64` blob `91b6d9c8a8184b2ae89218ab0f3e22dade50c43d`, `act2_golden_harvest/royal_deserter_shield.webp.b64` blob `70ae7d9631c1dd6961f3ce66ab35a6fe8dbf36fb`). Actor heights ~100–112 pixels; no actors in the plates. Prompt: landscape 16:9, card-specific landmark, modest human-scale props set behind the open dry ground, no obstacles in x130–1190/y442–574 visible contact band, restrained painterly pixel clusters, no baked people/UI/text or external reference. Source PNG 1672×941 → RGB 1280×720 LANCZOS, WebP Q92 method 6. Commercial-release audit remains outstanding.


### 17B · watchtower_whistle
Small wooden lookout with lantern, modest stair/rail, distant hut and cold rainy hill road.

- Card `assets/pixel/act2_southern_road/cards/act2_watchtower_whistle.webp` blob `e90440ce942260d456f51c95fb847b6530c2645e`.
- ImageGen `exec-a220eed6-07ae-4254-8b60-e033f2e8cbdd.png` PNG SHA256 `d7dd63bb0b0f517feb7c1eba18dc470d704d810c3a1b97cedf6d9e47bae7f075`.
- Runtime `assets/pixel/battle/arenas/act2_southern_road/watchtower_whistle.webp` SHA256 `94d532db572206e73d5cd6b4959ef9a68e9f8edc077ec889ae8339aa7ef96359`.

### 18A · snare_on_trail
Rocky ravine, rooted tree, slack rope and small iron jaw trap only behind the battle strip.

- Card `assets/pixel/act2_southern_road/cards/act2_snare_on_trail.webp` blob `3ed67415a3cd023709262d01f9531100500d4f3b`.
- ImageGen `exec-f0fce598-e195-43d8-bf6c-9107c69bb44c.png` PNG SHA256 `d8f10009119dc80cc766006ca5599e740d54cc3353f120009eb3a0c082f53848`.
- Runtime `assets/pixel/battle/arenas/act2_southern_road/snare_on_trail.webp` SHA256 `458feee6e83a636f8644df6baf810cb0e92678068669d2dbf457bbea8408eaab`.

### 19B · pine_marks
Marked pine trunks, receding misty winding track, and separate ranged approach implied by the forest setting.

- Card `assets/pixel/act2_southern_road/cards/act2_pine_marks.webp` blob `2a26147cfa421fed5abe827d4b9e00993662e269`.
- ImageGen `exec-be856add-bc4a-476b-bf32-930bc1a461f8.png` PNG SHA256 `701e1c3e26d4659e91dcad49ed2668b78f7af04585b2dcc0b61821ce0491aa25`.
- Runtime `assets/pixel/battle/arenas/act2_southern_road/pine_marks.webp` SHA256 `977e83f892c7bb2f4b3eb05f1d60f9cc1249f94842c5cf41f3e58480dcc71b1f`.

## Verification

Godot 4.7.2: **888/888** across all 3 batches, 27 actual native Battle setups, 9 natural trio victories, the real second wave #15 and #17 intercept success. Exact original encounter data, actor scale and screen sole contact, deployment and live contact inside the dry painted floor, original timer/target, result return and persistence checked. Candidate IDs stay out of the ordinary deck. `godot --headless --path . --script res://scripts/dev/act2_arena_pilot_smoke.gd`.

Full deck: **3018/3018**, including six direct normal Battle start fixtures, exact accepted plate/floor and original roster (including #15 first wave), complete seeded route. `godot --headless --path . --script res://scripts/dev/act2_southern_road_deck_smoke.gd`.

Static visual QA composites used the actual Godot idle textures, flips, scale and canvas positions. All three ground bands are unobstructed; rear lookout, fence, rocks, trap and trees are outside contact band and HUD. Native visible-window review by player remains open. Upon acceptance migrate only the exact forest profiles to APPROVED_ARENAS, then #22/24/31.

License inventory: 265 changed resources, 265 registered paths, 0 errors; 8 unchanged legacy release warnings.
