# Travel 2.63 · Flour on Boots

The far lane belongs to the crossbowman and the near lane to the shield bearer. Both card views name them. The paired readout follows each enemy's native target and clears when combat ends. A solo player receives separate advice. No change to balance, movement, rewards, save data or arena art.

## Reproduction and evidence

[Godot 4.7.2 Linux headless run 50244762033](https://github.com/zampolit73/Misdeal/actions/runs/50244762033), candidate d440cda on bc5bb09. The diagnostic workflow and probe stay on qa/flour-263. Use normal Southern Road review with seed 713, select card 13 directly and keep default orders. Repeat each layout at 30, 60 and 120 fixed FPS. The Mage stays at (220,375) for the trio.

| Knight | Ranger | First bolt | First shield attack |
| --- | --- | --- | --- |
| (440,335) | (440,415) | Knight | Ranger |
| (440,415) | (440,335) | Ranger | Knight |
| (440,335) | (300,415) | Knight | Knight |
| Solo default | absent | Knight | Knight |

The opening names matched all 24 observed attacks in 12 completed fights. The target line hid at battle end. Southern Road 3564/3564, production save 484/484, QA Hub routes 1650/1650. No Windows visual review.

## QA Hub regression

Base run 50072684623 failed three checks for the isolated river healer treatment film. Give one party member a one-point injury only in that film fixture. Leave ordinary previews and live treatment eligibility intact. Skip restoring table focus after leaving the scene tree during QA Hub teardown. The route suite covered 63 film outcomes with no script errors in the candidate.
