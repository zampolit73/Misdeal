# Bone Ritual 2.5 · Knight

2026-12-15 · Campaign and F6 `combat25` only. Compare with [combat24](BONE_RITUAL_RANGED_24.md). Both versions keep the same Mage, Ranger and enemy reactions.

## Replay

Open `scenes/dev/qa_hub.tscn` with F6. Search for `combat25`, use a solo Knight and select assault. Compare with `combat24`. F9 repeats and F10 returns to the catalog. In a normal run use the Bone Ritual encounter.

For an isolated deterministic check, use Godot 4.7.2 on Linux. Repeat with `cast` (2.4), `swing` (2.5 in F6) and `campaign` (direct campaign battle). Set a fresh disposable profile for each run.

```sh
XDG_DATA_HOME=$(mktemp -d /tmp/misdeal-ritual-XXXXXXXX) godot --headless --fixed-fps 60 --audio-driver Dummy --script scripts/dev/ritual_replay.gd -- swing knight assault
```

## Timing

The existing six-frame C3 attack is sampled visually. The previous steady-state preparation required a stationary cooldown update, so the first approach went directly from walking to contact. A ready Knight moving toward a valid target on the facing side can now use preparation cels 1 and 2 in the final 24 pixels of the gap. Locked poses take priority. No targeting, damage, collision, clock, facing or RNG writes are added.

| Seed 713, Knight assault | 2.4 | 2.5 |
| --- | --- | --- |
| First approach | Walk through tick 196 | Preparation at 190, raised pose at 193 |
| First damage | 197 | 197 |
| Second contact | 250 | 250 |
| Second extension, cel 4 | 253 | 255 |
| Second recovery, cel 5 | 258 | 260 |
| Second return to idle art | 265 | 269, interrupted by incoming hit |

The brief local arc uses the painted character transform and display offset. It ends within 90 ms and stops on interruption. Contact remains on cel 3. A miss never produces a new damage reaction.

## Checks

Across 32 seeded fixtures per route, the previous campaign, updated campaign and F6 combat25 had identical 38,642 simulation samples, 7,511 events, 106 Knight attacks, rounded display origins, results and HP losses. No living silhouette reached half occlusion. Overall covered area was approximately 1.2% in both campaign versions. Twelve QA starts exercised F9/F10 and switching back through combat24, combat23, combat22 and the original control. The test covers prepared battles, not a full campaign run.

[Native recording run](https://github.com/zampolit73/Misdeal/actions/runs/49556890788) targets 275b24af. The recording branch pairs F6 combat24 and the new campaign battle at 1280×720, 60 Hz. The separate combat25 shortcut and regression tests were added after the recording branch was cut. The workflow remains outside main.

Godot 4.7.2 GUT passed 544/544 across 101 scripts with 25 warnings. QA Hub passed 1,650/1,650 checks, with two existing Act II custom sampler errors on burning hay.
