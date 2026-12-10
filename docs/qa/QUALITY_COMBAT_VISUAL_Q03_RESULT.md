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


## Q03c ownership analysis and acceptance
Original artifact 16370780037: compute Euclidean distance between closed HP and ink rectangles (horizontal and vertical separation, zero when intersecting). For each actor compare own distance with nearest other actor; flag other at least 15 px closer as an exploratory ownership risk, not a player-tested threshold. Armory bone_thrall: f0 p1 178.0 vs bone_bailiff 83.6; f0 p3 180.0 vs 86.0; f1 p1 50.0 vs 28.2; f1 p3 49.0 vs 28.2. All other actors in 10 A setups have no >15 px ownership disadvantage; no change to Kennels/Mill based on this metric. Candidate side lanes are isolated and false by default. Compare all four pairs: own/other distances, leader displacement, HP/body and caption/body, caption/caption, native visual owner readability. Do not consider vertical gap alone an acceptance criterion. Reject any new overlapping captions or worse owner ambiguity, even if the original outlier shrinks. Current capture 48484511057 pending. Motion initial capture failed due to array type; rerun 48484278699 pending; no motion visual conclusions.

## Deferred targeted shutdown reproduction
Post-merge Kennels campaign artifact 16369973479: independent ZIP scan 36/36 summary logs and 36 ObjectDB warnings; 13 logs report 6 resources still in use, 1 reports 4, and one contains unexpected DummyTexture RID error. Failing exact route: `mage 29002 recruit staged 4 kennels`; actual terminal was defeat at XIII, not a crash during the battle. Use isolated `/tmp/misdeal-control-XXXXXX` XDG_DATA_HOME, verified Godot 4.7.2 `--headless --path . --fixed-fps 60 --verbose --script res://scripts/dev/kennels_campaign_trial_run.gd -- mage 29002 recruit staged 4 kennels`. Compare control and repeat only this case first, no seed substitution and no error suppression. Inspect leaked types and actual owner before proposing teardown correction; immediate SceneTree.quit from control driver is a hypothesis, not proof. No rerun launched while motion and caption CI are active.


## Q03c A/B result — partial candidate
[Run 48484511057](https://github.com/zampolit73/Misdeal/actions/runs/48484511057) PASS; [artifact 16372121855](https://github.com/zampolit73/Misdeal/actions/runs/48484511057/artifacts/16372121855), eight native frozen PNGs. Actual trio A/B visually inspected for both formations. Watchman f0 solo own/nearest other distances A 178.0/83.6, B 44.4/52.4; trio A 180.0/86.0, B 42.4/52.4. Leader displacement 179.1→131.9px both. f1 remains 50.0/28.2 and 49.0/28.2; all four pairs zero HP/body, caption/body, caption/caption AABB intersections. B moves joined watchman label alongside its own silhouette, improves f0; f1 remains visually identifiable by leader but geometry still ambiguous. Do not globally approve or merge B. Candidate C may score valid lanes by own-vs-other distance, preserve closest unambiguous option and existing style. No new target lines.

## Q03b real fight ledger — video packaging failure
Run 48484278699 all 6 Godot captures completed, 6/6 wins, all jobs FAIL after successful AVI write: ffmpeg command not found. AVI excluded from uploaded artifacts; unavailable for review. Raw surviving archives independently checked for consecutive ticks and unique engine frames, ordered event sequence and matching summary counts. Table: live frames / HP-body AABB frames / events / artifact.

| Arena | Policy | Live | HP-body | Events | Artifact |
|---|---|---:|---:|---:|---:|
| Armory | packed |358|0|65|16371207969|
| Armory | spread |517|0|79|16372735407|
| Kennels | packed |331|0|56|16371058638|
| Kennels | spread |446|0|66|16371143342|
| Mill | packed |486|486|32|16371148811|
| Mill | spread |600|35|38|16373050804|

Total 3746 sampled frames, 2738 live, 336 events. Mill packed Ranger ink intersects Mage HP in every live sample; spread 24 such pairs, Mage own ink/HP 29 and Knight ink vs shield enemy HP 6, some concurrent. Bounds include weapons, not actual occluded pixel count. No unknown living displayed poses or horizontal reversed walk in sampled eligible movement. No claim of good contact, sound, gait or actual visual quality without video. Mill lacks the scene-specific silhouette obstacle override used by Armory/Kennels. Reuse proven local painted-rectangle reservation as isolated live-caption candidate only after reviewing videos, require same authoritative event and state ledger and no added ambiguity. Corrected CI dependency and AVI fallback in motion head 3311f6a674537ac2e09cac56c6448c04fb0e3b69; no capture logic or production changes. Q02 scoped acceptance unchanged; full restart and Kennels shutdown issue remain.
