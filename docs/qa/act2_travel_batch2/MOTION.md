# Travel II Batch 2 — layered F6 candidate

Playable presentation candidate, not visual acceptance or campaign integration. Use
`scenes/dev/act2_travel_batch2_motion.tscn`: Z/X event, arrows outcome, 1/2/3 party size,
Q/E exact party, P pause, R replay, H hide labels. Real in-memory resolver, no save I/O.
All nine outcomes use their genuine costs, healing and flags. Preceding #9 iron
choice is actually resolved for restore_iron. Original cards, full Act II deck,
batch 1, Act I, campaign and saves unchanged.

| Event | Outcomes | Visible staging |
|---|---|---|
| #10 Чужая койка | rest / help | Open cottage with visible bed; helper takes purse and gives linen/herbs. Help uses the carter's tying pose and blanket on the stationary handcart (no false sliding of cart or standing NPC). |
| #11 Жернов в тишине | restore / restore_iron / buy / pass | Purse or exact smith iron, miller work pose, rotating gear, locally animated upper stone surface and falling flour only on repair. Buy transfers food; pass leaves machine still. |
| #14 Рыбачья коптильня | meal / boat / pass | Fish platter offer, or rope release, sequential party boarding, actual two rowing poses, common boat/hull/passenger displacement. Pass keeps ferry tied. |

## Source, prompts and reproducibility

Original generated bitmap inputs from built-in ImageGen, 2026-12-01, using these
exact approved internal card references in main at `9e07eff8c06577922a6aa61bf47440864ef1be0b`:

- `assets/pixel/act2_southern_road/cards/act2_borrowed_bed.webp` — blob `0f2020bacc83b8ce93cf15642fb3c0e6434c3bf8`
- `assets/pixel/act2_southern_road/cards/act2_silent_millstone.webp` — blob `2477e40e4588ee8922743a8a85e1893bbe065002`
- `assets/pixel/act2_southern_road/cards/act2_fisher_smokehouse.webp` — blob `9c7eb028c97acc0d5968200e7b09958f7c308a95`

Prompt set (production constraints): wide 16:9 fixed side-view clean cinematic plates in the
exact reference's detailed autumn HD pixel-art style; cottage/open door/visible bed and
open road; mill's stone base, timber, masonry, open left floor, clear gear area; smokehouse
with uninterrupted wooden quay and empty water for the ferry. No baked actors/UI/text.
Three alpha sheets: same card NPC identities, consistent full-body scale and feet;
3×2 isolated poses and props. Carter idle, rope tying, offer, handcart, blanket, linen/herbs.
Miller seated, stand/offer, working on hopper, gear, stone and meal. Fisher idle, offer,
kneel/untie, platter, rope, chimney smoke. Separate broadside left-bow boat with three
benches for four passengers, and two authored seated rowing poses based on the generated
fisherman sheet. No outside art references. The mill sheet contains an unused stone,
because the clean plate already has a coherent upper stone; its surface is animated in place.

Eight intact lossless source WebPs: `assets/source_archive/act2_travel_batch2/`.
`python tools/art/pack_act2_travel_batch2.py` derives the 1280×720 plates, trimmed isolated
alpha sprites, and foreground hull mask on the **identical** boat canvas. Trim thresholds
remove isolation noise; mill grid lines excluded by crop margin. The two rowing poses
use explicit boot anchors so an oar cannot become a fake sole. The exact original
purse and iron textures are referenced from batch 1, not duplicated. The local mill
shader and deterministic flour particles are original project code, not imported VFX.
Rights registry: PROJECT-ORIGIN; no third party intake; release review still outstanding.

## Observed verification

Godot **4.7.2**: `godot --headless --path . --script scripts/dev/act2_travel_batch2_motion_smoke.gd`
— **7588/7588 checks**, zero failures. 63 actual outcome×party combinations, 14
time samples each. Includes genuine healing and cost, prior iron choice, grounded
HD actors, actual alpha bounds outside protected action zones, non-overlapping waiting
silhouettes, direction from signed motion, repair-only gear/stone/dust state, shared
boat/hull transform, boat-bound driver and party, no passenger walk/shadow at sea,
and no state mutation by seek/replay.

[Offline composition proof](composition_review.jpg): frames derived from Godot's actual
layer positions, texture sizes, pose choices and alpha masks. 72 composites created;
inspected scene/outcome contact sheets, corrected the rower anchor and passenger positions.
These are static CPU composites, **not** native GPU/window captures or a player playtest;
the mill surface shader is not reproduced in the CPU composite. Native graphical display
could not be opened in this environment, so on-screen animation continuity, the shader
appearance, handoff contact and sound remain for F6 player review. NPC animation is
authored pose switching, not a full continuous NPC walk cycle.

License inventory: DEV; **403/403** registered, **0 errors**, 8 existing legacy release-review warnings.

Next: inspect F6, then integrate the exact accepted candidate with the full F6 deck
after user visual feedback. No campaign/saves changes.

## Full F6 deck integration · 2026-12-01

After the player's instruction to continue, the exact layered films are routed by the already resolved outcome and actual party in the isolated full deck. The player adapter displays the actual summary at arrival, supports the native Continue button and automatic 9.6-second completion, and emits completion once. Failed prepare falls back to the next offer without re-resolving the event. No sources, choreography, game rules, campaign or saves changed. The independent motion scene remains available.

`godot --headless --path . --script scripts/dev/act2_travel_batch2_deck_smoke.gd`: **434/434**, 27 real deck card/outcome/party routes; includes previous smith choice, conditional and affordability gating, exact costs/heals/facts/roster, auto and skip, one completion, stable next offers and unsupported-presentation fallback. Full deck smoke: **3157/3157**, seeded route 713 defeated Gart, Ranger 20.125 HP. Native visual feedback still pending. Next proposed forest packet #16/#20/#21 (7 outcomes).
