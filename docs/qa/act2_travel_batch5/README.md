# Act II · Cinematic Travel Batch 5 — river road candidate

Independent F6: `scenes/dev/act2_travel_batch5.tscn`. Z/X location, arrows choice, 1/2/3 party size, Q/E roster, C actual previous-record witness, P pause, R replay, H captions. Full deck integration and native visual approval are separate next steps. These are staged moving films, with discrete authored NPC poses and item tracks, not a full continuous skeletal character animation.

| Card | Actual outcome ID | Staging |
|---|---|---|
| #27 Хлебная ведомость | grain_provenance_documented / wagons_hired / leave | Scribe behind ledger table, document offer or porter contract, no transfer on leave. Check costs 14 or 5 with the real prior #6 pay_for_family; wagons costs 12. |
| #28 Приём у лекаря | treat / infirmary_supplied / leave | Treatment pose and bandage, or provision delivery, or leave. Treat/fund cost 10; treatment heals up to 22 HP per living hero. |
| #32 Возчики у канавы | fix / hire / pass | Prior #1 wheel moves to the broken axle; carter relief pose. Hire costs 10, replacement cart visible; no transfer on pass. Fix requires the actual earlier wheel choice. |

## Scale and staging

Three actor-free plate images at 1280×720; 17 separate transparent character/prop cels. Every scene measures human scale against existing furniture or cargo. #27 table height 181 px / approx. 0.95 m at floor y645; #28 cot height 100 px / approx. 0.70 m at y495; #32 freight wheel diameter 240 px / approx. 1.50 m at y605. Depth slopes .62/.42/.42 px per vertical px, adult and individual hero statures at their own sole anchors. These are artistic perspective estimates rather than physical world units. Ledger table and sacks occlude scribe with a polygon sampling exact plate pixels. Healer and refugee stand on the raised plank platform, party on the cobble. Road-party spacing keeps the repair and hire visibly separate; no shrinking the heroes to fit.

[Composition evidence](composition_review.jpg): nine representative frames from 36 CPU composites (nine outcomes × four times) using actual stage transforms and textures, alpha, depth and foreground. This is not a native graphical capture. Discrete pose continuity, hand-to-object contacts and fluidity require local F6 review.

## Source and packing

Generated 2026-12-01 solely from exact approved internal card pixels at base `81c3ac17c7e29a5d935c4233e40a049f0218d9c0`:

- `assets/pixel/act2_southern_road/cards/act2_grain_ledger.webp` blob `c3d8b5399b28fe09eeeb0d8708f650c3e4952575`
- `assets/pixel/act2_southern_road/cards/act2_river_healer.webp` blob `b47564edc837482050d60a7f2f94cff0706edfa2`
- `assets/pixel/act2_southern_road/cards/act2_carters_in_ditch.webp` blob `d3710f0911ea41bd16a79b37ad6f4ec658a1100f`

Production prompt set: reference #27 autumn riverside grain warehouse, blank ledger table with sacks and empty dry wharf, long camera-level lateral lane; #28 timber infirmary with empty cot, warm lanterns, cold wet river street and raised plank floor; #32 autumn country road, stranded freight cart with exposed axle, ditch and clear approach. Exact original mood/materials, finely textured HD pixel-art, believable adult-scale environment, no baked people, no UI. Three genuine alpha sheets against same exact card refs: ledger scribe writing/sealing/offering, porter idle/contract, parchment; healer idle/treat/accept, refugee, bandages and supplies; carter idle/crouch/relief, driver idle/hire, spare chocks. Full silhouette with visible soles, native proportions, no labels, transparent gutters. Six intact lossless source WebPs in `assets/source_archive/act2_travel_batch5/`; repeat crops using `python tools/art/pack_act2_travel_batch5.py`. Central plate crop, no anisotropic scaling; alpha threshold and measured cell boundaries; unused chocks retained only in original sheet. Exact existing wheel `act2_batch1/ruts/cel_4.webp`, ferry-road cart `act2_batch2/bed/cart.webp`, prior purse and approved HD hero variants reused, not regenerated. No external assets.

## QA

- Godot 4.7.2 headless: `godot --headless --path . --script scripts/dev/act2_travel_batch5_smoke.gd` **18617/18617 checks**, 63 outcomes × rosters in total, 18 time slices for each combination, plus seven witness cases. Real prices, normalized outcomes, flags, HP, no presentation mutation, exact earlier wheel, direction and sole anchors, adult-size bounds independent of prior arbitrary sprite sizes, action/hero clearance, branch-only props, insufficient gold and unavailable-wheel gates. Initial clearance check found 24 overlaps; route gap increased in the infirmary and ditch and checks re-run.
- Final regression after asset packing cleanup: Batch 5 **18617/18617**, Batch 4 integrated deck **504/504** (24 cases). License inventory: **491/491**, zero errors and eight pre-existing legacy-release warnings.
- Native visual/motion/audio review is open. Original card faces, game rules, full deck routing, Act I, campaign and saves remain unchanged.
- Next step after explicit instruction: route exactly nine actual outcomes through shared post-resolve player, bypass old RED_TRAVEL only for matching #27/#28 resolved branches, with a deck regression exercising actual previous #6 witness and #1 wheel. Never repeat resolve or fake discounts/flags.
