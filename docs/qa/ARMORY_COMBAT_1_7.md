# Armory combat 1.7 · Melee contact

2026-12-15 · Godot 4.7.2 · F6 on `qa/armory-combat-1` · [Code 9a8d2fc8](https://github.com/zampolit73/Misdeal/commit/9a8d2fc8b8b43a29d5ebe3a57999301393aa619b) · [Previous H comparison](ARMORY_COMBAT_1_6.md)

In H, the Knight could turn toward a Watchman below him, deal damage and still miss the sprite by 66.66 px. In I, the blade points down and passes within 3.42 px of the Watchman. The HP change is still at 5.92 s. The biggest remaining gap at 60 Hz is the Armorer approaching a Mage on the lower line.

## Review in Godot

Run `scenes/dev/qa_hub.tscn` with F6. Search `combat17` and launch H. F8 moves to I, F7 returns to H, F9 restarts, and F10 opens the hub. Apply the orders again after switching. The comparisons use seed 713, default deployment, no upgrades and a 60 Hz clock. Real-time play can give slightly different times.

| Party and order | Battle time | What to compare | H → I, px |
|---|---:|---|---:|
| Solo Knight, center, T before starting | 5.05 s | The Watchman passes on the left and turns toward the Knight | 52.56 → 0.31 |
| Same | 5.92 s | The Knight angles down toward the Watchman | 66.66 → 3.42 |
| Same | 8.32 s | The Knight raises the blade to the suit during the warning | 24.62 → 0.96 |
| Knight and Mage, lower line, «Общий натиск» | 4.37 s | The Armorer commits to a deeper step toward the Mage | 33.80 → 9.86 |
| Three heroes with Jack, lower line, «Прикрытие → охота» | 4.65 s | The Watchman makes room for Jack on the way to the Mage | 34.84 → 2.97 |

## How I works

I inherits H. Only the projected artwork changes. The Knight can use eight additional contact poses extracted in memory from the current D412 frame. The blade turns at the wrist while the painted hand, feet and torso stay intact. The release follows the displayed edge. A separate probe confirmed that all eight blade tips connect to the wrist through opaque pixels. The Armorer uses his existing near and far downward poses with extra preparation for a deep step. The Watchman faces the target in screen space through a crossing. His route leaves room for Jack even during a brief stop.

Each hit uses the victim's posed silhouette once, when the primary damage event is confirmed. A bounded adjustment fades during recovery. The sweep origin stays fixed. A small shoulder shift on the suit at the start of the warning does not move the floor marker. In a tight crossing the Knight settles back by two pixels to leave the Armorer visible. The earlier scenes keep their original defaults. Campaign scenes, damage, attack range, targeting, audio cues, rewards and saves are unchanged.

## Reproduction and limits

After import, use a disposable profile from the project root.

```bash
export XDG_DATA_HOME=$(mktemp -d)
for rate in 30 60 120
do
  godot --headless --path . --fixed-fps "$rate" --script res://scripts/dev/armory_choreography_audit.gd -- alignment extended
done
godot --headless --path . --fixed-fps 60 --script res://scripts/dev/armory_choreography_audit.gd -- alignment 0 1 guard
godot --headless --path . --fixed-fps 60 --script res://scripts/dev/qa_hub_smoke.gd
```

Replace `extended` with `0 0 focus`, `3 1 assault` or `5 1 staged` for the three review fixtures. Each full run checks 48 H/I pairs. All six parties try assault and focus in both formations. Four also try defense, hunt and staged orders. Within each rate the versions matched on initial state, simulation steps, ordered attacks, HP changes, audio requests and results. The simulation itself can differ between rates.

| Fixed rate | Checks passed | Paired steps | Events | Measured strikes per version | Gaps over 12 px, H → I | Worst gap in px, H → I |
|---|---:|---:|---:|---:|---:|---:|
| 30 Hz | 3,974 | 12,968 | 4,675 | 290 | 41 → 0 | 78.73 → 11.35 |
| 60 Hz | 3,989 | 25,049 | 4,663 | 290 | 40 → 0 | 66.66 → 9.86 |
| 120 Hz | 3,983 | 49,913 | 4,604 | 290 | 40 → 0 | 69.83 → 11.85 |

The audit measures distance at 1280×720 from the marked striking edge to the nearest sampled opaque pixel of the surviving target on the HP-loss tick. It samples one point per 2×2 block. It excludes kills, interrupted contact poses and the area sweep. The 12 px threshold is a review criterion. Small gaps remain. The audit independently rotates the original Knight measurement point, checks opacity at the painted endpoint and verifies the release origin within 0.72 px. A local negative control displaced one Watchman pose at 5.05 s. It triggered exactly one failure at 56.17 px.

At 60 Hz all 290 baseline measurements matched the previous G/H run. The 40 large gaps in H came from 22 Knight, 12 Armorer and six Watchman strikes. The mean gap fell from 5.20 to 1.66 px, the median from 1.07 to 0.98 px. Of the 290 paired measurements, 74 decreased, 209 stayed the same and seven increased by at most 0.14 px. All 944 HP changes, 25 first-link breaks and 52 resolved sweeps matched. The 128,637 actor samples per version passed the lane and hazard checks.

No living fighter was at least half hidden at any sampled tick in these three runs. At 60 Hz, the share of covered costume pixels rose slightly from 1.256% to 1.274%. The worst single overlap rose from 49.32% to 49.68%. Coverage counts living costumes in projected depth order. It excludes text, effects and fallen units. The lower-line guard test passed 84 checks with 24.192 sweep damage and ten glint ticks on both sides. All 518 F6 entries passed the smoke test. Local input and link probes passed 22 and 30 checks respectively. The F/G hero anchor replay passed all 242 checks.

The development license inventory matches 1.6. The existing mill shader hash and two unregistered Travel shaders still need review. No new art or shader was added.

## Native evidence

[Godot workflow 49471047078](https://github.com/zampolit73/Misdeal/actions/runs/49471047078) on 9a8d2fc8 produced artifact 16847437076. All 21 checksums matched. The three pairs passed 3,170 checks across six 1280×720 recordings at 60 fps, twelve stills and three traces. Each version has 640 frames for the Knight, 369 for the duo and 447 for the group with Jack.

`Misdeal_Armory_17_HI.mp4` opens with normal-speed footage, then compares five hits side by side at half speed. Freeze frames start at 3.53, 6.33, 9.13, 11.93 and 14.73 s. The full I fight starts at 16.57 s. The live sections use a separate clean Godot I audio capture from d969b25f for the solo fight. Its 57 audio events and hit times matched the final replay. The maximum residual for non-step cues after alignment was below 44 ms. All 170 cue requests matched H across the three pairs. Slow motion and holds are silent. The H.264/AAC review decoded end to end, 817 frames at 1280×800. SHA-256 is `6ee33f8c46fbaeccfcf3dd1ae909dcf4e7531a201bef44998fecc12005836b99`.

Keep this F6-only until the owner reviews the step and recovery at normal speed. Pay particular attention to the lower-line Armorer and the Watchman's spacing next to Jack.
