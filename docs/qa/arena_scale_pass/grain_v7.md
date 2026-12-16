# Act II · Grain scenes V7 · 2026-12-16

The owner accepted the two grain scenes in the [V7 comparison](https://github.com/zampolit73/Misdeal/tree/319bf91d569493a712cb02723f0d0eb6066d9ca7/docs/qa/arena_scale_pass/v7). That record contains the project source plates, prompts, generation date and rights evidence. [Native review](https://github.com/zampolit73/Misdeal/actions/runs/49717315898) on 3ef81bf5 covered deployment and combat. The two files are copied unchanged from the review.

| Battle background in assets/pixel/battle/arenas/act2_southern_road | SHA-256 |
|---|---|
| sack_under_canvas_v7.webp | 2963cad5825f930c861d9ec89d5693147ffd469a6441ed0a6c74c1b9e6d15ed2 |
| sealed_granary_v7.webp | c9b13df813f1e3a285e024be254d3094ca1ae2a3e72460f293917867116d4f0a |

The deck and F6 arena list point to the same files. Original controls are kept. No changes to formations, battle bounds, simulation, camera, travel, card art or combat text. Check the exposed sack near the fence and the lit doorway behind the party. The V5 quay framing and White Dust number tests remain in the QA branch.

Local Godot 4.7.2 headless with isolated data directories and 60 fixed FPS. The Southern Road deck passed 3465/3465, arena pilot 2511/2511 and scale 77/77. Imported RGBA pixels matched both approved images at 1280 × 720. Both larger suites reported the previously documented [Burning Hay sampler diagnostic](../ENEMY_SPRITE_PAIR.md) twice while configuring that unrelated shader. No distribution build.
