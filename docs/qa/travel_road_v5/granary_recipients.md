# Travel 2.68 · Sealed Granary

The existing countdown now lists the wounded allies currently within the medic's range. This list can change before the next attempt. The same line previews crossbow aim and tracks its actual target during combat. No changes to AI, healing, rewards, arena art or saves.

## Verification

[Godot 4.7.2 Linux headless run 50250955730](https://github.com/zampolit73/Misdeal/actions/runs/50250955730), candidate 05ccc58 on 67803a4. The diagnostic probe and workflow stay on qa/granary-268. Select card 33 in Southern Road review with three heroes, seed 713 and default orders. Repeat each test at 30, 60 and 120 fixed FPS.

Rotate Knight, Ranger and Mage through x=440, 340 and 220 at y=370. The opening shot matched the front hero in all nine ordinary fights. With the Knight ahead no healing landed. With Ranger ahead the shield bearer recovered 16.8 HP, with Mage ahead 18 HP. These observations describe this fixture only.

For three controlled fights place the shield bearer and crossbowman 160 and 100 px from the medic, remove 20 HP from each and trigger one attempt. Both displayed recipients recovered 18 HP apiece. Separate controlled checks include the shield at 205 px and exclude it at 206 px. Maximum observed line width was 541 of 750 px.

All twelve wins recorded grain_reserved and paid 9 gold without debt or multipliers. No duplicate payment. Defeat resolver checks with and without a prior grain reserve preserved the prior state and gave no gold. Southern Road 3594/3594, campaign save 484/484 and enemy diversity 290/290. No Windows visual review.
