# Combat & Boss Polish 2.0 — motion-facing and actual phase readouts

Baseline: [28d957a](https://github.com/zampolit73/Misdeal/commit/28d957a74912770b4a8133ec08ac13f21afe2f86). Implemented runtime: [a4f77f3](https://github.com/zampolit73/Misdeal/commit/a4f77f33b24d7dc3ca558b34d3953daa42a7ea4c). Scope: AS-02 residual combat presentation (walk/facing), AS-04 boss phase presentation. This is a focused technical regression, not full animation or commercial quality approval.

## Findings and changes

- **P1 motion facing**: in `scripts/battle/unit.gd`, the prior walk sprite faced the target while minimum-range retreat and separation moved the actor away. Actual native Last Bell (Ranger) and Two Uniforms (crossbowman) reproduced this. Face actual post-plan, post-clamp horizontal displacement (18 px/s threshold; horizontal/vertical ratio 0.55), retain side for tiny/vertical changes. Respect canonical source-left atlases, and align contact before diagnostic/FX/damage. Active strike/recoil keeps its orientation until the next real strike. C3 and polished enemy distance stride remains; legacy art retains old time cadence when moving, no cycling stationary hysteresis. No changes to AI, separation, bounds, spawn positions, hits, real cooldowns or RNG.
- **P1 boss identification/phase presentation**: `scripts/battle/battle.gd`, `scripts/dev/act2_deck_battle.gd`, `unit.gd`: Warden's redundant central orange phase announcement obscured the throne composition even with the phase already in HUD. Gart's rage text intersected his small HP bar. Both existing HUD controllers display the actual transition; a short warm header accent replaces central duplication. Real threshold notch on the existing HP bar disappears on enrage. Gart's bar is 88 px wide with a gold name and bronze edge, not a rescaled actor. Enemy team square, existing phase ring, audio and true mechanics remain. No new asset or shader. Standalone unit fixtures without boss signal connections keep a local rage cue.

## Native comparison

Godot 4.7.2 stable; Linux Mesa llvmpipe Compatibility; Russian; 1280×720 actual framebuffer; dummy audio; fixed simulation 30 fps, every second frame captured (15 fps playback at simulation speed); seed 713, trio + one upgrade each; real F6 route and actual planned-battle start, no experimental melee rollout. Capture each frame's actor state and compare the same routes. Meaningful horizontal walk samples require displayed walk cel, actual combat and `abs(dx)>0.65` at fixed 30fps with `abs(dx)>0.55*abs(dy)`.

| F6 route | Frames per before/after | Direction samples | Reversed before → after | Actor-state rows equal |
| --- | ---: | ---: | ---: | ---: |
| `card:last_bell` | 149 | 771 | 5 → 0 | 1635 |
| `road_battle:act2_two_uniforms` | 180 | 787 | 95 → 0 | 1455 |
| `card:bone_warden` | 157 | 654 | 0 → 0 | 1744 |
| `road_battle:act2_gart_xiii` | 157 | 752 | 0 → 0 | 1482 |
| Total | 643 | 2964 | 100 → 0 | 6316 |

Equality covers route/frame/role/team/position/HP/enraged/displacement, not every possible seed or encounter. Boss threshold reached by a **labelled controlled QA damage injection** at frame 221 (real `take_damage`, same before/after), not natural victories; Gart's first wave and intermission use the real start. The final boss recapture (314 frames) includes the threshold notch and removal of floating rage labels. Compare native frames `0107.jpg` before threshold and `0111.jpg` after; for crossbow retreat `0137.jpg` is representative. Actual side-by-side video retained outside the repo as user-facing evidence (42.9 sec, H.264, no audio). Sampled frames and telemetry verified; subjective normal-speed motion acceptance remains open and capture on software renderer is not hardware performance evidence.

Reproduce with a native X11/desktop renderer (not headless), in an isolated profile:

```sh
godot --path . --rendering-method gl_compatibility --audio-driver Dummy --resolution 1280x720 --fixed-fps 30 --script res://scripts/dev/anti_slop_motion_capture.gd -- /absolute/output/directory
```

Optional route IDs after output select individual captures. The script starts F6 sandbox, stores JPEG and JSONL only in requested output, logs whether the phase was injected. For baseline use the same capture tool on the baseline revision in a separate checkout.

## Regression coverage and limits

- Existing tests preserve original hero art (exact 75 approved cels, alpha), legacy moving stride contract, team source orientations, boss thresholds and stat multipliers. New real retreat fixture exercises Ranger, Crossbow and source-left funeral priest, real contact and next-strike direction. Dense readout test checks Warden HUD and absent central phase label. Gart test asserts 88 px bar, notch position/expiry and exact original sprite scale.
- Focused GUT 27/27 and existing Combat Readability smoke 233/233 on initial code. Full GUT initial pass found one legacy cadence contract, resolved by keeping its wall clock during movement; final stride+boss+hero+visual audit GUT 24/24 (1076 assertions). Boss/hero/visual/enemy 24/24 on the preceding guard; final full GUT **454/454**, 102,525 assertions across 89 scripts (20 warnings), 133.851 s, Godot 4.7.2. All tests passed.
- License inventory ancestry check blocked by shallow checkout; no new assets or dependencies. Distribution rights gate remains.
- Remaining: real-time human viewing of ally/enemy occlusion, foot contact, VFX target readability, boss choreography and sound; no complete artwork redesign, movement/pathfinding collision change, full F5 campaign, or score increase claimed. Verify Warden and Gart at 1× and preserve the QA-only melee alternatives.
