# Armory combat 1.2 · attack weight and enemy falls

2026-12-15 · QA Hub only on `qa/armory-combat-1`. [Implementation 90b4cd24](https://github.com/zampolit73/Misdeal/commit/90b4cd24002128cbbd9f20d8dcd34b3b5ed29a40) builds on [Combat 1.1](ARMORY_COMBAT_1_1.md). No changes to F5, gameplay scripts, saves, imported art or audio. No approval for a campaign rollout.

## Play in Godot 4.7.2

Run `scenes/dev/qa_hub.tscn` with F6, search `combat12` and pick C. F8 goes to D, F7 returns to C, F9 repeats and F10 returns to the hub. Use the same unmodified starting positions, no upgrades and seed 713 in both variants. The previous pairs remain under `combat10` and `combat11`.

1. «Все герои — trio» and «Центр». Press T to load the same sample orders before each start. Watch the Mage extend the staff on the first release at 1.35 s, the Ranger interrupt the hold at 3.32 s, and the simultaneous falls of the Armorer and watchman at 5.60 s. Both versions win in 6.73 s and lose 31.8 hero HP at fixed 60 fps.
2. A solo Knight and «Центр». Use ordinary Assault without T. The Knight survives the sweep and delivers six strong hits against surviving targets. Watch the recovery at 4.57 s and the heavier armor fall near 6.23 s. The fight ends in 9.78 s with 74.72 HP lost at fixed 60 fps.
3. Solo Knight, lower line, ordinary Assault. The existing obstruction of `bone_thrall` near 4.25 s remains a separate staging issue. Repeat with the Knight and Mage on the lower line using T and check the Mage's name and silhouette at the crossing.

## Presentation contract

D inherits the C camera, floor projection, hazard, captions and original planning flow. The separate scene extends `armory_choreography.gd`. Anticipation uses the current target, distance, facing and cooldown. It can end without a strike. Only a confirmed attack selects the release, and only HP loss drives a reaction. The Knight transfers weight through existing attack cels 3–5. The Ranger draws, releases and recoils. The Mage reaches full extension on release, then lowers the staff. The held suit uses its existing sweep pose and cancellation rules.

The game has a strong-hit threshold and a separate low-health notification. There is no new critical roll or damage multiplier. On a survivor, the threshold is the greater of 18 HP and 18% of maximum HP, after mitigation. Lethal HP loss may be capped by remaining HP and is handled as a finish. A brief glint marks heavy contacts and finishes. The three enemy roles keep the six existing death poses and fade. Body and floor shadow move together on the drawing transform with decreasing speed. Projected travel is capped by role (20, 30 or 43 px before rounding) and by the arena bounds. The result still starts immediately, so the final enemy's complete slide need not be visible.

## Checks

The headless C/D audit with Godot 4.7.2 matched 24 pairs at fixed 60 fps across six lineups, two placements and two plans. It compared 11,286 corresponding steps and 2,164 ordered attack, HP-loss and audio-request events. All 1,158 checks passed. D recorded 435 positive losses, including 84 strong hits on survivors and 72 enemy deaths. The audit compared heavy responses with the unit's existing hit flash at the health signal. The B/C control also passed all 1,014 checks. The hub listed 513 routes. A separate viewport navigation run passed 12 checks including T, the start button, F8, F9 reset and F10 return.

A second local run enabled the existing alpha sampler on every pair. Across 5,637 samples per version, the covered share was 434,741 / 26,921,720 (1.615%) in C and 435,436 / 26,940,306 (1.616%) in D. This estimate samples opaque pixels of living actors and excludes captions, effects and falling enemies. One lower-line solo Knight sample still hides 97.23% of the watchman. The Mage was half-hidden in two samples instead of one with the lower Knight/Mage focus plan. The center trio with T had no half-hidden sample in either version.

| Center scenario | C covered | D covered | C worst actor | D worst actor |
|---|---:|---:|---:|---:|
| Trio, T | 1.61% | 1.60% | 48.09% | 47.37% |
| Solo Knight, Assault | 1.42% | 1.50% | 44.10% | 53.63% |

The four extra trio C/D comparisons at 30 and 144 fps matched within each frame rate. The pre-existing frame-rate dependency remains. With T on the lower line the party lost 91.4 HP at 30 and 16.0 HP at 144. This test covers one seed and does not establish balance.

## Native replay

[GitHub Actions 49441715232](https://github.com/zampolit73/Misdeal/actions/runs/49441715232) passed on 90b4cd24. The 1280×720 recordings used 60 simulation frames per second and sampled video at 30 fps. A/B and B/C passed 453 checks each. The C/D trio passed 460 checks with 202 combat frames per version and 408 captures including preparation and result stills. The solo Knight passed 638 checks with 294 combat frames per version and 592 captures. All 43 checksums verified across the four recordings. The software renderer reported unavailable V-Sync.

The review clip starts with D in the center trio and compares C and D side by side for the solo Knight. The half-speed detail repeats are silent. Watch the Ranger interrupt at 13.27 s, the Knight at 15.33 s and the Mage at 17.47 s. The two defeated actors still overlap as they settle. Sound at normal speed comes from the game's Master bus in separate fixed-rate Godot replays using identical orders and seed. The outcome rows and impact measurements matched the native recordings. All 59 trio and 61 solo audio requests matched across C/D in those replays. The clip uses the D mix with trim, fades and gain. After alignment the maximum timing residual of non-footstep requests was about 39 ms. This review did not test sample-accurate audiovisual sync.

## Reproduce

```bash
XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --fixed-fps 60 --script res://scripts/dev/armory_choreography_audit.gd -- impact
XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --fixed-fps 60 --script res://scripts/dev/armory_choreography_audit.gd -- impact 4 0 focus
XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --fixed-fps 60 --script res://scripts/dev/armory_choreography_audit.gd -- impact 0 0 assault
```

Omit `impact` for B/C. Pass individual roster indices 0–5, formations 0/1 and plans assault/focus to reproduce the per-pixel checks for all 24 pairs. The native workflow uses `scripts/ci/capture_armory_impact.sh` after the existing A/B and B/C comparisons.

The license inventory still reports the three pre-existing Travel shader issues documented in [Combat 1.0](ARMORY_COMBAT_1.md). No new imported media. The initial editor import could not retrieve the GUT version remotely. The focused checks run through SceneTree scripts. No release or packaging attempted. Next review the normal-speed contacts and remaining lower-line overlap with a player before considering any broader use.
