# Combat Readability · QA pilot

Open F6 QA Hub. The first case compares the two ranged heroes.

- **Act I → Battle → Last Bell («Последний звон»)**: choose a trio or
  Mage + Ranger, or compare each solo. Mage raises the existing staff;
  the violet beam is replaced by a crystal release and local cinders
  at real impacts (including splash victims). Ranger holds existing
  bow draw cels, then shows one short wood-and-feather shaft already
  at the hit and small local release flecks. No delayed flight, aim
  bracket or flash crossing the arena. Knight's feedback is unchanged.
- **Act II → Battle → Gart XIII (placement)**: the boss appears in wave II.
  Look for Gart's existing axe poses with a planted body lean: weight
  back before the strike, then a sharp forward downstroke and recovery.
  There is no ground ring. Small marks under victims still indicate real
  HP loss only. Compare at 1×, ideally on his second strike: the first
  charged attack need not have a cooldown-driven tell.
- **V** toggles the pilot in the same battle, including while fighting.
  Replay via F9; use speed 1×. Ordinary campaign battles do not attach the
  preview. Other roles’ contact sparks, UI, audio and battle rules still work.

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
both actual QA Hub routes and V in each. It also checks the fixed sole,
left-facing anticipation and downstroke, target loss and V cleanup. Ranged
checks include the actual release cels and anchors, no B beam, real-only
splash marks, same-frame damage and expiry (89/89).
Native A/B captures use actual F6 encounters at 1280×720: Last Bell
with each ranged hero solo, and Gart wave II. Player acceptance remains open.
