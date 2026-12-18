# Travel 2.71 · Watchtower Whistle

The card names both enemies. The objective line shows the shield bearer's predicted target during deployment and actual target in combat. The countdown changes to a signal outcome while the battle continues. Art, deadline, AI, payouts and persistence rules are unchanged.

## Verification

[Godot 4.7.2 Linux headless](https://github.com/zampolit73/Misdeal/actions/runs/50259683777) on 1f76972 based on 7923044. Probe and workflow remain on qa/whistle-271. Southern Road 3599/3599, campaign save 484/484 and enemy roles batch 2 338/338.

In the deck review start card 17 with three heroes and seed 713. At each of 30, 60 and 120 fixed FPS set combat_elapsed after target acquisition and apply lethal damage to the scout. Check that the ring disappears, the shield remains alive and its target stays visible. Finish via controlled damage and call resolve_fight. Wins at 7.99, 8.00 and 8.01 seconds each paid nine gold. Only the first recorded quiet_road. Defeat after a 7.5 second intercept yielded neither gold nor flag. All 108 probe checks passed. No Windows visual review.
