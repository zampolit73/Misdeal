# Bridge Ranger recovery · 2026-12-15

Only the resolved recruit film uses these poses. The seated waiting sprite and party actor share frame zero, with exclusive visibility across the 3.22 s handoff. The Ranger takes the far lane at 4.24 s and companions depart at 4.46 s. The presentation ends at 6.6 s. No event, reward or save changes.

## Artwork provenance

- Reference at 24333b1, assets/pixel/travel/batch_02/rattling_bridge/layers/ranger_seated.png, SHA-256 86b50e6adaed1cee67062f065b049937a499372585c65d8482ccbd9c7110fefc.
- ChatGPT ImageGen, transparent 1536×1024 source SHA-256 98645bbf5233e9d78a2babfadcb9a13aaaac58a3997411f68e7b3f82980ae07b. Brief: six isolated frames in a 3×2 sheet matching the seated mature hooded Ranger, olive cloak, bronze brooch, leather boots and gloves, quiver and slung bow. Warm left and cool right rim light. Seated, lean and plant glove, kneel, brace, stand and look back, step away facing up-right. No scenery or effects.
- ImageMagick crops in reading order: 470x448+28+22, 468x453+534+11, 438x457+1069+6, 352x518+105+493, 291x528+611+484, 376x525+1058+484. Alpha level 3%,98%, fit within 276×276 and center each on transparent 288×288. Montage 3×2 WebP quality 94, SHA-256 9bcf588f3a5a2f88ffee53e5bf39ec1852fd0da138eb76fe85d44475e3cb13e8. Base64 without line breaks at assets/pixel/travel/cinematic_v5/road_batch/bridge_ranger_recovery.webp.b64.
- Project input only. Registration records provenance, commercial review remains open. Q08 paused.

## Native evidence

[Godot 4.7.2 A/B](https://github.com/zampolit73/Misdeal/actions/runs/49444928260) · [artifact 16835238227](https://github.com/zampolit73/Misdeal/actions/runs/49444928260/artifacts/16835238227) · SHA-256 c9db778e4b404a908b930ce7523225ef0ca1232e46f5d830c885057eeec7d490. Road V5 11792 checks across 109 contexts, live routing 2207 across 112, zero failures.

Baseline 24333b1 vs 23719ad. The first pilot 7a6f390 showed a one-frame side idle at 4.25 s. The second pass holds the rear walk after the turn, adjusts the planted position and grades the cloak transition. Walking retains the existing lower-detail sprite and equipment. A/B films cover Knight + Mage + Ranger and Mage + Ranger without Jack, 159 frames each at 1280×720 and 24 fps. Eleven compact B stills at 960×540. Smoke also exercises Jack.

For frames 78–158, the Ranger stays entirely on screen for both parties. Axis-aligned bounds are separate from every companion on 76/81 trio frames and 81/81 duo frames, previously 0/81 in both. Trio bounds intersect on frames 98–101 (cloak near shield) and 122 (0.14 px horizontally). Bounding boxes include transparent areas. No alpha collision claim. Review captures isolate the film, with no live campaign HUD.
