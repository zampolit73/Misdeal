# Travel 2.82 · Opening path and pursuit

[Godot 4.7.2 Linux run](https://github.com/zampolit73/Misdeal/actions/runs/50520940988) compared 39006ef on qa/gart-282 with 4f6d58c. During wave two the mage temporarily leaves room for Jack crossing from behind. The detour fades between 0.32 and 0.86 s. Lethal hits blend from their impact point into pursuit over 0.025–0.36 s. Other strikes retain their previous timing.

Repeated the [2.80 matrix](gart_recovery.md) at three fixed rates, plus rendered KRMJ, RMKJ and RMK at 1280 × 720 and 30 FPS. All 48 pairs matched on 191430 serialized position, HP and target role entries. Southern Road, save and roles passed 3604 + 484 + 338 checks. Capture processes on both sides warned of resources still in use at exit. Windows and full campaign play were outside this test.

| FPS | KRMJ peak hidden share of Jack | Frames ≥30% | RMKJ peak Gart step in px | RMKJ peak second difference in px/frame² |
|---|---|---|---|---|
|30|67.1% → 25.1%|4 → 0|6.10 → 5.23|4.65 → 2.53|
|60|71.3% → 27.3%|9 → 0|3.19 → 2.66|1.29 → 1.37|
|120|71.3% → 18.6%|18 → 0|1.57 → 1.30|0.62 → 0.67|

Jack's mask metric covers living frames and respects draw order. Partial overlap remains. Gart measurements use 0.40 s following the Knight kill, including the end of the blend. Peak step fell at each rate despite a small increase in the second difference at 60 and 120 FPS. The maximum sampled gap across 315 impacts stayed at 2.52 px. Peak bite intersection stayed at 11.1% across 64 bites. Both 2.81 follow-ups are covered.
