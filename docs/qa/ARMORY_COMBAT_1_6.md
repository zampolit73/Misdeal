# Armory combat 1.6 · Enemy movement

2026-12-15 · Godot 4.7.2 · F6 on `qa/armory-combat-1` · [Implementation 64d62c46](https://github.com/zampolit73/Misdeal/commit/64d62c466c43f437ddaf11adeb0d630cd29da099) · [Previous G comparison](ARMORY_COMBAT_1_5.md)

## Review in Godot

Run `scenes/dev/qa_hub.tscn` with F6 and search `combat16`. Open G. F8 moves to H, F7 returns to G, F9 restarts and F10 returns to the hub. Reapply the same orders after changing scenes. Use default deployment and no upgrades. The times below use seed 713 and a fixed 60 Hz clock.

| Setup | What to watch in H |
|---|---|
| Solo Knight, center, «Натиск» | Compare the three strides as they enter. The suit raises the axe, absorbs a hit during the warning and sweeps at 3.67 s. At 4.93–5.63 s the Armorer holds the hammer even during brief pauses. |
| Solo Knight, lower line, «Натиск» | The Armorer attacks downwards at 3.98 s. The Watchman recoils at 7.23 s and lunges again at 7.75 s. |
| All three heroes, center, T | The Ranger targets the Armorer. The suit folds at 3.32 s with no contact cel, trail or sweep damage. |
| Solo Knight, lower line, B and «Натиск» | Check that the partial guard still precedes the immediate counter. B toggles the trial Iron Rosary before combat. |

## Presentation boundaries

H inherits G and uses only the existing Armory textures. A foot cycle uses the actor's actual distance travelled during walking. Camera motion, formation spacing and the displayed lunge contribute no distance. The cycle spans 57 world pixels for the suit, 48 for the Armorer and 38 for the Watchman. The suit dwells on planted feet. The Watchman leans forward. Small corrections from crowd separation no longer turn the attacker away from a living target.

The suit keeps the authoritative warning even when struck. Only the hazard's resolve signal starts the sweep trail. A broken first link gets a 0.42 s slump if the link was visible. The first cancellation cannot suppress a later sweep. In a close crossing with the Knight the horizontal follow-through falls from 14 to 6 px. The sector and vulnerability timer retain their original coordinates and timing.

The Armorer starts loading within an estimated 0.49 s of contact. Once in that window, a small backward step cannot lower the hammer while the target stays the same. His recovery can last 0.46 s and eases away from the Watchman in a crossing. The Watchman loads over at most 0.15 s, draws back up to 13 px after a confirmed strike and settles by 0.34 s. An approach estimate can change as fighters move. It never applies damage. Both keep F's confirmed contact, including the two downward cels. The hit reaction uses the incoming direction, the original strong-hit flag and the role. Lethal hits use the existing fall.

No campaign route, AI decision, resource, save, reward, command, audio cue or combat statistic changed. No approval for F5 is implied.

## Reproducible checks

After import, use a disposable profile and the project root.

```bash
export XDG_DATA_HOME=$(mktemp -d)
godot --headless --path . --fixed-fps 60 --script res://scripts/dev/armory_choreography_audit.gd -- enemies extended
godot --headless --path . --fixed-fps 60 --script res://scripts/dev/armory_choreography_audit.gd -- enemies 0 1 guard
godot --headless --path . --fixed-fps 60 --script res://scripts/dev/armory_choreography_audit.gd -- enemies 4 0 focus
godot --headless --path . --fixed-fps 60 --script res://scripts/dev/qa_hub_smoke.gd
```

The extended run passed 3,626 checks. All 48 paired fights matched on initial state, 25,049 simulation steps, 4,663 ordered attack, HP-loss and audio events, and final state. Each version recorded 944 HP losses, 25 first-link interruptions and 52 resolved sweeps. The six party presets include Jack. Both formations use assault and focus. Four presets also use defense, hunt and staged orders. Lane and hazard checks covered 128,637 actor samples per version.

| Projected costumes and melee at 1280×720 | G | H |
|---|---:|---:|
| Opaque samples hidden by a living costume | 1.232% | 1.256% |
| Worst single overlap | 49.32% | 49.32% |
| Actor ticks at least half hidden | 0 | 0 |
| Worst overlap, trio defending in the center | 48.03% | 40.00% |
| Melee samples | 290 | 290 |
| Median gap to target | 1.09 px | 1.07 px |
| Gaps above 12 px | 44 | 40 |
| Largest gap | 66.66 px | 66.66 px |

The coverage test samples 2×2 opaque costume blocks in projected depth order at every live tick. It excludes captions, effects and fallen units. Early H drafts obscured the suit once under the Knight and the Watchman twice under the Armorer. The reduced follow-through and crossing adjustment cleared those frames. Mean coverage is very slightly higher in H.

The contact measure uses the marked tip and the nearest sampled opaque pixel on a surviving victim. All 195 Armorer and Watchman distances match G. The suit's different posture changes some Knight distances. Two gaps increased by more than 3 px. None crossed upward through 12 px. The 40 remaining large gaps include 22 Knight, 12 Armorer and six Watchman strikes. For the two largest, run `enemies 0 0 focus`. At 5.05 s the Watchman is 52.56 px short of the Knight, and at 5.92 s the Knight is 66.66 px short of the Watchman. For the largest Armorer gap, use `enemies 3 1 assault` at 4.37 s against the Mage. Check those three oblique contacts before widening rollout.

The guard replay passed 75 checks with 24.192 sweep damage and ten glint ticks on each side. The trio matched within each of 30, 60 and 120 Hz. Tick counts were 208, 404 and 799. Timing varies across rates. The earlier B/C through F/G comparisons each passed a center trio replay. The F6 smoke test found 517 valid routes. Local input probes passed 22 checks including T, B, restart, navigation and Mage target loss. A separate controlled probe passed 30 checks for a late interrupt, an Armorer lost before the warning, a real second sweep and multiplier cleanup. The six hero anchor categories in H kept all 159 samples within 1.62 px of their painted features.

The development license inventory has the same three existing errors as G. The mill shader hash differs and two Travel shaders lack registration. No art or shader was introduced. This QA branch is unsuitable for release.

## Native evidence

[Paired native run 49466457457](https://github.com/zampolit73/Misdeal/actions/runs/49466457457) passed on 64d62c46. Artifact 16845765084 has six 1280×720 recordings at 30 fps, twelve stills and three traces. All 21 checksums matched. Godot produced 202 frames per version for the trio, 294 for the Knight in the center and 299 for the lower line. The three pairs passed 487, 665 and 675 checks respectively. Inspection included the held hammer across the brief pauses at 5.18 and 5.40 s, the real sweep and the interrupted link.

The 24-second review `Misdeal_Armory_16_GH.mp4` shows matched crops at normal and half speed. The full H trio starts at 17.27 s. Normal-speed audio comes from separate Godot H captures of the same scenarios. All 182 cue requests matched G. The largest residual after alignment was below 39 ms for non-step cues. Slow sections are silent. The H.264/AAC review decoded end to end, 720 frames at 1280×800. SHA-256 is `6da87440676212b33063773a3b2543de0190e15fdc3fe380bfda168bec431054`.

Review the three enemies at game scale before any campaign work. A separate pass can address the close-range gaps above without altering damage, range or enemy timing.
