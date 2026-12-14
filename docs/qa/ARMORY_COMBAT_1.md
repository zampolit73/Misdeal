# Cursed Armory · first swing experiment

2026-12-15 · `qa/armory-combat-1` · Based on `d8c5d192`. The registered encounter, campaign deck, saves, rewards, stats, audio and existing art stay unchanged. This experiment has no live approval.

## Play the pair

1. In Godot 4.7.2 run `scenes/dev/qa_hub.tscn` with F6. Search `combat10`. Choose «Все герои — trio» (Knight, Ranger, Mage), no upgrades, enemy formation «Центр».
2. Open A, press T in preparation with the order editor closed and start the fight. T replaces all orders with an editable example. One hero targets the Armorer first, using Ranger, then Mage, then Knight in order of availability. The others attack the nearest enemy.
3. Open B with F8 or return to the hub with F10. Use the same party, formation and T. F9 replays the scene. Repeat on «Нижняя линия» and compare with «Общий натиск» without T.
4. Watch for the amber link at the feet during the first warning. A broken link, no impact, and shrinking pale arcs mark a successful interrupt. The result subtitle reports total hero HP lost, excluding Jack. For the lower line, select that variant explicitly in each route in the hub. No changes of orders during combat.

A keeps the existing 110° swing. In B positive HP loss to the Armorer during the first 1.1 s windup cancels the swing. Killing him beforehand also cancels it. A nonlethal hit before the window does nothing. An interruption exposes the armor for 3 s at the existing 1.25× incoming damage multiplier. Ordinary swings retain the original 1.6 s recovery and cannot be interrupted after the first warning. The effect is local to the F6 candidate.

## Matched results

Godot 4.7.2 headless, fixed 60 fps, seed 713. Total hero HP lost, lower is better. † marks an interrupted first swing. These are specific scenarios, not win probabilities.

| Party | Formation | A assault | B assault | A with T | B with T |
|---|---|---:|---:|---:|---:|
| knight | Center | 74.72 | 74.72 | 122.56 | 122.56 |
| knight | Lower | 74.56 | 74.56 | 111.52 | 81.28 † |
| ranger | Center | 68.32 | 68.32 | 109.92 | 49.44 † |
| ranger | Lower | 55.52 | 55.52 | 92.48 | 62.24 † |
| mage | Center | 36.48 | 6.24 † | 79.68 | 49.44 † |
| mage | Lower | 30.24 | 0.00 † | 60.48 | 30.24 † |
| knight / mage | Center | 96.48 | 96.48 | 137.88 | 103.86 † |
| knight / mage | Lower | 82.26 | 14.22 † | 123.48 | 89.46 † |
| knight / ranger / mage | Center | 69.60 | 69.60 | 209.40 | 31.80 † |
| knight / ranger / mage | Lower | 69.40 | 31.60 † | 129.40 | 91.60 † |
| ranger / knight / mage / jack | Center | 107.40 | 107.40 | 171.60 | 171.60 |
| ranger / knight / mage / jack | Lower | 99.40 | 23.80 † | 171.60 | 23.80 † |

All 48 fights ended in victory. Both versions had matching starting stats and positions in all 24 pairs. All nine pairs without an interrupt matched on outcome, elapsed time, hero HP loss, warnings, resolutions, hits and swing damage. The example triggered 10/12 interruptions, ordinary assault 5/12. A successful interrupt does not guarantee the best plan. For the trio the example beat assault in the center by 37.8 HP but cost an extra 60 HP in the lower formation. These are the QA hub defaults, including the usual party size scaling.

A separate placement check used the existing legal spread positions from `combat_diversity_armory_sector_audit.gd` before assigning either plan. Knight (505, 365), Ranger (245, 330), Mage (180, 405). In all four 60 fps pairs, ordinary assault and T in both layouts, the first windup started at 1.48 s (center) or 1.60 s (lower) and finished without an interrupt. A and B then matched exactly. In the center the plan with T cost 131.2 HP, compared to 31.8 in B at the default positions. Do not move the party before the first matched comparison.

## Reproduce

Run these from the repository root, each in a fresh data directory.

