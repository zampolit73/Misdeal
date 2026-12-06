# 14.4 — actual F5 exit and minimal threaded resource lifetime

Date: 2026-12-06. Source runtime: `727590358932fcb0a4f6d126760613950f7a5500`; Godot official 4.7.2. [Machine-readable evidence](lifetime144.json). No production code, art, audio, game data, load policy, export profile or rights changes.

## 14.3 actual CI, independently verified

[Raw export run 47643296093](https://github.com/zampolit73/Misdeal/actions/runs/47643296093) SUCCESS. Original artifact 15985321554, SHA-256 `68b0b2e5a8b319e85de5bed6a3e72187c900e81bdde72be559f394d0767fd931`, all 47 archive members CRC and individually hashed. Recomputed all 14 archived gates from their original raw logs and matched the stored JSON exactly. Forge, Relic, Ritual strict shutdown gate PASS; Merchant/Road also no observed terminal diagnostics. Actual Blood Ledger OPEN 32 objects; Final Five 2; Act I 138; Act II 44 objects and one resource. These are not a global clean-shutdown claim. Internal E 877,526,767 bytes vs D 926,625,977 (−49,099,210; 5803 common members byte-exact; 1875 retained UID mappings and 27 class records). No package or rights clearance. 14.2 Smart QA cancelled; 14.3 Smart QA last observed running.

## Actual normal game buttons and reload

External QA driver `scripts/ci/f5_quit_lifetime_probe.gd.txt` loads normal Main, sends actual viewport mouse/key input, observes authentic production ExitButton or SaveExitButton pressed signals after their handlers. No success-path quit in the QA script, no injected save/state, no direct shortcut to Table. An isolated profile begins New Game -> intro skip -> Ranger -> confirm -> settled Table, repeats Escape/pause/confirmed return to Main/Continue three times, then saves and exits. A fresh process resumes the exact persisted checkpoint (only saved_at excluded) and exits. The baseline Main exit checks the fresh profile; no gameplay progression is attempted beyond the first Table.

Two independent headless runs of 3/3 Main + 27/27 fresh + 7/7 resume (74/74 combined). Real old Main/Table weakrefs released, pause removed, zero orphan nodes across samples. Main baseline clean both. Table sample after first Main/Continue stabilizes exactly across cycles 1–3: e.g. second run Main 1958 objects/122 resources/39 nodes; Table 2432/135/239. First run 1962/123/39 and 2436/136/239. No progressive growth demonstrated across these cycles, not whole-campaign memory certification. Exit from pause: fresh 24 objects + one resource, then 22 + one; resume 13 objects then 15 + one. Three of four game exits retain an AudioStreamWAV and its playback with exact path `res://assets/audio/pilot/d367_deal_b_oak.wav` (the other had only RefCounted rc0). Real quit behavior, not the earlier QA-only drain. Audio and residual shutdown remain OPEN.

## Resource loader diagnostic

Same actual Travel scene, 24 loads without instantiating: direct clean; threaded and subthreads 13 RefCounted rc0 each, stable 88 resources and 29 nodes after first iteration with no orphans. An individual single-load matrix on TravelTransition.gd and each 14 direct preloaded scripts: 30/30 successful loads, all 15 direct clean, 12/15 background cases report 1–13 RefCounted rc0. Includes TravelPanorama (3), Staging (3), relic/ritual (5 each), final (8), outer Transition (13). Not additive; shared dependencies overlap.

Independent tiny project, no Misdeal files, autoloads, shaders or gameplay from Misdeal. The runner generates the minimal fixtures exactly; none instantiate a loaded script or call the shader accessor. Direct vs both background modes:

| Fixture | Direct | Background (initial full matrix + 3 fresh repetitions each mode) |
| --- | --- | --- |
| Empty scene | clean | 0/2 diagnostic |
| Empty RefCounted script | clean | 0/8 |
| Constant shader preload | clean | 8/8, one RefCounted rc0 |
| Function-local shader preload | clean | 8/8, one RefCounted rc0 |
| Uncalled dynamic shader load | clean | 0/8 |
| Constant script preload | clean | 0/8 |
| Constant plain .tres preload | clean | 7/8, one RefCounted rc0 |

Earlier direct/subthreads exploratory round (12/12 loads) also retained separately: shader constant and local preload both reproduce; plain .tres clean in that round. Thus the trigger is not shader-exclusive, and can occur from background loading a GDScript with a preloaded resource, independent of game scene ownership. Neither an engine-wide causal proof nor a justified production fix. Dynamic load accessor was never executed; it is not a validated replacement. Keep production threaded loader and shader preloads intact pending native comparison and focused ownership/audio evidence.

## Reproducible native comparison

New workflow `.github/workflows/f5-quit-lifetime.yml`: independent headless and native Linux X11/GL Compatibility with Xvfb/software Mesa, Dummy audio for matched driver, official same pinned Godot. Both 27-case manifests include actual F5-like button routes, 3 Travel modes (24 each), and 7 minimal controls (3 modes each) in fresh processes. Native requires actual X11 display, OpenGL renderer log, real frame_post_draw from Godot (only headless mirrors missing signal). Logs, exact hashes, counters, terminal diagnostics and functional results retained on failure. Diagnostic functional gate is strict and checks process status, marker, scopes, sample order, no orphan nodes, and unknown runtime errors; known terminal cleanup diagnostics recorded as OPEN, never presented as clean. This workflow has six local parser tests and the complete headless harness passed 27/27, 10 OPEN terminal cases. Existing raw export parser 14/14 tests pass. Local Xorg failed because environment disallows listening UNIX sockets; native results not claimed until GitHub artifacts are verified. Not a Windows or human F5/playtest.

Next: verify 14.3 Smart QA and new native/headless workflow (the latter may have variable resource diagnostics); independently verify artifact hashes and matched renderer logs. If headless-only loader warnings vanish native, separate engine dummy backend/worker lifetime from real live teardown. In either case, F5 pause shutdown WAV remains open until native evidence; inspect SoundDirector player lifetime separately and test actual quit with/without active UI sound. Do not suppress warnings, change approved audio or replace asynchronous production loading without evidence. Windows/human and independent strict rights gates still block distribution.
