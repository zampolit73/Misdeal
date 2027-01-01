# Gallows Volley V2 · 1 January 2027

Compare with `e46b80478ee4c12645b941fc432323df9b77ffec`. The [V1 painting and owner decision](gallows_volley_v1.md) still apply. The new Godot shader is original Misdeal code. The registered plate, the original gallows fallback, the D337 card, actor art, audio and combat data are unchanged. The profile still supplies the mist and firelight masks.

Only the encounter plate selects `gallows_wind.gdshader`. A bone archer's attack starts a right-to-left gust on the local presentation clock. A 1.2 s interval between gusts prevents the second arrow from restarting the pendulum. The pause, finish and static controls retain the ordinary backdrop lifecycle. The front archer's HP bar, team marker and leader move clear of the rear skull when their lanes converge. The leader then points to the front archer's shoulder. Other encounters use the default leader origin.

## Reproduce

Use the V1 protocol on two imported checkouts at the base and candidate commits. Select **B --gallows on both**. The A switch selects the historical floor, not the V1 baseline. For the alternate capture use the same movie options, with resolution 960×540 and `--small --alternate`. Give each capture a fresh profile. Compare the corresponding `fight.jsonl` files with `cmp`.

Native Godot 4.7.2, GL Compatibility, Mesa software renderer, 60 Hz, seed 713. Ranger, Knight, Mage and Jack against the skeleton and both archers. The scene, actors, order and clock are identical within each pair. The review recorder also logged bar positions after drawing. For a repeatable geometric check, count frames with both archers alive where the lower archer's 58×7 bar extended 15 px to the left for its badge intersects the upper archer's 37×34 head region at local (−21, −62), in 1280×720 canvas coordinates. This measures a protected rectangle, not opaque sprite pixels.

| Formation | Samples | Hits | Victory sample | Overlap V1 → V2 |
| --- | ---: | ---: | ---: | ---: |
| Standard 1280×720 | 877 | 31 | 838 | 535 → 0 |
| Alternate 960×540 | 802 | 28 | 763 | 240 → 0 |

Both pairs have identical state and damage logs, including frame numbers, positions, HP, survival and animation state. At sample 307 the badge clears the rear face. On the unobstructed 1280×720 plate capture, RGB rows 360–719 match byte for byte. Review the paired movie `Misdeal_Gallows_V2_AB.mp4` at 4 s for the first volley, 11 s for the close view and 17 s for the alternate formation.

## Regression checks

- `tests/unit/test_living_arenas.gd` covers the two shot signals, coalescing, pause, static mode, end of battle, reopening the old plate, stacked and separated HP lanes, and battle outcomes with motion on and off.
- `scripts/dev/arena_scale_pass_smoke.gd` checks source pixels and routing, including both formations and legacy gallows.
- `scripts/dev/combat_planning_campaign_smoke.gd` covers 22 encounters, party sizes, fallback and wave handoff.

For rollback revert the V2 changes together. Keep the V1 plate registration. Release package review remains a separate step.
