# Act II · Red Sails battle art V5 · 2026-12-16

Owner approved the Market and False Receipt V5 studies and the daylight quay as the Act II art reference. [Project inputs and generation record](https://github.com/zampolit73/Misdeal/blob/cb445593ac0294a603921f9dd1c4e72c364bbf7e/docs/qa/arena_scale_pass/v5/README.md). The battle files are exact copies of the 1280×720 WebPs from 712318366c160bc2b347c719b45361f7a05e2519. Registry entry act2-red-sails-battle-v5. No new external components. Existing licensing and release gates remain in effect.

| Encounter | Runtime raster under assets/pixel/battle/arenas/act2_southern_road | SHA-256 |
|---|---|---|
| act2_closing_market | closing_market_v5.webp | c6e5f8d0c4fe13d774b03bf848544307637dff2c33f8345a34cfc7a23bd3935b |
| act2_false_receipt | false_receipt_v5.webp | 966c4a107358dd2f48aa53226db1087f6eb525f84cc6b32d95ecf3af03aaa6f3 |

The live campaign and F6 both use act2_red_sails_battle.gd. The standalone travel illustrations and unrelated tier fallbacks retain their original artwork. The market screen crops the new awning using the same coordinates and scale. Preserve its lift, the existing F6 motion toggle and the receipt objective. No combat data, positions, camera, sprites or timings changed. Theatre V4 stays in separate review.

Godot 4.7.2 headless, 60 fixed FPS. Run scripts/dev/act2_red_sails_smoke.gd and scripts/dev/arena_scale_pass_smoke.gd with --script in isolated data directories. 74/74 and 77/77 passed. A separate local run compared decoded runtime pixels to the approved previews, checked the screen lift and second wave and forced early book recovery. All four exported sprite layers (five actors each, planning and 2.3 s) matched the approved review byte for byte. The Red Sails smoke drains remaining audio on exit. [Dedicated V5 native run](https://github.com/zampolit73/Misdeal/actions/runs/49655391648) is on the review revision. Check the hanging screen at the gate and the dock posts in the integrated campaign. No release build.

Next visual comparison covers Broken Signpost and White Dust. Keep the clear floor, hand-painted materials and a distinct local light source. Preserve the chalk road's brightness.
