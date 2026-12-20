# Southern Road 2.84 · Normal difficulty

Owner requested a normal challenge. This is a default balance pass, with no new mode or save setting. The first four cards, native fights, garrisons, boss escort, healing, timing, enrage and party compensation retain their previous rules. Only regular road patrol shield and crossbow stats on cards V–XII and Gart's base stats changed.

| Base HP / damage | Before | Now |
|---|---|---|
| Middle shield | 77 / 8 | 85 / 10 |
| Middle crossbow | 49 / 9 | 57 / 11 |
| Late shield | 85 / 9 | 101 / 13 |
| Late crossbow | 57 / 10 | 73 / 14 |
| Gart | 340 / 22 | 390 / 24 |

## Evidence

Godot 4.7.2 Linux headless at fixed 60 FPS on c9578fa plus candidate files. [Screening](https://github.com/zampolit73/Misdeal/actions/runs/50654490873) tested 340/22, 390/24, 430/25 and 475/26 from each pre-boss save. The two highest settings lost all four solo Mage trials. [Candidate](https://github.com/zampolit73/Misdeal/actions/runs/50655396644) passed 3604 road, 484 save and 338 enemy checks, including the fresh F6 trio victory with 16 HP on Mage and Knight down. The intervening Table 3D merge did not change the three affected game/test files. No live Windows run.

[Raw comparisons](normal.csv) include only the standard plan for matched campaign runs. K Knight, M Mage, R Ranger, J Jack. Synthetic Act I completion includes style, upgrade, party bonuses and max HP minus 21 per hero. Starting relic counts 0, 2 and 5 on seed 713 plus 2 on 759. The 2-relic subset retains the last two fixture items. Eight lineups, one fight-heavy selection policy for KRMJ, other parties prefer events and available healing. All 32 route pairs picked the same cards and options. Each boss attempt starts from a restored checkpoint with the same random seed. No Last Deal retries counted at the boss.

| Measure | Before | Now |
|---|---:|---:|
| Regular fight wins | 120/120 | 120/120 |
| Median pooled HP at end of regular fights | 93.1% | 90.6% |
| Gart wins on first attempt | 31/32 | 29/32 |
| Median pooled HP after Gart | 57.1% | 49.1% |
| Heroes down against Gart | 9 | 11 |

Percentages use living non-pet HP over combined hero maximum before victory healing, including losses at zero. These controlled samples do not predict player win rates. Regular fights remain forgiving. All three default-plan losses were solo Mage on 713, while solo Knight still had at least half HP rounded to the nearest percent.

[Order check](https://github.com/zampolit73/Misdeal/actions/runs/50656470488) used a separate 20-save subset and verified the classic order remained selected through both waves. Earlier planned-mode button presses reset to assault and are excluded. Plan 17 wins, Formation 18, Hunt 9, Formation with legal repositioning 18. Five-relic Mage on 713 survived with Formation, but the zero and two relic solo Mage cases there still lost under all four tested tactics. Two-relic Mage won with the default plan on 715 and 759. Next compare low-power Mage opening placement and the available pre-boss escort choice across more routes. Avoid a further global increase on this evidence.
