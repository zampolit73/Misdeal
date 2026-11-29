# Act II · Golden Harvest 1.1 — Хлеб с короной (F6)

## Scope
User accepted the Golden Harvest 1.0 battle, arena and two human atlases ("все ок. продолжай") on 2026-11-29. Existing sources are retained exactly. This stage adds the playable story event following the mill meeting in the Gateway comic. F6 `scenes/dev/act2_gart_bread_preview.tscn`; default fixture Knight + Ranger, 35 gold, 26 missing HP each. Fullscreen existing scene → actual two native Black & Gold choice cards → result → different consequence page → reset/replay. No Act I pool changes, campaign routing, new checkpoint, or disk writes. No new event animation; native user visual acceptance pending.

**Original art:** `assets/pixel/intro/act2_gateway/gart_mill.webp` directly loaded (Git blob `aa974507a12c8a5210a37e590db3f4905caa1c6e`, SHA256 `aae16fa48709270452a790c50a880b481ad22489349c05ee44007b66d8dadf24`). Both decision artworks are runtime AtlasTexture crops of that same registered image, not repainted variants; the full plate is preserved. Reuse `EventChoicePresentation`, `EventChoiceSkin`, `UI` and existing assets. No new bitmap/shader/dependency shipped by this event.

## Event contract
- `act2_bread_with_crown` standalone RunCardData (art_path intentionally empty pending D168 selection); not in Act I CARD_PATHS/ACT1_CARD_IDS; target is dev-only scene.
- `take_ration`: actual current HP +18 per party hero, capped at effective maximum. No gold change. Forecast lists the true summed healing, result actual credited HP per hero.
- `pay_for_family`: −15 gold, no HP change, disabled with <15 gold. Stable event outcome is stored in RunState.event_outcomes, context derives family_helped and grain_source_lead = three_yards_miller_witness. This is a lead to a witness (not a confirmed origin or documentary receipt); consequence screen reads the real branch. A later river event «Хлебная ведомость» can consume the context; not yet implemented. Prices/heal are provisional and not a fundamental campaign rebalance.
- Both choices are exclusive; an unselected/invalid/duplicated input changes nothing. No castle fact, archive unlock, restoration-map progress or new persistent fields. F6 checks inactive save/memory/archive paths and absence from live pool before resetting or resolving.

## QA
Godot 4.7.2 headless, actual RunState + native EventChoicePresentation: **69 passed, 0 failed**, no runtime errors in final run. Four fixtures: solo no gold, duo pay, trio near-full heal, trio exact funds/full HP pay. Checked original texture reference, choice availability, actual HP/gold, caps, exact cost, duplicate inputs, story outcome and consequence navigation, no active card, persistent paths empty, Act I pool unchanged.
`godot --headless --path . --script res://scripts/dev/act2_gart_bread_smoke.gd`.
Native GPU/visual review, full II act persistence and subsequent river story remain open.

1.3 linked mode reuses this exact scene, rule and source with the post-battle party; no fixture reset in linked mode, no replay at individual event, one exit via «К итогу». Standalone default remains unchanged, original 69/69 regression passes. See [linked route QA](../act2_golden_harvest/README.md#linked-f6-route-13).
