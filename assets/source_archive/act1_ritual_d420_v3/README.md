# Ritual · supplemental D420 sheets

15 December 2026. Five original Misdeal variants for review. Reference inputs are the matching D420 atlases at [97e6f59d](https://github.com/zampolit73/Misdeal/tree/97e6f59d305edb1f543999ec3222da38398d5452) in assets/pixel/units/enemy_visual_polish. Each master was generated in OpenAI ImageGen using just the transparent decoded atlas of that role. See prompts.txt for the requested directions. The retained PNGs are authoritative and required for reproducible packing. Commercial rights review is pending.

Each transparent master has three columns and four rows. Read left to right, first six walk cels then six attack cels. The other thirteen RGBA cells per role are preserved from D420. The gutter above the third row of the Pallbearer is shifted to fit the coffin finial. Preserve zero-based contact indices 4, 3, 3, 3, 3 in the order below.

## Reproduce

Copy this folder to scratch. Use a checkout of 97e6f59d as INPUT. Use Bash, GNU coreutils, ImageMagick 7.1.1-43 and Python with Pillow, numpy and scipy.

```bash
set -eu
actors="bone_archer bone_shepherd funeral_priest grave_bellkeeper pallbearer"
sha256sum *-audit.json > expected.sha256
bash pack.sh "$INPUT" $actors
python audit.py "$INPUT" $actors
sha256sum -c expected.sha256
```

The five *-audit.json records pin the input, packed file and cell hashes. Each *-v3.webp.b64 holds a 576 × 480 lossless WebP of 96 × 96 cells, with 25 occupied and five empty. Use the original role filename in the review build. This archive is separate from runtime.
