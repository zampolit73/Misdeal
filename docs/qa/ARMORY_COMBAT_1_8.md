# Armory combat 1.8 · Weight of a heavy hit

2026-12-15 · Godot 4.7.2 · [Implementation 81be8c3b](https://github.com/zampolit73/Misdeal/commit/81be8c3bf09ef5c389513f359e058b43118009cd) · [I reference](ARMORY_COMBAT_1_7.md)

F6 comparison on `qa/armory-combat-1`. J changes how a confirmed hit looks. The combat model, original art, sound requests, campaign, saves and rewards are unchanged.

## Review at game speed

Open `scenes/dev/qa_hub.tscn` with F6, search `combat18`, and launch I. F8 advances to J. F7 returns to I, F9 restarts, and F10 opens the hub. Choose one Knight, center, no upgrades. Press T before starting each fight so the Armorer is the first assigned target. Timings below use seed 713 with a fixed 60 Hz clock.

| Fight time | What to watch in J |
|---|---|
| 4.30 s | The Armorer gives way slightly later, sinks under the hit and takes longer to stand upright. |
| 5.92 s | The Watchman snaps back, lands low, then takes his next attack at 6.10 s. The new attack cancels the reaction. |
| 8.32 s | The Knight's blade meets the lower plate and kicks back up. The helmet shifts with the shock but the axe keeps charging. The sweep still resolves at 9.07 s. |

For the opposite outcome, use all three heroes, center and T. The first link breaks at 3.32 s. There is no sweep damage or extra recoil. For the guard, use the solo Knight on the lower line, the default attack plan and B before starting.

## What changes

- A strong primary Knight strike on a surviving enemy replaces the generic central flash with a single group of three, four or six short fragments at the painted edge. The origin follows I's final wrist adjustment on the damage frame, then stays fixed in the arena. The ordinary hit, projectile and death accents retain their existing paths.
- Strong enemy reactions reuse the three authored hit poses. The Watchman catches himself low, the Armorer absorbs the load more slowly and the suit stays near its footprint. A held axe keeps its warning, cancellation or sweep animation. No whole-body scaling, extra pause, new audio or camera movement is used.
- The Knight uses I's wrist angles after the original contact. The blade carries through against light targets and lifts off hard plate. An unguarded, resolved sweep can push the Knight's stance back. The shield response takes priority on reduced damage.
- The trial never writes to targeting, hit stop, HP, cooldowns, floor anchors or hazard timing. The new poses are bounded by the existing attack and reaction states. The only shared visual change extracts the original accent drawing into an overridable method.

## Measurements

| Fixed rate | Checks passed | Paired steps | Events | Strong enemy reactions | Pinned Knight accents | Worst gap in both versions |
|---|---:|---:|---:|---:|---:|---:|
| 30 Hz | 4,322 | 12,968 | 4,675 | 119 | 65 | 11.35 px |
| 60 Hz | 4,352 | 25,049 | 4,663 | 121 | 65 | 9.86 px |
| 120 Hz | 4,340 | 49,913 | 4,604 | 121 | 65 | 11.85 px |

Each rate covers 48 paired fights using six parties, two formations, assault and focus. Four parties also use defense, hunt and staged orders. Each pair matched on initial state, every sampled simulation step, ordered attacks, HP losses, audio requests and outcome. Comparisons are within a rate. All 290 measured melee contacts per rate kept their time, actor, target and gap to 0.01 px. The gap check samples the surviving target's opaque silhouette on the damage tick at 1280×720. It excludes lethal strikes and the area sweep.

At 60 Hz the 944 HP losses, 25 first-link interruptions and 52 resolved sweeps matched. No live actor had at least half its sampled costume hidden at any tick. Average covered costume pixels at 60 Hz went from 1.2745% to 1.2733%. Both versions peaked at 49.68%. Effects and labels are outside this costume test.

| Target after a strong Knight hit | Samples | I | J |
|---|---:|---:|---:|
| Watchman | 10 | 12.1 px | 22.3 px |
| Armorer | 13 | 9.2 px | 15.3 px |
| Empty Armor | 40 | 4.0 px | 8.0 px |

These are mean absolute horizontal sprite offsets from the actor's projected anchor 100 ms after contact, including the suit's ongoing warning pose. Of 65 contacts at 60 Hz, 63 still had an eligible reaction at that point. The sample excludes an actor once the hit state ends or a new attack takes over. These numbers describe presentation only.

## Reproduce after import

```bash
export XDG_DATA_HOME=$(mktemp -d)
for rate in 30 60 120
do
  godot --headless --path . --fixed-fps "$rate" --script res://scripts/dev/armory_choreography_audit.gd -- weight extended
done
godot --headless --path . --fixed-fps 60 --script res://scripts/dev/armory_choreography_audit.gd -- weight 0 1 guard
godot --headless --path . --fixed-fps 60 --script res://scripts/dev/qa_hub_smoke.gd
```

Use `weight 0 0 focus`, `weight 0 0 assault` or `weight 4 0 focus` for the three recorded pairs. `WEIGHT_RESULT` reports the event, pose at 100 ms when eligible and pinning checks. During development the audit caught three mismatches caused by the delayed wrist adjustment in one solo fight. The final pass uses the same point as the release after that adjustment.

The guard replay passed 95 checks with 24.192 sweep damage, one brace and ten glint ticks in each version. The F6 smoke test found 519 valid entries. Separate local probes passed 22 input checks and 30 interruption and cleanup checks. The H/I solo and F/G hero anchor replays passed 93 and 244 checks. License inventory matched the branch baseline with the same three open shader issues for the mill and Travel. No art, shader or dependency was imported.

## Native evidence

[Godot capture 49472864384](https://github.com/zampolit73/Misdeal/actions/runs/49472864384) · artifact 16848416397. All 21 checksums matched on 81be8c3b. Six 1280×720 recordings at 60 fps, twelve stills and three traces passed 3,561 checks. Frame counts per version were 640 for the solo focus fight, 587 for the normal solo fight and 404 for the trio. The native and headless traces agreed on measured gaps, reactions, hero releases, enemy poses and results.

`Misdeal_Armory_18_IJ.mp4` starts with a normal-speed I/J comparison, then shows three contacts at quarter speed. Freeze frames at 4.10 and 7.77 s compare horizontal offsets after 100 ms. At 11.10 s compare the glint on the lower plate. The full J fight starts at 13.70 s. The live sections use a separate Godot J capture of that fight. All 57 audio requests matched I. The maximum non-step cue residual after alignment was below 44 ms. Slow motion and holds are silent. The 24.37 s review decoded end to end, 731 frames at 1280×800, H.264/AAC. SHA-256 is `e1758b40dda6309015a9e10ff383a47d746693966524e6131e52e605f67b9889`.

Next review the timing of the Knight's return to stance and the size of the Watchman's recoil at normal speed. The F5 campaign remains unchanged.
