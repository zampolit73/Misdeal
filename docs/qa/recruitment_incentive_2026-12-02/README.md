# Recruitment Incentive 1.0 — matched real-checkpoint benchmark (2026-12-02)

Base: main `cf9c8753d0b8ea484a4ba5927721118f07b87273`; Godot 4.7.2 headless, isolated user data. This is provisional tuning, not a population win-rate estimate or native visual acceptance.

## Question and method

Does recruiting a companion accidentally reduce the strength of a developed protagonist enough to punish accepting a story choice? Six real scripted Act I routes (three protagonists, seed 29002, baseline/recruit policies) produced builds, wounds, upgrades, relics, scars and event consequences. [Campaign routes](campaign_routes.json), [nine checkpoints](checkpoint_profiles.json). Knight's actual first recruitment at Ash Rest reduced max HP from 473 to 250, with a real rescue scar; that is an observed combined event/size effect, not a pure size comparison.

The isolated runner restores those checkpoint combat fields and absolute HP; baseline reconstructed stats match recorded campaign stats. It calls the real recruitment operation only for still-unknown companions. Counterfactual additions omit the encounter price to isolate party size, not to model a free rescue in production. No injected battle outcomes, no rewards, default deployment and Assault, seed 29100. Early checkpoints (after II): Bone Patrol, Last Bell; late (after IX): Ossuary Gate (both formations), Firing Square; pre-XIII: Bone Warden. Same 55 scenarios per configuration, 165 resolved fights. The candidate string is a report label, not a runtime balance switch.

| Config | Hero HP/damage duo | Hero HP/damage trio | Early wins / fallen (24) | Late wins / fallen (24) | XIII wins / fallen (7) |
| --- | --- | --- | --- | --- | --- |
| baseline | 1.20 / 1.15 | 1 / 1 | 24 / 11 | 19 / 28 | 1 / 15 |
| group_a (selected) | 1.50 / 1.45 | 1.20 / 1.20 | 24 / 2 | 22 / 14 | 4 / 12 |
| group_b | 1.40 / 1.35 | 1.15 / 1.15 | 24 / 5 | 21 / 21 | 3 / 13 |

All solo coefficients and all enemy pressure/debt/mark coefficients were held constant. Fallen counts sum terminal dead heroes across cases; not unique heroes/player deaths. No baseline ordinary win became a loss under A. A was selected over B because its reduced casualties and improved late wins were more convincing in these matched cases. See [per-case data](matrix.jsonl) for actual HP, maximum HP, nominal DPS before/after recruitment, role-specific start/end HP, and outcomes.

Late Ranger Ossuary formation 0 total terminal HP: solo 169.8 unchanged; +Knight 92.1→147; +Mage 84.9→138; trio 50→179 (rounded). All four win before and after. In formation 1 the corresponding A HP is approximately 170/154/153/245. Knight late duo still loses both Ossuary formations; trio now wins both. Wounded Knight/Mage checkpoint groups still lose Warden. Ranger XIII solo win 125.4 HP is identical; its three recruited compositions switch to wins. Different upgrades, formations, pursuit, costs and player choices can produce different results.

## Production follow-up

Three actual routes on A: Ranger solo 4/4 (identical ending 131.11 HP); Knight duo 3/5 and Mage trio 3/5, both lose XIII after Last Deal, as on baseline. Routes are scripted and reward choices may diverge. [Nine route comparisons](campaign_comparison.json). No assertion that recruitment now always wins or that all protagonist routes are balanced.

A's actual Ranger victory v3 continued through II (seed 713): four wins, City ending, 126/126 save/transition checks, original UID and inherited HP/gold/build. [Trace](act2_natural.txt). Twelve matched Act II regression cases using the existing equipped Knight synthetic fixture: Sealed Granary 6/6 before and after (terminal HP 92.7–100% before; 92.7–100% after); Gart 5/6→6/6 (staged trio victory at 1.8% HP), solo results identical. See [matched data](act2_regression.jsonl). Group A makes some already easy II cases easier; retain the planned separate Act II ordinary encounter pressure audit using real inherited builds. Do not silently retune Gart or damage solo viability.

Targeted GUT: 64/64, 3239 assertions (party scaling, HUD, event choices, camp, save, Jack, planning). Existing save schema unchanged; stored absolute HP stays unchanged/clamped, no free refill on loading or recruitment of an existing wounded hero. New companions still enter at normal current rules; actual rescue effects remain. Headless teardown ObjectDB warnings remain; full suite not rerun, known sparse fixture/unrelated failures in prior report. Native F5/F6 visual/audio and human validation remain open.

## Reproduce

From project root, isolated Linux headless Godot 4.7.2:

```sh
# For each role and each configuration (run baseline/B in separate worktrees;
# use constants in the table in scripts/core/run_state.gd; A is production).
for role in knight ranger mage; do
  XDG_DATA_HOME=$(mktemp -d /tmp/misdeal-combat-audit-XXXXXX) godot --headless --path . --fixed-fps 60 --script res://scripts/dev/recruitment_incentive_audit.gd -- "$role" group_a
  XDG_DATA_HOME=$(mktemp -d /tmp/misdeal-combat-audit-XXXXXX) godot --headless --path . --fixed-fps 60 --script res://scripts/dev/recruitment_incentive_audit.gd -- "$role" group_a boss
done
# Actual campaign; preserve the same isolated profile for continuation.
export XDG_DATA_HOME=$(mktemp -d /tmp/misdeal-control-XXXXXX)
godot --headless --path . --fixed-fps 60 --script res://scripts/dev/act1_control_run.gd -- ranger 29002 baseline
godot --headless --path . --fixed-fps 60 --script res://scripts/dev/act2_campaign_natural_smoke.gd
```

The evidence is deliberately separated from production balance data. F6 QA Hub → Act I → Battle: Ossuary Gate, solo/duo/trio, both formations; inspect actual preparation modifiers, play choices and casualties (hub fixtures are synthetic, not the checkpoint builds). Continue regular F5 campaign for lived recruitment and recovery.
