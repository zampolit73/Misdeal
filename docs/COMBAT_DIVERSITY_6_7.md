# Combat Diversity 6.7 — natural VI–VII Last Battery campaign pressure

2026-12-07 · draft PR #163 · based on exact GitHub revision `3ba427a19d3876a83ebb9c281032c6f01db521ba`. 6.6 [damage CI 47897999058](https://github.com/zampolit73/Misdeal/actions/runs/47897999058), tactical, pre-slot, selected-role paired native battle and native gallery all green. Both draft PRs held; main `1bf5a9648` remains 46 cards; #162 Kennels native cohort still below minimum (five of ten wins, minimum six).

## Contract and procedure

Compare three actual full campaigns: ordinary offered tier-1 combat, original B battery at 1.70, and B at 1.35. Use the real default assault/nearest preparation (not 6.6 spread/quick), naturally carried HP, party, upgrades, relics and real card reward. Same seed and preceding actions, same offered card and formation draw. Ordinary control uses its own arena, roster, floor/deployment and, when present, wave transitions, so it is a contextual comparison, not a damage-only control. The two battery arms have exactly identical opening actors, positions, resources, plans, art and first lock. No post-start writes.

The existing transition gate can mount the selected A/B inherited battle only for a debug/headless `/tmp/misdeal-control-*` profile with a matching resolver and coefficient 135 or 170. Unregistered QA resource is only instance-local; original real card ID and formation key/persisted scene remain. Later cards and ordinary F5, reward logic, Last Deal, save schema, live card pool, approved art and unit data unchanged. The driver removes Kennels from its isolated historical pool before the first deal (46 identical IDs), not in a player profile. Actual Main → Continue from Reward, reward choice(s) through genuine UI, one card resolution and natural XIII/terminal flow.

Primary input: all five previously recorded VI/VII route seeds and policies from 4.7. Attempted strict historical-card replay first, rejected because the current build naturally offers different cards (e.g. Knight 29001 recruit VII: Grave Bell/Last Bell, not historic Threadbare Theatre). Do not claim the five old HP compositions replay exactly. Preserve all five input seeds regardless of results, choose default if it is eligible tier-1 ordinary combat, otherwise first eligible offered card; if none, leave real choice and no replacement. No forcing or seed hunting. First result 15/15 terminal, 5/5 triplets, but no solos actually carried at target. Follow-up predeclared separately: earlier recorded solo Knight 29003 baseline and Ranger 29001 baseline, both VI and VII, all 12 routes. Actual VI no offer on both; VII two real solo fights (both formations represented across the complete cohort). Primary and follow-up are kept distinct. None of the fresh eligible profiles exactly matches historical snapshot. Two fresh profiles have carried damage, none with a hero below 75% of effective max HP; wounded stress remains a separate gate.

## Local Godot 4.7.2, fixed 60 Hz

27/27 isolated processes exited 0, 9/9 exact pre-slot triplets, 7 actual target triplets, 2 no-offer triplets (6 untouched routes). 951 independent verification assertions, 21/21 target wins, 21/21 real Main Continue and single target resolution. All three heroes, two solo/four duo/one trio, five layout 0/two layout 1. VI one eligible, VII six; not sufficient for an unbiased slot comparison.

| Metric (7 real paired target fights) | Ordinary tier 1 | Original 1.70 | Candidate 1.35 |
|---|---:|---:|---:|
| First victory | 7/7 | 7/7 | 7/7 |
| Mean carried human battle HP loss | 19.094% | 42.542% | 39.519% |
| Max carried HP loss | 37.818% | 72.482% | 67.846% |
| Human downs | 1 | 1 | 1 |
| Mean net carried loss after reward | 5.462% | 20.551% | 18.077% |
| Actual bolt contacts | — | 17 | 17 |
| XIII reached / won | 7/4 | 6/3 | 6/3 |
| Paid Last Deals | 3 | 4 | 4 |

Primary five mean loss 19.169/48.681/45.475%, all five win each; follow-up two solo mean 18.909/27.194/24.627%, all two win with no downs. Candidate lower loss in **all 7/7** comparisons with original B, same casualties; still +20.425pp vs contextual ordinary controls. Mage 29004 baseline VII duo loses 67.846% of carried HP, Ranger 11.07 HP before victory heal/reward; the Knight-led VII loses one Ranger in every arm (native post-victory recovery verified). Original and candidate have same first lock, same 17 observed hits but actual source ×1.35 proofs. Not a guarantee of safety under different plans, especially low carried HP.

## Limits / reproducibility

Ordinary Iron Wall has a real second-wave start; verifier counts it separately, not a second attempt. Actual 7/7 fixed prior starts match within each triplet, not the earlier historical version. Six of seven 1.35 vs 1.70 later selected-card sequences match, zero of seven ordinary vs B; different acquired builds/rewards and later routes also matter. The no-offer control Knight 29003 VI has identical prior actions through VI and NO Battery scene in all three runs, but first later offers diverge at VIII and X. The original stronger full-terminal-equality assertion rejected this run. Refined gate insists on equal actual through-target prefix and zero replacement in no-offer arms, records terminal mismatch explicitly instead of attributing it to damage. This is an observed RNG reproducibility limitation (cause unproven); do not present XIII rates as causal. No full native playtest of 6.7; known shutdown ObjectDB/resource warnings remain (four logs with resource-in-use, no unexpected engine/runtime errors). Negative test altered measured multiplier from 1.35 to 1.36: verifier rejects. Activation smoke 28/28 across isolated and ordinary user-data paths, invalid coefficient/callback/clear gate. Existing F6 6.6 launch/replay 91/91; full 132-fight 6.6 regression 5,808/5,808, all raw cases and summary exactly identical to prior local run. Exact new CI pending.

[Declared primary](qa/combat_diversity_67/cases.txt) · [declared follow-up](qa/combat_diversity_67/solo_followup.txt) · [actual compact evidence](qa/combat_diversity_67/results.json) · [rejected replay and no-offer observation](qa/combat_diversity_67/observations.json) · [full CI replay](../.github/workflows/battery-campaign-pressure.yml).

## Decision / next action

Continue with 1.35 as **isolated candidate**, not production promotion. VII better represented; do not lock in VI or mandatory slot. 6.8 should verify real campaign preparation counterplay (default vs legal spread/quick from 6.5, same current natural prefix, explicitly wounded cohort without HP injection), ensure worst carried loss and casualty protection improve without removing the encounter's distinct pressure, then native/owner review and independent registration. No main merge or deck expansion without those gates; no unnecessary damage reduction on the strength of seven routes alone.

**6.8 follow-up:** [actual preparation and wounded results](COMBAT_DIVERSITY_6_8.md). Exact 6.7 CI 47900637450 startup_failure (zero jobs, retry HTTP 403), cause unproven; fresh CI triggered by 6.8. The 6.8 wounded exact-prefix gate remains blocked, no production approval.
