# Act II · Shield angle V27 · 2026-12-17

F6 **res://scenes/dev/act2_angle_v27.tscn**. Compare the full party at tick 280 with [V26](../v26/README.md). A reversible lateral step moves the shield away from the column between a ranged ally and an approaching Knight. Limit the step to 32 px and use up to 8 px of remaining reach toward the Knight. The opponent returns smoothly when either contact ends. The V26 approach and caption placement still own all other actors. No live scene edits.

[Code](https://github.com/zampolit73/Misdeal/commit/a7db5ceb1bc36d3f5ccf86d41508c8fe08ad9d60) · [Actions](https://github.com/zampolit73/Misdeal/actions/runs/50043699661) · [Linux archive](https://github.com/zampolit73/Misdeal/actions/runs/50043699661/artifacts/17110018362) · [Windows archive](https://github.com/zampolit73/Misdeal/actions/runs/50043699661/artifacts/17109513605) (7 days).

Godot 4.7.2, seed 283, formation 0, nine party orders per road. Linux [30](trace-30.log), [60](trace-60.log) and [120 Hz](trace-120.log) matched simulation state in 54 pairs over 33,556 ticks. [Windows](windows.log) ran 18 headless pairs at 60 Hz over 9,576 ticks. Compare log records after rounding damage to ten decimal places to account for float formatting. Native captures are Linux only at [1280](1280/capture.log) and [960](960/capture.log).

SPACE first pair counts shield/hero pair ticks under 28 px apart horizontally and under 110 px vertically, second pair counts any shared opaque sample. These include weapon and cape pixels. STRIKE records projected offsets and any silhouette contact at the Knight damage signal. This does not identify a blade tip. ROOM retains the V26 checks for allied pairs and medic captions. CAPTION checks Knight name drift over 8 px.

At 60 Hz near-column pair ticks fell from 1273 to 416, while any shared ink was essentially flat (2056 to 2058). Shield contact at damage was 24/25 in both runs. The granary leader line still crosses the Knight near tick 280. Next isolate that connector and inspect the crossbow strikes without shared ink. Campaign unchanged.

    30 SPACE act2_sack_under_canvas [201, 75] [355, 357]
    30 SPACE act2_sealed_granary [465, 144] [727, 727]
    30 before Knight swings 46 touch 32 shield 24 shield touch 23 max distance 86.8
    30 after Knight swings 46 touch 32 shield 24 shield touch 23 max distance 87.1
    60 SPACE act2_sack_under_canvas [379, 141] [662, 669]
    60 SPACE act2_sealed_granary [894, 275] [1394, 1389]
    60 before Knight swings 46 touch 32 shield 25 shield touch 24 max distance 89.1
    60 after Knight swings 46 touch 32 shield 25 shield touch 24 max distance 89.1
    120 SPACE act2_sack_under_canvas [744, 277] [1271, 1279]
    120 SPACE act2_sealed_granary [1775, 544] [2717, 2727]
    120 before Knight swings 46 touch 33 shield 24 shield touch 23 max distance 86.3
    120 after Knight swings 46 touch 33 shield 24 shield touch 23 max distance 86.7

Extract V26 into clearance/, V27 into angle/ and Windows into win27/. Run [checks](checks27.py) and [RGB verification](verify27.py). [Stills](frames.sha256) and [clips](clips.sha256) cover the full party, 141 frames per clip. Visible differences use a channel delta above 8. Peak frame is zero-based.

    sack_under_canvas min_y 308 max_y 494 frames >8 5 peak 140 pixels 3998
    sealed_granary min_y 149 max_y 509 frames >8 25 peak 129 pixels 10238

Linux sha256:79032ea41315ed3e4eb643f6bc28e849e668a5b1150f4a3ba522690a3436f0f0. Windows sha256:94c66ef2bfa27898c58348dce95180dcba8994704b8ba7b021053df536c31fc2. See [inventory](inventory.log) for legacy warnings.
