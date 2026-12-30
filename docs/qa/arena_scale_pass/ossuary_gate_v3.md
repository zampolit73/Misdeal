# Ossuary Gate V3 · the stone choir

Use both formations in F6 with Ranger, Knight, Mage and Jack. Check
chain pivots in planning, the archer's sightline, support numbers at the
first heal, the hooded skull and the top of the two side niches. A
positive heal sends a short pulse from the skull into the vault. The
lamps move at different rates. No contact or position comes from the
backdrop. The foreground parapet and the wet paving keep their V2 masks.

## Native comparison

Use the same `scripts/dev/ossuarygate_review.gd` on the 9a89b214 base
and candidate. Import each in a separate Godot 4.7.2 workspace. Use
a fresh absolute destination and an isolated profile per run.

```sh
dest=$(mktemp -d)
mkdir -p "$dest/profile"
XDG_DATA_HOME="$dest/profile" godot --path . --audio-driver Dummy --windowed \
  --resolution 1280x720 --rendering-method gl_compatibility --fixed-fps 60 \
  --write-movie "$dest/vault.avi" --script res://scripts/dev/ossuarygate_review.gd -- "$dest"
```

Only the empty hall uses a demonstration cue on frame 272. The two
battles use seed 713, Assault and the existing Combat Planning start.
Read positive `VAULT heal` events from the log. Compare `fight.jsonl`
byte for byte between revisions. Include health, targets, Jack's
occlusion state and actual finish ticks. Verify identical pixels below
y=288 on paired PNGs, matching static plates and identical paused frames
within each build. For lifecycle, duplicate heals and switching between
the gate, Death Wager and the generic ossuary, run
`scripts/dev/arena_scale_pass_smoke.gd` with a separate profile.
