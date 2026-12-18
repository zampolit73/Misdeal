# Travel 2.64 · Pine Marks

The card names both crossbowmen. The readout identifies each by initial left or right position and combines matching targets into a single warning. With only one shooter targeting a hero it shows that target alone. Solo heroes receive separate planning advice. No changes to AI, damage, rewards, saves or artwork.

## Reproduction and evidence

[Godot 4.7.2 Linux headless run 50246546129](https://github.com/zampolit73/Misdeal/actions/runs/50246546129), candidate a23c486 on a1d4f35. The workflow and diagnostic probe stay on qa/pine-264. Select card 19 directly in Southern Road review with seed 713 and default orders. Repeat each formation at 30, 60 and 120 fixed FPS. For the trio, Mage stays at (220,375).

| Knight | Ranger | Left first shot | Right first shot |
| --- | --- | --- | --- |
| (440,335) | (440,405) | Ranger | Knight |
| (440,405) | (440,335) | Knight | Ranger |
| (440,335) | (300,405) | Knight | Knight |
| Solo default | absent | Knight | Knight |

All 24 opening shots matched the displayed targets. All twelve fights showed the single-shooter line and cleared the notice by the end. Southern Road 3571/3571, production save 484/484, QA Hub routes 1650/1650. No Windows visual review.
