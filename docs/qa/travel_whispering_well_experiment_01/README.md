# Travel Experiment 01 — Whispering Well A/B

**Status:** isolated F6 candidate. Not integrated into production and not artistically approved.

## What is compared

- **A — Current:** the exact current road_v5.gd film for whispering_well / rescue_gold, trio party, canonical Well Mage recovery preview enabled.
- **B — Experiment:** the same film, original 1280×720 plate, foreground, well-rim occlusion, Mage recovery atlas, authored actor poses, routes, handoff, outcome patch, title and narration. Only two presentation changes are tested:
  1. a more deliberate camera push that holds through the Mage's emergence, then returns to the current framing;
  2. one restrained, low-ground mist layer behind the heroes and original foreground.

No generated/repainted art, new character poses, gameplay state, outcome, card, save, routing, duration or production script changes. The effect is deterministic and follows the film's local clock.

## Open in Godot

1. Check out qa/travel-whispering-well-experiment-01.
2. Open scenes/dev/travel_whispering_well_ab_preview.tscn.
3. Press **F6** at 1280×720.

Controls: **A** current, **B** experiment, **Space/P** pause, **R** replay, **Esc** finish, **H** hide the developer toolbar. The A/B switch keeps the same timeline position, so the exact handoff can be compared without replay drift.

The bottom caption uses the existing authored outcome text. The developer toolbar is outside the production UI and can be hidden with H.

## Native evidence

The branch workflow captures A and B at 0.65, 1.15, 2.50, 3.22, 3.55, 4.18, 5.12 and 6.20 seconds at native 1280×720. It also creates comparison_contact.png (A left / B right).

## Acceptance boundary

This is a visual proposal only. The user decides whether B is better. Until then, keep this branch separate; do not merge, add the experiment to the live allowlist, or alter any production Travel route.

## Latest validation

- Godot 4.7.2 native A/B capture: passed, 16/16 frames at 1280×720, Actions run 49255297391, artifact ID 16734754107.
- GUT 9.7.1: passed in PR smoke run 49255307298.
- A/B contact sheet is included in the native artifact as comparison_contact.png.
- B remains an unapproved visual proposal. Do not merge or wire it into production before owner review.
