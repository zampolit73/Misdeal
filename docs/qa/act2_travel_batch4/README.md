# Act II · Cinematic Travel Batch 4 — roadside trade candidate

Standalone F6 `scenes/dev/act2_travel_batch4.tscn`: Z/X location, arrows real choice, 1/2/3 party size, Q/E exact roster, P pause, R replay, H captions. Real isolated catalog resolution with normal gold, HP, facts and artifact state. The corrected films are now opt-in in the full development F6 deck (not the campaign). These are 9.6 s staged motion candidates, not fully authored continuous NPC walk/hand animation.

| Event | Outcome | Staging |
|---|---|---|
| #23 Долговая доска | list / redeem | Scribe writes on his book, rises with paper; a single copy on list. Redeem alone pays 9 gold and changes the family's pose to receiving the record. |
| #25 Подрядчик с клеймом | tools / supplies / pass | Paid toolkit handoff (8 gold), or exact previous smith iron handed to the foreman, or no transfer. Supplies uses a real prior #9 iron resolve in the preview; it remains unavailable without that fact. |
| #26 Соль за муку | food / gear / pass | Merchant weighs grain, offers a parcel or shield pendant only for the chosen purchase; food costs 6 and heals 17 per hero, gear costs 18 and grants the actual shieldbond artifact (ЦЕПЬ ЩИТОНОСЦА); pass retains gold and stock. |

Three 1280×720 environment plates and 16 independent RGBA layers (no baked actors). Original candidate was rejected by player screenshots due to dwarf-like scale; revised scale is independently anchored to the environment (see Scale correction below). Approved HD heroes reused, leftward approach and rightward exit with original directional walk cels. No new hero pose, no simulated transfer of an artifact outside the resolver. NPC pose changes are discrete, and small item position tracks represent the handoff; native hand contact and continuity remain for player review.

## Source and packing

Original ImageGen production assets generated 2026-12-01 exclusively against the exact approved internal cards in `32485c9fe5f54c20b8ce08f284d71179b31d6177`:

- `assets/pixel/act2_southern_road/cards/act2_debt_board.webp` blob `26703fc4cab531651555502d5773f4d074f55a0a`
- `assets/pixel/act2_southern_road/cards/act2_marked_contractor.webp` blob `89d022d295f27736dc2210cd101bf22d5fb9e96f`
- `assets/pixel/act2_southern_road/cards/act2_salt_for_flour.webp` blob `96baac91ce2ad1cb3fb151c095ededb0461f96c0`

Generation prompt set (internal refs only): empty wide 16:9 side-view debt cottage, tally board/stool/table and mud road; stone culvert, wooden empty tool cart and autumn hills with clear road; river market, canopy and empty counter beside a level walkway. Muted brown and grey, fine HD pixel texture, adult human-scale architecture, no NPCs/UI on backgrounds. Three six-element genuine alpha sheets using the same faces and fabric: seated/upright scribe, waiting/relieved family, ledger and parchment; foreman idle/accept, contractor idle/offer, tools and iron; merchant weighing/food/pendant, stock, satchel and shield pendant. Retain full feet, clean gutters, no labels. Six lossless source WebPs archived. Unused sheet ledger and newly drawn iron intentionally not packaged; exact prior iron and purse are reused from batch 1. The contractor offer is mirrored during packaging to maintain facing.

Reproduce crops: `python tools/art/pack_act2_travel_batch4.py`. Alpha threshold and measured gutters, native source pixels retained as lossless WebP. Exact file hashes in THIRD_PARTY_ASSETS.json; no external intake. Commercial release rights audit still outstanding.

## Scale correction (player feedback, 2026-12-01)

The original arbitrary NPC-based heights were inadequate: the table was near shoulder level and the counter dwarfed the merchant. In the corrected manifest, heights are anchored to the plate: debt table 150 px / approx. 0.95 m at y612 (286 px adult), cart wheel 132 px / approx. 1.10 m at y401 (216 px adult at cart, taller in foreground), counter 145 px / approx. 0.90 m at y532 (290 px adult). The intended character statures are preserved at their own depth (0.42 px height change / vertical px). These are artist-calibration estimates; not a world-metre map. Reposition family and scribe around their table/stool; workers on dry lane, stagger the party where necessary; merchant behind the counter. Original plate pixels form precise UV foreground polygons, not additional painted assets. Rescaled handoff items and their endpoints; tools partially concealed by the cart's front, stock and food above counter.

[Corrected scale review](scale_review.jpg) — six representative static frames from 40 compositions (eight branches, five snapshots each), using Godot runtime transforms, texture pixels, alpha bounds, z and polygon UVs. Native graphical animation is not asserted: window unavailable in the testing environment. Verify item/hand continuity and actual F6 after pulling. Previous composition evidence below is retained as historical, rejected-scale evidence.

## QA

- Corrected candidate: Godot 4.7.2 **16597/16597**, 56 combinations, 18 sampled times, actual resolver gates. Additional independent environment-to-human height bounds, depth reference, NPC pose proportions, hero visible adult silhouette heights, exact foreground texture/UV and stock/merchant ordering. Batch 2 **7588/7588**, Batch 3 **8206/8206**. All pass. License inventory: **462/462** registered changed resources, zero errors, eight pre-existing legacy-release warnings.

- Historical original candidate (before player scale rejection), Godot 4.7.2 headless: `godot --headless --path . --script scripts/dev/act2_travel_batch4_smoke.gd` **12350/12350 checks**, 56 real choices × supported rosters, 18 sampled times, four actual availability-gate assertions. Real economics, facts, healing, shieldbond, previous iron, direction, grounded soles, separated party/NPC bounds, branch-specific cels and prop visibility, state unchanged on seek. First pass caught four merchant/knight overlaps; moved merchant off the hero path and recentered the culvert workers on dry ground.
- Original license inventory: **461/461** registered changed resources, zero errors, eight existing legacy-release warnings.
- Existing motion previews: Batch 2 **7588/7588** and Batch 3 **8206/8206** passed on the same revision and engine.
- [Historical composition evidence (rejected scale)](composition_review.jpg): 32 actual-runtime transform snapshots CPU-composited from real textures/resolved rosters, eight representative frames shown. These are offline static reviews, not native graphical screenshots or human playtest. Native motion, audio and hand/prop contacts still await F6 player review.

## Full development deck integration

After the player's instruction to continue, route exactly these eight corrected outcomes in `scenes/dev/act2_southern_road_deck.tscn` via the existing presentation-only player. Keep the same 3 plates, 16 cels, scale references and foreground polygons; do not duplicate the resolver. Gold, HP, actual outcome, artifact IDs and route facts/history are snapshotted before and after presentation, skip/automatic completion and subsequent offer.

- Godot 4.7.2 headless: `godot --headless --path . --script scripts/dev/act2_travel_batch4_deck_smoke.gd` **504/504**, 24 actual outcomes across three party sizes. Actual #9 iron prerequisite, insufficient gold for four paid options, duplicate shieldbond rejection, exact reward/HP/flags and committed fallback. Corrected scale/foreground retained in the integrated movie. Skip and time completion emit once.
- Batch 2 deck **434/434**, Batch 3 deck **349/349**, full southern road **3157/3157**. Seeded XIII result unchanged (Ranger 20.125 HP); exits and native battles tested headless.
- Native graphical review is still pending; the earlier corrected static compositions and motion tests on unchanged inputs remain the evidence for the scale.

No Act I, accepted card art, live campaign, save, combat or balance changes.
