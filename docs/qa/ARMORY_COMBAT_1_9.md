# Armory combat 1.9 · The final hit

2026-12-15 · Godot 4.7.2 · [Implementation 8085653e](https://github.com/zampolit73/Misdeal/commit/8085653ea9b68dce30a212b0d9a9ac2407617037) · [Input correction d39c8464](https://github.com/zampolit73/Misdeal/commit/d39c846460e5f65c7164031271b5bcd4df8dffa4) · [J reference](ARMORY_COMBAT_1_8.md)

K is an isolated F6 comparison on `qa/armory-combat-1`. In J, the victory panel appeared on the last damage tick. In K, the same tick still decides the outcome, stops combat and triggers the existing victory sound. The panel waits 0.70 seconds while the last enemy falls. F5, campaign saves, rewards and enemy decisions remain unchanged.

## Review at game speed

Open `scenes/dev/qa_hub.tscn` with F6. Search `combat19` and launch J. F8 opens K, F7 returns to J, F9 restarts and F10 returns to the hub. Use center placement and no upgrades for each comparison. The times below use seed 713 at 60 Hz.

| Party and order | Fight time | What to watch |
|---|---|---|
| Solo Knight, T before start | 5.13 s and 6.75 s | The Armorer catches his weight midway down. The Watchman slips further and reaches the floor sooner. |
| Solo Knight, default attack | 6.23 s | The suit pauses, then settles as the plates reach the ground. Watch the live actor in front of it. |
| All three heroes, T | 5.60 s | One Mage hit drops the Armorer and Watchman on the same tick. The Watchman reaches the floor first. The Ranger finishes the fight at 6.73 s. |
| Solo Knight, T | 10.67 s | The Knight makes contact and lowers the blade. The suit falls. The panel appears at 11.37 s. |

To skip the finish, press Space, click or tap once while the panel is hidden. The first input reveals the result and is consumed. A loss still opens its panel immediately.

## Implementation

- `scripts/dev/armory_falls.gd` inherits J. The Watchman, Armorer and Empty Armor use the same six painted death poses as before. The final pose starts at 0.320, 0.445 and 0.485 seconds respectively, rounded up to the next rendered frame. Each role distributes the original displacement differently. Late poses draw behind live actors. A short burst at the floor marks the landing.
- A lethal Knight contact samples the victim once. Where applicable, K uses the earlier wrist adjustment and contact glint, then lowers the blade for the last hit. Death of a target does not retime a hero's next attack.
- Only the presentation advances after a win. There is no timer that can fire after a restart. The audit observes an extra 0.90 s beyond the result tick, separately from combat. It verifies stable elapsed time, outcome and event count, a usable return button, order review and an isolated save path.

## Paired runs

| Fixed rate | Checks passed | Paired steps | Events | Complete before panel J → K | Panel delay in K | Worst melee gap in both |
|---|---:|---:|---:|---:|---:|---:|
| 30 Hz | 7,298 | 12,968 | 4,675 | 85 → 144 | 21 frames | 11.35 px |
| 60 Hz | 7,328 | 25,049 | 4,663 | 86 → 144 | 42 frames | 9.86 px |
| 120 Hz | 7,316 | 49,913 | 4,604 | 86 → 144 | 84 frames | 11.85 px |

At each rate 48 J/K pairs cover six parties, two formations, assault and focus. Four parties also use defense, hunt and staged orders. Each pair matched on starting state, combat steps, ordered events, audio requests, death sources, death times and outcome. The comparisons are within a rate. Differences in event counts between rates predate K. All seven baseline reports for J matched the saved 1.8 runs.

A complete fall means all six distinct textures appeared in order while the sprite was in the visible scene tree, opacity was at least 90% and the panel was hidden. This counts 144 deaths per version at each rate. It does not claim every costume pixel was unobstructed. J showed no pose of the last death in any of the 48 wins at each rate. K showed all six every time without a skip.

At 60 Hz there were 944 HP losses, 25 first-link breaks and 52 resolved sweeps. The Mage dealt 62 lethal hits, the Knight 42, the Ranger 38 and Jack 2. The fraction of sampled living costume pixels covered went from 1.2733% to 1.2746%. Both peaked at 49.68%. The 290 measured melee gaps at each rate were identical. The gap test excludes lethal blows and area attacks. It measures opaque silhouettes on the damage tick at 1280×720.

## Reproduce after import

```bash
export XDG_DATA_HOME=$(mktemp -d)
for rate in 30 60 120
do
  godot --headless --path . --fixed-fps "$rate" --script res://scripts/dev/armory_choreography_audit.gd -- falls extended
done
godot --headless --path . --fixed-fps 60 --script res://scripts/dev/armory_choreography_audit.gd -- falls 0 1 guard
godot --headless --path . --fixed-fps 60 --script res://scripts/dev/armory_result_smoke.gd
godot --headless --path . --fixed-fps 60 --script res://scripts/dev/qa_hub_smoke.gd
```

Use `falls 0 0 focus`, `falls 0 0 assault` and `falls 4 0 focus` for the three recorded pairs. `FALL_RESULT` lists the death time, source, poses, poses before the panel, texture transition times on the unit clock, opacity, travel and landing marker. The panel tick is relative to the result. The tail field counts only frames written to disk.

The guard replay passed 157 checks with 24.192 sweep damage, one brace and ten glint ticks per version. F6 smoke found 520 valid routes. Local probes passed 22 key checks and 30 interruption and cleanup checks.

The first skip probe sent window coordinates that missed the visible playfield in headless mode. The new test uses viewport coordinates from the future button rectangle. This exposed a real input issue in 8085653e. The battle control could consume a pointer event before the skip callback received it. In d39c8464 K consumes the skip before GUI dispatch. The same point now reveals the result on the first click and returns to the hub on the second. The 48 result checks passed at each of 30, 60 and 120 Hz. They include simulated touch, Space, F9 during the delay, forced defeat and restoration of the QA profile. No physical touchscreen or Windows test was performed. The development license report matched the previous baseline with three unresolved shader issues for the mill and Travel. No assets, shaders or dependencies were added.

## Native evidence

[First capture 49478952353](https://github.com/zampolit73/Misdeal/actions/runs/49478952353) · artifact 16851765594 · 8085653e. All six triggered Armory workflows passed, including the previous comparisons that share the audit.

The Linux OpenGL compatibility renderer produced six 1280×720 recordings at 60 fps, twelve stills and three traces. The 21 checksums and 4,071 native checks passed. Each version contains 694 frames for solo focus, 641 for solo assault and 458 for trio focus, including 54 frames of aftermath per clip. The native and headless traces agreed on heroes, enemies, melee gaps, ground contacts, visible death poses and results.

`Misdeal_Armory_19_JK.mp4` compares J on the left with K on the right. At 7.13 s the close-up freezes the Watchman 0.35 s after the hit. At 10.33 s the Mage drops two enemies together. At 12.40 s compare when each panel appears. The full K fight starts at 15.07 s. The normal speed sections use a separate Godot capture of the K master bus. All 57 audio requests matched J, with no discarded samples and a maximum non-step cue residual under 44 ms after alignment. The half-speed sections and the freeze frame are silent. The 26.63 s H.264/AAC review decoded end to end with 799 frames at 1280×800. SHA-256 is `6b926d616f83cbbcbd13437df6e5428539bc83cae0c32190812acf66a026e087`.

[Repeat capture 49480321660](https://github.com/zampolit73/Misdeal/actions/runs/49480321660) · artifact 16851532456 · d39c8464. All 48 input checks and 4,071 native checks passed. All six video files, twelve stills and three traces matched the first capture byte for byte. The full 30, 60 and 120 Hz headless logs also matched the first pass byte for byte. The review clip therefore shows the same unskipped finish as the input correction.

Next judge the duration of the finish at 1×. Compare the campaign Armory with K in isolation before selecting changes for F5.
