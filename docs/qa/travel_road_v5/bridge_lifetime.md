# Travel 2.12 — exit after the bridge

Godot 4.7.2 · 2026-12-15 · follow-up to Travel 2.11 and [F5 lifetime 14.4](../anti_slop_demo_readiness/F5_LIFETIME_14_4.md).

## Diagnosis

[Control run](https://github.com/zampolit73/Misdeal/actions/runs/49554988326) on Linux with Xvfb and software GL reproduced the original exit diagnostics. The route through the bridge back to Table reported 10 instances. Continuing to Battle reported 32. Empty startup, Table, event, Travel, Battle and active combat in isolation showed zero leaked instances, including three successive loads of each scene. Passing the route assertions alone did not imply a clean shutdown.

A local resource-only probe using the pooled loader without instantiating scenes left 37 RefCounted instances at exit with either setting of use_sub_threads. Counts stabilized after warmup. This is evidence of shutdown retention, not evidence of unlimited growth. Loading dependencies synchronously cleared the warning but could block the UI for nearly half a second. Separately, Save & Exit on a paused Table could retain the oak deal WAV and its playback even after fixing the scene loader.

## Change

SceneTransition owns one worker while busy. Only resource loading runs there. The main thread joins the worker on completion or tree exit, and still handles node creation, scene replacement, retries and fades. A failed worker start falls back to a direct load. Missing resources still reach the retry path.

After a successful checkpoint, Save & Exit stops Table voices, releases streams and observes weak playback references for up to 180 ms between frame checks. It leaves ordinary audio, pause/resume and failed saves alone. The F5 probe allows one second for actual shutdown before reporting failure. It never quits on behalf of a successful button press.

## Verification

Local headless: 12 passes over Table, event, Travel and Battle, 48 successful loads, 29 nodes and zero orphan nodes after each load. Object count stayed at 1797 after warmup. The missing path returned null. Fresh and resumed F5 runs with three cycles each passed 27/27 and 25/25 checks. Two instrumented exits observed 41 and 91 ms of audio drain. These timings are samples, not a target.

Menu exit also guards against late card touch callbacks and retains a weak reference to the last playback for the same bounded drain. The F5 probe waits for the intro fade to enable input before pressing Skip.

[Final native run](https://github.com/zampolit73/Misdeal/actions/runs/49560392481) at 1fff5dee1780312e402609c6cc6dd439a1cff382 passed all ten processes. Linux Xvfb, software GL compatibility, Dummy audio. No script errors, ObjectDB leaks, leaked instances or resources still in use in any of the ten logs.

| Route | Result |
| --- | --- |
| Bridge to Table, leave | 10 → 0 instances |
| Bridge to combat, duo | 32 → 0 instances |
| Jack and trio, through combat | Both passed, 0 instances |
| Quit during an active scene load with a second navigation request | Worker present, clean shutdown |
| Main menu Exit, three separate launches | 3/3 checks each |
| New game, Ranger, three return/continue cycles, Save & Exit | 27/27 |
| Relaunch and Continue, same checkpoint excluding saved_at | 7/7 |

Artifact lifetime SHA-256 25de5435287a5240ef3921d54e8e3d3f220d8781b29cf53933d906af16c6ec87. Harness and temporary workflow remain on qa/travel-212-joined. These results cover the targeted Linux paths, not physical Windows audio or release certification.

## Travel 2.13 — production shutdown regression check

The F5 lifetime runner now returns failure after writing report.json if Main Exit, fresh Save & Exit or resumed Save & Exit reports retained objects or resources. Check f5_shutdown_failures for scenario names. Functional checks and shutdown evidence remain separate. Raw loader experiments still contribute to open_shutdown and retain their logs. They exercise engine code paths outside the production router.

Replayed [main 89fe8c6 logs](https://github.com/zampolit73/Misdeal/actions/runs/49564422155) through the updated Python runner. Both native and headless reported 27/27 functional passes, 8 open loader controls and zero F5 shutdown failures per display. Replacing only the native main exit log with the [pre-fix capture](https://github.com/zampolit73/Misdeal/actions/runs/49558664297) kept 27 functional passes but returned exit code 1 with f5-main flagged. Seven unit tests passed. No runtime or asset changes.
