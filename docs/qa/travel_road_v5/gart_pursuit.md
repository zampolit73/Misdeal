# Travel 2.81 · Pursuit and bite spacing

[Godot 4.7.2 Linux run](https://github.com/zampolit73/Misdeal/actions/runs/50483038651) compared 0d4859c on qa/gart-281 with c92e2a2. Gart now recovers from a fixed impact point after lethal strikes. Jack uses the current projected boss position after both resting offsets have been resolved. The foreground constraint keeps the bite near the edge of Gart's silhouette.

The [2.80 matrix](gart_recovery.md) ran at 30, 60 and 120 FPS. Three extra rendered pairs used KRMJ, RMK and KRJ at 60 FPS (1281 × 720 capture, cropped). All 48 pairs had identical position, HP and target role traces (197100 entries). Southern Road, save and roles passed 3604 + 484 + 338 checks. Capture processes still reported resources in use on exit on both sides.

| FPS | RMK Knight kill, peak step over 0.30 s in px | Path length in px including impact | Peak Jack/Gart intersection at bite |
|---|---|---|---|
|30|5.83 → 5.01|35.56 → 28.11|33.3% → 10.5%|
|60|4.18 → 2.80|34.29 → 26.32|44.8% → 11.1%|
|120|2.13 → 1.40|31.94 → 26.30|38.6% → 10.5%|

Across 64 bites the mean share of sampled Jack pixels in occupied Gart cells fell from 15.24% to 8.45% (4 px cells, alternate pixels, alpha ≥ 0.6). This estimates contact area independently of draw order. Minimum horizontal origin separation at bite was 57 px. Sampled gap stayed below 1 px at every bite and below 3 px for all 315 impacts.

Remaining observations include Jack passing behind Mage on the initial KRMJ approach (nine frames at ≥30% occlusion over the video in both builds). Some individual recovery steps rose, including RMKJ at 30 FPS from 5.83 to 6.10 px. The maximum full-sequence step over both actors at 60 FPS rose from 7.54 to 7.64 px. No Windows or live campaign validation in this pass.
