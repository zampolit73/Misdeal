# Armory combat 1.4 · melee reach and partial guard

2026-12-15 · F6 only · Godot 4.7.2 · `qa/armory-combat-1`. Builds on [Combat 1.3](ARMORY_COMBAT_1_3.md). [Initial melee pass](https://github.com/zampolit73/Misdeal/commit/30d7d02b45c00d2ef8bb8ff9cdc64d74a5751ec2), [crowded formations](https://github.com/zampolit73/Misdeal/commit/a011a4ae2a36da8219f13809e2f7e8d4cf18b0dd), [tested revision 36b2c029](https://github.com/zampolit73/Misdeal/commit/36b2c0298b23dc32d4c47a5d055ae4598d51f4d4).

## Reproduce in the editor

Open `scenes/dev/qa_hub.tscn` with F6. Search `combat14`. Select E, play and use F8 for F. F7 goes back, F9 reloads and F10 returns to the hub. Use the same roles, positions and enemy formation on both sides. Reapply any optional preset or key in each fresh trial. The recorded examples use seed 713, the default deployment, no upgrades and 60 fixed steps per second.

| Party | Formation and setup | What to watch |
|---|---|---|
| Knight | Центр, Натиск, no T or B | Compare the watchman at 3.18 s, the Armorer at 5.63 s and the Knight at 7.07 s. |
| Knight | Нижняя линия, Натиск, B before start on both sides | At 3.83 s the reduced sweep is immediately followed by the Knight’s return strike. Remove B for the full-damage control. |
| Knight, Ranger, Mage | Центр, T | At 3.32 s the Ranger interrupts the sweep. There is no shield response to a cancelled impact. |
| Ranger, Knight, Mage, Jack | Центр, Удерживать позицию | At 5.82–6.02 s both enemies converge on the Mage. Check that the smaller watchman remains visible. Use party index 5 in the audit for the recruited pet. |

B toggles the existing Iron Rosary on the trial Knight only. It cannot replace an occupied opening-guard slot or be toggled during combat. The equipment is discarded on reload. It changes the matched test loadout in both E and F. The default fight has no added mitigation.

## What changed

F uses the existing painted cels. The step uses an estimate of time to range or the current cooldown. The extended strike and recovery use the confirmed primary victim and HP loss. The step retreats over 0.36 s from the strike. The unit still owns targeting, damage, cooldown, hit stop and audio. No changes to campaign routing, unit resources, save data or rewards.

The extra drawing transform carries the shadow, depth, captions, health and contact effects. The hazard keeps the suit fixed, the first tether holds the Armorer and the warning and impact keep the Knight’s foot anchor on the authoritative floor. The existing attack and hit cels can move over that anchor. A short preparation tolerance stabilizes facing when separation alternately puts the Armorer just inside and outside range.

The Knight braces only after a smaller positive HP loss than the expected incoming attack or sweep, with a surviving target. In the lower replay the raised shield is visible for one 60 Hz tick before the counter. The pale spark stays at the shield contact for 0.16 s, across the return strike. There is no new block chance. The method uses the known enemy damage and sweep factor in this isolated encounter. Revisit the comparison if future enemies acquire variable outgoing modifiers.

## Verification

The extended audit on 36b2c029 passed 3,146 checks in 48 paired fights. At fixed 60 Hz all 25,049 corresponding simulation steps, 4,663 ordered attack, HP and audio events, and all recorded outcomes matched. The audit covered six parties in both formations on Assault and T, then parties 0, 3, 4 and 5 in both formations on defense, hunt and staged orders. No anchor or path violations across 128,637 living and fallen actor samples per side. The speed bound on E's approach lanes is independent of the short attack steps.

For each confirmed primary hit by an eligible melee actor, the audit measures from a manually marked point on the displayed contact cel to the nearest opaque sample in the victim’s scaled sprite. It samples one pixel per 2×2 block at the HP-loss tick, taking account of horizontal flip, stage projection and offsets. This is an approximation at 1280×720. It excludes lethal hits, the held sweep, ranged attacks, unconfirmed contacts and effects. It does not measure hit boxes or infer player perception. Both variants yielded the same 290 observations.

| Attacker | Hits | Median E → F, px | Within 3 px, E → F | Over 12 px, E → F |
|---|---:|---:|---:|---:|
| Knight | 95 | 15.11 → 5.74 | 16 → 35 | 51 → 26 |
| Watchman | 122 | 5.18 → 0.88 | 49 → 116 | 41 → 6 |
| Armorer | 73 | 24.13 → 1.07 | 7 → 56 | 56 → 12 |
| All | 290 | 12.96 → 1.09 | 72 → 207 | 148 → 44 |

Mean gap fell from 18.96 to 5.31 px. All 46 fights with a qualifying contact improved on average. Two solo Mage cases had no qualifying hits. In the center solo Assault trial, the Armorer’s first hit at 5.63 s went from 49.92 to 0.74 px. In the center solo Knight T trial near-vertical alignment is still difficult at 5.05–6.10 s. The worst remaining gap is 66.66 px. Nine individual contacts worsened by more than 3 px, eight of them by the Knight.

The full-rate overlap check uses the scaled opaque costumes of living units, ordered by drawn depth. Covered samples rose from 1,291,077 of 129,632,029 (1.00%) to 1,621,981 of 129,665,212 (1.25%). Closer contact brings more shallow overlaps. Both versions had eight actor samples at least half hidden, all Jack in the center hunt with four members (52.04% peak). The first F draft had 53 additional observations concentrated in four defense or staged fights. Letting the watchman pass on the near side, including near Jack, removed those new cases. The regression check now runs on every tick in the extended set. It excludes UI, labels, fallen bodies and Jack’s extra contour.

## Extra checks

- The F6 smoke test found 515 launch routes. The 20 checks in the local keyboard probe covered E and F, T, B on and off, lock after start, F8, F9 and F10. The probe used the real hub input path.
- With the Iron Rosary the lower sweep did 30.24 damage at 89% HP and 24.192 at 90%. The center watchman hit did 5.12 at 90% instead of 6.4. Only the two qualifying hits produced a brace. The no-Knight case rejected B. These probes set the starting health on the trial actor only.
- The solo center Assault, lower guarded Assault and center trio T trials also matched within each of 30 and 144 fixed fps. The existing timing differences across frame rates remain. No performance claim.
- A local probe submitted the draw transforms and checked 1,041 line origins, 410 floating numbers, 218 marks and 36 hero observations at sweep resolution. All 3,283 checks passed. This validates coordinates independently of captured color.
- License inventory was byte-identical to 1.3. The pre-existing mill hash and two unregistered Travel shader issues remain. No new art or audio imports. No release build, distribution or campaign promotion.

## Reproduce the paired measurements

```bash
audit=res://scripts/dev/armory_choreography_audit.gd
XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --fixed-fps 60 --script "$audit" -- melee extended
XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --fixed-fps 60 --script "$audit" -- melee 0 0 assault
XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --fixed-fps 60 --script "$audit" -- melee 0 1 guard
XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --fixed-fps 60 --script "$audit" -- melee 4 0 focus
XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --fixed-fps 60 --script "$audit" -- melee 5 0 defense
```

The single-case commands keep the standard even-tick silhouette sampling. The extended run samples every tick. Contact gaps are sampled on confirmed events in either mode.

## Native evidence

[Run 49451213480](https://github.com/zampolit73/Misdeal/actions/runs/49451213480) passed on 36b2c029. [Artifact 16839381358](https://github.com/zampolit73/Misdeal/actions/runs/49451213480/artifacts/16839381358) contains 11 pairs captured from Godot at 1280×720 with 60 fixed steps per second and video at 30 fps. All 92 checksums verified, including the revision. A/B, B/C, both C/D and all three D/E controls still pass.

| E/F clip | Checks | Frames per side | HP lost | Battle time |
|---|---:|---:|---:|---:|
| Center Knight | 655 | 294 | 74.72 | 9.78 s |
| Lower guarded Knight | 667 | 299 | 68.512 | 9.95 s |
| Center trio, T | 477 | 202 | 31.80 | 6.73 s |
| Center defense with Jack | 685 | 308 | 85.20 | 10.27 s |

The review movie opens on the center solo fight. It holds the Armorer contact at about 6 s and the reduced sweep with the counter already starting at about 17 s. The defense segment begins at 19.30 s. The watchman stays in the foreground, though the silhouettes still touch and Jack's label is offset to the left. The center trio follows at 22.50 s and F with the full HUD at 26.30 s. Seven of the eight E/F source videos were byte-identical to the preceding crowd fix. Only the F guard recording changed. The new glint was active for ten ticks in that fight and zero in the controls.

Normal-speed sound uses separate Godot Master bus replays at the same seed and frame rate. E/F audio requests matched within each fight (61, 62, 59 and 78 in table order). Native and sound replays matched on outcomes, impact records, contact gaps and covered pixel counts. The opaque sample denominator differed by 10 for the trio and 14 for defense in both variants. Sound is trimmed and gain adjusted. Maximum residual for non-footstep cues was under 44 ms. Slow sections and editorial holds are silent.

## Next review

Ask for player assessment of the contact distance and motion in F. Prioritize the Knight's vertical mismatch and the crowded captions if iterating. Use E as the unchanged visual control with the same loadout. No campaign adoption has been approved.
