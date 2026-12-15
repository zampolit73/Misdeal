# Ranger departure · 2026-12-15

Only rattling_bridge recruit after 4.24 s. The six-frame local walk keeps the bow on the back. Distance is measured in projected actor heights. No changes to route, timing, other encounters, Jack phase or shared walking sheets.

## Provenance

- Input: original sixth cel of the [recovery sheet](bridge_ranger.md) before WebP encoding. PNG SHA-256 a4d56dedb68ee0a39a964abfc3b9440b07fc894c7682efa38d75d6342d0bd825.
- ChatGPT ImageGen, 1536×1024 transparent 3×2 walk, same rear view and slung equipment. First sheet SHA-256 91b7694d0a6b2ed2d236a36171533e9d0a447e96b5586cf7e975748fae16b617. Second pass corrected opposite contact and passing leg, SHA-256 477a3148aaa5948f047c1967a1f35986b7c50a48bbbec069be63b45f438625fa.
- Top row from pass one, lower row from pass two. ImageMagick 512×512 cells, alpha levels 3%,98%, resize to fit 276×276 and center on transparent 288×288 tiles. 3×2 WebP quality 94 SHA-256 d78c6b32633c58a2a5c459ab1431a87e2a554b122cf5ad442f259048766666eb. Base64 without line breaks at assets/pixel/travel/cinematic_v5/road_batch/bridge_ranger_walk.webp.b64.
- Internal provenance only. Historical rights and tool terms pending review. Q08 paused.

## Existing Travel shader inventory

The DEV inventory at d81b4a0 had three stale entries. Verified both Travel shader hashes against run 49445648020. The well mist (Travel 2.2, 7a041d4) is procedural. Local motion (including Travel 2.6 bridge vapour and crown masks) samples the existing plate. Mill comparison against 3663587 reproduces the previously registered SHA-256 c780bf055f0ad4c1a9e17ed32f7597d3e5c51924e237c0522cfde07c68c95dae. The subsequent Travel update replaces reversing sine displacement with two bounded wrap samples blended on the stone band. No new texture input. Registered reviewed hashes from d81b4a0, no shader or gate changes.

## Validation

- [Godot 4.7.2 run ea3cde9](https://github.com/zampolit73/Misdeal/actions/runs/49449929346) vs d81b4a0. [Artifact 16835814785](https://github.com/zampolit73/Misdeal/actions/runs/49449929346/artifacts/16835814785) SHA-256 4ba489a76cc11ed31c8d4270c1b98461c41cbdfc28e3ca1b95e261476d8587a2. Road 11798 checks across 109 contexts and live routing 2207 across 112, zero failures.
- Native A/B films at 1280×720, 159 samples at 24 fps, Knight/Mage/Ranger and Mage/Ranger. First walking frame 102 matches the previous slung equipment. Mean absolute RGB change from 101 to 102 in the encoded 214×252 crop at (798,230) fell from 16.65 to 14.10 for trio and 16.75 to 14.04 for duo (0–255 scale, includes camera movement). The wide opposite contact remains conspicuous on close inspection.
- Ranger within viewport on all 81 post-handoff samples per party. Trio bounding boxes overlap on 33 samples vs 5 before due to wider trailing hem and extended stride. Duo 0 in both. These boxes include transparency. Fourteen compact 960×540 B stills with Jack, who partially covers boots. Isolated film, campaign HUD still pending.
- The capture branch retains three prior inventory errors. [Separate corrected inventory b601f4b](https://github.com/zampolit73/Misdeal/actions/runs/49450065683) tested the same atlas and final registry. DEV 897 changed resources, 897 registered paths, 8 warnings and zero errors. Release clearance remains outstanding. Do not merge either QA branch.
