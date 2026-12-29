# Funeral Procession V2 · approved · 29 December 2026

Based on main at `92fb2d8c7fc7e9557d7ee06d44cc67cb87da943a`. The owner approved [the reviewed version](https://github.com/zampolit73/Misdeal/pull/173) at `681c5ffa3ed5b1c9759ebdee96127f2429aaf857` for main on 29 December 2026. No change to the camera, paving, HUD, balance, cards, audio, saves or animation atlases.

## Origin and scope

The existing cathedral B painting `assets/pixel/battle/arenas/qa_art_correction_85/funeral_procession_b.webp` is unchanged (SHA-256 `693278c457cc9bbe389fa5a3346cfc1e962e7f3e0dff17d5402bf559d1a0707a`). The new project shader samples this same runtime texture. Nine small patches bound the cathedral motion. Five torn banners move below fixed seams. Two depths of mist cover the open gate and sill. Eight candle groups flicker. All drawing stays behind combat.

The child reads only the encounter's Last Rite controller. Warning progress follows its one-second telegraph. Revive count drives a cold updraft. Active fury drives a warm sweep from the gate towards the outer candles. Stopping the rite clears light cues. Turning motion off restores the painting. The shared graveyard and the alternate arcade do not mount the effect. Pause and result freeze the clock. For rollback remove the motion binding and child, leaving cathedral B in place.

## Repeat the comparison

Use a new isolated profile per take. From the project root with a graphical display and imported resources, run the following in Bash.

```bash
out=$(mktemp -d)
for v in A B; do
  d="$out/$v"
  mkdir -p "$d/profile"
  XDG_DATA_HOME="$d/profile" godot --audio-driver Dummy --disable-vsync --fixed-fps 60 --resolution 1280x720 \
    --write-movie "$d/full.avi" --script res://scripts/dev/funeral_procession_review.gd -- "$d" "$v"
done
cmp "$out/A/fight.jsonl" "$out/B/fight.jsonl"
```

The reference take was recorded before runtime changes. A on this branch disables motion to reproduce that reference. B enables motion. Solo Knight, seed 713, assault with formation 0 and defense with formation 1. Both battles run through the first resolution plus 155 frames. No scripted damage in the movie. The final comparison trims matching intervals and adds captions, replay crops and project courtyard ambience outside the combat clips.

## Local checks

- Godot 4.8 stable, OpenGL Compatibility on Mesa llvmpipe. The 4.7.x target was unavailable locally. This run does not measure player hardware performance.
- Movie Maker at 1280×720, 60 Hz. Revival at frame 704 and fury at 1327. All 1,228 paired state samples match byte for byte, including positions, health, life flags, unit animation states and rite phases. Trace SHA-256 `7c86686b46eff71e2ef24dd5758d8054bbd2512b456aff90bdc411b2bb0cebea`. Across 15 pairs of lossless stills every changed pixel fell inside the nine patches. Additional controlled 960×540 render checks covered warning, both effects, freeze and static mode.
- `funeral_motion_smoke.gd` passed 24 checks. `last_rite_smoke.tscn -- --ci-exit` passed after updating its obsolete 35-card expectation to the current 46 in RunState and test_final_five_events. Both card membership checks remain. Original failure occurred before the ritual cases. No change to the roster.
- `funeral_procession_smoke.tscn -- --ci-exit` passed 54/54 simulations. GUT `test_art_correction_8.gd` filtered to `funeral_procession_selected` passed 150 assertions.
- Arena scale 150/150, campaign planning 22 encounters plus party and wave checks, QA hub Act I 574/574 including the A/B/C return path.

## Godot 4.7.2 · pre-merge checks

[PR verification](https://github.com/zampolit73/Misdeal/actions/runs/52539763835) passed 641/641 GUT tests including the Last Rite background test, 22 campaign encounters and 1,656/1,656 QA Hub checks. The hub exercised A → B → C → A during this encounter. The [Court regression suite](https://github.com/zampolit73/Misdeal/actions/runs/52539763863) passed its separate 54 fights. Hosted graphical jobs used the dummy audio driver. The paired video above was recorded on 4.8.
