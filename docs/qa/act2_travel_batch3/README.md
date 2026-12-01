# Act II · Cinematic Travel Batch 3 — forest candidate

Isolated F6 `scenes/dev/act2_travel_batch3.tscn`; Z/X event, arrows choice, 1/2/3 party size, Q/E exact roster, P pause, R replay, H labels. Real catalog options resolved once in memory. The original candidate was isolated; see the integration update below. No economy, campaign, combat or save changes.

| Event | Outcome | Staging |
|---|---|---|
| #16 Лесная доля | share / reserve | Foreman gestures, separate grain on the table is exchanged for the carter's actual carrying cel; reserve alone has payment. |
| #20 Охотничий навес | rest / shelter | Same hunter rises and gestures. Paid rest uses exact prior Act I living kneel/rise cels, never death. Shelter gives the mother and child a distinct seated pose and replaces the separate bundle. |
| #21 Костёр без знамён | escort / hire / pass | Escort shows provisions and pack-checking poses; hire shows payment and a guide gesture; pass does neither. Fire is anchored in the painted stone ring. |

NPCs use authored pose transitions rather than an invented continuous NPC gait. The fire has bounded luminance flicker, not a claim of new flame frames. The hero group waits clear of the area of action and exits on a signed route. Rest happens at the clear shelter-side roadside, not a bed animation. Escort depicts the pair preparing to depart, not a new recruited combatant.

## Source / generation

Original ImageGen production assets, 2026-12-01, using only these exact approved internal references at `3baef38224e5e888d471b9380aac8b30cb8421f6`:

- `assets/pixel/act2_southern_road/cards/act2_forest_share.webp` blob `538588b90ad90829184825d23293a0af508f602e`
- `assets/pixel/act2_southern_road/cards/act2_hunter_shelter.webp` blob `9dd094d3ecc752762cd3cc664e4452b6aa46101d`
- `assets/pixel/act2_southern_road/cards/act2_no_banners_fire.webp` blob `1e431229718e492f07f01152d3dacf15428d73ef`

Prompt set: three original wide, empty 16:9 fixed side-view plates preserving each card's exact visual world, muted finely clustered HD pixel art, adult human scale, open right-side walk lane, no actors/UI/baked movable props. #16 autumn rain forest, amber lantern canvas canopy and loaded wagon; #20 primitive branch-and-canvas lean-to, bench and cold ring; #21 twilight oak, distant mountain, damp forest clearing and cold stone ring. Three genuinely transparent 3×2 six-asset sheets matching identities and fabrics: grain foreman ledger/offer, carter idle/carry, grain sack/table; hunter sit/stand cup, mother/child standing/seated, bedding/fire; ex-soldier sit/offer, runner standing/packing, provision sack/fire. Entire silhouettes/boots, clean gutters and no labels or grids. Exact generated pixels archived as six lossless WebPs. No external assets.

Reproduce runtime crops with `python tools/art/pack_act2_travel_batch3.py`. Measured actual alpha component bounds (the generated sheets do not conform to a rigid half-sheet cut), preserve alpha; three 1280×720 plates and 18 isolated cels. Existing batch1 purse and Act I living poses are reused, no duplicate source. Registry exact SHA-256 and credits. Commercial release review still outstanding.

## Observed QA

Godot 4.7.2 headless `godot --headless --path . --script scripts/dev/act2_travel_batch3_smoke.gd`: **8206/8206 checks**, 49 actual outcome × party configurations, 14 time samples apiece. Checks exact resolved gold, HP, flags, actor roster and original grounded cels; signed direction; actual alpha bounds of waiting heroes outside NPC zone and each other; paid rest cels only at rest; genuine prop/pose differences; no mutation on seek. Shared Batch 2 data-source hooks regression: **7588/7588** (63 cases). These motion tests preceded full-deck routing.

[Composition evidence](composition_review.jpg), 42 CPU composites from actual Godot runtime sprite transforms, texture pixels and depth; final review shows one frame per outcome. Corrected fire contact, family shelter placement and hero spacing for resting cels. These are static/offline compositions, not native GPU screenshots or a human playtest. Native animation continuity, sound and hand/prop contact remain for the player's review.

## Full-deck integration update · 2026-12-01

Exact candidate connected after the player's instruction to continue. `godot --headless --path . --fixed-fps 60 --script scripts/dev/act2_travel_batch3_deck_smoke.gd`: **349/349**, 21 real outcome / party-size combinations with exact resolved cost, healing, flags, living kneel, unsupported path fallback, gold gate, one completion on skip or timeout, stable next offers and no mutation by presentation. Previous batch deck smoke **434/434**; full southern road deck smoke **3157/3157** with previous XIII result (Ranger 20.125 HP). No asset changes. Player assent to proceed is not an independent native graphics or human playtest report.
