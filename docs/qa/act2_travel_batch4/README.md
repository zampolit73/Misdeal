# Act II · Cinematic Travel Batch 4 — roadside trade candidate

Standalone F6 `scenes/dev/act2_travel_batch4.tscn`: Z/X location, arrows real choice, 1/2/3 party size, Q/E exact roster, P pause, R replay, H captions. Real isolated catalog resolution with normal gold, HP, facts and artifact state; no production deck routing yet. These are 9.6 s staged motion candidates, not fully authored continuous NPC walk/hand animation.

| Event | Outcome | Staging |
|---|---|---|
| #23 Долговая доска | list / redeem | Scribe writes on his book, rises with paper; a single copy on list. Redeem alone pays 9 gold and changes the family's pose to receiving the record. |
| #25 Подрядчик с клеймом | tools / supplies / pass | Paid toolkit handoff (8 gold), or exact previous smith iron handed to the foreman, or no transfer. Supplies uses a real prior #9 iron resolve in the preview; it remains unavailable without that fact. |
| #26 Соль за муку | food / gear / pass | Merchant weighs grain, offers a parcel or shield pendant only for the chosen purchase; food costs 6 and heals 17 per hero, gear costs 18 and grants the actual shieldbond artifact (ЦЕПЬ ЩИТОНОСЦА); pass retains gold and stock. |

Three 1280×720 environment plates and 16 independent RGBA layers (no baked actors). Relative scales and soles calibrated against the scene ground, cart, stool and counter. Approved HD heroes reused, leftward approach and rightward exit with original directional walk cels. No new hero pose, no simulated transfer of an artifact outside the resolver. NPC pose changes are discrete, and small item position tracks represent the handoff; native hand contact and continuity remain for player review.

## Source and packing

Original ImageGen production assets generated 2026-12-01 exclusively against the exact approved internal cards in `32485c9fe5f54c20b8ce08f284d71179b31d6177`:

- `assets/pixel/act2_southern_road/cards/act2_debt_board.webp` blob `26703fc4cab531651555502d5773f4d074f55a0a`
- `assets/pixel/act2_southern_road/cards/act2_marked_contractor.webp` blob `89d022d295f27736dc2210cd101bf22d5fb9e96f`
- `assets/pixel/act2_southern_road/cards/act2_salt_for_flour.webp` blob `96baac91ce2ad1cb3fb151c095ededb0461f96c0`

Generation prompt set (internal refs only): empty wide 16:9 side-view debt cottage, tally board/stool/table and mud road; stone culvert, wooden empty tool cart and autumn hills with clear road; river market, canopy and empty counter beside a level walkway. Muted brown and grey, fine HD pixel texture, adult human-scale architecture, no NPCs/UI on backgrounds. Three six-element genuine alpha sheets using the same faces and fabric: seated/upright scribe, waiting/relieved family, ledger and parchment; foreman idle/accept, contractor idle/offer, tools and iron; merchant weighing/food/pendant, stock, satchel and shield pendant. Retain full feet, clean gutters, no labels. Six lossless source WebPs archived. Unused sheet ledger and newly drawn iron intentionally not packaged; exact prior iron and purse are reused from batch 1. The contractor offer is mirrored during packaging to maintain facing.

Reproduce crops: `python tools/art/pack_act2_travel_batch4.py`. Alpha threshold and measured gutters, native source pixels retained as lossless WebP. Exact file hashes in THIRD_PARTY_ASSETS.json; no external intake. Commercial release rights audit still outstanding.

## QA

- Godot 4.7.2 headless: `godot --headless --path . --script scripts/dev/act2_travel_batch4_smoke.gd` **12350/12350 checks**, 56 real choices × supported rosters, 18 sampled times, four actual availability-gate assertions. Real economics, facts, healing, shieldbond, previous iron, direction, grounded soles, separated party/NPC bounds, branch-specific cels and prop visibility, state unchanged on seek. First pass caught four merchant/knight overlaps; moved merchant off the hero path and recentered the culvert workers on dry ground.
- License inventory: **461/461** registered changed resources, zero errors, eight existing legacy-release warnings.
- Existing motion previews: Batch 2 **7588/7588** and Batch 3 **8206/8206** passed on the same revision and engine.
- [Composition evidence](composition_review.jpg): 32 actual-runtime transform snapshots CPU-composited from real textures/resolved rosters, eight representative frames shown. These are offline static reviews, not native graphical screenshots or human playtest. Native motion, audio and hand/prop contacts still await F6 player review.

No Act I, accepted card art, live campaign, save, combat, balance or full test-deck routing changes. Next: native F6 review; after instruction to continue, opt in these exact eight branches using the existing presentation-only player.
