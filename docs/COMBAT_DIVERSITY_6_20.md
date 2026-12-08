# Last Battery 6.20 — measured preparation UI construction

2026-12-08 · draft #163. [Evidence](qa/combat_diversity_620/evidence.json). Baseline 6.19a 6597060 (source 02cd83d); same Godot 4.7.2 local headless host. No change to battle rules, approved art, role sprites, save schema, live candidate admission or scene loader.

## Implementation and measurements

Build the explicit-geometry preparation Controls detached, then mount the CanvasLayer **before** constructing the live HUD. Only the production adapter selects this path; the existing QA planning pilot still builds mounted as before. No deferred readiness, no skipping a control or hiding cost: mount and HUD time are included in planning_build. Full detached build was rejected: 13 live HUD labels gained 2–5px height. Hybrid mounted snapshot matches all 64 controls (positions, sizes, anchors, text, focus, visibility and mouse filters); new GUT also checks choice items and spinbox values. Native visual parity still needs exact new revision captures.

| Actual natural route (boot, same inputs) | Planner build 6.19 → 6.20 | Battery add_child + ready | Process maximum (whole route) |
|---|---:|---:|---:|
| Knight 29602 VI | 42.091 → 8.580 ms | 195.748 → 131.083 ms | 379.996 → 406.548 ms |
| Mage 29604 VIII | 44.068 → 8.823 ms | 157.186 → 118.524 ms | 473.249 → 381.944 ms |

Other battles in these routes: Kennels 48.843→28.777, Bone Shepherd 68.496→18.563, Court 39.933→9.062ms. Five paired repeated mounted/hybrid microbench samples (exclude first cold pair): median 35.799→8.308ms (all geometry equal). Both natural full terminal dictionaries exactly equal, 105 checks/arm, clean exits, actual reward and Main Continue. Peak RSS 378764→378936 and 420392→420980 KiB. Small-sample wall timings, not hardware FPS. Full process budget still fails; largest intervals from outgoing Event/Table and class selection, not isolated Battle planning. No global loader switch.

Local GUT 34/34 (1026 assertions) across combat HUD, planner, HUD v2, result and Battery resource tests; canonical stage four exact boot cases 80/80 strict clean incl win layouts, loss/Last Deal, reject. Existing workflow triggers the new exact revision on planner/test changes (native two natural and two canonical cases). Native rendering of 6.20 not run locally. Reuse unchanged 6.14 native canonical reference only as prior evidence, not new visual PASS.

## Loader and remote evidence

Cold actual Travel PackedScene minimal load-only in three fresh processes per arm (no warm, no instantiation): direct 3/3 clean, single background **without subthreads 3/3 with 13 ObjectDB retained each**, legacy subthreads 3/3 with 13–14. Reject no-warm single as lifetime fix; no need broad pilot. The existing narrow warm-single/boot mode remains QA-only. Do not weaken strict warning gates.

- #162 official [48062803289](https://github.com/zampolit73/Misdeal/actions/runs/48062803289) all six jobs green. Output artifact 16171651914 digest/revision verified, **complete results dictionary exactly equal** independently reassembled three raw archives from 6.19a. 30/30 actual strict native, 12 wins, 18 none, 435 checks, 78 presses, 60 captures. No production/owner/rights clearance.
- 6.19 [48068588316](https://github.com/zampolit73/Misdeal/actions/runs/48068588316) exact headless artifact 16172087690 independently digest/revision and unchanged staged verifier: 46/46 GUT (1274), 80/80 stage clean. Native jobs still queued at checkpoint.
- 6.18 [48065538942](https://github.com/zampolit73/Misdeal/actions/runs/48065538942) first raw native boot Mage 29604 artifact 16171469210 verified exact 3b5c67e. Actual ordinary prefix plus natural VIII Battery win, 6 real pointer presses, reward and both Continue, 26 transitions, no engine diagnostics. Software X11 peak RSS 742524 KiB, process/draw max 1.102s, process p95 85.506ms; full wall-frame gate fails on this runner. Not a target PC benchmark. Other arms pending.

## Handoff

Arena content is functional in the isolated canonical and natural candidate; preserve the approved arena/role design and ×1.35. F6 exact route: `diversity610:battery_registered_table`. Owner dedicated card review, native 6.20 capture parity, bounded production loading performance/lifetime and rights gate remain before ordinary-deck admission. Main 46 unchanged; stacked draft 47, Battery still off-deck. Next inspect exact native results and largest remaining transition intervals; keep systemic performance separate from arena's content acceptance and do not restart completed tactical/art work.
