# Firing Square V2 · approved 2026-12-30

Owner-approved in [PR #175](https://github.com/zampolit73/Misdeal/pull/175), merged as ed0404a2.

Gameplay base 149d232a, followed by the Kennels-only QA fix 243c74ba.
The new visual is scoped to the production Firing Square encounter and
the existing firing_square_v1.webp. No imported images, models, samples,
external art or dependencies were added.

The shader reads the original painting and the project's existing RGBA
mask. It follows the Battle backdrop clock. Five textiles lift from pinned
seams, three cages swing below fixed crossbeams, and firelight follows the
painted reflection lanes. The cobblestone joints, collision bounds, camera
and deployment regions stay still. Two short wind cues read archer attack
signals on their current side of the arena. The wave transition releases a
small flock above the far wall. All effects draw behind the units.
Disabling motion shows the base WebP. Pausing and battle completion hold
the clock. The fallback plate keeps the prior shader.

## Reproduce

For each revision put the same scripts/dev/firing_square_review.gd recorder
in the project, import it and use an isolated directory. Example for Linux
with Godot 4.7.2 and a graphical display:

```sh
dest=$(mktemp -d)
mkdir -p "$dest/profile"
XDG_DATA_HOME="$dest/profile" godot --path . --audio-driver Dummy --windowed \
  --resolution 1280x720 --rendering-method gl_compatibility --fixed-fps 60 \
  --write-movie "$dest/native.avi" --script res://scripts/dev/firing_square_review.gd -- "$dest"
```

Compare fight.jsonl byte for byte. Seed 713, Knight, Ranger, Mage. Both
authored formations use Assault, starting again after 48 intermission
frames. No injected damage, altered stats, forced targets or fake projectile
paths. The opening plate is a backdrop-only inspection. The fights use the
production battle.tscn. In F6 choose the D383 crossfire playtest and switch
between line and staggered formations. Check the first release, the second
wave from behind the party, the pause and the last frame at victory.
