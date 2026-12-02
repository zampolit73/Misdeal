# Bone Warden Counterplay 1.0 — 2026-12-02

Base: main `7d9a94ba07838b608a9aa6964da8a1dae367101d`, Godot 4.7.2 headless. Four actual Act I routes produced authentic first XIII checkpoints and any Last Deal retry. Knight/Mage 29002 baseline defeat twice; Ranger 29002 baseline solo and Ranger 29003 recruit trio win. [Checkpoints](checkpoints.json), [production route summaries](campaign_routes.json). The previous recruitment benchmark did not restore all wizard memory counters for reckoning; its XIII synthetic results must not be read as exact campaign replays. Here the inspector restores accepted wagers and memory counters, checks reckoning matches and preserves absolute HP, gear, companions, Jack, scars and other build inputs.

## Diagnosis

- Knight duo: 262 HP Knight, 45 HP Ranger, riskbound (two accepted marks, one rescue scar). Default slot-ordered spawn put Knight behind Ranger. Phase II damage and two archers overwhelmed both; focusing Warden immediately could kill the boss but leave the archers alive. Valid Knight-front stagger + Assault won at Ranger 15.3 HP; clear-then-focus also won. No automatic target or buff needed.
- Mage trio: 20/20 Mage, 138 Knight, 66 Ranger, Jack. Glass Heart, party HP penalties, Broken Crown and two rescue scars leave the Mage at the existing 20 HP floor. Scarred reckoning summons Grave Bellkeeper. Phase I exhausted the frontline, and the default rush lost both actual attempts. Editable staged example (Knight defense nearest 5s → hunt support until personal kill, timeout 8s → assault; Ranger hunt support until damage dealt, timeout 8s → defense weakest 3s → hunt support; Mage assault support until damage dealt, timeout 6s → defense) wins the isolated baseline at 7.2 Ranger HP. Keeping risk costs and requiring tactic adaptation is intentional.
- Ranger solo: developed 111.2 nominal DPS and distance make it strong; wins all five isolated baseline plans, Assault ends at 125.4 HP. Ranger trio with Jack is more fragile; spreading or default staged orders were not universal improvements. Do not automatically apply staged to everyone.

## Matched experiments

20 valid baseline cases: four actual first checkpoints × Assault, role spread, staged, immediate explicit Warden focus, spread clear-then-focus. Spread and explicit target variants use valid player-drag positions and separate Jack; rejected overlap trials excluded and re-run. The runner uses actual Battle and diagnostic signals, seed 29100, no injected outcomes. No rewards or healing from winning isolated scenarios go into subsequent fixtures. Candidate is a report label, not a gameplay switch.

| Damage / interval during rage | Comparable Assault/spread/staged wins (12) | Mage staged end hero HP | Ranger solo Assault HP |
|---|---:|---:|---:|
| 1.45 / 0.68 baseline | 6 | 7.2 | 125.4 |
| 1.45 / 0.80 | 6 | 7.2 | 125.4 |
| 1.25 / 0.68 selected resource | 7 | 14 | 125.4 |
| 1.25 / 0.80 | 7 | 14 | 125.4 |

The combined variant did not add wins and some outcomes had fewer surviving HP. Keep the faster rage cadence and movement; change only damage multiplier from 1.45 to 1.25 (still +25% per strike with interval ×0.68). Keep boss HP 700, base damage 24, splash radius and fraction, threshold 50%, reinforcements, enemy/hero scaling, rewards, risk prices, save schema, UI/art/audio. Scope starter placement to Warden duos containing Knight: x520/source y280 Knight, x375/y142 ranged, valid projected positions independent of protagonist; all other encounter/party-size layouts unchanged. Help in the existing Command Ribbon/tooltip; no automatic orders. Final production resource + deployment: 7/8 resolved isolated Assault/staged cases (Mage Assault loss). [Compact matrix](matrix.jsonl), [full actor/phase/damage/attack/death records (gzip)](matrix.jsonl.gz). 64 completed valid isolated cases total (20 baseline + 36 candidates + 8 final).

## Actual Act I routes after change

Same scripted card selections as baseline; fresh isolated user data. Battle terminal HP, before rewards/recovery.

| Route | Base XIII | Final default XIII | Final alternative |
|---|---|---|---|
| Knight 29002 | 2 losses | first win; Ranger 25.2 HP | — |
| Mage 29002 | 2 losses | 2 losses | staged first win; Mage 20, Ranger 50 HP |
| Ranger 29002 | first win; Ranger 97.6 HP | first win; Ranger 101.4 HP | — |
| Ranger recruit 29003 | first win; Ranger 22 HP | first win; Ranger 11 HP | — |

The two new successful routes retain serious casualties (Knight falls in both; Jack falls in Mage case). All four selected routes reach Act I victory without Last Deal; the default Mage route still fails. This demonstrates reachable counterplay, not balanced population win rates. A weaker boss does not monotonically reduce casualties because targeting/timing changes; Ranger trio's lower terminal HP is a real observed tradeoff (still a win). Stage advice is a player-editable example, not guaranteed or silently applied. Focused GUT 34/34, 503 assertions (boss, party scaling, HUD, combat planning), including Warden front/back distances, valid floor and preserved other placements, Gart unaffected. Previous headless teardown warnings persisted on campaign/audit exit. Full suite, actual new routes continuing into II, native UI/audio, licensing release gate and human playtest not re-run here.

## Reproduce

Run from the project root with Godot 4.7.2, Linux headless, fresh isolated profile for every run:

```sh
for f in knight29002 mage29002 ranger29002 ranger29003; do
  XDG_DATA_HOME=$(mktemp -d /tmp/misdeal-combat-audit-XXXXXX) godot --headless --path . --fixed-fps 60 --script res://scripts/dev/warden_balance_audit.gd -- "$f" selected assault,staged
done
XDG_DATA_HOME=$(mktemp -d /tmp/misdeal-control-XXXXXX) godot --headless --path . --fixed-fps 60 --script res://scripts/dev/act1_control_run.gd -- mage 29002 baseline staged
```

Baseline/candidates use separate worktrees, original placement for candidate comparison, values in the table, and the additional modes spread,focus,clear_then_focus for baseline. Driver fourth argument only applies an existing editable plan at XIII. No production auto-plan or save-state additions. F6 QA Hub → I → Battle → Warden, select duo with Knight both as protagonist and as companion; inspect placement, hint/tooltip, 50% phase. F6 fixtures are synthetic; F5 actual route and player judgement determine demo readiness.
