# Q03a — native scale results

2026-12-10. Source `1ae5bf4c601f2260b078112eb22dc38bafea1341`, branch qa/quality-q03-visual-pilot. [Experiment design](https://github.com/zampolit73/Misdeal/blob/1ae5bf4c601f2260b078112eb22dc38bafea1341/docs/qa/QUALITY_COMBAT_VISUAL_Q03.md). [Run 48479215705](https://github.com/zampolit73/Misdeal/actions/runs/48479215705); [raw artifact 16370780037](https://github.com/zampolit73/Misdeal/actions/runs/48479215705/artifacts/16370780037). Artifact retention 14 days; download originals for archival review. ZIP SHA256 a88ce403b08efecadac3d42017974c0b8af0bb7131dd83d12edc16d30d14fd75 verified. Godot 4.7.2, Mesa llvmpipe compatibility, native 1280x720. Capture log Q03_NATIVE_CAPTURE: 10 cases; 0 failures; Q03_NATIVE_CAPTURE_PASS. Audio fell back to dummy (not audio evidence). All 30 PNGs visually reviewed as overview contact sheets; three first-formation trio sets additionally compared at 1:1 combat-strip crops. No live combat, no pixel-level intersection measurement, no user approval.

| Setup | A bodies/HP-body | B bodies/HP-body | C bodies/HP-body |
|---|---:|---:|---:|
| Armory f0 solo | 1/0 | 2/0 | 2/0 |
| Armory f0 trio | 1/0 | 2/0 | 2/1 |
| Armory f1 solo | 1/0 | 2/0 | 2/0 |
| Armory f1 trio | 1/0 | 2/0 | 2/1 |
| Kennels f0 solo | 0/0 | 0/0 | 0/0 |
| Kennels f0 trio | 0/0 | 0/0 | 0/1 |
| Kennels f1 solo | 0/0 | 0/0 | 0/0 |
| Kennels f1 trio | 0/0 | 0/0 | 0/1 |
| Mill f0 solo | 0/0 | 0/0 | 0/0 |
| Mill f0 trio | 0/0 | 0/1 | 0/2 |
| Total | 4/0 | 8/1 | 8/6 |

AABB is conservative bounding rectangle of nontransparent ink (including weapons), not pixel overlap or gameplay collision. C has HP/body intersections in 5 of 10 setups (Ranger 5, Mage 1); B has 1 (Mage at Mill). All variants retained same actor position, HP/maxHP and persistent state in frozen capture. No evidence about live combat event invariance yet.

## Visual assessment / recommendation (not owner decision)
Armory: B and C make the already close enemy silhouettes more crowded; armorer/guard separation and long leader lines are more consequential than a 10% gain in detail. A remains best control. Kennels: B makes human/hound silhouettes slightly more legible without new AABB overlap in the sampled placements, so keep B as isolated candidate for motion review; C brings Ranger near HP bar and enlarges sprites beyond existing floor ring proportions. Mill: A retains accepted human-scale plate; B staff reaches own bar and C Ranger also intersects own bar. No global enlargement. Current empty floor impression and distant HP leader lines persist across all variants. These are native visual review observations, not defects proven during live combat.

## Next
Q03b: native 1x actual movement/attacks/telegraphs for canonical A on these arenas, packed and spread, compare isolated B only for Kennels if exact same authoritative event/state ledger can be demonstrated. Improve HP/label ownership and integration only on reproduced issues, preserve existing accepted art and mechanics; no global redraw or change until user review. Retain separate Q02 full campaign/restart follow-up in project state.


## Q03b follow-up — measured caption ownership problem
Recalculated from the original Q03a measurements.json (A variants, not screenshots manually guessed): Armory formation 0 watchman (visual role bone_thrall) bar bottom to visible ink top = 177.99 px solo and 180.05 px trio; horizontal bar-center to ink-center separation ~49.5/52.0 px. Other Armory enemies' vertical gaps about 49–53 px, formation 1 all three around 49–53. This is an actual static placement outlier, not a measured physical leader length or combat defect. Existing battle._readout_rect uses 14 lanes, horizontal offsets only 0/±25/±50/±75, returns original when no free lane; Armory/Kennels override _caption_obstacles and _join_enemy_caption during preparation. The joined name+HP block can be displaced far even with zero body overlap. Candidate direction: evaluate nearer side lanes and compact joined placement with current owner identity, no new target arrows, no bar-body collision, no long leader / clipping, only isolated comparison after motion baseline. Do not modify global art/scale. Motion capture remains in progress; no new production code.
