# Bone Shepherd V2 · Dead Pasture

Visual review only. The existing approved bone_shepherd_v1.webp is the
sole source for all sampled regions. No external media, additional sounds,
gameplay changes or shared cemetery masks. Same camera and authored floor.
Clouds, low fog, brook, lantern, loose cloth and fire can move even when
the Shepherd never gets to whistle. Wind gathers during TELEGRAPH.
Only an increment of rush_count starts a damped bell swing and pushes
the fog aside. An interrupted warning cannot start either. The existing
red warning and whistle sound remain the encounter's gameplay signals.

## Repeat

In F6 choose Bone Shepherd with one Knight and Hold Position. Play both
formations with seed 713. Compare the first whistle and first rush. Check
pause and the result. For the isolated lifecycle checks run
scripts/dev/arena_scale_pass_smoke.gd at 60 Hz. Those checks cover a stopped
warning, a committed rush, toggling motion and switching to Ambush.

For paired captures use the same scripts/dev/pasture_review.gd on both
revisions. Copy only the recorder to ae0be62d. After import in Godot 4.7.2
with a graphical Linux session use a disposable data directory.

```sh
dest=$(mktemp -d)
mkdir -p "$dest/profile"
XDG_DATA_HOME="$dest/profile" godot --path . --audio-driver Dummy --windowed \
  --resolution 1280x720 --rendering-method gl_compatibility --fixed-fps 60 \
  --write-movie "$dest/native.avi" --script res://scripts/dev/pasture_review.gd -- "$dest"
```

The opening inspection shows the backdrop alone. Both fights run the
production Battle scene, with its actual plan, targets, damage and timer.
Compare fight.jsonl through both victories byte for byte, static.png after
disabling motion, and the original render below the lowest patch at y=317.
The review film is an edit of these recordings. The original V1 painting
and its provenance are documented in [production.md](production.md).
