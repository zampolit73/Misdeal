# Act II · Sight lines V28 · 2026-12-17

F6 **res://scenes/dev/act2_sight_v28.tscn**. Compare both grain roads with [V27](../v27/README.md). The absolute depth of HealthLeader is 2 during combat, behind living sprites. Names, bar depth and the original visibility rules remain intact. Only a targeted crossbowman adjusts his final approach within 158 project pixels of the Knight. Strip the last correction before updating V27 and ease it out after a target change. No campaign edits.

[Code](https://github.com/zampolit73/Misdeal/commit/78c66770ad9a6e7e4c60ce11b11d95995196fd2a) · [Actions](https://github.com/zampolit73/Misdeal/actions/runs/50046741759) · [Linux](https://github.com/zampolit73/Misdeal/actions/runs/50046741759/artifacts/17112961234) · [Windows](https://github.com/zampolit73/Misdeal/actions/runs/50046741759/artifacts/17111926565) (7 days).

Godot 4.7.2, seed 283, formation 0, nine party orders per road. [30](trace-30.log), [60](trace-60.log) and [120 Hz](trace-120.log) matched simulation state in 54 Linux pairs over 33,556 ticks. [Windows](windows.log) matched 18 pairs at 60 Hz over 9,576 ticks. Probe records match across systems rounding printed damage to ten decimal places. Native Linux [1280](1280/capture.log) and [960](960/capture.log) include full-party tick 280 and two extra post-draw captures per granary replay at crossbow damage.

LINES pairs are active line ticks, ticks crossing another fighter's opaque pixels per line/fighter pair, then those also drawn above that actor by z order. Samples use centerlines and alpha >= 0.5, not antialiased edges. STRIKE tests silhouette contact at damage, not sword tip identity. First granary hit visibly closes the gap. At 60 Hz the remaining six without overlap are four cleaver, one medic, one shield. Review these next. ROOM allied and medic probes and Knight caption drift remain zero.

    30 LINES act2_sack_under_canvas [1248, 1248] [279, 279] [279, 0]
    30 LINES act2_sealed_granary [4308, 4327] [924, 855] [924, 0]
    30 before Knight swings 46 touch 32 crossbow 11 crossbow touch 3 max distance 87.1
    30 after Knight swings 46 touch 40 crossbow 11 crossbow touch 11 max distance 87.1
    60 LINES act2_sack_under_canvas [2328, 2328] [542, 542] [542, 0]
    60 LINES act2_sealed_granary [8391, 8429] [1739, 1624] [1739, 0]
    60 before Knight swings 46 touch 32 crossbow 11 crossbow touch 3 max distance 89.1
    60 after Knight swings 46 touch 40 crossbow 11 crossbow touch 11 max distance 89.1
    120 LINES act2_sack_under_canvas [4630, 4630] [1058, 1058] [1058, 0]
    120 LINES act2_sealed_granary [16603, 16680] [3484, 3236] [3484, 0]
    120 before Knight swings 46 touch 33 crossbow 11 crossbow touch 4 max distance 86.7
    120 after Knight swings 46 touch 40 crossbow 11 crossbow touch 11 max distance 86.7

Extract V27 into angle/, V28 into sight/ and Windows into win28/. Run [checks](checks28.py) and [RGB verification](verify28.py). [56 stills](frames.sha256), [four clips](clips.sha256) verified including both baseline RGB hashes. [Inventory](inventory.log) has eight legacy warnings.
