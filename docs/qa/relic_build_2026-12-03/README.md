# Relic Build Audit 1.0 — 2026-12-03

Base main `5ce97c7cfe9ae4b69536b744047e7a7889382ced`; Godot 4.7.2, headless, isolated profiles, fixed 60 FPS, seed 29100. Reuse real late Act I checkpoints from the recruitment benchmark. The existing relics, upgrades, wounds, party, rescue scars and difficulty multipliers remain; only eligible additional relics vary. Additions cost nothing in the audit to isolate combat value. Same authored encounters and plan within each comparison: Ossuary Gate formation 0 / Hunt and Firing Square formation 0 / Assault. Eight builds per protagonist (original, each new class relic, class pair, hourglass, rosary, applicable solo/group relic, class pair plus solo/group relic). No injected hits or outcome edits, no campaign progression or acquisition claim.

## Results

48/48 resolved, 32 wins, 16 losses. All 42 non-baseline cases matched their paired baseline's win/loss result; terminal party HP increased in 18, unchanged in 24; combat time decreased in 22 and was unchanged in 20. No slower cases or HP regressions observed. This is not statistical evidence of balance across the population.

| Checkpoint / encounter | Original final HP / seconds | Relic candidate | Final HP / seconds |
| --- | --- | --- | --- |
| Knight + Ranger / Firing Square | 2.0 / 43.4 | Vanguard Spurs | 61.4 / 38.3 |
| Knight + Ranger / Firing Square | 2.0 / 43.4 | Cursed Hourglass | 35.8 / 42.1 |
| Ranger solo / Ossuary | 137.0 / 14.4 | Watchful Eye + Hunter Charm + Hermit Medallion | 143.4 / 12.6 |
| Ranger solo / Firing Square | 165.0 / 9.6 | Watchful Eye + Hunter Charm + Hermit Medallion | 191.4 / 7.6 |
| Mage + Ranger / Firing Square | 33.6 / 14.1 | Cursed Hourglass | 49.8 / 13.3 |
| Mage + Ranger / Firing Square | 33.6 / 14.1 | Eclipse Shard + Ash Chalice | 33.6 / 13.9 |

HP is the sum of living heroes' absolute end HP, not a percentage. Knight and Mage duos lost every Ossuary candidate; Ranger solo won both battles for every build. Vanguard Spurs made no difference under Hunt, but mattered in Assault. Iron Rosary improved the solo Ranger's end HP by 1.3 / 3.5 respectively; wounded duos saw no measurable benefit. Ash Chalice and Executioner Blade did not show isolated end-HP or duration gains in this sample. This does not show that their mechanics do not work: encounter geometry, actual kill ownership, thresholds and overkill matter. Need a healthy, kill-rich Mage route and more varied formations for that hypothesis. Usurer Key and Pilgrim Flask are economic/recovery items, deliberately excluded from this combat benchmark (their rules covered by previous tests).

Retain the current numbers, no new rarity, item drops or balancing change. Prioritize normal F5 player decisions: wounded duo recovery, actual Mage kill chains, cost/value of one relic vs gold, and whether condition copy helps choose the correct plan. This is scripted fixed-policy self-check, not human balance acceptance. Native display and audible mix not reviewed here. Headless import clean; Mage process printed resource-in-use teardown warning after successful summary. [Current main CI](https://github.com/zampolit73/Misdeal/actions/runs/47058716268): GUT and relevant native smoke passed; broader smoke failed on existing Travel Batch 03 step. [Unified Card System](https://github.com/zampolit73/Misdeal/actions/runs/47058716332) passed.

[Raw per-fight results](matrix.jsonl), including wounds, roster, actual plan targets, phase flags and terminal casualties.

## Reproduce

```sh
for role in knight ranger mage; do
  XDG_DATA_HOME=$(mktemp -d /tmp/misdeal-combat-audit-XXXXXX) godot --headless --path . --fixed-fps 60 --script res://scripts/dev/relic_build_audit.gd -- "$role"
done
```
