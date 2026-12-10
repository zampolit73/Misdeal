# QC-19 hound vocal — source provenance

Source: bonebrah, **Dog Growl**, 2023-05-04, [original listing](https://opengameart.org/content/dog-growl), [original OGG](https://opengameart.org/sites/default/files/dog-growl.ogg). Listing confirms CC0 and the uploader describes recording their own dog's growl on a Pixel 4. Rechecked 2026-12-10. [CC0 1.0 Universal](https://creativecommons.org/publicdomain/zero/1.0/) legal code archived at `licenses/qc19-hound-vocal/CC0-1.0.txt`. Exact audio acquired by source-only run 48613590139, artifact 16437411248. No other sound ingredients. Source and edit are pinned by SHA-256:
- `assets/source_archive/qc19_hound_vocal/dog-growl.ogg`: 75655fe1bb7415dcd5af93fee82224544bdb03580e710b35e7547388281ab3d5
- `assets/audio/combat/v2/hound-attack.wav`: cb38c3c42c055686b761c37be6da5039f660fb5dad8ef6a2e3bb855e2ce09d92

Edit recipe: high-pass 75 Hz, low-pass 6 kHz, leading silence removal at -48 dB, trim at 0.65s maximum, 12ms onset and 80ms tail fade, mono 24kHz signed16 PCM. Actual 14240 samples, 0.593333s, -10.65dBFS peak, -27.38dBFS RMS. Exact source OGG archived behind .gdignore. No new runtime dependency.

Paired native audition [48620734509](https://github.com/zampolit73/Misdeal/actions/runs/48620734509), revision c32ecc5, artifact 16442070192 SHA256 e3019ee7f6db6ec2e0dae28ee061385b19a212b483a7b1296feb18ac65c7afc7. ZIP CRC and 16 evidence entries independently verified (5+5 battle files, 6 source). 4038 exact non-mixer rows, 47 matching cue requests, two actual hound attacks at samples 166 and 206 mapped and played, all dispositions unchanged. 455200 stereo 48kHz PCM frames each, peaks -17.34/-17.31dBFS, no clip; changed PCM samples confined to 2.860083–4.099458s (55496 frames). No subjective full-speed listening approval. This branch is staging only, not approval for main or commercial distribution. Legacy release clearance remains open.

2026-12-10 production update: import 48625733019 SUCCESS, 10/10 GUT, 0 DEV errors, exact stage aea3876. Exact scoped runtime/resource promotion; subjective listening and commercial release review remain open.