```bash
XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --fixed-fps 60 --script res://scripts/dev/armory_link_audit.gd
XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --fixed-fps 60 --script res://scripts/dev/armory_forge_living_audit.gd -- "$(mktemp -d)"
XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --fixed-fps 60 --script res://scripts/dev/qa_hub_smoke.gd
```

The paired audit also exercises an early kill, zero damage, late damage during the first warning, the next uninterruptible swing and restoration of a pre-existing multiplier. 582 checks passed. The original forge regression passed 9,868 checks with all four reference fights matching. The hub smoke test found 511 routes.

## Evidence and limits

On [4967d7ba](https://github.com/zampolit73/Misdeal/commit/4967d7ba2e0fdcb4750e63aad76200337fdd55bf) a separate headless navigation check filtered the real Hub, activated its launch and start buttons and sent key events through the viewport for T, F8, F9 and F10. All 11 checks passed, including both result labels. No human playtest has been reported.

[Native comparison 49406052612](https://github.com/zampolit73/Misdeal/actions/runs/49406052612) passed at 1280×720 with 453 checks and 431 captured frames, including preparation and result stills. Both routes used the same center deployment and the T example. The first warning appeared at 2.383 s in both versions. A made contact at 3.483 s and landed five hits across two swings. B interrupted at 3.317 s, with no swing hits before victory. Native hero HP losses matched headless at 209.4 and 31.8. Both clips use the dummy audio driver. All 14 checksums verified. The link is anchored at the feet and remains small when actors cluster. The top-right countdown provides a second cue.

### Timing sensitivity

The initial 1.6 s cancellation window still let a second attack hit the central trio, costing 145.2 HP with T at 60 fps. With 2.7 s the same party lost 31.8 HP at 60 fps and 145.2 at 30 fps. The 3 s experiment produced 31.8 at every tested rate in the center. Lower-line outcomes still depend on simulation cadence. Exact HP totals should not be promised across machines. No global change to the engine or actor update loop.

Total hero HP lost in the trio, same seed and unmodified placement. Pass `-- 4 0 focus` after the paired audit command and vary `--fixed-fps` to reproduce a center pair. Use 1 instead of 0 for the lower formation and `assault` instead of `focus` for ordinary assault.

| fps | Center A assault | B assault | A with T | B with T | Lower A assault | B assault | A with T | B with T |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 24 | 69.6 | 69.6 | 209.4 | 31.8 | 69.4 | 31.6 | 129.2 | 91.4 |
| 30 | 69.6 | 69.6 | 209.4 | 31.8 | 69.4 | 31.6 | 129.2 | 91.4 |
| 50 | 69.6 | 69.6 | 209.4 | 31.8 | 69.4 | 31.6 | 129.2 | 91.4 |
| 60 | 69.6 | 69.6 | 209.4 | 31.8 | 69.4 | 31.6 | 129.4 | 91.6 |
| 75 | 69.6 | 69.6 | 209.4 | 31.8 | 69.4 | 31.6 | 133.8 | 99.4 |
| 90 | 69.6 | 69.6 | 209.4 | 31.8 | 69.4 | 31.6 | 133.8 | 99.4 |
| 120 | 69.6 | 69.6 | 209.4 | 31.8 | 69.4 | 31.6 | 133.8 | 99.4 |
| 144 | 69.6 | 69.6 | 209.4 | 31.8 | 69.4 | 31.6 | 129.4 | 16.0 |

At 144 fps the lower formation with T avoided a later swing and changed the preferred order. A single seed is a diagnostic only. Keep this open for balance work.

No media imported. The repository inventory check still flags three pre-existing shader issues. The stored digest for `act2_batch2_mill_motion.gdshader` differs and `travel_v3_local_motion.gdshader` and `travel_well_experiment_mist.gdshader` are unregistered. The shaders and registry match the base revision. No release check or distribution was attempted.

Next, review whether the first swing and its cause are readable at normal speed without coaching. Test other placements and actual campaign builds in isolation before considering live adoption. Check the no-loss Mage case, incidental interruptions and the second swing in particular. This experiment does not supersede the main branch handoff.
