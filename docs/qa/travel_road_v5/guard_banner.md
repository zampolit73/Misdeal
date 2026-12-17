# Travel 2.59 · Guard Change

The existing notice previews the opening beneficiaries without granting a bonus. During combat it names the units with modified attack intervals. The text refreshes on membership changes, including recipient death. Range, attack rules, orders, rewards and saves are unchanged.

## Verification

Godot 4.7.2 Linux headless on bc38e4d with this patch. Use the Southern Road deck review with three heroes, seed 713. Select card 38 directly. Repeat both formations with default orders at 30, 60 and 120 fixed FPS. Compare every enemy's interval with its starting value each frame, including removal, and check that the link map agrees with the interval map.

| Crossbow lane | Initial crossbow distance | Initial shield distance | Shield first joins in these runs |
| --- | --- | --- | --- |
| Far | 85.76 px | 265.87 px | 4.41–4.53 s |
| Near | 104.96 px | 230.94 px | 4.03–4.17 s |

All six fights started with the crossbowman as the only beneficiary and reached two beneficiaries. The crossbow interval changes from 1.60 to 1.28 seconds and the shield interval from 1.15 to 0.92 seconds. Multiplying intervals by 0.80 means 25% more attacks per unit time. The bearer never receives his own bonus. Death of the bearer restored the original intervals and cleared all links. The notice hid at battle end.

Controlled tests cover 185 and 186 px, repeated updates without stacking, the empty radius, both names fitting the line and restoration of the initial state. No Windows visual review.

Southern Road 3535/3535, enemy diversity 290/290, enemy roles batch 2 328/328 and campaign save 484/484.
