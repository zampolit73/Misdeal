# Court of the Mute V2 · approved 2026-12-30

[PR #177](https://github.com/zampolit73/Misdeal/pull/177) merged as ae0be62d. Both fights matched across 1083 recorded frames on Godot 4.7.2.

The approved D271 plate remains intact. Its paired standards, two hanging
pans and four fires move locally. Light through the tracery carries the
existing dust mask. The heraldry on the throne follows the live warning,
then the beam tips on the verdict. The tilt always points the same way.
It means judgement, never the location, team or class of the target.
Only the existing combat seal marks the unit. No effect is drawn over the
units, and the shader leaves every pixel from row 520 down unchanged.
No new bitmaps, sound files, external references or dependencies.

The backdrop reads the controller without mutating it. Pause freezes
motion. Loss of the live mark or scribe clears the emblem, victory dims
the window, motion off uses the original plate and D265 stays static.
Check both F6 entries by searching for `court133`. Start with the supplied
placement, orders and seed 713. F9 restarts and F10 returns to the hub.

- Positive — both living guards switch from Mage to Knight on judgement.
- Negative — both keep targeting Mage. The same ceremony must play.
- Control — the regular Court card must launch without a fixture.

Run scripts/dev/court_redirect133_smoke.gd at 60 Hz in an isolated profile.
For the paired movie use scripts/dev/court_review.gd unchanged on the two
revisions. On the baseline ed0404a2 copy only the recorder. Example after
import in a graphical Linux session with Godot 4.7.2:

```sh
dest=$(mktemp -d)
mkdir -p "$dest/profile"
XDG_DATA_HOME="$dest/profile" godot --path . --audio-driver Dummy --windowed \
  --resolution 1280x720 --rendering-method gl_compatibility --fixed-fps 60 \
  --write-movie "$dest/native.avi" --script res://scripts/dev/court_review.gd -- "$dest"
```

The opening backdrop is isolated. The two fights run through the actual
QA Hub and Battle scene. Compare fight.jsonl byte for byte, including units,
HP, animation states, targets, verdicts, redirects and victory frames.
Compare static.png and check the combat strip on the isolated plate frames.
The private film is a review copy. Approval covers both verdict cases.
