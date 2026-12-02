# Physical Cards C — tactile pass 1.2

Date: 2026-12-02

## Scope

Advance the already selected C direction (physical game cards) without treating the C2 Tarot face as final. C2 remains the provisional common face while the shared runtime behavior is refined.

## Runtime changes

- `PaperStock` now exposes a restrained lower/right paper edge and shared shadow.
- Hover/focus raises the printed layers by 7 px, scales them to 1.018 and leans toward the cursor (maximum ±0.014 rad).
- Press compresses the card to 0.986 and sinks it by 2 px.
- Shared choice cards keep their Button hitbox stationary; only decorative layers move.
- Event cards delegate to the same physical motion helpers.
- Table cards retain the original two-offer layout and deal animation, with cursor-directed lean and a short press response.

## Protected behavior

No illustration, card ID, source copy, reward, price, economy, event result, selection/confirmation signal, hidden-card state or save data was changed. The existing C2 art is not replaced.

## Verification

- Updated `tests/unit/test_unified_card_system_v1.gd` for stationary hitbox, hover tilt, stock shadow, press compression and reset.
- Updated `tests/unit/test_event_choice_vnext.gd` for shared event motion.
- Extended `scripts/dev/d289_table_ds3_smoke.gd` to check Table hover/press/reset.
- Godot 4.7.2 GitHub Actions are the verification gate after push. Native F5/F6 visual acceptance by the player remains open; headless checks do not replace it.
