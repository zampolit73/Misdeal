# Southern Road · Paths V13 · 2026-12-16

QA branch only. [Baseline e6b7069b](https://github.com/zampolit73/Misdeal/commit/e6b7069be3d6ade7230036e5af2ac37f596c0e0a). Follow-up to the [twelve arena samples](https://github.com/zampolit73/Misdeal/blob/a16532dadf4945568e65e557dd1dcd17e8a8e0d4/docs/qa/arena_scale_pass/v12/series.md). Compare unchanged live plates, previous proposals and a new lighting edit. The two original campaign textures, encounter rules, scale, positions, camera, landmarks and tactical marker coordinates remain in the project. No production wiring in this branch.

## Reproduction

The branch workflow runs isolated battle scenes under Godot 4.7.2 at 1280 × 720 with seed 283, fixed 60 Hz. Compare the Knight-led trio at deployment, 1.283 s and 2.317 s, including a live snare at (665, 507) in the second frame. Each image triplet holds the exact same pose. Transparent diagnostic layers omit effects and approximate floor rings. Four lossless clips capture two presentations per arena from a common simulation at 30 samples/s for the first 210 live ticks. Compare poses, HP and simulation time at each paired sample. Compare separate headless replays for each trio leader and all three two-hero combinations. Tracks include wave and time flags, trap state, remaining snare time, actor team, role, position, HP, life and rage.

## Provenance

Each OpenAI ImageGen edit used just the corresponding project WebP listed below. QA copies with the _v6 and _v8 suffixes are byte-identical to those inputs. All four WebP SHA-256 values are registered in THIRD_PARTY_ASSETS.json. Originals exported using Godot Lanczos resampling to 1280 × 720, RGB8 WebP quality 0.955. No external material.

### Broken Signpost

[Project input V6](https://github.com/zampolit73/Misdeal/blob/11b5059a2b1daafbd185baa7620535e77be016ee/docs/qa/arena_scale_pass/v6/broken_signpost.webp). Generated PNG exec-9cf3370d-79af-4c23-bfea-31dc662c98b7.png SHA-256 90f42dfbb5713f09e687e5c83960bd78b03697d5ea9e461750107656a8fd28a5.

Edit this single original game background from Misdeal. Make a precise and local lighting correction on the empty earthen ground. Same 16:9 full bleed composition, same camera. Lock the complete upper landscape including every landmark, silhouette, small detail, color and light in its original position. Keep pixel art with deliberate crisp accents and hand painted dark fantasy character. Below the scenery the earth must be MUCH LIGHTER in value than the original very dark brown fighting area. Replace the dark chocolate ground with lighter matte compacted dirt in reflected soft skylight. In particular the horizontal band y=47%..77% of frame must now be a medium value, over two stops lighter, from left edge to right. Subtle natural color variation, calm and level, faint uneven scuffs, some muted broken horizontal brush strokes fading into one another, patchy flattened dust. No spotlights, no shafts or light stripes, no hard-edged shadows, no visible horizon line dividing the area, no puddles, no sand, no pattern, no tiles, no lane markers or roads crossing the arena. Keep the top edge of ground naturally darker at the point it meets the original scenery and let it fall away into original shadows around bottom 15%, keeping framing in corners. No characters, text, icons, borders, animals, structures or new objects anywhere. The dirt should be warm gray taupe, aiming RGB 116,101,91 all across center stage. Preserve the exact broken wooden sign with a single splintered board pointing left and a crimson rag, BOTH forking paths, farms, crop fields in sunlight, sunset against blue storm clouds, and the tiny wagon and barrel on the left. Leave the dark framing rocks down at the very bottom.

### Snare on Trail

[Project input V8](https://github.com/zampolit73/Misdeal/blob/7b519d21072e1bd51af300451bfc1ac3db155914/docs/qa/arena_scale_pass/v8/snare_on_trail.webp). Generated PNG exec-1c388c29-ee1a-468c-9f92-a7314e48502e.png SHA-256 b40d1a2af15beb5d3df3aee52c5ac89404e760248c0c44dcf892ba70330b6d0b.

Edit this single original game background from Misdeal. Make a precise and local lighting correction on the empty earthen ground. Same 16:9 full bleed composition, same camera. Lock the complete upper landscape including every landmark, silhouette, small detail, color and light in its original position. Keep pixel art with deliberate crisp accents and hand painted dark fantasy character. Below the scenery the earth must be MUCH LIGHTER in value than the original very dark brown fighting area. Replace the dark chocolate ground with lighter matte compacted dirt in reflected soft skylight. In particular the horizontal band y=47%..77% of frame must now be a medium value, over two stops lighter, from left edge to right. Subtle natural color variation, calm and level, faint uneven scuffs, some muted broken horizontal brush strokes fading into one another, patchy flattened dust. No spotlights, no shafts or light stripes, no hard-edged shadows, no visible horizon line dividing the area, no puddles, no sand, no pattern, no tiles, no lane markers or roads crossing the arena. Keep the top edge of ground naturally darker at the point it meets the original scenery and let it fall away into original shadows around bottom 15%, keeping framing in corners. No characters, text, icons, borders, animals, structures or new objects anywhere. Cool misty reflected skylight in the forest clearing. Target a cool muted umber gray dirt approximately RGB 102,97,93 in the entire middle band behind future figures. Retain precisely the original rocks, dark conifers and moss, cold silver glints, rope on left tree with small rusty prop near its roots, hint of orange leaves, wooden fence and box on right. Keep everything in the forest as dark as source with beautiful deep cobalts. The original narrow path disappears into mist in the distance. Do not add any more objects or trails.

## Silhouette checks

Headless Godot 4.7.2 at 60 fixed frames per second. All 12 replay pairs (24 battles) matched over 4,508 paired ticks. The six forest parties consumed the snare on the same tick in both versions. This is a single-seed isolated battle test.

The same local diagnostic as in [V12B](https://github.com/zampolit73/Misdeal/tree/a16532dadf4945568e65e557dd1dcd17e8a8e0d4/docs/qa/arena_scale_pass/v12) samples the opaque actor contours. In x = 100…1219 and y = 344…559, select sprite pixels at alpha ≥ 245 with at least one of four immediate neighbours below 245. Compute linear sRGB relative luminance Y and measure (lighter Y + 0.05) / (darker Y + 0.05) against the unshaded plate at that pixel. Use the sorted value at zero-based index floor(n/2). A diagnostic of local separation does not rate style or the legibility of names or floating damage digits.

| Room | Phase | Contour pixels | In game | Prior study | V13 |
|---|---|---:|---:|---:|---:|
| Broken Signpost | Prep | 2,085 | 1.58 | 1.36 | 2.04 |
| Broken Signpost | 1.28 s | 2,048 | 1.68 | 1.38 | 2.04 |
| Broken Signpost | 2.32 s | 1,914 | 1.63 | 1.33 | 2.07 |
| Snare on Trail | Prep | 2,033 | 1.43 | 1.35 | 1.64 |
| Snare on Trail | 1.28 s | 1,969 | 1.45 | 1.34 | 1.63 |
| Snare on Trail | 2.32 s | 1,978 | 1.46 | 1.36 | 1.67 |

Restricting the final sample to the lower strip y = 463…559 gives 1.68 / 1.26 / 2.32 on Broken Signpost and 1.46 / 1.27 / 1.85 on Snare on Trail. Check the rim of the active marker separately on the actual rendered frame.

## Native capture results

[GitHub Actions 49778375882](https://github.com/zampolit73/Misdeal/actions/runs/49778375882) passed on a28a064ccf9fd6376b2f27720e713c462ef4b2e2 in Godot 4.7.2. [Artifact 16990060515](https://github.com/zampolit73/Misdeal/actions/runs/49778375882/artifacts/16990060515) ZIP SHA-256 5b684dab0c19042f1339271a9f6d8c8a0b7bca3ec86809d5066b48c501756eb2. All [24 PNGs](frames.sha256) verified, including 18 full renders and 6 actor layers. The diagnostic layers and paired headless trace log agree byte for byte with the local results. Verified [four lossless clips](clips.sha256) of 105 frames each, including each [decoded RGB24 digest](motion.sha256). The DEV inventory registered 931/931 paths with eight pre-existing warnings and no errors.

At 1.283 s the armed snare stays visible to the right of the Mage. The brighter floor trades some of the marker contrast for better actor separation. On the exposed right half of the orange outline, median luminance contrast to the adjacent ground fell from 4.89 (in game) and 6.81 (V8) to 3.51 (V13). Sample the rendered PNG at 61 angles from −90° through 90° every 3°. For each angle compare (665 + 60 cos θ, 507 + 26 sin θ) against (665 + 66 cos θ, 507 + 32 sin θ), rounding both coordinates down. This is a local diagnostic. It excludes the arc overlapped by the Mage and does not imply a minimum acceptable value. In the signpost scene the crossbowman and spearman still partially overlap in the 2.32 s sample across all versions.

Leave these variants in QA until selected. Review the marker on the forest frame at gameplay size before adoption. A separate marker study could keep a darker edge on lit ground without affecting timing or hit area. For further work on unreviewed details, inspect damage digits on White Dust V6 and the scout's ring in Signal Horn V10 in motion. If promoting, update the production deck and arena preview, records and tests on current main. Keep both campaign controls and leave the QA scripts out of the runtime change.
