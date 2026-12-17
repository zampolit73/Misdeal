# Act II · Recovery V31 · 2026-12-17

F6 **res://scenes/dev/act2_recovery_v31.tscn**. Compare [V30](../v30/README.md). Isolated preview only. Keep campaign unchanged pending visual approval. V31 smooths visual offsets after enemy melee attacks and direct redirects, caps transitions at 428 px/s and restores simulation positions before advancing. Review the shield returning from the Knight in the granary, then check naturally occurring redirects across other seeds before expanding coverage.

[Code](https://github.com/zampolit73/Misdeal/commit/afa0a2d8b7995a8e8b0e5caf8e8b38be152d2468) · [Actions](https://github.com/zampolit73/Misdeal/actions/runs/50072133262) · [Linux](https://github.com/zampolit73/Misdeal/actions/runs/50072133262/artifacts/17125493816) · [Windows](https://github.com/zampolit73/Misdeal/actions/runs/50072133262/artifacts/17125297597) (7 days).

Godot 4.7.2, seed 283, formation 0, nine party orders per road. Linux [30](trace-30.log), [60](trace-60.log) and [120 Hz](trace-120.log), [Windows 60 Hz](windows.log) headless. Native Linux [1280](1280/capture.log), [960](960/capture.log), 320 verified [frames](frames.sha256). Selected 60 Hz records match across platforms rounding printed damage to ten decimal places. No live campaign or Windows rendering validation. Run [checks31.py](checks31.py) with Linux logs in recovery/ and Windows logs in win31/.

Side 0 is V30, 1 is V31. Step is projected displacement in pixels. Delta is the norm of the change between consecutive step vectors. Compare within each rate over 0.30 s of advancing combat after melee cooldown resets. Standard attacks retained contact and logged damage. No direct target switches occurred in standard fights. Two additional pairs per rate force a shield redirect from Mage to Knight. At 30 Hz those measurements are unchanged.

    30 EDGE act2_sack_under_canvas [0, 0] [0, 0] [588, 588]
    30 EDGE act2_sealed_granary [0, 0] [0, 0] [588, 588]
    30 before STRIKE 46 / 46 max 84.0
    30 before ENEMY 33 / 33 max 72.0
    30 before road_cleaver 3 / 3 max 62.0
    30 before royal_deserter_shield 24 / 24 max 70.7
    30 before road_field_medic 6 / 6 max 72.0
    30 after STRIKE 46 / 46 max 84.0
    30 after ENEMY 33 / 33 max 72.0
    30 after road_cleaver 3 / 3 max 62.0
    30 after royal_deserter_shield 24 / 24 max 70.7
    30 after road_field_medic 6 / 6 max 72.0
    60 EDGE act2_sack_under_canvas [0, 0] [0, 0] [588, 588]
    60 EDGE act2_sealed_granary [0, 0] [0, 0] [588, 588]
    60 before STRIKE 46 / 46 max 84.0
    60 before ENEMY 32 / 32 max 86.0
    60 before road_cleaver 3 / 3 max 61.3
    60 before royal_deserter_shield 23 / 23 max 86.0
    60 before road_field_medic 6 / 6 max 55.4
    60 after STRIKE 46 / 46 max 84.0
    60 after ENEMY 32 / 32 max 86.0
    60 after road_cleaver 3 / 3 max 61.3
    60 after royal_deserter_shield 23 / 23 max 86.0
    60 after road_field_medic 6 / 6 max 55.4
    120 EDGE act2_sack_under_canvas [0, 0] [0, 0] [588, 588]
    120 EDGE act2_sealed_granary [0, 0] [0, 0] [588, 588]
    120 before STRIKE 46 / 46 max 84.0
    120 before ENEMY 32 / 32 max 85.9
    120 before road_cleaver 3 / 3 max 60.7
    120 before royal_deserter_shield 23 / 23 max 85.9
    120 before road_field_medic 6 / 6 max 56.8
    120 after STRIKE 46 / 46 max 84.0
    120 after ENEMY 32 / 32 max 85.9
    120 after road_cleaver 3 / 3 max 60.7
    120 after royal_deserter_shield 23 / 23 max 85.9
    120 after road_field_medic 6 / 6 max 56.8
    FORCED_ROOM act2_sack_under_canvas [[0, 0], [0, 0], [0, 0], [0, 0], [0, 0], [0, 0]] [0, 0] [0, 0]
    FORCED_ROOM act2_sealed_granary [[0, 0], [0, 0], [0, 0], [0, 0], [0, 0], [0, 0]] [0, 0] [0, 0]
    30 return 0 328 step p95/max 16.333 17.121 delta p95/max 16.334 28.834 sum 1015.48
    30 return 1 328 step p95/max 13.346 14.267 delta p95/max 7.138 19.849 sum 637.93
    30 switch 0 20 step p95/max 6.019 13.651 delta p95/max 13.162 16.55 sum 65.43
    30 switch 1 20 step p95/max 6.019 13.651 delta p95/max 13.162 16.55 sum 65.43
    FORCED_ROOM act2_sack_under_canvas [[0, 0], [0, 0], [0, 0], [0, 0], [0, 0], [0, 0]] [0, 0] [0, 0]
    FORCED_ROOM act2_sealed_granary [[0, 0], [0, 0], [0, 0], [0, 0], [0, 0], [0, 0]] [0, 0] [0, 0]
    60 return 0 606 step p95/max 8.167 8.579 delta p95/max 7.374 14.669 sum 516.92
    60 return 1 606 step p95/max 7.133 7.133 delta p95/max 2.06 8.536 sum 342.82
    60 switch 0 38 step p95/max 5.939 9.047 delta p95/max 8.581 10.347 sum 46.21
    60 switch 1 38 step p95/max 5.939 7.133 delta p95/max 7.775 8.442 sum 42.37
    FORCED_ROOM act2_sack_under_canvas [[0, 0], [0, 0], [0, 0], [0, 0], [0, 0], [0, 0]] [0, 0] [0, 0]
    FORCED_ROOM act2_sealed_granary [[0, 0], [0, 0], [0, 0], [0, 0], [0, 0], [0, 0]] [0, 0] [0, 0]
    120 return 0 1159 step p95/max 4.083 4.28 delta p95/max 2.293 7.334 sum 265.18
    120 return 1 1159 step p95/max 3.567 3.567 delta p95/max 0.501 3.803 sum 182.19
    120 switch 0 73 step p95/max 2.766 4.786 delta p95/max 3.665 5.499 sum 25.4
    120 switch 1 73 step p95/max 2.766 3.567 delta p95/max 2.678 4.282 sum 22.8
