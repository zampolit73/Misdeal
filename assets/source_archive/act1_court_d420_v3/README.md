# Court and Puppets · supplemental D420 sheets

15 December 2026. Five original Misdeal variants for review. Reference inputs are the matching D420 atlases at [d72e300c](https://github.com/zampolit73/Misdeal/tree/d72e300ce3c520a341803dfe3e3015b3491df4cf) in assets/pixel/units/enemy_visual_polish. Each master was generated in OpenAI ImageGen using just the transparent decoded atlas of that role. See prompts.txt for the requested directions. The retained PNGs are authoritative and required for reproducible packing. In particular the Magistrate retains a single visible pan in profile, consistent with the original. Commercial rights review is pending.

Each transparent master has three columns and four rows. Read left to right, first six walk cels then six attack cels. The other thirteen RGBA cells per role are preserved from D420. The last row of the marionette has a shifted crop boundary for the stretched reach. Neither the master nor its strings implement in-game tether behaviour. The theatre controller remains authoritative. Keep zero-based contact indices 4, 3, 4, 5, 5 in the order below.

## Reproduce

Copy this folder to scratch. Use a checkout of d72e300c as INPUT. Use Bash, GNU coreutils, ImageMagick 7.1.1-43 and Python with Pillow, numpy and scipy.

```bash
set -eu
actors="ash_scrivener bone_bailiff mute_magistrate threadbare_puppeteer bone_marionette"
sha256sum *-audit.json > expected.sha256
bash pack.sh "$INPUT" $actors
python audit.py "$INPUT" $actors
sha256sum -c expected.sha256
```

The five *-audit.json records pin the input, packed file and cell hashes. Each *-v3.webp.b64 holds a 576 × 480 lossless WebP of 96 × 96 cells, with 25 occupied and five empty. Use the original role filename in the review build. This archive is separate from runtime.
