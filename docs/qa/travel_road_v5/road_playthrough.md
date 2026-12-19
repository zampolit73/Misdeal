# Travel 2.83 · Southern Road campaign pass

Godot 4.7.2, Linux, 60 fixed FPS. Production code d1feb4b. [Pass A](https://github.com/zampolit73/Misdeal/actions/runs/50522536690) used test revision 9124788. [Pass B](https://github.com/zampolit73/Misdeal/actions/runs/50523444321) used 5e6d738 on qa/road-283 to select previously unplayed cards when dealt.

The test starts at a synthetic completed Act I save with five artifacts, style, oath, upgrade and party bonuses. The production campaign opens from the victory action and restores from disk. Card decisions and combat starts are scripted. The normal simulation resolves every wave. No forced damage, healing, wins or route injection in Act II. Active card resumes at III, VIII and XIII, post-card reloads at V and XI and epilogue reload at XIII. The ending must persist and disable Continue.

| Pass | Seed | Lineup in order | Fights | Ending |
|---|---|---|---:|---|
| A | 713 | Ranger Mage Knight Jack | 4 | City |
| A | 713 | Ranger Knight Jack | 4 | City |
| A | 714 | Mage Knight Ranger Jack | 4 | City |
| A | 716 | Knight Ranger Mage Jack | 10 | City |
| A | 715 | Knight | 4 | City |
| B | 713 | Ranger Mage Knight Jack | 4 | Divide |
| B | 715 | Ranger Knight, token only | 6 | Villages |
| B | 759 | Mage Knight Ranger Jack | 6 | Villages |
| B | 759 | Knight Ranger Mage Jack | 8 | Villages |

Across nine headless runs, 45/45 regular IDs and Gart were selected and resolved. All 50 fights won, no Last Deal. Two additional rendered repeats (A Ranger 713, B Mage 759) matched route, choice, gold and post-fight HP logs. 62 and 69 JPEG frames at 1280 × 720. Combined assertions including repeats 1464 passed, zero failed. Software rendering warned that V-Sync was unavailable.

This covers card IDs, not all choices or permutations. The opening save, automated selections and sample size preclude estimating win rate. Solo Knight finished at 467.8/484 HP after victory healing (25% of maximum). Check solo compensation, incoming damage before healing and relic dependence on lower-power inherited saves before considering balance changes. Windows hardware, manual input and natural Act I progression remain outside this pass.
