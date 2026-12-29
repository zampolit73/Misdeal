# Grave Bell V2 · Act I visual review · 29 December 2026

Review branch `visual/grave-bell-v2` starts from `360cb71e8ec0ee7a2c7dbc39595160593229244f`. Pending owner review. The comparison movie `Misdeal_Grave_Bell_AB.mp4` has SHA-256 `3c7bd59e6d4801c97caf082643d9e9bd7897b1c3e3ef0fcf4392d45de9b0ff3f`. The first 4.2 seconds compare empty stages. The previous and proposed fights start at 4.2 and 20.6 seconds. The last five seconds replay the same first heal in two synchronized crops.

## Stage and cue

The ruined iron gate at left replaces a second bright chapel similar to Graveyard Ambush. The broken arch frames the original cracked bronze at (800, 108), clear of the order panel. Keep the previous painting in the build. The bell samples it at runtime. The clapper swings separately and a short glint follows the split. The first positive heal by the opposing grave bellkeeper starts one 3.6 s damped swing. Multiple recipients in a single frame cannot restart the cue. No extra audio trigger, gameplay timer, camera, formation, healing or balance changes.

The movie uses A for the **previous live** backdrop and B for V2. In the F6 art review the three choices are the shared graveyard, V2 with the bell, and the ruined abbey. Only V2 mounts the moving layer.

## Provenance

- Sole reference from Misdeal, `assets/pixel/battle/arenas/qa_art_correction_84/grave_bell_b.webp`, SHA-256 `d62dae9c8ad0d94d7db64c8b04d169795cd443d51be53f7b95e0e035423d9f71`.
- OpenAI ImageGen edit `exec-9b7c65f8-551a-4879-b69f-99df7e178e0d.png`, 1672×941, SHA-256 `87e616b9f9d7b03cbba6286c7dedca9eca77711d75c28278d8a4a65421a8a851`. Brief condensed below.
- Lanczos resize to 1280×720 and lossless WebP output `assets/pixel/battle/arenas/grave_bell_v2.webp`, SHA-256 `8ca6dcfb918c95b4cc9943d06bf26dd0c7812bc308f4100021eac16fd73d4364`. The background leaves the arch empty for `grave_bell_swing.gd`. Review release packaging separately.

> Keep a clear lane over wet night flagstones and warm lamps at the corners. Replace the lit left chapel with an ivy-covered iron crypt gate. Frame a misty hillside with a ruined belfry just right of center. Leave the beam clear for a suspended bell. Keep the floor free of emblems.

## Reproduce

Use imported project assets in a graphical Linux session with fresh profiles. The team of Ranger, Knight, Mage and Jack faces two skeletons and the bellkeeper with seed 713.

```sh
set -eu
dest=$(mktemp -d)
for variant in A B; do
    out="$dest/$variant"
    mkdir -p "$out/profile"
    XDG_DATA_HOME="$out/profile" godot --path . --audio-driver Dummy --fixed-fps 60 --disable-vsync --resolution 1280x720 --write-movie "$out/full.avi" --script res://scripts/dev/grave_crossfire_review.gd -- "$out" "$variant" --bell
    alt="$dest/alt$variant"
    mkdir -p "$alt/profile"
    XDG_DATA_HOME="$alt/profile" godot --path . --audio-driver Dummy --fixed-fps 60 --disable-vsync --resolution 960x540 --script res://scripts/dev/grave_crossfire_review.gd -- "$alt" "$variant" --bell --small --alternate
done
cmp "$dest/A/fight.jsonl" "$dest/B/fight.jsonl"
cmp "$dest/altA/fight.jsonl" "$dest/altB/fight.jsonl"
```

## Local verification

Godot 4.8 stable on Linux, GL Compatibility, fixed 60 fps. The project target remains 4.7.x. Inspected the bare stage, HUD, first heal and victory. Both A/B pairs produced byte-identical combat traces.

| Formation | Samples | Damage events | Heals in one frame | Victory sample |
| --- | ---: | ---: | --- | ---: |
| Standard 1280×720 | 990 | 34 | 18 and 18 | 951 |
| Alternate 960×540 | 769 | 29 | 18 and 14.4 | 730 |

- Standard trace SHA-256 `36968ed9032f4ed4a29b71a3bed50ea759cc330359eea5f73d97c9f99bcff5bd`.
- Alternate trace SHA-256 `7abfc689eaab5da0e105b998cdcebafade87536f8d2e1de0707b05493f070d2c`.
- `arena_scale_pass_smoke.gd` passed 143/143 checks, including the single strike, pause, static mode and gallery changes.
- `combat_planning_campaign_smoke.gd` passed 22 encounters and wave handoff.
- `qa_hub_routes_smoke.gd -- --act1-only` passed 571/571 checks covering 48 live cards, 29 Travel routes and two fixed Court replays.
- Development inventory passed with 2,525 registered paths, zero warnings and zero errors.
