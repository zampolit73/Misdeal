# Travel 2.66 · Night Collectors

The card now states both requirements for recovering the ration. The target line distinguishes the cutthroat from the shield carrier, while the existing objective line reports interception or expiry. No change to AI, deadlines, rewards, saves or artwork.

## Verification

[Godot 4.7.2 Linux headless run 50248751284](https://github.com/zampolit73/Misdeal/actions/runs/50248751284), candidate 5866061 on ae4f477. The probe and workflow stay on qa/collectors-266. Select card 8 directly in Southern Road review with three heroes, seed 713 and default orders. Repeat at 30, 60 and 120 fixed FPS.

Place the Knight at (440,370), Ranger at (340,370) and Mage at (220,370). Swap the two ranged heroes for the second fight. In all six ordinary fights the cutthroat pursued the closer ranged hero before switching to the Knight and striking him. The collector targeted the Knight. All six victories recovered the ration.

In nine additional controlled fights set combat_elapsed and inflict lethal damage on the collector during combat. Finish the fight normally and call the production route resolver.

| Time in seconds | Intercepted | Ration after victory | Gold without debt or multiplier |
| --- | --- | --- | --- |
| 10.99 | Yes | Yes | 9 |
| 11.00 | No | No | 9 |
| 11.01 | No | No | 9 |

Repeated resolution gave no extra payment. A separate defeat resolver check with the objective flag set granted neither gold nor rations. Southern Road 3583/3583, campaign save 484/484 and enemy diversity 290/290. No Windows visual review.
