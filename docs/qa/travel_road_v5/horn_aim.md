# Travel 2.57 · Signal Horn

During redeployment the intercept result and current crossbow target share the existing objective line. Both reserves put the crossbowman in slot zero. The projected spawn selects the nearest living ally, and the clock no longer overwrites this prediction. The line clears at wave II entry. A prediction describes the current formation. Later movement or a death can change the shot. No changes to targeting, the eight-second deadline, the reserve, rewards or saves.

## Verification

Linux Godot 4.7.2 headless, base 74b384c. At 30, 60 and 120 fixed FPS the enemy roles pilot checked both a natural intercept and a forced timeout. For each outcome, reposition survivors twice, refresh the objective, check the outcome and hero name, then compare the actual new shooter's chosen target and first diagnostic attack to the final prediction. 211/211 checks at each rate.

Also run the regular Southern Road deck review with seed 713, select card 39 directly and start with the default plan. Let both waves run without modifying the clock. Test each lineup at all three rates.

| Party | First wave | Reserve | First shot after placing Knight at (440,370) |
| --- | --- | --- | --- |
| Solo Knight starting at (160,370) | Signal sounded | Crossbowman and shield bearer | Knight, 3/3 |
| Standard trio | Intercepted | Crossbowman | Knight, 3/3 |

Other survivors deployed at x=340 and 240, y=370. All six opening shots matched. Southern Road 3531/3531 and campaign save 484/484 at 60 Hz. No Windows visual review.
