# Relic Build Audit 1.1 — follow-up — 3 декабря 2026

Base main `5ce97c7cfe9ae4b69536b744047e7a7889382ced` for measured combat and production fix; integrated on `79df88b` without replacing the [independent 48-case audit](../relic_build_2026-12-03/README.md). Godot 4.7.2 headless. Only production correction: the expired usurer key no longer appears in normal card IX rewards (the VIII merchant stock generation is explicitly exempt). Existing locked stock, owned relics, prices, effects, original art, acquisition quantities and save schema retained.

## Method and evidence

[45 battle rows](battles.jsonl), [merchant and rest transactions](economy.json). 33 late/healthy cases + 12 early Mage solo cases, all completed; no timeouts. The actual Battle scene, Act II battle adapter, existing Assault preset and diagnostic runner. Reconstructed earlier run checkpoints from [the recruitment audit](../recruitment_incentive_2026-12-02/checkpoint_profiles.json); seed 29100, default deployment and formation, same absolute starting wounds, upgrades, original held relics and actor roster for matched cases. No injected damage or victory; new items are deliberately granted free to isolate effects, not claimed to be obtainable together at that point. The multiwave Firing Square trio of cases starts healthy by design. Earlier checkpoint records predate the final recruitment balance: the current engine recalculates max HP; report uses the actual spawn and terminal HP, not historical values. Not exact campaign replay, no player or optimized alternate tactics, not a price-adjusted population balance study.

| Matched encounter, build | Baseline | Test | Observation |
|---|---:|---:|---|
| I Ossuary, Knight/Ranger, spurs + execution blade + oath banner | loss | victory, 1.6 HP | individual spurs and blade, or opening pair, still lose; combination matters |
| II Granary, same party, vanguard | 7.98 s, 235.6 HP | 7.32 s, 235.6 HP | same win, minor time gain |
| I Crypt Guard, Ranger solo, watchful eye + hunter charm + hermit | 6.98 s, 200.2 HP | 5.37 s, 200.2 HP | 23% faster; ceiling fixture, unchanged HP |
| II Gart, Ranger solo, same hunter build | 12.02 s, 184.2 HP | 9.50 s, 184.2 HP | 21% faster; charm alone 10.63 s |
| I Firing Square, healthy Knight/Ranger, hourglass + rosary | 19.65 s, 315.5 HP | 18.88 s, 349.7 HP | +34.2 terminal HP |
| I Firing Square, healthy pair, watch bell + rosary | 19.65 s, 315.5 HP | 19.65 s, 339.8 HP | +24.3 terminal HP |
| I Bone Swarm, early Mage solo, ash chalice + ash grimoire | 4.43 s, 75 HP | 3.28 s, 91 HP | 26% faster, +16 HP; chalice alone unchanged |
| I Crypt Guard, early Mage solo, cracked focus + eclipse | focus alone: 9.13 s, 39 HP | 8.03 s, 59 HP | conditional isolation compensates for focus tradeoff in this case; bare baseline 8.70 s, 59 HP |

Mage/Ranger late pair: no difference between the five build variants in Last Bell or Three Stone Knocks; outcome alone cannot identify activation or prove a weak item. In solo Crypt Guard and Bone Swarm, eclipse/chalice alone also did not change terminal outcome or time. No numerical rebalancing selected from these limited inputs. 41/45 wins (all 4 losses in Ossuary); comparing wins across unrelated conditions is not a win-rate estimate.

## Actual trade and rest

All 18 purchase scenarios (six Oath ranks × three modes) and six rest scenarios (ranks 0/2/5, with/without flask) completed through `RunCampStops.apply`.

Most favorable possible VIII stock costs 50 (ordinary) + 75 (premium). With normal oath, buy both for 125; if the key is already owned, 100; buying the key first then both costs 150. In Oath I/V the corresponding totals are 157, 127 and 190. Even the best case is an extra 25/33 gold if purchased from the only relic merchant, not a net saving. A previously found key saves 25/30. For two ordinary items, the normal savings ceiling is 20. This is economy-only; collecting a relic for the Archive is separate utility. Recommendation for next design decision: offer the key as an early find/rite/wager rather than a merchant purchase, or set a modest price expressly for purchase utility. Do not silently change prices/stock/Act II economy now.

Rest at 30% starting HP: normal 70% → 80% with flask; Oath II/V 60% → 70%. Exactly +10 percentage points before cap; no need to buff.

### Correctness fix
Card VIII reward is constructed with `cards_resolved == 7`. Successful resolution increments to 8 and constructs the merchant; after leaving, normal card IX rewards still see 8, previously allowed by the `>8` filter. Now normal acquisition excludes key at >=8, except explicit VIII shop stock generation. Keeps previously saved stock/owned keys (including existing legacy locked offers) valid. Targeted GUT tests verify VII eligibility, VIII stock, purchase, leaving, ownership, expired acquisition, IX exclusion and existing roundtrip/reward behavior. Full GUT 450/450 (102283 assertions, 19 warnings); 30/30 focused tests (1276 assertions), with one unfreed-children warning in existing build suite. Full suite ran after the production fix and before only the audit runner’s solo/rest extension (not player code). Native rendering/audio not run; no artwork or animation change. Actual human playtest pending.

## Reproduce

```sh
XDG_DATA_HOME=$(mktemp -d /tmp/misdeal-combat-audit-XXXXXX) godot --headless --path . --fixed-fps 60 --script res://scripts/dev/relic_build_followup_audit.gd -- all 29100
XDG_DATA_HOME=$(mktemp -d /tmp/misdeal-relic-gut-XXXXXX) godot --headless --path . -s res://addons/gut/gut_cmdln.gd -gconfig= -gtest=res://tests/unit/test_build_relics.gd,res://tests/unit/test_run_camp_stops.gd,res://tests/unit/test_relic_reward_presentation.gd -gexit
```

Integrated renamed runner on 79df88b: all 12 solo cases repeated with identical outcomes, HP and seconds, and economy/rest passed; editor import completed. First command reproduces the 45 cases; the initial 33 and solo 12 were run separately as the diagnostic scope evolved. Optional filter: knight, ranger, mage, mage_solo. Next: player F6 check Relic Reward UX already in main, and real F5 routes with differing relic choices; prioritize meaningful choices over universal buffs, especially Ranger solo ceiling and late duo survivability. Preserve approved C cards and appearance.
