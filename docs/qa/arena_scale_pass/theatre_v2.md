# Theatre · two control bars

In F6, open Threadbare Theatre at 1×, both formations. Confirm the first
puppet is clear of the lower one during Curtain planning. Its visual shift
fades in 1.35 seconds of live combat. The second formation stays in place.
Check the attachment to each actor as the group closes. Only a linked
puppet has a golden cord. Each bar above the stage moves independently.
The mechanism turns inside the stationary rim of the painted winch.
Disable arena motion to compare with the original V1 plate and straight
combat links. Pause and finish should freeze the mechanism.

Use Godot 4.7.2 on isolated copies of 5feb8ae3 and this branch after import.
Use the same scripts/dev/theatre_review.gd from this branch on both.

```sh
dest=$(mktemp -d)
mkdir -p "$dest/profile"
XDG_DATA_HOME="$dest/profile" godot --path . --audio-driver Dummy --windowed \
  --resolution 1280x720 --rendering-method gl_compatibility --fixed-fps 60 \
  --write-movie "$dest/stage.avi" --script res://scripts/dev/theatre_review.gd -- "$dest"
```

Compare fight.jsonl byte for byte. Check positions, health, targets, poses,
Jack visibility, the three D153 counters, both protection flags and multipliers.
The isolated run uses Ranger, Knight, Mage and Jack with Assault and seed 713.
The stage-only prelude does not force events. Exercise release, fallback and
pause separately in scripts/dev/arena_scale_pass_smoke.gd.
