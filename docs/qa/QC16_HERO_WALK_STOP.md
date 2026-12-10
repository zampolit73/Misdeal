# QC-16 — C3 hero walk stop, bounded candidate

Base: 9e1bd1f87cc3eb61d1b5d48da888ae3fa50ce7f4. This is a separate QA candidate, not production.
Existing D404 test `test_walk_cels_advance_only_on_real_travel_for_each_live_c3_hero` explicitly expects WALK1 to remain displayed after 0.05 s stopped; logical hysteresis is 0.18 s. Enemy Motion 12.0 already validated a similar 0.05 s visual settle for three human enemy roles (42 corrected native samples, five exact PCM pairs). Those results do not prove a current hero defect at normal playback.

B uses the existing post-clamp stationary test (movement <0.20 px, visual_moving false), only the exact live C3 Knight/Ranger/Mage frame pack, and only WALK1–5. Replace with IDLE0 after 0.05 s; preserve state, distance clock, facing, RNG, hit/attack/idle logic, transforms, original enemy allowlist and all audio. Jack, fallback art and normal F5/F6 stay A. No new art. No change to hit-stop early return.

Added focused D404 fixture checks for B dwell, state/clock, resumed movement, attack/hit ownership and A/Jack exclusion. Native recorder opt-in `HERO_WALK_SETTLE=A|B` adds separate hero_stop_pose rows on the same real F6 fight. No new workflow or additional CI queue; Godot runtime tests NOT RUN at this checkpoint.

Next after existing arena queue: run the focused GUT test and capture Last Bell + Two Uniforms with native recorder, both sides same 60 Hz, fixed mixer clock, no forced attacks. Existing capture command: `HERO_WALK_SETTLE=A godot --path . --windowed --resolution 1280x720 --rendering-method gl_compatibility --audio-driver Dummy --write-movie /absolute/output/native.avi --fixed-fps 60 --script res://scripts/dev/natural_combat_av_capture.gd -- /absolute/output last_bell_jack live fixed` (separate output/profile per side/route). Compare exact ordered gameplay and cue rows after normalizing actor IDs and excluding ONLY hero_stop_pose / expected pose cel changes; compare PCM bytes, actual native 1x footage, stationary dwell and resumption. No promotion without positive coverage and visually useful difference; zero natural extended stops means retain A and move on. No generalized hero motion rewrite or Q08.

QC-17 Night Collectors LIVE 48602132165 and Captains Yard A/B 48602313061 remain queued at inspection; no duplicate job or merge. Main remains unchanged.
