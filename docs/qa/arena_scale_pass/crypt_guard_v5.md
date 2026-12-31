# Crypt Guard V5 · the chained seal

The V4 gate stays closed. Its bronze seal recoils and a short blue
reflection travels outwards along four pinned chains. Each attack by
the elite Guard drives one response. Neither the start cue nor attacks
by the two thralls drive it. The effect uses the existing backdrop
clock, with no timers or gameplay callbacks from the shader.

## Native comparison

Use the same `scripts/dev/guard_review.gd` in isolated worktrees on
f1f553f4 and 4d5b2ee7. Import both with Godot 4.7.2. For each run

```sh
dest=$(mktemp -d)
mkdir -p "$dest/profile"
XDG_DATA_HOME="$dest/profile" godot --path . --audio-driver Dummy --windowed \
  --resolution 1280x720 --rendering-method gl_compatibility --fixed-fps 60 \
  --write-movie "$dest/guard.avi" --script res://scripts/dev/guard_review.gd -- "$dest"
```

The isolated hall receives demonstration strikes at frames 115 and 268.
The two battles use the actual attack signal. Both recordings use Assault,
seed 713, formation 0, the Ranger alone and then Ranger, Knight, Mage and
Jack. Check the seal in planning, at contact and after the recoil.
Compare the full `fight.jsonl` files and the Guard attack frames.
Match each pair of PNGs from row 350 down, both paused images and the
static image against the original plate. With a separate profile run
`scripts/dev/arena_scale_pass_smoke.gd` for the two thralls, pause,
resume, disabled motion, result, reload, Patrol, Laboratory and the
plain crypt. The V4 approval in production.md covers the base artwork.

## Accepted on 2026-12-31

The owner approved [PR #187](https://github.com/zampolit73/Misdeal/pull/187).
The [V4 recording](https://github.com/zampolit73/Misdeal/actions/runs/52960983642)
and [V5 recording](https://github.com/zampolit73/Misdeal/actions/runs/52961476099)
matched on all 1,622 combat frames and four Guard attacks. The floor
matched in 72 paired stills. The two pause frames were identical and
disabling motion restored the exact V4 image. The arena suite passed
305/305. The merge at 4d5b2ee7 preserved all twelve files from the
reviewed revision 8d9c0334.
