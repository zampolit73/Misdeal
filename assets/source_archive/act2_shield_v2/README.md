# Shield deserter · V2 source record

Misdeal, 15 December 2026. Review artwork for `royal_deserter_shield` in «Два мундира» and «Запечатанный амбар». This branch preserves the editable inputs. The approved V1 runtime sheet is unchanged.

1. Decode `assets/pixel/units/act2_golden_harvest/royal_deserter_shield.webp.b64` from e7402131. Its registered Base64 SHA-256 starts with fc1e2318. The RGBA sprite sheet, converted to PNG, is the only initial reference. No external material.
2. OpenAI ImageGen edit cf11e480-f7c6-43e1-a7ba-276cd8f1a886 created `v2.png`. Keep idle, hit and fall. The preliminary walk and attack remained too close to the old action and are excluded.
3. Edit 9d2fbfa8-1cef-4f67-adf3-1304b18af191 used that full sheet to create `motion.png`. The last two rows provide a complete six-pose action. The fourth cel leads with the ochre shield. The first row (1086×362, top left) provided the reference for a new gait.
4. Edits 9ddb667d-e2ea-4dc5-a405-db038599aa92 and cf22ea75-d4a9-48cf-8225-c2fec0085fe7 produced `left.png` and then `right.png` from it, one half-stride per strip. Look for the lighter boot moving from the front to the back and forward again. The stance and arm motion are visual only. No new combat mechanic. See prompts.txt for the four briefs.
5. Copy this directory to a temporary location. Run `bash pack.sh` with ImageMagick 7.1.1-43 and GNU coreutils, then `python audit.py` with Pillow, NumPy and SciPy. Compare the output against audit.json. The script checks the masters before packing. Crops differ on the last action row where the contact silhouette extends beyond the nominal cell. No runtime modification or procedural generation is needed.
6. Expected runtime SHA-256 `a4002c4d910d0e66c4ec2634196e549ab6762a93dfcce10869670c6c6c4847b2` for the Base64 file. [Match against the native recording branch](https://github.com/zampolit73/Misdeal/commit/113e8b057d1ae229681c8daeb4dada7f0501676b). Commercial release review is separate.
