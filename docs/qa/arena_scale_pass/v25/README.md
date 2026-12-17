# Act II · Hero spacing V25 · 2026-12-17

F6 `res://scenes/dev/act2_flank_v25.tscn`. Compare tick 200 of each full-party fight against [V24](../v24/README.md). The isolated scene reuses the V17 approach around ranged allies without binding the archer lanes. The shield can turn toward an exposed caster. Captions track projected poses and the stationary medic retains the joined V24 allocator. No edits to the campaign, weather, sprites or combat rules.

ROOM columns are [before,after] totals across parties. Columns 1–3 count overlapping Knight/Ranger, Knight/Mage and Ranger/Mage silhouettes per combat tick. A single shared sample at alpha ≥ 0.5 counts. Columns 4–6 count ticks with medic name vs another body or ring, medic bar vs body, and medic block vs other captions. These are geometry checks, not a judgment of attack reach or animation quality.

| Hz | Encounter | Hero pair ticks V24 | V25 | Medic checks V25 |
|---|---|---:|---:|---|
| 30 | act2_sack_under_canvas | 478 | 34 | 0 / 0 / 0 |
| 30 | act2_sealed_granary | 1239 | 258 | 0 / 0 / 0 |
| 60 | act2_sack_under_canvas | 925 | 60 | 0 / 0 / 0 |
| 60 | act2_sealed_granary | 2423 | 489 | 0 / 0 / 0 |
| 120 | act2_sack_under_canvas | 1865 | 128 | 0 / 0 / 0 |
| 120 | act2_sealed_granary | 4903 | 987 | 0 / 0 / 0 |


Remaining issues at 60 Hz: the granary has 293 Knight/Mage and 196 Knight/Ranger pair ticks. Start with the full party and Knight/Mage duo (129 and 127 Knight/Mage ticks respectively). On the road 59 of 60 remaining ticks come from Mage/Knight/Ranger order. At tick 200 the Knight name can drift left near the Ranger HP bar. Check caption ownership and melee reach when returning from the far lane. No Ranger/Mage overlap in any tested run.

[Code](https://github.com/zampolit73/Misdeal/commit/15b4aa8264ef9fd33577b71285168a7a42430538) · [CI](https://github.com/zampolit73/Misdeal/actions/runs/50027193275) · [Clips and stills](https://github.com/zampolit73/Misdeal/actions/runs/50027193275/artifacts/17103506102) (7 days). Archive sha256:38fbd0c7d69b69fb709dd63521199de7013c79c561299996d51e307ba772cca5.

Godot 4.7.2 Linux. Seed 283, formation 0, nine party orders per room. 54 headless pairs matched over 33556 ticks at [30](trace-30.log), [60](trace-60.log) and [120 Hz](trace-120.log). Checks include HP, slot targets, contacts, actions, positions, completion and floating text, its anchor and fade clock. Caption lane offsets can change. The F6 menu opens both cards and returns. See [1280](1280/capture.log) and [960](960/capture.log) for full party native replays. No Windows verification.

[48 stills](frames.sha256) and [four lossless clips](clips.sha256) verified. Formation frames match at both sizes. Both clips include visible motion changes. The first 108 frame pairs per encounter cover 3.6 seconds at 30 fps. Min/max y are bounds of RGB differences (720/0 means none). Counts use any channel difference above 8 out of 255. Peak is a zero-based frame index. Run [verification](verify25.py) with the extracted archive in flank/.

```
sack_under_canvas min_y 233 max_y 553 frames >8 107 peak 107 pixels 30831
sealed_granary min_y 228 max_y 553 frames >8 107 peak 62 pixels 41000
```

[Development inventory](inventory.log) records remaining legacy warnings.
