# Combat Readability · QA pilot

Open F6 QA Hub. Choose a trio or Knight + Ranger for the first case.

- **Act I → Battle → Last Bell («Последний звон»)**: existing Knight and
  Ranger wind-up poses follow the legal cooldown window; the original
  contact/release poses coincide with the actual damage. Knight shows one
  short contact stroke, or a distinct spark when an armored target actually
  mitigated damage. Ranger shows small floor brackets on the current target
  during aim and only a short terminal arrow mark at impact.
- **Act II → Battle → Gart XIII (placement)**: the boss appears in wave II.
  A dashed circle follows the current eligible target during the cooldown
  window. The solid impact rim uses the true radius and the saved primary
  location; small ticks mark only opponents that actually lost HP. To see
  the rim, let the party close with Gart instead of fast-forwarding.
- **V** toggles the pilot in the same battle, including while fighting.
  Replay via F9; use speed 1×. Ordinary campaign battles do not attach the
  preview. Existing contact sparks, UI, audio and battle rules still work.

This is intentionally not a new projectile simulation. The authoritative
attack applies damage immediately, so no arrow arrives after the victim
has reacted. Effects and pose samples do not create RNG calls or change HP,
cooldown, hit-stop, target, movement, unlocks or save contracts. The wind-up
is revocable: if the original AI loses the target/range, it disappears
rather than promising an attack. A fully charged first hit may have no
lead time in the original fight. No atlas, third-party art or plugin added.

## Checks
```sh
godot --headless --path . --script res://scripts/dev/combat_readability_smoke.gd
godot --headless --path . --script res://scripts/dev/combat_planning_campaign_smoke.gd
godot --headless --path . --script res://scripts/dev/act2_southern_road_deck_smoke.gd
```

The focused smoke compares same-seed A/B damage, cooldown, hit-stop and RNG;
checks real Gart splash at the inclusive range boundary, off-range and
friendly exclusions, correct authored poses and immediate HP loss, expiry,
both actual QA Hub routes and V in each. Godot 4.7.2: focused 56/56.
Native framebuffer and human motion acceptance remain open.
