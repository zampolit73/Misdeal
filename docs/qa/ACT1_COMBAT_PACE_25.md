# Act I combat pace and visibility

15 December 2026 · Godot 4.7.2 on Linux · [gameplay baseline 989d1662](https://github.com/zampolit73/Misdeal/tree/989d16629b91030c64a9b62b35eee360d72911bd)

Combat 2.5 remains scoped to Bone Ritual in the campaign. No default encounter, order, balance, save data, or F6 behavior changed in this pass.

## What players may notice

- A Ranger who took the first available fight reached seven consecutive fights at VII–XIII. The alternative route contained three fights in these slots. Both cleared the act. Compare fatigue and anticipation in a human playthrough before adding forced breaks.
- Bone Crush ended in 4.12 s with Mage and Ranger and 4.45 s with Ranger alone. Enemies never attacked. Mage and Ranger also cleared Bone Ritual in 7.77 s before any enemy attack. Check the reward for a strong build before increasing enemy HP.
- Assault won and Hunt lost in three of the 23 fixed encounters, Last Bell, Firing Square and Bone Ritual. The other 20 pairs kept their outcome, sometimes with different damage or duration. This single unupgraded trio cannot establish optimal orders.
- Black Lantern Road ranged from 5.91% to 58.59% of sampled ticks with a half-hidden actor, depending on the order. Bone Swarm and Ossuary Gate exceeded 30% under **both** plans. That is why they were selected for a draw-space experiment.

## Paired draw-space check

| Encounter | Plan | Baseline | Probe | Comparison tick |
| --- | --- | ---: | ---: | ---: |
| Bone Swarm | Assault | 37.78% | 1.11% | 225 |
| Bone Swarm | Hunt | 32.74% | 0.88% | 198 |
| Ossuary Gate | Assault | 39.16% | 0.74% | 552 |
| Ossuary Gate | Hunt | 35.89% | 0.00% | 267 |

All four pairs matched on the per-tick SHA-256 trace of positions, HP, attack cooldowns, alive flags and target indices. Duration, incoming damage, hit counts and outcome also matched. These checks cover only the recorded formations and plans. Gate under Assault still reached 85.7% occlusion at the worst instant, with up to three consecutive affected samples. Check the front rank and lower arena edge in motion.


The comparison uses the existing Ritual stage in an isolated test scene after spawn. Bone Swarm uses four dedicated approach offsets. The stage affects poses, depth, effects and spacing together. The percentage is the share of every third live tick with at least one living sprite covered by at least 50% by other living sprites in front. It estimates overlap on a 2 px grid at alpha ≥ 0.5, excluding captions, particles and scenery. Sampled ticks need not correspond to individually rendered frames. Check contact, motion and captions in real time before expanding the campaign scope.

## From the menu to a terminal state

| Starter | Seed | Event and recruitment priority | First available combat |
| --- | ---: | --- | --- |
| Knight | 29004 | 4 attempts · 63.37 s · cleared | 8 attempts · 103.58 s · lost at X |
| Ranger | 29002 | 4 attempts · 35.45 s · cleared | 10 attempts · 126.90 s · cleared |
| Mage | 29003 | 5 attempts · 60.78 s · lost at XIII | 9 attempts · 79.58 s · cleared |

These six runs used a graphics device. Durations are active combat seconds summed across attempts. The driver used menu and card choices, available rewards and Last Deal when offered. Knight and Mage use recruitment and a staged boss plan. Ranger uses the baseline policy and Assault at the boss. Sequences can diverge even with matching seeds, especially across graphics and headless runs. Do not infer a win rate or isolate orders from the route table.

In a separate headless comparison, three routes per starter changed the order only on Firing Square at X. The recorded opening party, positions, stats and run state matched within each starter. With Assault in wave one, the first wave-two snapshots also matched. Knight entered wave two with 6.35 HP, Mage with 17.20 and Ranger with 144.65. Switching to Hunt only then did not change the win or loss of any attempt. Knight won on retry in both cases, Mage lost twice and Ranger won immediately. With Hunt from the start Knight lost both attempts. Review the first wave and the condition of the party arriving at X before retuning wave two.

## Reproduce and inspect

Use the linked run's exact commit for the test script and workflow. Use a fresh temporary data directory per case, a fixed 60 Hz clock and dummy audio. The workflow artifacts expire. The two CSV tables below preserve per-attempt results.

| Series | Branch | Result |
| --- | --- | --- |
| [Graphics routes](https://github.com/zampolit73/Misdeal/actions/runs/49633410203) | `qa/act1-combat-pace-frames` | 6 runs · 40 attempts · 159 stills |
| [Headless routes](https://github.com/zampolit73/Misdeal/actions/runs/49633226159) | `qa/act1-combat-pace-25` | 9 runs · 61 attempts |
| [Firing Square](https://github.com/zampolit73/Misdeal/actions/runs/49634261558) | `qa/act1-square-choice-25` | 9 runs · 78 attempts across all slots |
| [Fixed formation](https://github.com/zampolit73/Misdeal/actions/runs/49635046714) | `qa/act1-formation-matrix-25` | 23 pairs · seed 713 · Knight, Ranger, Mage |
| [Spacing](https://github.com/zampolit73/Misdeal/actions/runs/49636573627) | `qa/act1-pace-formation-probes` | 4 pairs · same formation and seed |

- [Campaign attempts](act1_pace_attempts.csv) covers 24 automated runs and 179 attempts including retries and repeated openings. The group, starter and route identify a run. Incoming HP is the sum of observed damage before healing.
- [Fixed pairs and spacing checks](act1_formation_pairs.csv) contains 46 fixed fights and eight separate probe fights. Compare plans within a fixed card, or control versus probe within a spacing card and plan. Trace hashes are available only for the spacing checks.
- All 24 campaign runs reached an end state. Nine logs reported resources still in use on exit (one graphics, three headless routes, five Square). Clean shutdown remains unverified. The fixed-pair driver opens the compact plan screen when required and returns to the hub for cleanup. Discard the preliminary spacing run 49635234908, which mounted a stage without connecting the battle layout callback. The corrected probe requires live offsets at the comparison tick.
