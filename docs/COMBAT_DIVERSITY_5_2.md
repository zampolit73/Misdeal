# Combat Diversity 5.2 — living selected Kennels courtyard B

Date: 2026-12-07. Base `c4b0a61987b57d525288398ef4cd41e03d32911d`. This is an isolated visual candidate for the exact owner-selected background in [5.1](COMBAT_DIVERSITY_5_0.md#51--owner-selected-b). No production integration or new owner approval.

## Review

F6 → I / БОЙ → `diversity52` — ПСАРНЯ · B · ЖИВОЙ КАРАУЛЬНЫЙ ДВОР. Both layouts; F9 repeat and F10 return. Exact static B and A/C remain under `diversity50`. Same original 3.7 hounds/keeper, same B sequential lunge, planner, enemy stats and mechanical geometry.

- Inspected and verified the actual 1280×720 runtime B plate: SHA-256 `1577a566b93a46172f80be1579149f91dc4eb7bb82a5a0caf9208f2c6b279533` (Git blob `2fb6fd8d28ffdbda759acbc4ea568760c4b58554`). No re-export, crop, external art or shader borrowing.
- `shaders/kennels_courtyard_living.gdshader` moves only interior folds of the painted burgundy banner, source-gated (both sampled pixels must be cloth); x66–126/y37–277, top anchor/holes/outline preserved, at most 2.65 px sampling displacement. Existing lantern above the right doorway and its painted warm highlights vary within x1030–1260/y57–300; no added halo disc. All floor pixels y≥300, doors/ironwork geometry, roof, stars, props, combat warnings and actors remain undisplaced. No new particles, fog, UI, light sources or combat-reactive flash.
- 12-second phase-coherent local clock, no shader TIME or gameplay RNG, no per-frame node creation. Instance opt-in guarded by exact B path/label/size and isolated arena review; existing backdrop's toggle, pause, result freeze; no shared profile, global shader, audio or F5/persistence changes. Normal-speed acceptance still open.

## Evidence

5.0 retry: [run 47835204974](https://github.com/zampolit73/Misdeal/actions/runs/47835204974), revision `d7dc14f`, both stages succeeded after the prior Godot import crash. Headless 956/956 checks, 24 natural fights, 16/16 exact pairs, 72/72 contact cels, 46,434 caption rectangles; native 720/720 checks, 12 fights, 8/8 exact pairs, 42/42 contacts, 27,894 rectangles, 111 captured frames. Zero body intersections/ownership errors in both. Prior native workflow verified prep/result files and SHA256 manifest. No at-speed owner review inferred from CI.

5.2 local Godot 4.7.2: exact selected source verified and isolated shader asset import succeeded; local X server cannot listen on sockets, so real GLSL/native visual rendering is NOT RUN locally. No full checkout/history available here. New [CI](../.github/workflows/kennels-courtyard-living.yml) uses actual F6 routes and compares 16 headless fights (8 pairs), 8 native fights (4 pairs), including actual damage, start/end HP/positions, exact paths, timing, contact cels, captions, toggle/pause and terminal freeze. Native isolated material renders static plus five sample times; each of both regions changes, every outside pixel exactly matches static, loop ≤2 channel values over 12 seconds. Full frame PNGs of actual preparation, phases, contact and result kept separately; no claim of runtime pass until the job finishes. Native artifact and normal-speed owner inspection still pending. Project-authored original shader registered under `combat-diversity-52-kennels-courtyard-living`; DEV evidence, not commercial clearance. No runtime asset rewriting.

## Next

Check the new exact CI (including the focused headless/native route and broader F6 smoke) and view static/live B at 1×. If native probe fails, correct only the visual profile. Then evaluate real pre-slot pressure of the selected candidate, decide its possible campaign position and prepare independent card art A/B/C. Keep the existing F5 live Armory, 12+XIII, Battery/Orchard B and separate strict release lane unchanged.

## Observed CI result

[Run 47838348922](https://github.com/zampolit73/Misdeal/actions/runs/47838348922) on `31c694a` succeeded: 692/692 headless checks (16 fights, 8 exact pairs), 574/574 native (8 fights, 4 exact pairs), 76/76 contacts total, zero caption collisions/owner errors. Native 74 battle frames, five separate installed-material frames plus static: both traced regions visibly change, the protected floor and outside pixels match exactly, 12-second loop channel delta 0.0. Native still/probe evidence is not independent human normal-speed inspection. Continue with [5.3 pressure](COMBAT_DIVERSITY_5_3.md); retain the accepted exact B plate/living candidate.
