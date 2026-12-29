# Grave Bell V2.1 · Act I · 29 December 2026

The owner preferred the original cemetery and requested the paving and bell movement from the [V2 study](https://github.com/zampolit73/Misdeal/tree/bb86c7716f98a1aa1a1295d95ee8c4fe54482ea2). The V2 belfry layout is superseded. The owner approved [V2.1](https://github.com/zampolit73/Misdeal/commit/71e697dd9deeac4272cbaf756049c15a1bddb927) on 29 December 2026. The preview was based on `e2db60b8343b280a2ad9475dce1bf65f463ca818`. The old chapel, moon, lanterns, graves, foreground and right-hand belfry stay in place. The top of the bronze remains behind the existing orders panel in combat. The UI and camera are unchanged.

## Artwork and source records

- Existing project source `assets/pixel/battle/arenas/qa_art_correction_84/grave_bell_b.webp`, SHA-256 `d62dae9c8ad0d94d7db64c8b04d169795cd443d51be53f7b95e0e035423d9f71`. Preserve this asset at runtime. It supplies the moving bronze and the original reference for the comparison.
- Paving donor `assets/pixel/battle/arenas/grave_bell_v2.webp` at `bb86c7716f98a1aa1a1295d95ee8c4fe54482ea2`, SHA-256 `8ca6dcfb918c95b4cc9943d06bf26dd0c7812bc308f4100021eac16fd73d4364`. Original provenance and prompt summary in [V2 QA](https://github.com/zampolit73/Misdeal/blob/bb86c7716f98a1aa1a1295d95ee8c4fe54482ea2/docs/qa/arena_scale_pass/grave_bell_v2.md). Only the paving was transferred. A soft edge meets the original steps, gate, lamps and broken stones.
- OpenAI ImageGen edit `exec-00bf5b59-dbf1-48f3-8aaa-7a1933ecf83e.png`, SHA-256 `c2e2a4564e360473b29c95d7a3503757699c93f7b6aa9292456d332904efcede`. Sole input was the original B. The brief was to remove the fixed bronze and clapper, fill the occluded area with distant night mist and window tracery, and retain the beam and rope. Resized once to 1280×720. The small masked area behind the animated prop is the only part of this edit used.
- Combined lossless plate `assets/pixel/battle/arenas/grave_bell_v21.webp`, SHA-256 `602af73e25e0c9080a7edc7fa0ab258ffd928632eeff95ec7b835fab823a34dc`. Pixel comparison against the original has zero differences in 940×308 at (0,0), 139×308 at (1141,0) and 1280×32 at (0,688). A central rectangle of 752×156 at (264,383) matches the donor exactly. Reinspect release packaging separately.

## In game

The axle is back at its painted location (1034,55). Reduced angular travel keeps the bronze inside the narrower arch. The clapper lags the casting and a brief highlight follows the existing crack. Only the first effective heal from the enemy bellkeeper triggers movement. Two recipients on one tick produce one stroke. Static mode preserves the bell and the motion settles after 3.6 seconds. The F6 art gallery mounts the rig only for variant B. Variant A is the shared cemetery and C is the ruined abbey. In the movie, A is the original live Grave Bell and B is this candidate.

## Capture recipe

Run from an imported Godot project in a graphical Linux session. Both deployments use seed 713, Ranger, Knight, Mage and Jack with a fresh isolated profile for each run.

```sh
set -eu
dest=$(mktemp -d)
for v in A B; do
    out="$dest/full$v"
    mkdir -p "$out/profile"
    XDG_DATA_HOME="$out/profile" godot --path . --audio-driver Dummy --fixed-fps 60 --disable-vsync --resolution 1280x720 --write-movie "$out/full.avi" --script res://scripts/dev/grave_crossfire_review.gd -- "$out" "$v" --bell
    alt="$dest/small$v"
    mkdir -p "$alt/profile"
    XDG_DATA_HOME="$alt/profile" godot --path . --audio-driver Dummy --fixed-fps 60 --disable-vsync --resolution 960x540 --script res://scripts/dev/grave_crossfire_review.gd -- "$alt" "$v" --bell --small --alternate
done
cmp "$dest/fullA/fight.jsonl" "$dest/fullB/fight.jsonl"
cmp "$dest/smallA/fight.jsonl" "$dest/smallB/fight.jsonl"
```

## Local evidence

The capture was made on the game code at `88e58c10847743b51de32b2e5d58378085fa98fe` with these arena changes. The preview also preserves later unrelated test cleanup and Jack event work from main. The campaign check was repeated with the current mixer cleanup.

- Captured both deployments with Godot 4.8 stable on Linux, GL Compatibility and Mesa software rendering, at fixed 60 fps. Target version remains Godot 4.7.x. No release build.
- Standard 1280×720. Both traces have 990 states, 34 damage events and two heals (+18 and +18 on engine frame 495). Victory occurs at sample 951. The matching trace SHA-256 is `36968ed9032f4ed4a29b71a3bed50ea759cc330359eea5f73d97c9f99bcff5bd`.
- Alternate 960×540. Both traces have 769 states, 29 damage events and two heals (+18 and +14.4 on engine frame 337). Victory occurs at sample 730. The matching trace SHA-256 is `7abfc689eaab5da0e105b998cdcebafade87536f8d2e1de0707b05493f070d2c`.
- First close-up comparison found four changed pixels at the tip of the clapper after settling. Reset the secondary motion to zero at rest. The repeated before and after rest frames now match exactly. The video ends with a separate Godot replay of the backdrop cue synchronized to the recorded battle.
- `arena_scale_pass_smoke.gd` passed 150/150, including both original anchor checks, single trigger, pause, static mode, settling and switching F6 variants. `combat_planning_campaign_smoke.gd` passed 22 encounters and the two-wave handoff. `qa_hub_routes_smoke.gd -- --act1-only` passed 571/571 checks including 48 live cards, 29 Travel routes and two fixed Court replays.
- Development asset inventory passed with 2,525 registered paths, zero warnings and zero errors. No external art was imported. The local reference index was unavailable. The retained project sources at the revisions above served as direct references.
- Review movie Misdeal_Grave_Bell_2_1_AB.mp4, 43 seconds, 1280×720 at 60 fps. SHA-256 `032c1f6e6d571565f2b0a5326404aea49e8148696bb35fd1f7718070feffc5c1`. Full fights start at 5.2 and 21.6 seconds. Close-up starts at 38 seconds.
