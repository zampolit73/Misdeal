# Travel 2.56 · Three Stone Knocks

The first wave announces both reserves. During deployment the crossbowman's projected target follows the nearest living hero to his actual floor-projected spawn. This is an opening prediction only. On wave II entry the label switches to the medic's live cooldown during combat. An attempt can miss. The timer stops when the medic dies or the crossbowman is gone. The editor calls the priority «Поддержка». «Охота» alone is a tactic. No combat stats, movement, rewards, assets or save data changed.

## Reproduction and evidence

Godot 4.7.2 Linux headless, main a51265d with this patch. Start the ordinary Southern Road deck review with three heroes, seed 713, select act2_three_stone_knocks directly and play the shield wave. Use y=370 for all heroes. At 30, 60 and 120 fixed FPS test each row.

| Knight / Ranger / Mage x | Orders | Predicted and first shot | Ranger attack order |
| --- | --- | --- | --- |
| 440 / 345 / 250 | Hunt preset | Knight | Medic then crossbowman |
| 345 / 440 / 345 | Assault with support priority | Ranger | Medic then crossbowman |

In each diagnostic fight the second-wave intro included a controlled heal probe with HP, position and cooldown restored before combat. At 206 px the crossbowman received zero, at 205 px he received 18 HP. The medic never healed himself. A separate pilot run observed 18 natural healing. Early probe exits reported retained resources. Waiting for effects and releasing audio before teardown yielded six clean exits.

Southern Road 3531/3531, enemy diversity 272/272, roles pilot 203/203, campaign save 484/484 and BattleUnit 14 tests with 57 assertions. No Windows visual review. Next inspect Signal Horn opening aim with one and two reserves.
