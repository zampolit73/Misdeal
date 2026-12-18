# Travel 2.67 · Convoy in the Ditch

The paired readout identifies the cleaver and the carrier. The objective timer stays on the carrier. Interception still requires a victory to secure the grain. Missing the deadline leaves the victory payment intact. No changes to combat rules, timing, rewards, saves or artwork.

## Verification

[Godot 4.7.2 Linux headless run 50250213563](https://github.com/zampolit73/Misdeal/actions/runs/50250213563), candidate 794f44f on 2692c4e. The diagnostic probe and workflow stay on qa/convoy-267. Select card 31 in the ordinary Southern Road review, seed 713 and default orders. Repeat at 30, 60 and 120 fixed FPS.

Rotate the Knight, Ranger and Mage through x=440, 340 and 220 at y=370. In nine ordinary fights the cleaver struck the displayed front hero, the remaining label tracked the carrier after the cleaver died, and victory secured the grain.

In nine controlled fights set combat_elapsed and inflict lethal damage on the carrier. Check that the ring disappears, finish the fight, then invoke the production resolver.

| Elapsed seconds | Interception | Grain after victory | Gold without debt or multiplier |
| --- | --- | --- | --- |
| 8.99 | Yes | Yes | 9 |
| 9.00 | No | No | 9 |
| 9.01 | No | No | 9 |

No duplicate payment on a repeated resolution. A separate defeat resolver test with the objective flag set gave neither grain nor gold. Southern Road 3588/3588, campaign save 484/484 and enemy diversity 290/290. No Windows visual review.
