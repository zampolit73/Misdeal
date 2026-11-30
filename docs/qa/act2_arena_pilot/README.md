# Act II · Southern Road Arenas 1.0 — first review

F6: `scenes/dev/act2_arena_pilot.tscn`. Select one of cards 3, 4, 8 and a solo/duo/trio; real Battle and the current planning controller. Upon result return to the selector. This only stages candidate art: the full Act II deck, three accepted native arenas, Act I, persistence, enemy stats, reward rules and card faces remain unchanged. Existing human atlases and exact source formation/target order retained. The pilot restricts feet to Rect2(110,310,1060,132) after visually inspecting the three plates; the initial placements use Battle's existing depth projection and intersected player deployment region. No baked combatants, text, or UI in the plates. Environmental motion and new enemies are future passes.

## Provenance and source contract

Generated 2026-11-30 with built-in OpenAI ImageGen, exclusively using the three approved project card images and the accepted Two Uniforms arena as a camera, depth, palette and pixel-style reference. No external reference asset supplied. Two Uniforms (`assets/pixel/battle/arenas/act2_golden_harvest/two_uniforms.webp`) remains untouched, blob `3e7b595cb94ff91990770e1e899cc6d7da78ce4d`. Card sources remain untouched. New PNGs 1672×941 → RGB LANCZOS 1280×720 WebP Q92, method 6. Runtime file hashes registered together. The art is a new camera showing the approved places, not a replacement of card faces. Commercial release rights audit remains outstanding. [Project license policy](../../LICENSE_POLICY.md).

Common prompt: original medieval rural late-autumn dark-fantasy arena for Misdeal II; exact approved place and original atmosphere; second reference only for camera, style and floor. Elevated three-quarter side view, broad continuous uncluttered dirt ground, recognizable props outside playable area, deliberate painterly pixel clusters, subdued palette, human-scale scenery, no painted people, silhouettes, creatures, lettering or UI. Foreground boundary outside the continuous floor, distant horizon. Per-scene briefs:

### 3 · Мешок под брезентом (B)

- Blue-gray dusk, tarp and exposed pale grain sack at the far right/back roadside, peripheral bramble drainage ditch, old trees and damp ruts.
- Exact approved card: `assets/pixel/act2_southern_road/cards/act2_sack_under_canvas.webp`, Git blob `376c7b15af9d772e144e795a4c3a8eb433b9e365`.
- ImageGen source: `exec-8ef02553-ad38-4536-989c-9196ba989584.png`, SHA256 `4db0ad828674d4c19fdc18a72d989ff33300781a7aa5564cc4c53721a49fddaa`.
- Runtime: `assets/pixel/battle/arenas/act2_southern_road/sack_under_canvas.webp`, SHA256 `03783370736330c39913537cfbd09a04fdca3fce35a1db5af4a2e40941aa1c55`.

### 4 · Сломанный указатель (A)

- Overcast autumn fork, exact broken plain sign and broken piece, wrecked canvas wagon at left perimeter, pale fields and distant village.
- Exact approved card: `assets/pixel/act2_southern_road/cards/act2_broken_signpost.webp`, Git blob `baeb56fc4e75374fb28a7079269d60486bc32e72`.
- ImageGen source: `exec-28d4aee0-e329-494a-8842-58dfcca3254f.png`, SHA256 `936d750fd3b72b208c9c0c27e8b17e1e53d570648cd38cf97e1007dc790fb325`.
- Runtime: `assets/pixel/battle/arenas/act2_southern_road/broken_signpost.webp`, SHA256 `dbbfe38222d7e1336a67f5492841d123d528eb8d0693ca01971e51f84beaccd3`.

### 8 · Сборщики по ночам (B)

- Dark farmyard, stone cottage left, timber barn right, farm wagon and hay, wet mud and warm subdued lantern reflections, fence at perimeter.
- Exact approved card: `assets/pixel/act2_southern_road/cards/act2_night_collectors.webp`, Git blob `b00c669186d79200fca5679a50b05c458162a1b7`.
- ImageGen source: `exec-619fbdde-2075-4550-9acc-36a732c8f88b.png`, SHA256 `95ec9e25f1f66665ebd697b58597a34b450360e16e048f07829b74f08b478189`.
- Runtime: `assets/pixel/battle/arenas/act2_southern_road/night_collectors.webp`, SHA256 `a6ecb25b1b766d99aed9ebf21239df289fbb5eee0b745746b78b75df19090af0`.


## QA

```sh
godot --headless --path . --script res://scripts/dev/act2_arena_pilot_smoke.gd
```

Godot 4.7.2: 163 checks, zero failures. Nine actual Battle setups (3 locations × 1/2/3 heroes), exact imported textures and sizes, enemy roster/formation/wave comparison against preexisting deck battle, all spawn feet and deployment zones inside floor, same 11s Night Collectors target, existing polished atlases, no Act I progression or persistent paths. Three natural trio battles completed with victories, Night Collectors objective recovered, real result button returned to selector. The images and floor/perimeter were inspected statically, NOT a native visible-window or motion acceptance. User should verify feet, scale and UI in F6 once; only then integrate into full deck. No proof of campaign balance from these fixtures.

License inventory: 256 changed resources / 256 registered paths; zero errors, eight unchanged legacy release warnings.

## Native acceptance and deck opt-in

Player accepted all three in F6. Exact original plates and floor reused via the base deck script; 2992/2992 full deck smoke, three direct entries through the ordinary deck start_battle route, spawn feet, target and 11s timer verified. Existing selector uses the same routing. No change to Act I, enemies, economy or persistence.
