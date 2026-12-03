# Combat Animation & Impact 3.0 — transient contact feedback

Baseline: [d2cefa9](https://github.com/zampolit73/Misdeal/commit/d2cefa9bbb0a100ca5fdbdc801600efaed708436). Runtime: [0e73cd3](https://github.com/zampolit73/Misdeal/commit/0e73cd37595298bb22654e0f476a65f0ed1ab91b). Focused technical presentation regression, not full animation or commercial-quality approval.

## Findings and remediation

- **P1 / AS-02 — numbers and status captions overlap HP or each other.** `scripts/battle/unit.gd` formerly spawned damage/healing at identical fixed offsets with separate status placement; `scripts/battle/battle.gd` separated only persistent HP/name readouts. At native Last Bell (simulation frames 72, 190, 220) actual damage glyphs intersected bars, other numbers and detailed silhouettes. A shared detached event-local motion anchor now rises independently while the measured floating label reserves a free lane after HP/name placement. Captions keep their previous lane until blocked; candidates remain in the existing safe arena readout region. Retain red hero damage, bronze enemy damage, green healing and individual lifetimes. Dark outline improves contrast. Removed size bounce from strong numbers to keep geometry stable; strong damage still has larger font, longer rise, warmer color. Actor positions, art, targeting and controls unchanged. One transient intersection remains in the sample; do not claim perfect occlusion elimination.
- **P2 — misleading zero-loss contact.** `unit.gd` previously called hit pose, damage text and sparks even when mitigation made the amount zero; `unit_attack_visuals.gd` role accents were emitted before confirming HP loss. No false wound presentation when nothing is lost; existing role accents fire only on confirmed loss, on the same resolve tick. Existing hit-stop, real damage, guard logic, sound and approved attack pose mappings unchanged. Positive fractional values that round to zero show `-<1` or `+<1`. Existing rounded positive damage amounts (including overkill) remain as before; no numerical stat or relic change. Zero-loss fixture is a targeted regression, not a naturally observed encounter in the four captures.
- No new/replaced asset, shader or external dependency. Knight/Gart alternative melee poses remain F6-only. This pass does not fix body overlap, weapon choreography, static staging or footfalls; those are not established by caption geometry.

## Native comparison

Godot 4.7.2 stable, native Linux X11 llvmpipe Compatibility framebuffer, Russian, 1280×720, fixed simulation 30 fps, every second rendered frame saved at 15 fps. Both variants use real QA launch and planned-battle controller, seed 713, trio + upgrades, existing live ranged presentation, no QA-only melee pilot. At frame 221 both bosses use the same labelled controlled QA damage injection to exercise the actual phase, not natural victories.

Metrics: one sample per simulation frame, float labels with parent and self alpha >0.20, measured font text rectangle vs live health bars (including badge margin) and names, or other float text rectangles. Sum rectangle intersection pairs across frames, not unique defects, not pixel-exact screenshot segmentation. Both variants have the same number of sampled float instances; the single residual was Gart at simulation frame 193.

| Route | JPEG frames per variant | Float observations each | Caption intersections before → after | Float pairs before → after |
| --- | ---: | ---: | ---: | ---: |
| `card:last_bell` | 149 | 242 | 87 → 0 | 27 → 0 |
| `road_battle:act2_two_uniforms` | 180 | 154 | 41 → 0 | 8 → 0 |
| `card:bone_warden` | 157 | 262 | 29 → 0 | 23 → 0 |
| `road_battle:act2_gart_xiii` | 157 | 166 | 23 → 1 | 6 → 0 |
| Total | 643 | 824 | 180 → 1 | 64 → 0 |

All 6,316 paired actor-state rows exactly match route, frame, role, team, position, HP, phase and displacement. 244 → 1 intersections (99.59% fewer) in this fixture set, not a universal proof. 2,964 meaningful horizontal walk samples, 0 backward-facing in both variants. A/B video 42.867 s, 2560×752, 643 frames at 15 fps, H.264 silent, and contact sheet from matching frames provided to the player outside the repo. No production audio, hardware frame pacing or full campaign acceptance asserted.

```sh
godot --path . --rendering-method gl_compatibility --audio-driver Dummy --resolution 1280x720 --fixed-fps 30 --script res://scripts/dev/anti_slop_motion_capture.gd -- /absolute/output/directory
```

The enhanced capture script writes `readout_telemetry.jsonl` separately from the original `telemetry.jsonl` output and JPEGs. Use an isolated profile and the same enhanced capture script on the baseline (supports old sibling Labels as well as new anchors). Optional route IDs select a subset.

## Regression and remaining conditions

- Real BattleUnit test: fully mitigated hit produces no number, recoil or spark node; fractional damage/healing retain actual HP and distinct text. Dense battle test produces three simultaneous readouts at the same point, verifies no overlap with other tested captions and no HP/actor movement.
- Focused BattleUnit GUT 10/10; Combat Readability smoke 233/233.
- Full GUT: 456/456, 102,642 assertions, 89 scripts (20 warnings), 133.979 s, Godot 4.7.2; all passed.
- Still require normal-speed human review of targeting and body silhouettes, weapon/foot contact, mutually interrupted attacks and boss choreography, smaller-window behavior and audio. No visual score or broad release-readiness upgrade asserted. No scope change to distribution rights.
