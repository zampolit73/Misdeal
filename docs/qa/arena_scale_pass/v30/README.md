# Act II · Enemy melee and lower edge V30 · 2026-12-17

F6 **res://scenes/dev/act2_lunge_v30.tscn**. Compare [V29](../v29/README.md). A melee opponent closes the final diagonal gap during its windup, yielding early to a simultaneous Knight strike. A second reversible offset keeps the pursuit above the bottom edge without moving distant archers. Only isolated visuals changed.

[Code](https://github.com/zampolit73/Misdeal/commit/8748765ee81f1cfce1695db3ff24d461c207bac7) · [Actions](https://github.com/zampolit73/Misdeal/actions/runs/50067654669) · [Linux](https://github.com/zampolit73/Misdeal/actions/runs/50067654669/artifacts/17124382781) · [Windows](https://github.com/zampolit73/Misdeal/actions/runs/50067654669/artifacts/17123757285) (7 days).

Godot 4.7.2, seed 283, formation 0, nine party orders per road. Linux [30](trace-30.log), [60](trace-60.log) and [120 Hz](trace-120.log) replayed 54 headless pairs over 33,556 ticks. Windows [60 Hz](windows.log) ran 18 headless pairs over 9,576 ticks. Selected logs match with printed damage rounded to ten decimal places. Native Linux [1280](1280/capture.log) and [960](960/capture.log) each covered four extra pairs. Road orders Mage/Knight/Ranger and Knight/Ranger/Mage. Granary Knight/Ranger and solo Knight. Campaign and Windows rendering remain untested.

EDGE counts living actor ticks whose projected sprite bounds exceed the 1280×720 design viewport, then lower-edge counts and maximum bottom y. At 60 Hz the road went from 67 to zero and the granary from 256 to zero. Inspect the solo granary medic strike first. Maximum bottom y dropped from 950 to 588. ENEMY and STRIKE test shared opaque pixels during melee damage, not weapon tips. Both versions already passed silhouette contact. The cleaver versus Ranger changed from 93.9 to 61.3 px between projected origins. ROOM and CAPTION remained clean. Before adoption inspect full-speed recovery during simultaneous strikes and the lower boundary when changing targets.

    30 EDGE act2_sack_under_canvas [36, 0] [36, 0] [816, 588]
    30 EDGE act2_sealed_granary [133, 0] [133, 0] [958, 588]
    30 before STRIKE 46 / 46 max 84.0
    30 before ENEMY 33 / 33 max 96.5
    30 before road_cleaver 3 / 3 max 96.5
    30 before royal_deserter_shield 24 / 24 max 89.5
    30 before road_field_medic 6 / 6 max 84.0
    30 after STRIKE 46 / 46 max 84.0
    30 after ENEMY 33 / 33 max 72.0
    30 after road_cleaver 3 / 3 max 62.0
    30 after royal_deserter_shield 24 / 24 max 70.7
    30 after road_field_medic 6 / 6 max 72.0
    60 EDGE act2_sack_under_canvas [67, 0] [67, 0] [811, 588]
    60 EDGE act2_sealed_granary [256, 0] [256, 0] [950, 588]
    60 before STRIKE 46 / 46 max 84.0
    60 before ENEMY 32 / 32 max 93.9
    60 before road_cleaver 3 / 3 max 93.9
    60 before royal_deserter_shield 23 / 23 max 89.1
    60 before road_field_medic 6 / 6 max 84.0
    60 after STRIKE 46 / 46 max 84.0
    60 after ENEMY 32 / 32 max 86.0
    60 after road_cleaver 3 / 3 max 61.3
    60 after royal_deserter_shield 23 / 23 max 86.0
    60 after road_field_medic 6 / 6 max 55.4
    120 EDGE act2_sack_under_canvas [131, 0] [131, 0] [810, 588]
    120 EDGE act2_sealed_granary [502, 0] [502, 0] [947, 588]
    120 before STRIKE 46 / 46 max 84.0
    120 before ENEMY 32 / 32 max 92.3
    120 before road_cleaver 3 / 3 max 92.3
    120 before royal_deserter_shield 23 / 23 max 89.0
    120 before road_field_medic 6 / 6 max 84.0
    120 after STRIKE 46 / 46 max 84.0
    120 after ENEMY 32 / 32 max 85.9
    120 after road_cleaver 3 / 3 max 60.7
    120 after royal_deserter_shield 23 / 23 max 85.9
    120 after road_field_medic 6 / 6 max 56.8

Extract into lunge/ and win30/ for [analysis](checks30.py). [176 PNGs](frames.sha256) verified, including six paired damage samples at both resolutions and 12 subsequent cropped frames per 1280 sample. [Inventory](inventory.log) has eight legacy warnings. Linux sha256:a9e57492378bd1ca437dc9803fecfdd146aa807bbb97b9ad8a4f8d2d80bf1599. Windows sha256:e615cea40d52cfa289edffeb6645b5472b4866f5eea2504152440863884f9614.
