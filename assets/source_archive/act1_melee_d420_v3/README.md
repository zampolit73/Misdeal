# Act I · D420 melee movement and attacks

15 December 2026. Four supplemental masters, based exclusively on the corresponding original Misdeal D420 sprites at [e4c09acf](https://github.com/zampolit73/Misdeal/commit/e4c09acfb21100897c088f6dafb1aec3da1a7bfc). Generated using OpenAI ImageGen. Each master uses its role's full original atlas as a reference, decoded directly from assets/pixel/units/enemy_visual_polish/ROLE.webp.b64 and exported to a transparent PNG. The prompts are in prompts.txt. Rebuilding uses the four preserved outputs, as image generation is stochastic. Commercial review is pending.

Each portrait master has three columns and four rows. The upper two rows supply the six walk poses. The lower two supply the six attack poses. The idle, hit and death pixels stay identical to the corresponding D420 original, including hidden colour. Keep the SHA-256 pinned versions of each original as inputs. Do not rebuild against an already updated copy.

## Rebuild

Use Bash, GNU coreutils, ImageMagick 7.1.1-43, Python with Pillow, numpy and scipy. Run in a scratch copy of this directory. Set INPUT to the absolute path to the original checkout at e4c09acf.

```bash
set -eu
roles=(skeleton crypt_guard bone_thrall ossuary_lamb)
mkdir -p expected
cp *-audit.json expected/
bash pack.sh "$INPUT" "${roles[@]}"
python audit.py "$INPUT" "${roles[@]}"
for role in "${roles[@]}"; do
  cmp "$role-audit.json" "expected/$role-audit.json"
done
```

The importer checks each of the 25 different active tiles, five fully transparent unused cells, minimum padding of two pixels, sole boundary at 93, exact source pixels across 13 preserved tiles, and a single connected component above 16/255 alpha on every replacement. Original idle, hit and death art can contain isolated pixels and is retained without cleanup. No motion clocks, collisions, hero frames or arena assets are changed.
