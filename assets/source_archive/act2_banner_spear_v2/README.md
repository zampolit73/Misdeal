# Southern Road · Banner and spearman V2 masters

15 December 2026. Reproduction archive for two review candidates, based on the project at [6ca06479](https://github.com/zampolit73/Misdeal/commit/6ca06479b00b1274fe2adfde9dc6fc03b01812a2). No production changes in this branch.

The first two transparent PNGs were generated with OpenAI ImageGen by referencing the existing road_banner and road_spearman WebP atlases from assets/pixel/units/act2_golden_harvest. Decode each .webp.b64 and export as transparent PNG without changing its geometry. To obtain the third reference, stack the first three cells from the second row of each new master (687×229 from 0,229). The banner is on top. The third PNG supplies three distinct complementary walk poses for each actor. No external game assets used. See prompts.txt. Regenerating images is stochastic. The three exact image masters are included. Distribution review remains open.

Run the following commands in a scratch copy of this folder. Requires ImageMagick 7.1.1-43, GNU coreutils, Bash, and Python with Pillow, NumPy and SciPy for verification.

```bash
bash pack.sh
for actor in road_banner road_spearman; do
  python audit.py "$actor-v2.webp.b64" | diff -u "$actor-audit.json" -
done
python walk_metrics.py
```

Each lossless WebP uses a 6×5 grid, 96-pixel cells and a bottom boundary of 93. Cells are cropped at verified gutters and registered at the sole, with separate offsets for the cloth and the extended pose. The added walk poses have a separate exposure adjustment to preserve the shading of the originals. The audit checks the unoccupied cells, the uniqueness of all 25 poses, a clear border and connected silhouettes. Walk metrics describe pixels within each frame and cannot establish real contact timing. Use the Godot captures for that.
