# Act II · Knight reach V29 · 2026-12-17

F6 **res://scenes/dev/act2_reach_v29.tscn**. Compare [V28](../v28/README.md). Both grain roads, seed 283 and formation 0. The isolated stage restores the previous projection before easing the cleaver or medic toward the Knight and adjusting stacked shield contacts. No live scene, damage, hit time or target selection changes.

[Code](https://github.com/zampolit73/Misdeal/commit/aa947d3b3037e82c93966068342a183ab7b02f04) · [Actions](https://github.com/zampolit73/Misdeal/actions/runs/50059664525) · [Linux](https://github.com/zampolit73/Misdeal/actions/runs/50059664525/artifacts/17120706095) · [Windows](https://github.com/zampolit73/Misdeal/actions/runs/50059664525/artifacts/17120665704) (7 days).

Godot 4.7.2. Linux [30](trace-30.log), [60](trace-60.log) and [120 Hz](trace-120.log) replayed nine orders per road in 54 headless pairs over 33,556 ticks. [Windows](windows.log) matched 18 headless pairs at 60 Hz over 9,576 ticks. Compare selected record types with damage rounded to ten decimal places. Native Linux [1280](1280/capture.log) and [960](960/capture.log) each cover four extra pairs. Use the road with Ranger/Mage/Knight and solo Knight, granary with Ranger/Mage/Knight and Mage/Knight/Ranger.

STRIKE records the Knight damage signal, projected delta, silhouette contact (any shared sample with alpha ≥ 0.5) and damage. Test all contacts, then inspect the six changed poses because silhouettes alone do not identify sword tips. The first shot in each series is the first post-draw capture. The next twelve are 400×300 crops at 60 Hz for 1280 only. The isolated scene does not test the live campaign or Windows rendering.

All 46 Knight damage events per rate now have silhouette contact versus 40 in V28. The native granary second shield hit now shows sword against helmet. No allied overlap, leader overdraw or Knight caption drift in these cases. Next review enemy attacks, especially the cleaver against the Ranger at 93.9 projected pixels versus 74.6 logical at 60 Hz. Campaign unchanged.

    30 LINES act2_sack_under_canvas [1248, 1254] [279, 271] [0, 0]
    30 LINES act2_sealed_granary [4327, 4357] [855, 801] [0, 0]
    30 before Knight swings 46 touch 40 crossbow 11 crossbow touch 11 max distance 87.1
    30 after Knight swings 46 touch 46 crossbow 11 crossbow touch 11 max distance 84.0
    road_cleaver ['76.7', '12.0', '0'] ['48.0', '12.0', '1']
    road_cleaver ['46.4', '70.0', '0'] ['46.4', '36.0', '1']
    road_cleaver ['73.9', '12.0', '0'] ['48.0', '12.0', '1']
    road_cleaver ['73.9', '12.0', '0'] ['48.0', '12.0', '1']
    road_field_medic ['37.1', '75.4', '0'] ['37.1', '38.0', '1']
    royal_deserter_shield ['8.1', '85.9', '0'] ['48.0', '25.2', '1']
    60 LINES act2_sack_under_canvas [2328, 2338] [542, 519] [0, 0]
    60 LINES act2_sealed_granary [8429, 8471] [1624, 1523] [0, 0]
    60 before Knight swings 46 touch 40 crossbow 11 crossbow touch 11 max distance 89.1
    60 after Knight swings 46 touch 46 crossbow 11 crossbow touch 11 max distance 84.0
    road_cleaver ['76.7', '12.0', '0'] ['48.0', '12.0', '1']
    road_cleaver ['47.2', '69.5', '0'] ['47.2', '36.0', '1']
    road_cleaver ['75.7', '12.0', '0'] ['48.0', '12.0', '1']
    road_cleaver ['75.7', '12.0', '0'] ['48.0', '12.0', '1']
    road_field_medic ['37.0', '75.4', '0'] ['37.0', '38.0', '1']
    royal_deserter_shield ['10.8', '85.4', '0'] ['48.0', '25.6', '1']
    120 LINES act2_sack_under_canvas [4630, 4650] [1058, 1019] [0, 0]
    120 LINES act2_sealed_granary [16680, 16790] [3236, 3035] [0, 0]
    120 before Knight swings 46 touch 40 crossbow 11 crossbow touch 11 max distance 86.7
    120 after Knight swings 46 touch 46 crossbow 11 crossbow touch 11 max distance 84.0
    road_cleaver ['76.7', '12.0', '0'] ['48.0', '12.0', '1']
    road_cleaver ['46.8', '69.7', '0'] ['46.8', '36.0', '1']
    road_cleaver ['76.6', '12.0', '0'] ['48.0', '12.0', '1']
    road_cleaver ['76.6', '12.0', '0'] ['48.0', '12.0', '1']
    road_field_medic ['37.2', '75.3', '0'] ['37.2', '38.0', '1']
    royal_deserter_shield ['8.9', '85.7', '0'] ['48.0', '25.3', '1']

Extract into reach/ and win29/ for [analysis](checks29.py). [Frame hashes](frames.sha256) include 176 PNGs. [Inventory](inventory.log) records eight legacy warnings. Linux sha256:94c95989363f267f4ecfc44f4c601917799d01ea56e8c7141f19c7d214e1d22c. Windows sha256:d2f0db4bbf1a60b55ca2d37119f0dcfe62268dca6896f453bf30a2687c7dbab9.
