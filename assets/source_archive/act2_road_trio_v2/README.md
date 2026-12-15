# Southern Road · Medic, trapper and cutthroat V2

15 December 2026. Source archive for three candidates, based on [4c5f4d67](https://github.com/zampolit73/Misdeal/commit/4c5f4d670f36dbcaa0e18cd6c974c82215b23a7e). No production change in this branch.

Each transparent master was generated with OpenAI ImageGen using only the corresponding original Misdeal atlas from assets/pixel/units/act2_golden_harvest at the revision above. Decode the .webp.b64 files of road_field_medic, road_trapper and road_cutthroat and export each as a transparent PNG of the same size. Those three inputs yielded medic.png, trapper.png and cutthroat.png. For the reference used for steps.png, vertically stack the first three walk cells of each new master (687×229 from 0,229) in that order. The separate image supplies the other three walk poses per character. Generation is stochastic. These four exact image masters and their prompts preserve the work independently from the recording branch. Commercial review is pending.

Run in a scratch copy with Bash, ImageMagick 7.1.1-43 and GNU coreutils. Verification uses Python with Pillow, NumPy and SciPy.

```bash
bash pack.sh
for actor in road_field_medic road_trapper road_cutthroat; do
  python audit.py "$actor-v2.webp.b64" | diff -u "$actor-audit.json" -
done
python walk_metrics.py
```

Each sheet is a lossless WebP, 6×5 cells, 96×96, exclusive sole boundary 93. The crop margins stay transparent. Packing limits the idle height change between poses and matches exposure on the complementary walk poses. The checks require 25 different connected silhouettes, five unused clear tiles and a two-pixel border. Attack contact is index 3 for the medic and trapper, index 4 for the cutthroat.
