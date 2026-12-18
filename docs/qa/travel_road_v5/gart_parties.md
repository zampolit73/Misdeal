# Travel 2.75 · Gart party coverage

The boss notice refreshes on the attack signal before damage as well as on the normal HUD tick. The shorter axe label leaves more space for the full party and archer. No change to targeting, damage, movement or rewards.

## Reproduction

Use the Southern Road deck review with seed 713. Select each singleton, each pair and the trio, then repeat all four Ranger parties with recruited Jack. Run XIII with and without deserters_left at 30, 60 and 120 fixed FPS. Dispatch the opening guards by controlled damage, then press the wave button. This isolates wave two and does not measure campaign balance.

- [Controlled baseline](https://github.com/zampolit73/Misdeal/actions/runs/50264971378). Force primary targets and nearby positions for normal and enraged strikes. Compare the warning before each strike with positive HP losses via diagnostic_damage.
- [Autonomous second wave baseline](https://github.com/zampolit73/Misdeal/actions/runs/50265566711). In one of 130 attacks at 30 Hz, the last HUD text differed from the damage recipients. A synchronous refresh at attack time matched. The four-name stress case with an archer aiming at Ranger used 743 of 750 pixels.
- [Final Linux headless Godot 4.7.2 run](https://github.com/zampolit73/Misdeal/actions/runs/50266294983) on 9633878 based on d3faa5e. Both probes remain on qa/gart-275. The free combat observer reads the label without requesting a refresh. No recipient differences across 132 controlled and 383 autonomous strikes. Jack received 55 autonomous damage events. The stress string measured 676 pixels. Font metrics only, no Windows visual review.

| Fixed FPS | Controlled strikes | Autonomous strikes | Jack damage events in autonomous play |
| --- | --- | --- | --- |
| 30 | 44 | 130 | 19 |
| 60 | 44 | 127 | 18 |
| 120 | 44 | 126 | 18 |

Southern Road 3604, campaign save 484, enemy roles batch 2 338, controlled checks 1332, autonomous checks 776. All 6534 passed.
