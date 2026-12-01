# Act II · Cinematic Travel Batch 7 — gate approach candidate

Standalone F6: `scenes/dev/act2_travel_batch7.tscn`. Z/X location, Left/Right outcome, 1/2/3 party size, Q/E roster, P pause, R replay, H interface. Presentation only: actual catalog/model resolver in isolated state, no saves, at the initial candidate stage the full development deck had 18 locations / 48 films; subsequent integration is documented below.

| Card | Real outcomes | Staging |
|---|---|---|
| #40 Two wagon seats | carters / witnesses | Only the selected pair approaches the steps and sits inside the existing wagon. Other pair remains roadside; exact plate post/step in front of seats. |
| #41 Last lodging | rest / help / pass | Actual 7 gold and capped +24 HP, or 5 gold for shelter_open; paid rest shows living kneel/rise (not death) in courtyard, help shows family entering the inn; pass leaves family waiting. |
| #42 Rope under the bridge | repair / crew / path | 9 gold for maker's work; real earlier #25 tools purchase (8 gold, road_crew) for the crew, who carry and fit material; alternate path is pointed out without repair material. The board is staged at the work area, not a claim of fully animated bridge reconstruction. |
| #45 Gart's last offer | evacuate / stay | 8 gold for transport/carters; separate cart with seated carters, prepared for transport (stationary, no unsupported self-propelled motion). Stay leaves our party with carters and Gart stands aside. |

## Scale and composition

- #40 visible wheel 137 px / approx. 1.30 m, ground y480, depth slope .45; passengers' seated scale follows wagon floor plane rather than their raised sprite anchor.
- #41 large inn doorway 408 px / approx. 2.90 m, threshold floor y537, slope .30. Wider and asymmetric party formation (rank 1 -5 px, rank 2 -42 px) for broad living poses; doorway foreground masks sample the exact plate.
- #42 lower bridge upright 190 px / approx. 2.15 m, floor y470, slope .43.
- #45 second wagon wheel 135 px / approx. 1.30 m, floor y430, slope .40. Wounded pair in front of parked wagons; seated pair occluded by real cart side. Stay immobilizes the route after approach.

These are artistic physical estimates at the photographed plate depths, not engineering measurements. No arbitrary uniform downsizing to fit a crowded shot. Depth-aware NPC grounded anchors, exact plate UV masks, approved HD heroes, separate branch-only purse/cart/plank. Authored pose switching and interpolated positions (not continuous skeletal acting).

[Static composition review](composition_review.jpg): 20 selected frames from 50 static CPU composites of actual Godot layer transforms, textures, Z order and plate UV masks. All ten branches shown. This is not a native rendered video.

## Source and packing

Exact approved internal refs from main `0b4b0ae394f775c07407f7e5e017f4a6d0f8f499`, unchanged:

- `assets/pixel/act2_southern_road/cards/act2_two_wagon_seats.webp` blob `b56ed7e742b40978303618950606087aa5afa42b`
- `assets/pixel/act2_southern_road/cards/act2_last_lodging.webp` blob `de8d090f9ea8675a1631f42772614dd6433375ea`
- `assets/pixel/act2_southern_road/cards/act2_rope_under_bridge.webp` blob `7ed95d79c6e6600a7e680991536b079bc6a091ae`
- `assets/pixel/act2_southern_road/cards/act2_gart_last_offer.webp` blob `456753772d8da0c89460ad06841e5bd8111f418e`

[Production brief](PROMPTS.md). Eight original ImageGen outputs preserved as lossless WebP in `assets/source_archive/act2_travel_batch7/`. Runtime 4x1280×720 plates / 24 isolated alpha cels in `assets/pixel/travel/act2_batch7/`. Regenerate: `python tools/art/pack_act2_travel_batch7.py` (central aspect crop; no anisotropic stretch; threshold near-zero alpha and measured grid gutters). Two lodging variants (coin exchange featuring additional payer, seated family with inconsistent members) retained in archive/packed directory but deliberately not staged. Previously registered purse, cart and living HD kneel/rise reused; no external intake. Release rights audit remains outstanding.

## QA / handoff

- Godot 4.7.2 headless `godot --headless --path . --script scripts/dev/act2_travel_batch7_smoke.gd`: **17485/17485**, 70 real outcome/party combinations across 17 samples; exact outcome, HP, cost, flags, real #25 tool gate and insufficient gold, environment calibration, sole contact, direction, disjoint wait silhouettes, foreground UV and branch-only props, no mutation on seek. Earlier 137 / 39 / 3 failures in crowded formations corrected by route spacing, not stature reduction.
- Batch 6 integrated-deck regression: **804/804** (27 cases, zero failures).
- License inventory: 558/558 registered changed resources, zero errors, eight pre-existing release warnings.
- Native visual review open: movement interpolation, hand-to-prop contact, seating and occlusion, actual doorway entry, crew placement and stay framing. No display/GPU window available in this environment. Act I, campaign, combat, rules, balance, cards and saves unchanged.

The subsequent continue command authorized integration (below). Do not count "continue" as native playtest evidence.


## Full development deck integration

`scenes/dev/act2_southern_road_deck.tscn` selects the exact Batch 7 profile only for its ten actual outcomes via the existing shared player: 22 locations / 58 films total. Source art, motion profiles and standalone F6 remain unchanged.

- Godot 4.7.2: `godot --headless --path . --script scripts/dev/act2_travel_batch7_deck_smoke.gd` **843/843**, 31 cases (ten outcomes × three party sizes plus alternate crew prerequisite). Real #25 tools and #9 iron → #25 supplies, all paid-choice boundaries, capped healing, exact facts, real roster, branch-only seats/poses/props, stay route, exact foreground, no state mutation during presentation, invalid-film fallback, single automatic/skip exit.
- Standalone Batch 7 **17485/17485**, 70 cases; Batch 6 deck **804/804**, 27 cases; full route `act2_southern_road_deck_smoke.gd` **3157/3157**, natural control route through XIII with unchanged Ranger 20.125 HP.
- Native visual review still open; headless tests do not prove hand-to-prop contact, poses and animation continuity in the rendered game. No Act I, campaign, cards, combat, rules, balance or saves changed. Next: early #5/6 standalone candidate.
