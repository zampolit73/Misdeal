# Southern Road · two ranged enemies · V2 originals

Internal review artwork only, 15 December 2026. From [5622fbc1](https://github.com/zampolit73/Misdeal/commit/5622fbc11f5352e409fbb07a97a886f0ead9378e) with approved Shield V2. Human scout for «Свист с вышки» and the other road encounters, human deserter crossbowman for «Два мундира» and other road formations. No changes to unit data, combat, timing or the D412 Ranger.

## Inputs

Decode each original `assets/pixel/units/act2_golden_harvest/<role>.webp.b64`, export a transparent PNG of identical dimensions with RGB under fully clear pixels set to black. One internal reference per character, no third-party material.

| Role | Original Base64 SHA-256 | ImageGen edit | Source |
|---|---|---|---|
| road_scout | c4d635333b90d3730b7c3546e761155ade0818504880bcf428332899982f64d0 | e5467215-4c91-4d40-a35a-585146f35716 | scout.png |
| road_deserter_crossbow | cb7f4aa112584c4d65591b4d320d77bd904648d3310945e118204dc443dbca5f | 0ed5bf2f-26bd-4106-86f3-e342814ce398 | crossbow.png |

The preliminary scout study with a very small bow was discarded. The final scout keeps a tall amber curve, russet hood and kneeling contact pose. The crossbowman wears an open steel cap, blue cloak with a worn ochre stripe and pale sleeves. His last action frames lower his arms. Each holds a distinctive silhouette at distance.

The first three walk slots from each generated master (687×229 at x=0 y=229, scout above crossbowman) were vertically joined before ImageGen edit 1e103f8c-a667-40b6-b83a-4e9846e55d35 produced `steps.png`. Its two rows replace only walk indices 3–5 for their respective actors. Briefs for all three masters are in prompts.txt.

## Reproduction

In a temporary copy of this directory run `bash pack.sh` with ImageMagick 7.1.1-43 and GNU coreutils. For each role run `python audit.py <role>-v2.webp.b64` with Pillow, SciPy and NumPy. Compare with the corresponding audit JSON. The packer verifies the master files first. Each lossless sheet has 6×5 cells at 96×96, 25 distinct occupied slots, 5 transparent slots and an exclusive sole at 93. Animation order and speed come from the existing project. No procedural in-between images.

[Native comparison branch](https://github.com/zampolit73/Misdeal/commit/51b1d007a9613c8f17a7d282ff5619b4d823fbe9). The art direction remains subject to owner review. Commercial distribution review is separate.
