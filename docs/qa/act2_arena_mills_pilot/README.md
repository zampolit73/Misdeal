# Act II · Southern Road Arenas 1.1 — mill district

**Historical first version** — native player review requested human-scale correction. The active isolated F6 now uses the [scale revision 1.2](scale_v2.md); the following retains 1.1 provenance and historical QA, not current profiles.

F6: `scenes/dev/act2_arena_mills_pilot.tscn` (shared pilot selector, batch 2). Cards #12, #13, #15 remain candidate profiles only in the derived pilot Battle; the normal deck includes only the already-native-approved #3/4/8, in addition to native #2/29/30. Current hero and enemy atlases, formations, counts, wave order, HP, rewards, objectives and approved card art preserved. #15 retains two actual waves, not two fake units in an illustration. The background route and water are scenery; all feet use one intact strip on near platform/ground. No new navigation or water mechanics.

## Provenance

Built-in OpenAI ImageGen on 2026-11-30, from only exact accepted project cards and registered camera/scale references. Camera references unchanged: Two Uniforms `assets/pixel/battle/arenas/act2_golden_harvest/two_uniforms.webp` blob `3e7b595cb94ff91990770e1e899cc6d7da78ce4d` (#13), Red Sails `assets/pixel/act2_red_sails/crossing.webp` blob `ccc8e0921f0f6bbf1fc7c8b0c482dd2874dead03` (#12/15). No external asset, no repaint of accepted card. Generated RGB sources 1672×941 → LANCZOS 1280×720 WebP Q92 method 6. Project-origin record only; commercial release audit remains outstanding.

Common generation prompt: new original 16:9 Misdeal II battlefield, exact approved card location as source, second reference only for combat camera/scale, broad continuous dry usable floor, controlled foreground clutter, human-scale objects, muted autumn dark fantasy painterly pixel clusters, no people, text, signs, UI or water/obstacles in walkable area. Per-location brief and exact source:

### 12 · Мельничный рукав (B)

- Brief: Keep old sluice and fall at left, millrace, plank bridge behind and waterwheel at right; open dry gravel bank in front; damp dusk.
- Source card `assets/pixel/act2_southern_road/cards/act2_mill_channel.webp`, blob `65f98543fd728e11cfcc64f213104f49b4753811`.
- ImageGen `exec-a7f95c64-8d20-44ff-9ffa-5878ad69c9f7.png`, PNG SHA256 `a728baf69b5d72db669b09117253a8c3b333fca1b7e7380101fbc758e1c3f684`.
- Runtime `assets/pixel/battle/arenas/act2_southern_road/mill_channel.webp`, SHA256 `ac94fe9cc4b887900874d775d53b124aefa9e08b90faf534983d4be3898aaefd`.
- Feet floor Rect2(110,385,1060,132), placement Rect2(140,391,395,124).

### 13 · Мука на сапогах (A)

- Brief: Exact covered mill loading bay, two open sides, flour tracks, sacks and hoist to rear, open plank floor.
- Source card `assets/pixel/act2_southern_road/cards/act2_flour_on_boots.webp`, blob `10a763a0442584ea8ae959448fbba6d85f4f121f`.
- ImageGen `exec-aca864da-e632-4b9f-944a-0469ac7a8f59.png`, PNG SHA256 `5b5db9d9dc98dec81be9e6db6b07d07815b2c9a10c0a065ef6bb90680bcabcbc`.
- Runtime `assets/pixel/battle/arenas/act2_southern_road/flour_on_boots.webp`, SHA256 `363b842df3b0820efaaa2cf81c26369ab4a67f8a6c35d413ca9af3918550f3ba`.
- Feet floor Rect2(110,410,1060,132), placement Rect2(140,416,395,124).

### 15 · Под воротами воды (B)

- Brief: Heavy wooden gate, winch rope, rushing water and secondary distant route behind broad continuous working deck; modest lantern.
- Source card `assets/pixel/act2_southern_road/cards/act2_water_gate.webp`, blob `816c74425d4b4e842a8613f0a4924712ffa7b63d`.
- ImageGen `exec-79f366f6-85d2-468e-b2c5-803a93457e8e.png`, PNG SHA256 `1dea2e02f416734d93bf3b4d3530d58e327cc693094df7ca8de7357f4a5c75e2`.
- Runtime `assets/pixel/battle/arenas/act2_southern_road/water_gate.webp`, SHA256 `87df54a0795fece68879564a6e6f2663fd192bc1976a41a178e318bf9273d769`.
- Feet floor Rect2(110,390,1060,132), placement Rect2(140,396,395,124).


## Verification

```sh
godot --headless --path . --script res://scripts/dev/act2_arena_pilot_smoke.gd
```

Godot 4.7.2: **344 checks, 0 failures** across both batches, 18 native Battle setups (6 arenas × 1/2/3), six real trio victories, actual water gate intermission and second wave with original roster, unchanged prior interception. All living actors' feet remained inside the visually inspected dry/intact floor throughout natural combat. Both previews return via real result button; full deck keeps unapproved mill candidates out, persistence/Act I unaffected. Static visual check of floor overlays: no water, steps, winch or sacks in playable rectangles. Native visible-window review pending for #12/13/15. Upon acceptance enable exact plates and geometry in base deck and continue with Red Sails.

Full-deck integration test of previous approved package: 2992/2992 checks including direct ordinary start_battle for #3/4/8.

License inventory: 259 changed resources / 259 registered paths, zero errors; eight unchanged legacy release warnings.
