# Death Wager V2 · betting gallery

Only the original [Death Wager plate](production.md) at 1280 × 720 is sampled.
The gallery covers y = 0…287. V1 owns the floor and foreground steps.
The motion is cosmetic. No stake, payout, betting odds or outcome signal.

## Check in F6

Choose Death Wager with Knight, Ranger, Mage and Jack. Check the two archers
and their bars before and after deploying. The orders panel can mask part of
the right dish. Watch the hand to the left of the steps when combat actually
starts. The coin turns twice, returns and the beam rocks once with damping.
Pause mid-flight, resume, disable motion and turn it back on. No second toss.
The result stops the gallery. Switch to Ossuary Gate and check its own light
and parapet. Run `scripts/dev/arena_scale_pass_smoke.gd` after import.

## Repeat the comparison

Use a disposable working copy for each build. Copy just the recorder to
`6789f56b` for the baseline. Import using Godot 4.7.2, then run in a graphical
Linux session with an isolated profile.

```sh
dest=$(mktemp -d)
mkdir -p "$dest/profile"
XDG_DATA_HOME="$dest/profile" godot --path . --audio-driver Dummy --windowed \
  --resolution 1280x720 --rendering-method gl_compatibility --fixed-fps 60 \
  --write-movie "$dest/wager.avi" --script res://scripts/dev/wager_review.gd -- "$dest"
```

The opening gallery inspection sends the start cue after frame 119.
The second part uses the production Battle scene, seed 713, the assault
preset and the normal start command. The QA profile recruits Jack with
the rescue price available. Compare fight.jsonl, both pause frames, the
motion-off frame and rows 288–719 of all paired PNGs before encoding.
