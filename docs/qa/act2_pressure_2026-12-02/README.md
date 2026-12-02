# Act II Tactical Pressure 1.0 — scoped ordinary encounters

Base `ab2d24cfbb6c4b860c2736f109557f1b9f75868a`, Godot 4.7.2 headless. Provisional balance, not human playtest. Scope: three encounters of the 21 regular Act II fights; all other encounter compositions, rewards, route IDs, boss, healing, party compensation, AI, arena geometry, art and save schema unchanged.

## Why three encounters

Most non-native Southern Road shield/crossbow units were deliberately downscaled from authored resources. Early patrols remain lighter. The inherited upgraded Ranger solo finishes ordinary fights at nearly full HP, and healing after victory (+25% max per role, capped) erases smaller wounds. The freshly captured real Act I Ranger trio route (I seed 29003, recruit policy) won XIII and entered Act II with Ranger 38.5/66, Mage 37.8/84, Knight 75.6/168; it is not the same power profile as the synergistic solo (I seed 29002, baseline policy, 131.11/134.2 HP). Knight 29003 and Mage 29004 recruit routes did not achieve XIII victory; they are not claimed to be inherited legal builds.

Fixed actual build fields from these two victorious runs, with recorded HP at positions immediately before VI and X on natural II seed 713. No counterfactual companions or healing. Actual route 713 won with each build before changes. Alternative encounter choices at the same tier are isolated fixtures (no rewards/results injected); the gold and unrelated II event flags are not reconstructed, and the selected route decisions did not add relics or change combat modifiers. [Profiles](inherited_profiles.json), [campaign traces](campaign_routes.txt).

## Candidates

- Baseline: White Dust `sc`, Sealed Granary `sm`, Guard Change `cb` (two formations).
- Roster: respectively `scc`, `smc`, `scb`. Existing positions, three maximum actors per formation, standard lighter patrol stats.
- Selected **garrison**: same rosters; only Sealed Granary and Guard Change explicitly opt in to full authored shield 150 HP/13 damage and crossbow 88 HP/15 damage, **before** unchanged party-size enemy modifiers. White Dust remains lighter (77/8 and 49/9). Medics and banners keep existing mechanics/stats. Existing action ribbon and tooltip communicate approach/line of fire with no automatic commands. Formation alternative and grain_reserved flag preserved.

16 matched real-Battle cases per variant, two inherited profiles × four encounter/formation pairs × Assault/Hunt, seed 29100. All 48 resolved and won, no hero deaths. An additional 12 selected cases tested mixed explicit support focus and staged Assault → Hunt; both completed without losses, but the initial-hunt/direct-focus plans generally take more damage. Do not claim support focus always beats Assault: maintaining initial approach mattered more here.

| Config | Solo mean raw HP lost | Solo net HP after usual heal | Trio mean raw HP lost | Trio net HP after usual heal |
| --- | ---: | ---: | ---: | ---: |
| Baseline | 6.9 | 0.0 | 34.6 | +7.1 |
| Roster | 16.8 | 0.0 | 60.4 | -18.3 |
| Selected garrison | 25.5 | -4.1 | 94.8 | -52.7 |

Net HP is calculated from terminal role HP plus the unchanged capped 25% per-role heal, minus starting HP; all matched heroes survived. Raw damage is sum(start HP) minus sum(end HP), not attack-event telemetry. Solo attrition in 0/8→2/8, trio 1/8→8/8. In selected Guard Change formation 0, solo Assault loses 12 HP and Hunt 55.2 (net -21.65); trio Assault 93 (net -51), Hunt 132 (net -90). Baseline same cases loss 8/16 solo, 34/47 trio. In Granary trio Assault loses 77 vs Hunt 116. The prior group's health compensation remains intact, but the wounded group can run a meaningful resource deficit; do not extrapolate a global win rate or assume group always superior. [60 rows](matrix.jsonl).

## Production and regression

- Four complete real production continuation runs with selected data (I 29002 solo → II 700; I 29003 trio → II 700, 878, 713): all 4×126/126 save/route/ending checks, four live battle wins in each. 700 includes White Dust, Guard Change; 878 includes White Dust, Granary. On 700 trio, White Dust removes 53 HP from Knight, standard heal restores 42 (net -11); Guard removes 93 and heals 42 (net -51). On 878, Granary 77 damage / 42 heal (net -35). Actual 700 highly developed solo Assault remains strong and full after recovery; no attempt to suppress a successful build globally.
- Equipped synthetic Knight smoke: 12/12 wins (Granary/Guard, solo/duo/trio, Assault/Hunt); four terminal hero deaths across those cases. Not a real inherited build, no guarantee weaker parties survive. [Cases](knight_synthetic.jsonl).
- Southern Road deck smoke 3180/3180, Enemy Diversity 258/258, GUT HUD/planner/party 25/25 (449 assertions). Actual banner applies/removes and medic heals (both production rosters), both Guard formations resolve. Existing headless teardown ObjectDB/resource warnings persist. No whole suite rerun, no native graphics/audio or human playtest. Current saves retain canonical card IDs and read updated definitions on resume; no schema change.

## Replay

```sh
for profile in solo trio; do
  XDG_DATA_HOME=$(mktemp -d /tmp/misdeal-combat-audit-XXXXXX) godot --headless --path . --fixed-fps 60 --script res://scripts/dev/act2_pressure_audit.gd -- "$profile" garrison
  XDG_DATA_HOME=$(mktemp -d /tmp/misdeal-combat-audit-XXXXXX) godot --headless --path . --fixed-fps 60 --script res://scripts/dev/act2_pressure_audit.gd -- "$profile" garrison focus
done
# Actual victory through the campaign, then the same isolated profile:
export XDG_DATA_HOME=$(mktemp -d /tmp/misdeal-control-XXXXXX)
godot --headless --path . --fixed-fps 60 --script res://scripts/dev/act1_control_run.gd -- ranger 29003 recruit
godot --headless --path . --fixed-fps 60 --script res://scripts/dev/act2_campaign_natural_smoke.gd -- 700
```

Baseline/roster candidate replays require separate worktrees with the matching card definitions and garrison toggle absent. F6 QA Hub: Act II → Battle → White Dust, Sealed Granary, Guard Change (both formations); inspect actual stats, preparation advice and relative HP costs. F5 campaign remains the meaningful inherited resource test. Next: human feedback on these three encounters and unresolved Knight/Mage XIII losses, then demo readiness (do not add more encounter pressure until feedback).
