# Travel 2.60 · Broken Signpost

The card and printed preview name the spearman and crossbowman. Both planning views explain the crossbowman's nearest-target rule. Broken Signpost and False Pass now share the paired target readout. Deployment uses each enemy's native target selection. Combat follows actual targets and clears dead attackers. AI, balance, saves and rewards are unchanged.

## Verification

Godot 4.7.2 Linux headless on 647fc7a with this patch. Start the ordinary Southern Road review with three heroes and seed 713. Select card 4 directly. Place the party at x=440, 340 and 240 on y=370, rotating the lead through Knight, Ranger and Mage. Run default orders at 30, 60 and 120 fixed FPS.

| Front hero | First crossbow shot matched | Maximum observed spear strike distance in px |
| --- | --- | --- |
| Knight | 3/3 | 114.72 |
| Ranger | 3/3 | 116.22 |
| Mage | 3/3 | 113.87 |

Distances are center to center. The spearman's configured reach is 96 px plus the target radius of 22 px. All nine fights finished with the notice hidden. Southern Road 3542/3542, enemy diversity 290/290, enemy roles batch 2 328/328 and production save 484/484. No Windows visual review.
