# Act II · Southern Road Arenas 1.5 — Free Fair

The player approved #22/24/31 and requested continuation. Their exact plates and accepted floor profiles are now integrated in the ordinary F6 deck; 15/22 distinct arenas (3 native + 12 accepted). Candidates #33/35/38 remain isolated in `scenes/dev/act2_arena_free_fair_pilot.tscn` (batch 5). All card art, roster, stats, rewards, objectives, formations, player/enemy atlases, and persistence are unchanged. For #38 select ОСНОВНОЙ or БОКОВОЙ to review either authored formation; #35 retains a real intermission and second wave.

## Scale and origin

Original OpenAI ImageGen plates, 2026-11-30, based exclusively on the exact internal approved cards, the accepted camera/style plate `assets/pixel/battle/arenas/act2_southern_road/convoy_in_ditch.webp` (blob `c0705a3f19ca029d51c751d7cc927bc0ba3411cc`), and measured native idle cells (Knight D412 polish blob `91b6d9c8a8184b2ae89218ab0f3e22dade50c43d`, human shield bearer blob `70ae7d9631c1dd6961f3ce66ab35a6fe8dbf36fb`). Scale reference only: visible human sprites ~95–115 px; a person-sized door at fighter depth ~124 px, sacks ~30 px. Remote props smaller. The common local Rect2(110,310,1060,132) projects to screen boot Rect2(130,442,1060,132). Keep all furniture, walls and fire behind the clear band. No baked characters, labels, UI, or external artwork. Source 1672×941 PNG RGB, converted to 1280×720 (LANCZOS), WebP quality 92 method 6. Commercial release audit outstanding.

### 33B · sealed_granary

Sealed stone-and-timber granary, raised hayloft, barred doors, sacks and rear fence, hard-packed gravel and cobble yard.

- Card `assets/pixel/act2_southern_road/cards/act2_sealed_granary.webp` blob `fcf9fec4f308db413b45b32bebbb3597fb1bc068`.
- ImageGen `exec-158e5c01-c932-41a5-acf8-d264b010fae0.png` PNG SHA256 `0df69c7bce515ab75e18a604708f76ec07194685cca17d90945c95a36e91a381`.
- Runtime `assets/pixel/battle/arenas/act2_southern_road/sealed_granary.webp` SHA256 `44aaab319dcf4db8e96eb377082f38da9cbc4a63b6c373b8087c98c16746d34e`.

### 35A · burning_hay

Smouldering hay beside timber shed, low fence and open gate, damp rutted ground. Smoke and fire are backdrop only, not a new hazard; original second-wave crossbow.

- Card `assets/pixel/act2_southern_road/cards/act2_burning_hay.webp` blob `5112312d7adde1ba90bb9a45caba6b280fb5516e`.
- ImageGen `exec-42aeb288-f3d6-4c5c-8dc7-da9fae6e9b8f.png` PNG SHA256 `8b5102fe382b6d195286bb2e4e33c0cdf20aac41dafaa6b468293fd6c907617c`.
- Runtime `assets/pixel/battle/arenas/act2_southern_road/burning_hay.webp` SHA256 `b30e36ad4fa92afb3f5853a52b247ea7ef67e002882dae8fcb20f5ade047e7cd`.

### 38B · guard_change

Timber-roofed stone gatehouse, old red banner, human-sized service door, low stone enclosure and rear side approach. Both existing enemy formations available in F6.

- Card `assets/pixel/act2_southern_road/cards/act2_guard_change.webp` blob `8f540a649ee92cb5ba555c903ecaa1dd6b79438e`.
- ImageGen `exec-1badff6a-87dd-4765-afed-904a93ab4f10.png` PNG SHA256 `a829fa31864de7243254c8cfc577b3b69fe6df6ab4de04721eb47aaf1bac9861`.
- Runtime `assets/pixel/battle/arenas/act2_southern_road/guard_change.webp` SHA256 `c044a29aea5af3fd2acbf0da1924d5a777268cb9b472f3218e3d0c80c94c3dac`.

## Verification

Godot 4.7.2 headless import succeeded. **1626/1626 checks**, all five review batches, 48 actual Battle setups (solo/duo/trio for 15 plates plus second formation for #38), 16 natural trio victories. Verified exact texture, roster and native sprite scale, sole position and live foot contacts throughout combat, original waves (#15, #24, #35), original objectives (#8, #17, #31), both authored guard variants and native projected spawn positions, return to selector, candidate isolation and empty persistence paths. `godot --headless --path . --script res://scripts/dev/act2_arena_pilot_smoke.gd`.

Ordinary F6 deck: **3073/3073**, twelve direct ordinary Battle plate/floor/roster fixtures in addition to seeded route. `godot --headless --path . --script res://scripts/dev/act2_southern_road_deck_smoke.gd`.

Static composites of exact plates with imported actual idle sprite textures, flip, transform and visible boot band reviewed. Door, fence, sacks, barrels and hay appear at human scale, floor continuous; no window/display available for native screenshot. Player F6 visual review outstanding; on acceptance use exact candidate profiles in the normal deck. Next #39/43/44 then XIII separately.

License inventory: 271 changed resources and 271 registered paths, zero errors, eight unchanged legacy release warnings.

## Integration

The player requested continuation after this batch. The exact three plates and native floor are now in the ordinary F6 deck (18/22 distinct arenas); deck smoke 3099/3099. No separate native screenshot evidence was supplied. [Next batch](../act2_arena_city_pilot/README.md).
