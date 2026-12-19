# Travel 2.80 · Gart recovery

[Godot 4.7.2 Linux run](https://github.com/zampolit73/Misdeal/actions/runs/50481817382) compared qa/gart-280 at 822c31a with main at 5e65ec1. The presentation now eases into range, holds the lunge vector at contact and releases it over recovery. The Ranger closes the apparent gap when targeted by Gart.

Seed 713, controlled first wave clear, nine seconds per sample. K, M, R and J stand for Knight, Mage, Ranger and Jack. Orders tested at each fixed rate were K M R RJ KR KM RM KRJ RMJ KRM RMK MKR KRMJ RMKJ MKRJ. Four additional rendered pairs covered KRJ R KRMJ MKR at 60 FPS. Serialized position, HP and target role traces matched in all 49 pairs (199800 entries). Southern Road 3604, save 484 and roles 338 checks passed. Both capture variants reported resources in use on exit.

| FPS | Peak screen step in px, before → after | Peak in first 0.30 s after contact | Hits with gap over 10 px |
|---|---|---|---|
|30|41.73 → 14.71|14.22 → 11.63|10 → 0 of 105|
|60|39.84 → 7.54|7.22 → 5.92|10 → 0 of 105|
|120|38.87 → 3.79|3.64 → 2.97|10 → 0 of 105|

Peak step measures frame-to-frame origin displacement for Gart and Jack. Sampled attack-side opaque pixels give an approximate silhouette gap, with maximum 16.72 → 2.52 px across 315 contacts. Weapon geometry and continuous visibility are outside this measurement.

Recovery peak increased by more than 0.01 px in 2, 2 and 1 actor/order cases at 30, 60 and 120 FPS respectively. Inspect Gart in RMK without Jack first (2.89 → 4.18 px at 60 FPS, 1.48 → 2.13 at 120). Jack can still overlap Gart during contact.
