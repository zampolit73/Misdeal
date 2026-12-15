# Bone Warden · supplemental D420 sheet

15 December 2026. One original Misdeal alternative based on the [approved input at ad9d28d9](https://github.com/zampolit73/Misdeal/blob/ad9d28d94c9b944996a1d69c08623a2f4ab5ec98/assets/pixel/units/enemy_visual_polish/bone_warden.webp.b64). OpenAI ImageGen used the decoded transparent D420 sheet and the prompt in prompts.txt. Keep the retained master. Commercial review is pending.

Twelve poses read left to right in three columns and four rows. The first six replace walk. The last six replace attack. The other thirteen occupied cells stay identical to D420. The live anticipation uses attack index 0 without a painted crescent. Index 3 carries the contact arc. Indices 4 and 5 recover without a second strike. Preserve the existing frame clock and phase logic.

## Reproduce

Copy this folder to scratch. Point INPUT at a clean checkout of ad9d28d9. Use Bash, GNU coreutils, ImageMagick 7.1.1-43 and Python with Pillow, numpy and scipy.

```bash
set -eu
sha256sum bone_warden-audit.json > expected.sha256
bash pack.sh "$INPUT" bone_warden
python audit.py "$INPUT" bone_warden
sha256sum -c expected.sha256
```

The output is a base64-encoded lossless WebP of 576 × 480 pixels. The audit includes file and pixel hashes, bounds, alpha components, and cell-level differences. Use the original filename in the review build. The master belongs only in this source branch.
