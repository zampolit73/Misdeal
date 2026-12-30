# Last Bell V2 · terrace at sunset

Review both formations in F6 at 1×. Check the two cast silhouettes and
their bars, the arch and the distant sky when the first heal lands.

* Two Bells uses an opening canvas offset of ±71 pixels for the two
  aligned keepers. The caption lanes follow the same offsets. They ease to
  zero over 1.4 seconds of live combat. All combat coordinates remain those
  of the original encounter. The second formation has no offset.
* The V1 plate, camera, animated haze, steps, candles and floor remain.
  The tower samples the original bell and moves the clapper independently.
  A positive heal strikes the bell. Other recipients and simultaneous
  healers share that stroke until the pendulum settles. The flock leaves once.
* Pause, resume, disable effects, finish the fight and switch to Grave Bell.
  Run `scripts/dev/arena_scale_pass_smoke.gd` to verify the lifecycle and both
  approved galleries. Body separation at deployment remains enabled with
  motion off because it concerns readability.

## Paired recording

Use Godot 4.7.2 after import in a disposable working copy. Use the same
`scripts/dev/lastbell_review.gd` on the parent build 4080b4f6 and candidate.

```sh
dest=$(mktemp -d)
mkdir -p "$dest/profile"
XDG_DATA_HOME="$dest/profile" godot --path . --audio-driver Dummy --windowed \
  --resolution 1280x720 --rendering-method gl_compatibility --fixed-fps 60 \
  --write-movie "$dest/native.avi" --script res://scripts/dev/lastbell_review.gd -- "$dest"
```

Compare fight.jsonl, BELL heal lines, both end frames and motion-off PNGs.
The recorder uses the standard assault preset and a Knight, Ranger, Mage and
Jack with seed 713. It grants the rescue price to the isolated profile.
The empty hall is used only for ambient inspection. No heals are injected
in the recording.
