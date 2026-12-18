# Travel 2.73 · Closing Market

The upper row includes a shield bearer and a crossbowman. Both must fall before the awning lifts. The card and deployment guidance now describe this transition. The shared Red Sails caption previews market targets, follows live targets, clears during regrouping and identifies the lower shooter in wave two. No changes to enemy stats, rewards, art or wave rules.

## Verification

[Godot 4.7.2 Linux headless](https://github.com/zampolit73/Misdeal/actions/runs/50262647870) on 6642016 based on b9d1677. Workflow and diagnostic probe remain on qa/market-273. Southern Road 3603/3603, campaign save 484/484, enemy roles batch 2 338/338.

Start card 30 through deck review with seed 713 and three heroes. At 30, 60 and 120 fixed FPS use controlled lethal damage in both enemy orders with market motion preview on and off. After one death the survivor kept its target and the awning remained down. After both deaths its vertical scale passed through intermediate values from 3.18 to 0.18. Regrouping hid the old targets. Pressing the second-wave button spawned the lower shooter, whose caption matched its actual target. Finishing cleared the caption and the victory model paid nine gold. All 132 probe checks passed. No Windows visual review.
