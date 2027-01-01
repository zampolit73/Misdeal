# Defiled Laboratory V2 · 2027-01-01

Only the existing 1280×720 Laboratory plate gets the new material. The original
project code in `shaders/laboratory_v2.gdshader` samples that texture alone.
The input `assets/pixel/battle/arenas/scale_v3/laboratory.webp` retains SHA-256
`f2f4042af9f8c07748d8179a41dd7f902a3a8564d576d5bdf7f135d1edbf1bc3`.
No new art, sound or dependencies. Disabling living motion restores the source pixels.

## In game

Open the ordinary Act I card in F6 or enter from the campaign. Watch the right wall
and the floor together. While the amber circle fills over 1.2 seconds the liquid rises.
The elbow vents when a cast pool appears. An interrupted warning and a homunculus
spill do not vent the tank. The backdrop reads the existing controller after its tick.
The chamber uses the local arena clock and freezes on pause and results.
The separate F6 art comparison still switches to the original crypt with G.

## Reproduce

Use Godot 4.7.2 with the same review driver on baseline a96e1386 and the candidate.
Import first. Repeat with formation 0 or 1 and party solo or trio, in fresh folders.
Omit the movie flags and pass --headless for a simulation-only trace.

```sh
dest=$(mktemp -d)
mkdir -p "$dest/profile"
XDG_DATA_HOME="$dest/profile" godot --path . --audio-driver Dummy --windowed \
  --resolution 1280x720 --rendering-method gl_compatibility --fixed-fps 60 \
  --write-movie "$dest/lab.avi" --script res://scripts/dev/laboratory_review.gd \
  -- "$dest" 0 solo
```

Before integration the four fixed-step combat.jsonl comparisons matched byte for byte
(849 and 568 ticks in formation 0, 861 and 629 in formation 1). The native 720p60
captures of 0 solo and 1 trio also matched their respective baseline combat logs.
The first warning starts at tick 390 and the cast lands at 462. In 0 solo a minion
spills at 394 while the pressure is still building. Check that the two sources remain
distinct. The 1 trio fight has a spill before the warning and another after the cast.

On top of d3dbcc30, arena_scale_pass_smoke.gd passed 305/305. The two Laboratory
tests in test_art_correction_8.gd passed 82 assertions including cast cancellation,
pause, static mode, F6 rollback and neighbouring crypt materials. Review evidence
is from Linux software rendering. No target GPU timing claim.
