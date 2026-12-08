# Last Battery 6.22 — selected Travel overlay loading

2026-12-08 · draft #163 · baseline 15f58c4 / Godot 4.7.2. [Raw-source and local receipts](qa/combat_diversity_622/evidence.json).

## Measured bottleneck and correction

Temporary local-only phase probes separated synchronous PackedScene load, instantiation, ready data/film/chrome. First actual Travel cold load cost 222 ms (Knight candle seller) / 524 ms (Mage moon seal); instantiation itself was tiny. All eight V5 film scripts were eagerly preloaded regardless of the chosen ID, even for legacy and generic battle travel. Change only the existing overlay: resolve the explicit approved ID allowlist to one script path, load it synchronously, use that film's existing inherited clocks/cue constants. Keep original configure, fallback, subviewport, cross-dissolve, narration, input and finish. Unused panorama preload removed (actual panorama still comes from data). No async compilation, broad boot warming, resource lifetime cache, new art or progression change. Raw export presets use all_resources; actual packed release not rerun.

## Exact cold comparison

Twenty fresh local headless processes (one eager-reference and one candidate per case; alternating). Same probe, same actual overlays and triplet plus Jack. All start without cached film scripts. Old overlay load admits all eight; new overlay load admits zero; mounted candidate admits exactly selected film and its inherited dependencies (1–4), zero for generic battle travel/direct V4. Six sampled states per case incl reseek: exact captions, actor positions/scales/flip/visibility/z and frame pixel digests for all eight films; legacy snapshots compare narration/clock. All 20 clean, no additional renderer or human visual claim.

| Overlay | Cold load + instantiate + ready before → after, ms |
|---|---:|
| Forge | 722 → 566 |
| Merchant | 609 → 431 |
| Road | 495 → 390 |
| Camp | 754 → 529 |
| Relic | 568 → 565 |
| Ritual | 553 → 445 |
| Final | 605 → 533 |
| Rescue | 643 → 525 |
| Ordinary battle travel | 498 → 389 |
| Direct V4 | 542 → 289 |

One observation per case, median relative saving 21.4%; 0.6% relic change is noise-scale. These are wall preparation durations, not FPS. All eight full existing live Catalog→Router→Travel smokes **554 contexts, 12,403 checks, 0 failures**, each exit 0 and no engine diagnostics. Includes actual [pause, cue timing, finish, V4] regressions. Missing Smith HD atlas in disposable checkout still falls back (2/2); source restored. Strict new verifier also rejects an artificially eager candidate, changed pose and absent case. Import clean; new exact headless/X11 CI workflow queued on push.

## Real campaign passes, remaining global performance

Instrumented natural headless first full overlay (load + instantiate + ready): Knight 393→272 ms, Mage 772→500 ms. Later peaks still significant (ash_rest especially); some later first-family loads cost more. Two actual same seed boot winners VI/VIII, 105 checks per arm, full terminal dictionaries identical before, after and final uninstrumented code, strict clean reward/Continue. Whole process max instrumented 396→415ms / 776→504ms. Final uninstrumented 388/463ms, wall 10.352/11.713s. Small sample; don't claim every frame or every campaign faster. No ordinary loader switch or live deck admission.

## Remote independent evidence

- 6.18 [48065538942](https://github.com/zampolit73/Misdeal/actions/runs/48065538942) all twelve jobs green. All raw ZIP SHA/revision verified (eight in 6.21, four here). For each of Knight choose/reject, Mage choose, Ranger no-offer reject, full terminal dictionaries equal across legacy/single/boot, total 489 checks, 45 actual presses. Both warmed arms all eight clean; legacy all four retain objects (including the new Knight choose 134). All full-frame software gates fail; boot script budget passes all four, single does not. Do not mistake semantic job success for lifetime acceptance.
- 6.20 [48071094410](https://github.com/zampolit73/Misdeal/actions/runs/48071094410) prior exact headless 47/47 +80 stage. Newly verified canonical loss 16175242599 and win 16177551110 (44 checks, 11 presses, 14 original stage PNGs, clean), natural Knight VI actual win 16176209034 (40 checks, 7 presses, clean, reward+Continue), all exact raw SHA/revision and original verifiers. Knight software max 1.078s, peak 703328 KiB. Native Mage pending at checkpoint; 6.21 paired-native in progress. Stage captures present, not new human visual approval.

## Handoff

Arena itself functional; preserve approved B arena/A roles/×1.35, exact F6 `diversity610:battery_registered_table`. Main 46, #162 staged 47, Battery off ACT1_CARD_IDS. No deck/ordinary loader promotion. Next examine measured actual camp/rescue ready paths (living pose atlas/first allocations, especially ash_rest) rather than repeat already-proven arena mechanics or simply move stalls into other phases. Owner dedicated card, global ordinary loader performance/lifetime and licensing remain; inventory still fails locally on absent pinned historical ancestor in shallow clone, not rights clearance. Latest native/packed/human validation separate.
