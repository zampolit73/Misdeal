# Act II · Cinematic Travel Batch 6 — city road candidate

Independent F6: `scenes/dev/act2_travel_batch6.tscn` (Z/X scene, arrows choice, 1/2/3 party size, Q/E roster, P/R/H). Exact accepted card art unchanged. Nine real outcomes, 3 clean plate images and 16 transparent cels, prior props reused. Presentation-only 9.6-second staged films: authored discrete poses and position/scale tracks, not full frame-by-frame civilian locomotion.

| Event | Outcome | Staging and actual result |
|---|---|---|
| #34 Белый флажок | escort / rent | Carter gestures; wounded man and helper depart, setting carters_safe. Or pay nine for transport; carter presents reins, separate cart appears. |
| #36 Двор задержанных | ransom / back_way / pass | Ransom costs ten and guard lets family through gate. Back way requires actual #1 guide choice; guard turns away, family crosses gate. Pass leaves them inside. |
| #37 Плата за защиту | book / list / pay / pass | Show recovered toll book (#29) or actual debt copy (#23) to dispute toll. Pay seven for guide; pass retains gold. Distinct document and purse tracks. |

Preview prerequisite fixtures use the true route resolver: #1 guide and #23 list use prior event resolve; #29 book calls authoritative battle-result resolver with victory and objective recovered. This creates the outcome in isolated review without pretending a live fight occurred. The gate test uses actual victory with book lost as well; no state flag is manually fabricated.

## Scale and depth

- #34 wagon wheel 130 px / approx. 1.15 m at floor y538; depth slope .42. Adult height about 203 px at wagon depth, larger on foreground road.
- #36 gate upright 342 px / approx. 1.85 m at floor y674; slope .42. Adult figure scale changes with depth; family advances inside yard then emerges from actual gate opening, guard behind open leaf.
- #37 toll desk 206 px / approx. 0.95 m at floor y626; slope .65. Collector stands behind the table; far road staggers hero positions by depth. These are artistic estimates, not a physical world-metre map. Exact plate pixels form gate/desk foreground polygon masks, including separate desk legs and crossbar. Moving civilian silhouettes maintain grounded anchors and measured stature across the depth plane. No uniform arbitrary shrinking to fit.

[Composition review](composition_review.jpg): twelve selected static frames from 36 CPU composites of live Godot transforms, texture pixels, depth and exact UV masks. Nine actual outcomes and later civilian departure frames. Native visual movement and hand-to-object continuity still await local F6; this is not a native rendered video.

## Source and packing

Original built-in ImageGen outputs from exact internal refs at `5d909e8fc0f920a4ac2934ae2c54cad5a0f4a611`:

- `assets/pixel/act2_southern_road/cards/act2_white_flag.webp` blob `1c9397735d4c0552c2f6a0cf64e3763af5e210f1`
- `assets/pixel/act2_southern_road/cards/act2_detainee_yard.webp` blob `5fa3814b8a9602326dd9412611d150a2322c13ee`
- `assets/pixel/act2_southern_road/cards/act2_price_of_protection.webp` blob `74f977c053226dbce99eaa790dd6dd68f7970bef`
- `assets/pixel/act2_southern_road/cards/act2_false_receipt.webp` blob `fe1cbe5586af5dc315e3753e32d9bc273722f7dc` (reference solely for the recovered toll book, previously no separate book cel).

[Production prompt set](PROMPTS.md). Six lossless original source WebPs in `assets/source_archive/act2_travel_batch6/`; runtime resources in `assets/pixel/travel/act2_batch6/`. Regenerate with `python tools/art/pack_act2_travel_batch6.py`: central 16:9 crop, 1280×720 plates, no anisotropic deformation; alpha threshold and measured grid gutters, 16 isolated lossless cels. Extra flag/bundle cell remain archived but unused. Prior exact `act2_batch2/bed/cart.webp`, `act2_batch4/debt/parchment.webp`, `act2_batch1/ruts/cel_5.webp` and approved HD hero cels reused. No third-party intake; commercial release rights audit is still outstanding.

## QA

- Godot 4.7.2 headless: `godot --headless --path . --script scripts/dev/act2_travel_batch6_smoke.gd` **18466/18466**, 63 real choice/party combinations, 18 sampled times, no errors. Exact costs/facts/previous outcomes, gate rejections including book lost, no mutation on seek, silhouette scale independently pinned to plate measurements, depth and sole anchor, clear waiting silhouettes, foreground UVs, party and moving civilian grounded scale, correct directional walk, branch-only props. Initial tests caught 547 clearance failures; repositioned guard and formation without arbitrary height multipliers; subsequent runs removed overlap and edge clipping. Batch 5 integrated deck regression **765/765**.
- License inventory: 519/519 registered changed resources, zero errors, eight existing legacy-release warnings.
- Native visual motion/contact and audio review open. Full development deck routing unchanged; 15 locations/39 films still integrated. Original cards, Act I, campaign, rules, combat, balance and saves unchanged.
- Next command to continue: integrate exact nine supported outcomes after authoritative resolve into full F6 via shared player (no new resolver). Test true previous #1 guide, #23 list, #29 recovered and lost, gold gates and automatic/skip exits. Next package №40/41/42/45 plus early №5/6.
