# Black Lantern Road · five supplemental sheets for D420

15 December 2026. Original Misdeal art for visual review. The five reference images are the decoded project sheets from [f1cfb7bb](https://github.com/zampolit73/Misdeal/tree/f1cfb7bb3d4fca0d1089c135e5fd201a44aadda0) in assets/pixel/units/enemy_visual_polish. Each PNG master in masters/ was generated with OpenAI ImageGen using its corresponding full atlas as the only reference. The final prompts are in prompts.txt. Commercial clearance remains pending. Use the preserved outputs for reproducibility.

The first two rows of each master supply walk cels 0–5. The last two supply attack cels 0–5. Preserve the actual hit, death and idle cells, including hidden RGB. Contact indices are 2, 3, 3, 2 and 3 in the order below. Each output is a lossless WebP with a 6 by 5 grid of 96 px cells. The last pixel row of the figures is y=92. The sentinel needs an asymmetric gutter in the last row of the input. Pack the master against the original D420 files only.

## Rebuild

Use a scratch copy of this folder, Bash, GNU coreutils, ImageMagick 7.1.1-43, and Python with Pillow, scipy and numpy. INPUT is the absolute checkout path at f1cfb7bb. Do not use the review branch as an input.

```bash
set -eu
actors="extinguished_guide lantern_archer lantern_bearer oil_acolyte road_sentinel"
sha256sum *-audit.json > expected.sha256
bash pack.sh "$INPUT" $actors
python audit.py "$INPUT" $actors
sha256sum -c expected.sha256
```

Check each *-audit.json for exact source and candidate hashes, individual cell bounds and pixel hashes. The five *.webp.b64 outputs are the runtime files. scripts/dev/enemy_visual_audit.gd separately checks the in-engine resources. The six attack cells describe the available poses. Natural combat may skip poses due to contact timings or interruptions.
