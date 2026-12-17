# Travel 2.58 · False Pass

Card 43 and the printed preview identify the crossbowman and the cutthroat. The existing notice uses each enemy's native selection during deployment and its actual target during combat. A death signal refreshes the line immediately. The Knight interception tip appears only when a Knight and a ranged hero are both present. No changes to AI, damage, rewards or save format.

## Verification

Godot 4.7.2 Linux headless on c9f2c75 with this patch. Southern Road 3535/3535, enemy diversity 276/276 and production campaign save 484/484. The controlled guard test checks 101 px (Ranger retained) and 100 px (Knight selected). Moving the Mage closer also changes the displayed target.

Use the ordinary deck review, seed 713, select False Pass directly. Deploy the Knight at (440,370), Ranger at (340,370) and Mage at (240,370). Repeat with the Knight alone. Use default orders at 30, 60 and 120 fixed FPS.

All three trio fights showed the cutthroat initially pursuing the Ranger, then switching to the Knight before striking. The crossbowman targeted the Knight. All three solo fights showed both enemies targeting the Knight without the team tip. Early solo tests caught a stale shooter label on the death frame. After binding cleanup to the death signal all six reruns cleared the shooter immediately and hid the notice at battle end. No Windows visual review.
