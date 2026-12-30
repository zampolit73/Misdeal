# Iron Wall V2 · gate and forge

Check both formations in F6 at 1×. Keep the first wave and intermission
on screen. Neither opens the gate. Confirm Wave II normally. The entrance
title precedes the full lift. The gate hangs briefly, falls, then settles
with the hanging cage still moving. No actor waits for the animation.
The forge cycles independently. No new drawing below y=316 on the
1280 × 720 plate. Cursed Armory retains its own grate and shader.

## Reproduction

Use clean Godot 4.7.2 imports and the same `scripts/dev/ironwall_review.gd`
from this branch for 542b78e8 and the candidate. The empty courtyard
prelude calls the existing wave hook on frame 192 for inspection only.
The two live runs use Combat Planning, Assault, Ranger, Knight, Mage and
Jack, seed 713. Confirm Wave II after 105 frames of intermission. No
simulated kills, wave skips or edits to hero stats.

```sh
dest=$(mktemp -d)
mkdir -p "$dest/profile"
XDG_DATA_HOME="$dest/profile" godot --path . --audio-driver Dummy --windowed \
  --resolution 1280x720 --rendering-method gl_compatibility --fixed-fps 60 \
  --write-movie "$dest/wall.avi" --script res://scripts/dev/ironwall_review.gd -- "$dest"
```

Compare `fight.jsonl` byte for byte for both formations and both waves.
Compare the PNGs below the animation boundary and the paused pair.
The static screenshot must match V1. Run
`scripts/dev/arena_scale_pass_smoke.gd` to cover switch, pause, finish,
reload, second release rejection and armory isolation.
