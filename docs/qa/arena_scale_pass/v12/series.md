# Southern Road · twelve arena comparisons · 2026-12-16

These independent QA branches preserve the in-game controls at their respective capture revisions. The V7 grain pair is already in production and excluded here. Use revised V9 for the pines and V12B for the finale. No approval or campaign change is implied by inclusion.

Each row uses one pair of frozen Godot frames at the indicated phase. The accompanying edge measurement uses the corresponding transparent diagnostic layer with each unshaded 1280 × 720 plate, as described in [V12B](README.md#v12b--lighting-correction). The unmodified plate comes from the Southern Road asset directory at 7baac2b9. These ratios do not score composition, motion, damage text, sprite overlap or lighting effects. Small changes by a few hundredths are weak evidence alone. The sample is a single phase per arena.

| Arena | QA run | Phase | Original | Candidate | Review cue |
|---|---|---|---:|---:|---|
| broken_signpost | [V6](https://github.com/zampolit73/Misdeal/actions/runs/49657425696) | fight | 1.63 | 1.33 | Recover midtones under the crossbowman. |
| white_dust | [V6](https://github.com/zampolit73/Misdeal/actions/runs/49657425696) | fight | 4.75 | 4.89 | Check damage digits over chalk separately. |
| snare_on_trail | [V8](https://github.com/zampolit73/Misdeal/actions/runs/49756133610) | fight | 1.46 | 1.36 | Keep the trap rim while lifting shadow underfoot. |
| pine_marks | [V9](https://github.com/zampolit73/Misdeal/actions/runs/49758784765) | fight | 1.52 | 1.79 | Compare the two crossbowmen on the revised trail. |
| guard_change | [V9](https://github.com/zampolit73/Misdeal/actions/runs/49758784765) | prep | 1.89 | 1.94 | Compare the gate, door and barrels. |
| false_pass | [V9](https://github.com/zampolit73/Misdeal/actions/runs/49758784765) | fight | 1.68 | 1.69 | Actor and name overlap is present on both sides. |
| three_stone_knocks | [V10](https://github.com/zampolit73/Misdeal/actions/runs/49762267177) | wave | 2.03 | 2.17 | Check the medic at the right flank. |
| signal_horn | [V10](https://github.com/zampolit73/Misdeal/actions/runs/49762267177) | ready | 1.80 | 1.77 | Review the scout and the ring at 1.28 s. |
| night_collectors | [V11](https://github.com/zampolit73/Misdeal/actions/runs/49765462553) | fight | 1.33 | 1.48 | Check both lamp reflections. |
| watchtower_whistle | [V11](https://github.com/zampolit73/Misdeal/actions/runs/49765462553) | fight | 1.44 | 1.45 | Review in motion with rain. |
| two_captains_yard | [V12B](https://github.com/zampolit73/Misdeal/actions/runs/49770974777) | wave | 1.84 | 2.13 | Check both newly arrived crossbowmen. |
| gart_xiii | [V12B](https://github.com/zampolit73/Misdeal/actions/runs/49770974777) | wave | 1.72 | 1.94 | Check the silhouette on the approach to the gate. |

## Follow-up

First lighting priorities are Broken Signpost V6 and Snare on Trail V8. The contrast loss is consistent across both phases of the former and all three phases of the latter. Keep the fork, the marker, the trees and the active trap unchanged. Check Signal Horn separately in motion. Preserve the original plate next to every proposal. [V6 notes](https://github.com/zampolit73/Misdeal/tree/11b5059a2b1daafbd185baa7620535e77be016ee/docs/qa/arena_scale_pass/v6) and the [V11 review chain](https://github.com/zampolit73/Misdeal/tree/229c4841270e633060e5586e1bd44043ee5f67e2/docs/qa/arena_scale_pass/v11) remain independent.
