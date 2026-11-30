# Act II · Southern Road Arenas 1.7 — XIII, Gart

**Follow-up:** the exact XIII plate and floor are now integrated into the ordinary deck after continuation (22/22). This is the historical background-only review. The separate 25-frame human Gart combat art candidate is documented in [the next pilot](../act2_gart_animation_pilot/README.md).

The player requested continuation after #39/43/44; integrate the exact art and floor profiles in the ordinary F6 deck, not independent proof of native window approval. Now all 21 ordinary combat cards have distinct arenas (3 original native + 18 accepted). The final candidate XIII is isolated in `scenes/dev/act2_arena_gart_pilot.tscn` (batch 7). Two menu buttons choose the already-authored conditions, not new gameplay: first shield bearer + crossbowman; second Gart + crossbowman in the default branch, or Gart alone with `deserters_left`. Original stats, waves, deployment, reward and persistence remain unchanged. Gart uses the existing provisional shield-bearer atlas; unique boss art/weapon/animations are explicitly separate work.

## Origin and scale

Original plate from OpenAI ImageGen, 2026-11-30, using only registered internal references:
- Accepted XIII card B `assets/pixel/act2_southern_road/cards/act2_gart_xiii.webp`, blob `45bf10d6f993b256154e61e67ecf5b3044fa2854`, retains the illustrated sunset gate, distinctive wheat-stalk heraldry, two grain wagons and lanterns. No card repaint.
- Accepted city camera/style plate `assets/pixel/battle/arenas/act2_southern_road/two_captains_yard.webp` blob `8199fb18ec060c9e0b8a0b1a8c74f5537cefa92f`.
- The native scale guide uses Knight idle cell `assets/pixel/units/hero_c3_d412_polish/knight_packed.png` blob `03da618f4f887993ddc433763423209ee7324dae` and human shield bearer `assets/pixel/units/act2_golden_harvest/royal_deserter_shield.webp.b64` blob `70ae7d9631c1dd6961f3ce66ab35a6fe8dbf36fb`. Fighters ~98–112 px; distant wheel 35–48 px, sacks 18–26 px, rails human-scale.
- Prompt: widen the exact accepted dusk panorama for combat camera; two wagons on rear verges, distant illuminated gate and red wheat banners, no figures; keep all solid props above the native screen boot band. Local Rect2(110,310,1060,132) projects to Rect2(130,442,1060,132). No baked actors, UI, signs, or external artwork.
- Generated PNG `exec-0b75f9f1-3961-4dd4-87d3-680625028e0d.png` (1672×941), SHA256 `c31ce8f129c64c30914874ce09cec336a8afa5775a71f4eba8003cc708090725`.
- Runtime `assets/pixel/battle/arenas/act2_southern_road/gart_xiii.webp`, 1280×720 RGB LANCZOS, WebP quality 92 method 6, SHA256 `9b7163f5c517a41514610a9466c0a65719dba224274a50748474e5af3f59e37d`.

Commercial release audit outstanding; art approval is not clearance.

## Verification

Godot 4.7.2 headless import succeeded. **2220/2220 checks** in seven review batches, 64 actual Battle setups (58 previous plus six XIII: solo/duo/trio with and without escort), 22 trio victories including the controlled #39 clock expiry. XIII natural planned battles 2→2 and 2→1 completed, actual Gart arrival, 175 HP and 15 damage in trio, unchanged roster and wave branch, placement/scale/sole boundaries, nonpersistent F6 review. `godot --headless --path . --script res://scripts/dev/act2_arena_pilot_smoke.gd`.

Ordinary F6 deck: **3127/3127**, eighteen direct accepted arena/roster fixtures plus seeded route. `godot --headless --path . --script res://scripts/dev/act2_southern_road_deck_smoke.gd`.

Separate headless interaction probe emitted both actual selector buttons, checked the route fact, started each real battle, waited for and captured Wave I and II, verified return. Composites used the actual native idle/active sprite textures, positions, transforms and boot band; both wave variants visually reviewed for contact, architecture and wagon scale. No native window screenshot; visual review remains with player. Temporary Gart art is clearly marked in selector. On acceptance integrate the exact profile without changing game design. Unique Gart combat art/weapon pose pack separately.

License inventory: 275 changed resources / 275 registered paths, zero errors, eight pre-existing release warnings.
