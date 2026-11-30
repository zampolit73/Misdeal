# Act II · Southern Road Arenas 1.6 — City gates

The player requested continuation after #33/35/38; interpreted as consent to integrate their exact backgrounds and accepted floor geometry, not independent evidence of a native window pass. The ordinary F6 deck now has 18/22 individual arenas (3 native + 15 accepted). Candidates #39/43/44 are isolated in `scenes/dev/act2_arena_city_pilot.tscn` (batch 6). All approved card art, balance, encounter roster, waves, objectives, alternate formations, actor scale, persistence and campaign remain unchanged. Only XIII remains after this batch's acceptance.

## Scale and origin

Original OpenAI ImageGen plates, 2026-11-30, using exact internal approved card art below, the previously accepted human scale/boot band and camera/style plate `assets/pixel/battle/arenas/act2_southern_road/guard_change.webp` (blob `799606b3fc1230aa99331691549e205e374eb8d6`), with actual Knight idle cell from `assets/pixel/units/hero_c3_d412_polish/knight_packed.png` (blob `03da618f4f887993ddc433763423209ee7324dae`) and shield bearer from `assets/pixel/units/act2_golden_harvest/royal_deserter_shield.webp.b64` (blob `70ae7d9631c1dd6961f3ce66ab35a6fe8dbf36fb`). Scale diagram only: human sprites approximately 98–112 px, service door at fighter depth ~124 px, sacks ~30 px; rear assets at appropriate scale. Native local Rect2(110,310,1060,132) projects to screen contact Rect2(130,442,1060,132). Keep prop bases and stairs out of clear boot band, only traversable road and stone. No baked actors, UI or text; no external artwork. Source 1672×941 PNG RGB, downsampled to 1280×720 (LANCZOS), WebP Q92 method 6. Commercial release audit outstanding.

### 39A · signal_horn

Roadside signal outpost, raised portcullis on left, timber lookout and railing, open road apron, city beyond. Existing 8-second intercept changes reserve from two enemies to one.

- Card `assets/pixel/act2_southern_road/cards/act2_signal_horn.webp` blob `13b3eb8bf1ee4523e750285b21037b714b8ec422`.
- ImageGen `exec-06609f1b-b0da-4012-a94b-d2bda320ff42.png` PNG SHA256 `e26c3c09b3dec2bc1beaef6cf5cb158be805afb9330bcdc4b9968e35158c1382`.
- Runtime `assets/pixel/battle/arenas/act2_southern_road/signal_horn.webp` SHA256 `ea3e5cf570700f856560e912d3f7a102f94071b7ac536f85e83fa1674273c880`.

### 43A · false_pass

Stone inspection courtyard, dark arch on right with warm lantern, guard table, small service door and crates, no guards painted into the floor.

- Card `assets/pixel/act2_southern_road/cards/act2_false_pass.webp` blob `752dc16510f62c4c733884f06b1a8a62f47bb425`.
- ImageGen `exec-fc9644d6-351b-4762-9130-b85b72e65337.png` PNG SHA256 `081c0a104a2b1995aeea342a13bc5fda284b188f3e26b620c43b5564bc3efe13`.
- Runtime `assets/pixel/battle/arenas/act2_southern_road/false_pass.webp` SHA256 `4d399ad5b4087b62840c0a1b840a8cb5bc9fe7548ad2c327237c55cdf9539187`.

### 44B · two_captains_yard

Broad wet cobbled market court, city walls, modest red fabric awnings, merchants removed; original two shield bearers followed by two crossbowmen.

- Card `assets/pixel/act2_southern_road/cards/act2_two_captains_yard.webp` blob `f42c80293d7da64bb95e4380cf04dca2d6b1307d`.
- ImageGen `exec-0753b8cd-8087-45d2-955d-9f12ee714b09.png` PNG SHA256 `f70c1f3534cea05953fa62bab8ef4c3dee0932087d9127aadc33e60b63e7dc33`.
- Runtime `assets/pixel/battle/arenas/act2_southern_road/two_captains_yard.webp` SHA256 `3ef0f639538f7c4d3336af51d169eedbff7e8204aa7b64d1506a418e921286e4`.

## Verification

Godot 4.7.2 headless import succeeded. **1987/1987 checks**, six review batches; 58 actual Battle setups (18 plates × solo/duo/trio, three alternate guard setups, an extra signal timeout trio); 20 trio battles completed with victory. Nineteen are unmodified natural fights; in the extra signal test only the objective clock was advanced beyond 8 s once combat was live. The actual fight and waves resolved normally: natural #39 intercept = true, reserve count = 1; controlled expired-clock #39 = false, reserve count = 2. #44 real intermission and two crossbowmen arrived. Original wave paths and actual live arrival counts, objective actor/duration, formations, scale and sole alignment, floor and live foot contacts, F6 isolation, return to selector and empty persistence paths checked. `godot --headless --path . --script res://scripts/dev/act2_arena_pilot_smoke.gd`.

Ordinary F6 deck: **3099/3099**, fifteen direct ordinary Battle plate/floor/roster fixtures in addition to seeded run. `godot --headless --path . --script res://scripts/dev/act2_southern_road_deck_smoke.gd`.

Static visual composites of exact runtime plates with actual native idle textures, flip, transforms and screen boot band reviewed: human-sized props, unobstructed walking surface. No native window/display screenshot available; user F6 visual review is outstanding. On acceptance integrate exact three profiles, leaving XIII as separate arena and boss art review.

License inventory: 274 changed resources / 274 registered paths, zero errors, eight pre-existing release warnings.

## Integration

The player requested continuation. The three exact plates and native floor profiles are now in the ordinary F6 deck (all 21 ordinary individual arenas, 21/22 including XIII); deck smoke 3127/3127. No separate native window proof supplied. [Final XIII pilot](../act2_arena_gart_pilot/README.md).
