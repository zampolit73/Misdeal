# Bone Patrol V4 · signal fires

The approved V3 gallery remains the only texture. Its banner, sconces and
moon move during planning. The start cue ignites the ledge basket, then
the middle and far keeps at +0.88 and +1.89 seconds. All three fires stay
lit. Nothing new is drawn on the combat floor. The original crypt mask
stays on the original crypt. There are no new sounds or game events.

## Reproduce

Copy the same `scripts/dev/patrol_review.gd` into an isolated checkout of
5854ea4c and the candidate. Import both with Godot 4.7.2. For each, run

```sh
dest=$(mktemp -d)
mkdir -p "$dest/profile"
XDG_DATA_HOME="$dest/profile" godot --path . --audio-driver Dummy --windowed \
  --resolution 1280x720 --rendering-method gl_compatibility --fixed-fps 60 \
  --write-movie "$dest/patrol.avi" --script res://scripts/dev/patrol_review.gd -- "$dest"
```

The empty gallery receives a demonstration start on frame 96. In both
fights start comes from Battle. Use seed 713, Assault, formation 0, first
the Ranger alone, then Ranger, Knight, Mage and Jack. Compare the complete
`fight.jsonl` traces and the attack frames in the logs. Both parties face
three skeletons. Inspect the UI and the path of the signal in live footage.
Compare the lossless stills from row 358 down, the two paused frames, and
the motion-off frame against `bone_patrol_v3.webp`. Also run
`scripts/dev/arena_scale_pass_smoke.gd` with a separate QA profile for
restart, disabled motion, pause, result, Crypt Guard, Laboratory and the
plain crypt. This is a review candidate pending owner acceptance.
