# Graveyard Ambush V3 · ravens above the gate

The cemetery has one formation. Use the same Ranger alone, then with
Knight, Mage and Jack. During planning, the birds remain on the oak.
The first bone archer attack triggers both flights. The second bird
leaves a little later. One crosses to the chapel roof and the other
recedes over the wall. Repeated shots must not reset the animation.

## Native review

Use the recorder from this branch on both 62b078d1 and the candidate
with clean imports and an isolated profile. Godot 4.7.2, 1280 × 720,
60 Hz, seed 713 and Assault. The empty courtyard fires a demonstration
cue on frame 126. Both live battles use the real archer signal.

```sh
dest=$(mktemp -d)
mkdir -p "$dest/profile"
XDG_DATA_HOME="$dest/profile" godot --path . --audio-driver Dummy --windowed \
  --resolution 1280x720 --rendering-method gl_compatibility --fixed-fps 60 \
  --write-movie "$dest/ambush.avi" --script res://scripts/dev/ambush_review.gd -- "$dest"
```

Compare attack frames in the recording logs and the complete
`fight.jsonl` files. Check that all paired PNGs from y=315 down are
identical and that the static image matches the approved V2 texture.
Pause should stop the sky, the gate and both birds together.
Run `scripts/dev/arena_scale_pass_smoke.gd` for repeated attacks, the
motion toggle, reload and the other encounters sharing the graveyard.
