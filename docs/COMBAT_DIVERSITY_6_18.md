# Last Battery 6.18 — natural campaign wall-clock and memory profile

2026-12-08. **Clean candidate lifetime confirmed locally; frame/startup gate still open.** Parent d4485b5 (6.17). No main merge, no live Battery admission, no gameplay or production-loader change.

## Exact remote receipts

Downloaded ZIPs and matched their advertised SHA-256 and revision before recomputing the independent verifiers:
- 6.16 [actual natural pilot](https://github.com/zampolit73/Misdeal/actions/runs/48060574986), 5b85fe2: 15/15 clean, three natural wins, two rejections, ten no-offer. This is a different observation from local 6.16 (two wins), not an exact RNG replay.
- #162 [5.11b](https://github.com/zampolit73/Misdeal/actions/runs/48062803289), fc76fdf: warmed candidate 30/30 clean, 13 wins, 17 no-offer, 286 checks; legacy 15/15 semantic, six wins and nine no-offer, exit diagnostics remain. Three native shards and aggregate still pending when checked. No #162 promotion.

## Bounded comparison

The exact new disposable debug script permits headless and X11, with independent legacy (ordinary loading), single-scene warm, and boot arms. Boot uses 12 real destinations (not the old trial alias). Only the driver appends the candidate before the first deal; normal Main/selection/combat/reward/checkpoints/legacy RNG remain. Native driver additionally waits for the transition veil to release and uses viewport root mouse motion/press/release with exactly one actual button signal for natural offer, target combat, reward and Continue; the ordinary prefix retains signal-based QA input. Native is **not yet measured**. No real player profile can activate this gate.

Measure Godot monotonic time to first eligible Main New Game action (includes autoload work, not a physical human response), end-to-end process and native frame-post-draw wall intervals (headless draw omitted, synthetic), wall time until process exit including 2s QA drain, Linux child peak RSS via fresh Python launcher, sampled Godot static memory, and completed transition phases. Fixed-fps simulation doesn't represent hardware FPS. Report frame intervals over 50/100 ms; a fast script step alone is not the full-frame gate. Probe only; do not activate a loader in F5 based on this.

Four fixed role/seed cases per arm, initial pilot before phase instrumentation. All 12 semantic routes valid: single and boot 8/8 strict clean, two natural wins each and two no-offer each; legacy 4/4 semantic with lifetime warnings, one win and three no-offer. No exact replay claim. Boot preparation all within 1.180 ms in this pilot, no out-of-scope transitions. Ranges:

| Arm | Main first action | Max individual process interval | Peak whole-process RSS | Strict clean |
| --- | --- | --- | --- | --- |
| Legacy | 459–662 ms | 299–566 ms | 469–518 MiB | 0/4 |
| Single | 463–709 ms | 467–568 ms | 370–417 MiB | 4/4 |
| Boot | 2401–2604 ms | 305–466 ms | 370–410 MiB | 4/4 |

Independent phase follow-up (Knight 29602 choose all three arms): all three routed to actual VI Battery, won, reward and Table Continue. Warm arms strict clean; legacy lifecycle warnings. Each recorded 21 completed swaps. A fourth boot spot, Knight 29602 reject, natural VI offer chose Iron Wall and resolved with real Continue, strict clean. Both boot phase spots (choose/reject) met the script budget. In boot choose the worst loading wall-time was 46.933 ms (Main), instantiation 13.080 ms (Table), add_child including recursive ready **244.826 ms Kennels, 204.342 ms Last Battery, 186.864 ms Table**. Single choose highest loading wait 469.481 ms, worst ready 195.550 ms; legacy choose highest loading wait 718.523 ms, worst ready 303.481 ms. Boot removes cold script compile stalls but not incoming scene construction/ready stalls; no arm met full process budget. Memory advantage is observed, not guaranteed cross hardware or route; startup cost is material. Need phase-specific ready investigation, not simply globally adopting boot.

[Compact receipts](qa/combat_diversity_618/performance_receipts.json) preserve measured metrics, raw log SHA, diagnostic and outcome summaries, including four deliberately rejected verifier mutations. GUT exact profile isolation 9/9, 116 assertions. Existing strict verifiers keep warm required by default; explicit legacy comparison permits only lifetime diagnostics, never runtime errors. New workflow compares three isolated arms with four predeclared native routes incl known VI rejection, and reports raw phase/press/host evidence. It is a measurement experiment, not a release gate; inspect natural offer coverage and full-frame misses separately.

## Next

Observe exact X11 native performance/target outcomes and #162 aggregate; investigate incoming ready work in Table, Kennels and Last Battery (split art/decode, UI setup, units and initial draw; avoid speculative changes or broad preloading). Optimize and remeasure the measured hot path before deciding production loading strategy. Existing F6 review route diversity610:battery_registered_table remains intact. Owner card art approval and release rights remain, no live list admission, main 46.
