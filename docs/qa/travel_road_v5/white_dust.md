# Travel 2.65 · White Dust

The target preview identifies only the two crossbowmen by initial left and right positions. The shield bearer remains in the encounter. Shared targets collapse to one warning, and solo heroes receive separate advice. The hint follows actual targets in combat. No changes to targeting, stats, rewards, saves or art.

## Verification

[Godot 4.7.2 Linux headless run 50247500658](https://github.com/zampolit73/Misdeal/actions/runs/50247500658), candidate 07d8292 on fd6fe46. The probe and workflow stay on qa/dust-265. Select card 22 directly in Southern Road review using seed 713. Keep default orders and repeat at 30, 60 and 120 fixed FPS. In the trio the Mage stands at (220,375).

| Knight | Ranger | Left first shot | Right first shot |
| --- | --- | --- | --- |
| (440,345) | (440,415) | Ranger | Knight |
| (440,415) | (440,345) | Knight | Ranger |
| (440,345) | (300,415) | Knight | Knight |
| Solo default | absent | Knight | Knight |

All 24 opening shots matched the preview. All twelve fights displayed the single-shooter line and ended with the notice hidden. Controlled deployment checks covered either shooter removed first and both removed with the shield still alive. Southern Road 3579/3579, campaign save 484/484 and QA Hub routes 1650/1650. No Windows visual review.
