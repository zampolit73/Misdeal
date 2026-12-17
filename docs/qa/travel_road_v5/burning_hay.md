# Travel 2.55 · Burning Hay

The printed preview and reader previously described a shooter changing lanes. Both now identify the shield bearer and firepot thrower. The intermission reads the thrower's actual splash radius and lists the projected opening target and nearby living allies if the current formation puts more than one unit at risk. The label disappears when they separate or wave II starts. Advice uses the surviving lineup and avoids spacing instructions for a lone survivor. Movement, damage, AI and save format are unchanged.

## Verification

Godot 4.7.2 Linux headless. A stationary BattleUnit test invokes the actual attack with unmodified units. The primary loses 12 HP. An ally 72 px away loses 6.6 HP (55%) and an ally 73 px away loses none. The formation preview uses the same inclusive edge. The warning describes deployment only. Actual splash depends on positions at impact.

Use the production campaign fixture index 1, Ranger and Knight without relics or Jack, seed 5. Choose the first card and first available option through IX with controlled earlier victories. Reopen Burning Hay on X with 74 gold. Play both waves live. At intermission put the front actor at (440,370) and the other actor behind on the same line. Repeat each layout at 30, 60 and 120 Hz.

| Front actor | Separation in px | Runs | Observed loss from throw |
| --- | --- | --- | --- |
| Knight | 60, 72, 73, 150 | 12 | Knight 10.8 |
| Ranger | 60, 150 | 6 | Ranger 10.8 and Knight 5.94 |

The approaching Knight could close even a 150 px gap. Putting the Knight ahead avoided secondary damage in this fixture. All 18 runs reached the next offer with 85 gold. A separate single-survivor check confirmed the solo briefing. No Windows visual review.

Southern Road 3525/3525, enemy roles batch 2 328/328, campaign save 484/484 and focused GUT 41/41. Next check Three Stone Knocks. Verify medic targeting, healing range and priority against the crossbowman, including the plan editor's exact priority name.
