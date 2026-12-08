# Last Battery 6.23 — committed-party Travel assets and native diagnosis

2026-12-08 · draft #163 · baseline b3c4cfe · Godot 4.7.2. [Exact receipts](qa/combat_diversity_623/evidence.json).

## Scope and actual bottleneck

On the existing natural Knight VI / Mage VIII runs, `ash_rest` uses only two humans, no Jack. Temporary isolated phase instrumentation showed living-pose preparation 76.5/61.1 ms, rear preparation 88.7/0.3 ms (cache already warm in Mage), Ranger side preparation 45–54 ms. Camp and rescue previously built all four living rows; rear walk built all three human roles even when only one or two were present. Build only committed party rows, including Jack only if actually recruited/present. Validate all original low atlas cels and unallocated rear PNGs; retain existing HD/fallback, immutable per-film rows, existing rear cache and legacy all-role `build()`. Reconfigure can fill missing roles; no new global cache. Road, camp, rescue, relic and inherited ritual/final use the selected rear roles. No authored assets, positions, action rules, normal loader, deck, saves or RNG changes.

## Exact cold pair

Eight real fresh film configurations, 16 clean headless processes, baseline and candidate exact logical/HD texture digests, bounds, sizes and 80 sampled actor states (including reseek). Each expands the same film to a trio and eligible dog, then restores original party; initial state exact. Rejected Jack does not appear even with conflicting incoming flag.

| Case | Living rows now | Rear rows now | Configure before → after, ms |
|---|---:|---:|---:|
| Camp Knight | 2 | 2 | 362 → 332 |
| Camp Mage | 2 | 2 | 402 → 207 |
| Camp solo | 1 | 1 | 277 → 142 |
| Rescue duo | 2 | 2 | 292 → 224 |
| Jack recruited | 2 | 1 | 244 → 193 |
| Jack refused | 1 | 1 | 190 → 207 |
| Road duo | — | 2 | 238 → 149 |
| Relic solo | — | 1 | 168 → 143 |

Single measurements, not guaranteed speedup (refused Jack slower). Exact scope reduction, not whole-atlas decode elimination. Actual Knight/Mage instrumented living preparation 71.1/37.6 ms, rear 89.3/5.3 ms; some cost shifted because earlier films now build only their required rows. Final uninstrumented same terminal dictionary as both previous arms, 105 checks per arm, two wins/Continue, clean. Baseline → candidate-instrumented → final process maxima Knight 351→350→375 ms, Mage 394→326→359 ms; RSS 379236→376708→377156 and 420496→418264→417944 KiB. Full 50ms gate FAIL; final wall time also varied (10.60→10.30→11.37 s, 11.31→11.10→12.60 s). No target GPU FPS claim.

## Regression and exact native evidence

- Six direct smoke families: 621 contexts / 88,981 checks; same six actual-live router families: 466 / 10,288; actor HD 24 / 1,887; GUT 2/2 / 470. All exit 0 and no engine diagnostics. Five Python startup-diagnostic unit tests pass.
- [6.20 exact workflow](https://github.com/zampolit73/Misdeal/actions/runs/48071094410) all five jobs success. Independent raw Mage VIII X11 boot run 96 checks / 6 actual presses, win/Continue, clean; with previously verified canonical + Knight total 180 checks / 24 presses / 14 canonical captures. Software native max process 1206 ms remains beyond target.
- [6.21 exact workflow](https://github.com/zampolit73/Misdeal/actions/runs/48079358282) originally failed solely on X11 V-Sync capability warning; original native processes exit 0, independent raw verification 9 films / 81 identical sampled states, CPU seek median reduction 84.0–93.9%. No subsequent native Mage step executed.
- [6.22 exact workflow](https://github.com/zampolit73/Misdeal/actions/runs/48081429432) originally failed on the same X11 warning. Exact raw replay passes all 10 headless and 10 X11 fresh overlay cases, no runtime diagnostics; subsequent live step did not execute in that run.
- Both original workflows remain recorded failed. Shared strict verification admits only one exact V-Sync warning/source pair between the Godot and software Mesa llvmpipe OpenGL startup banners, X11 only. Raw logs and admitted warning preserved; late/duplicate, headless, wrong source/renderer and other diagnostics including leaks rejected. New workflow exact party allocation check in both renderers; native new revision pending.

## Acceptance boundary and next

Arena mechanics/art candidate remain functionally proven (75/75 original tactical gate, B/A, ×1.35). F6 `diversity610:battery_registered_table` remains registered; off-deck. Main 46, stack 47. Dedicated card owner approval, rights/provenance baseline (older pinned ancestor missing in shallow local checkout), packed export and actual target-hardware review remain. Do not equate a software-renderer startup limitation or global Travel preparation with an arena defect; no further tactical/art redesign without evidence. Whole-frame stalls are real and remain unresolved. If pursuing systemic performance further, measure whole HD WebP decode and scene preparation independently, then decide based on target hardware rather than promoting the warm QA loader or widening its global cache. No merge or live deck admission.
