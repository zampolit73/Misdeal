# Mill district · human-scale revision

**Accepted:** player confirmed scale-v2, 2026-11-30. Exact plates and geometry now in the ordinary deck; [integration and next batch](../act2_arena_red_sails_pilot/README.md). Historical candidate-validation details follow.

User's native F6 review of 1.1: the fighting people looked like dwarfs compared with mill architecture and props. Scope is only candidate cards 12B / 13A / 15B, not their approved card images, the six accepted arenas, the canonical sprite atlases, or combat rules.

## Measured scale

Godot 4.7.2, native 1280×720 logical canvas. Actual idle cel alpha boxes and inherited world transforms in the preview: Knight ~110–112 px high (75–76 px × 1.47); Ranger ~104 px (74 × 1.40); Mage ~115 px including staff (78 × 1.47); human enemies ~95–98 px (76–78 × 1.25). Do not multiply unit scale to accommodate a painting. The diagram given to ImageGen included the actual Knight and human enemy idle cels at native runtime scale, a 124 px doorway, 55 px rail, 54 px barrel and 29 px sack; the diagram and actors are reference only, absent from the backgrounds.

The original profile translated the walkable strip 75, 100 or 80 px down. The local position of a BattleUnit is **not** its screen boot position: the UnitsLayer's canvas transform translates by (20,96), and BattleUnit.FLOOR_CONTACT_Y = 36. Thus the prior mill bottoms had contact at screen y649, 674, 654 respectively, into the HUD/foreground. The replacement plates are composed for the established local Rect2(110,310,1060,132), giving visible ground contact Rect2(130,442,1060,132) at 1280×720. Placement inherits the standard player zone inset/intersection. Normal deck routes, enemy spawn source data, stats, objectives, waves, animation atlases and card faces remain unchanged.

## Source and generation

New original ImageGen backgrounds, 2026-11-30, using exact internal card artwork from 262e6fb0826fda2b82500bc400722b78e73d00a2, scale reference derived from the native battle sprite cells and accepted sack-under-canvas arena composite. No externally sourced content or baked characters/UI. Prompt: location-specific reconstruction, human-scale openings, smaller sacks/barrels and railings, no giant foreground props, wide dry unobstructed combat band under the accepted camera, muted grounded dark-fantasy pixel-art textures. Prior 1.1 plates preserved for provenance and rollback. Downsample RGB to 1280×720 (LANCZOS), WebP quality 92, method 6. Commercial release audit outstanding.

- **mill_channel**: source card `assets/pixel/act2_southern_road/cards/act2_mill_channel.webp`, blob `65f98543fd728e11cfcc64f213104f49b4753811`; ImageGen `exec-9f4dda6c-707f-441e-b12b-99b528218c1e.png`, PNG SHA256 `1dc30980770ad530997020657f4f7393077af06415ddf15ade37ef9969bc2492`; runtime `assets/pixel/battle/arenas/act2_southern_road/mill_channel_scale_v2.webp`, SHA256 `6df5347a24589e04ed844a0576b4316eff796c513944084ef331cbb0a0791a67`.
- **flour_on_boots**: source card `assets/pixel/act2_southern_road/cards/act2_flour_on_boots.webp`, blob `10a763a0442584ea8ae959448fbba6d85f4f121f`; ImageGen `exec-06e7e2d7-46ff-4f61-ac8c-5baa95a0092a.png`, PNG SHA256 `3dad0b635e5751499b2c0dd3f1e8d6d2478e1b825bb5819f6ffdfcb4a35ee96c`; runtime `assets/pixel/battle/arenas/act2_southern_road/flour_on_boots_scale_v2.webp`, SHA256 `030fbbc6d7880cc6bb432bd7ac33690b02ce76a352a3c07072db13277b0781db`.
- **water_gate**: source card `assets/pixel/act2_southern_road/cards/act2_water_gate.webp`, blob `816c74425d4b4e842a8613f0a4924712ffa7b63d`; ImageGen `exec-68d9c50f-1842-4079-8edd-6d80ea65d751.png`, PNG SHA256 `eab716ad98aa23ddd9161296e6c0ab627767bb01b63e35c34a22e3dc285b74d5`; runtime `assets/pixel/battle/arenas/act2_southern_road/water_gate_scale_v2.webp`, SHA256 `a1a12296dd807d9da972b2aac7b5dac2f1f8477d39dc36670ddbe9661c91038a`.

The first water-gate redraw still over-scaled the left door and barrel. It was rejected before import; the selected redraw explicitly moves the building, gate and winch farther back. The other two selected images were verified against the actual native idle cels.

## Verification

`godot --headless --path . --script res://scripts/dev/act2_arena_pilot_smoke.gd`: **587 checks, 0 failures** (Godot 4.7.2). 18 real Battle setups across both candidate and accepted batches (solo/duo/trio); six real trio victories, including original two-wave #15. The smoke additionally projects the local floor into the actual canvas, checks native placement intersection, real idle sprite ink height (90–125 px) and declared sole contact within 1 px at spawn, and projects all live grounded actor contacts throughout combat. Retains original encounter/formation/wave assertions, prior interception objective, isolation and native return-to-selector checks.

Static visual QA: before/after composites of actual Godot sprite textures, mirroring, transforms and spawn coordinates over the exact imported 1280×720 plates (not a rendered native window). In all three revisions the entire y442–574 contact band lies on dry gravel or intact plank surface. Doorways, sacks, barrels and guardrails are substantially reduced in apparent relative stature; the gate/sluice/bridge and props are set behind the combat zone. No foreground clutter in the verified strip. Prior approved backgrounds retained byte-identical. Player native F6 review is still required; only then migrate these exact profiles to the ordinary deck.

Asset registry and commercial review remain separate from visual approval.
