# Bone Ritual 2.4 · C3 ranged animation

2026-12-15 · Campaign and F6 `combat24` only. Compare against [combat23](BONE_RITUAL_IMPACT_23.md) using the same formation and plan. No atlas or gameplay data change.

The attack is still instantaneous. No extra projectile flight or delay is added. The approved C3 textures are sampled at these zero-based columns.

| Hero | Preparation, cooldown above 150 ms / above 70 ms / remaining | Strike | Follow-through |
| --- | --- | --- | --- |
| Mage | 0, 1, 2 | 2 | 3 until 67 ms, 4 until 175 ms, then 5 |
| Ranger | 1, 2, 3 | 4 | 4 until 100 ms, then 5 |

Only a valid attack candidate can present a preparation pose. A first hit on entering range can skip preparation. Hit or death can interrupt the gesture. The focus follows the staff's painted tip and respects facing. Only the C3 actors spawned for this encounter opt in. Knight, opponents, Jack, the ordinary Hub control, combat22 and combat23 retain their existing poses.

## Reproduce

In Godot 4.7.2 open `scenes/dev/qa_hub.tscn`, F6. Search for `combat24` and use a solo Mage, then a solo Ranger. Choose assault. Compare with `combat23`. Inspect the first cast and second shot. F9 repeats and F10 returns to the catalog.

For automated replay on Linux use an isolated profile per run. The driver accepts `campaign` for direct battle entry, `cast` for combat24 and `impact` for combat23.

```sh
XDG_DATA_HOME=$(mktemp -d /tmp/misdeal-ritual-XXXXXXXX) godot --headless --fixed-fps 60 --audio-driver Dummy --script scripts/dev/ritual_replay.gd -- cast ranger assault
```

## Checks

32 seeded fixtures (eight rosters by four plans) on campaign 2.3 at 3e84a59e, campaign 2.4 and F6 combat24. The 38,642 simulation samples, 7,511 events, rounded display origins, party HP losses and outcomes matched per variant. Includes 190 Ranger and 71 Mage attacks. The test enters prepared battles directly, without traversing a complete run.

The solo traces show Mage pose 2 at tick 185, 3 at 186, 4 at 190 and 5 at 196. Ranger enters poses 1, 2, 3, 4 and 5 at ticks 195, 199, 204, 208 and 215 respectively. The previous trace went from 4 to 0 at tick 215.

Godot 4.7.2 GUT passed 543/543 (25 warnings). Route smoke passed 1,596/1,596 with the two existing Act II burning hay shader diagnostics. Ten starts through combat24, combat23, combat22, the ordinary card and combat24 again exercised replay and return.

[Capture job](https://github.com/zampolit73/Misdeal/actions/runs/49554318374) targets 88dce4d2. The campaign candidate predates the F6 shortcut and the final suppression of the Mage focus while a hit pose is locked. Compare first cast and second shot outside the Mage interruption at ticks 247–250. Capture tooling remains on the QA branch.
