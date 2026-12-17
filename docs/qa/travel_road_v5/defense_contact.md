# Travel 2.52 · Defense against the Water Gate spearman

## Failure

At the card III checkpoint from 2.51 (135.05 HP, 97 gold), compare a single nearest-target order with Defense or Assault. The Knight reaches 56 + 21 = 77 px. The spearman retreats below 55 + 22 = 77 px. Full movement steps overshot this common distance. Retreat pushed the spearman beyond 90 + 77 = 167 px from the anchor, breaking the lock before the defender's attack cooldown could run down. At 60 Hz the enemy crossed to 168.03 px and the Knight repeatedly returned towards the anchor.

## Correction

Only planned defenders with a strike boundary matching the opponent's retreat boundary cap their closing step at contact. Both actors treat floating-point noise at that boundary as equality. A shorter distance still triggers retreat. Hold radius, eligibility, separation, normal closing speed, damage and cooldowns are unchanged. The fix uses effective distances instead of encounter or role IDs.

## Verification

Godot 4.7.2 Linux headless. Independent restarts from copies of the same paid campaign checkpoint. Start wave two when available. One live run per order, rate and revision. Timings vary with initial attack cooldowns.

| Fixed Hz | Defense before | Defense after | Assault before / after |
| --- | --- | --- | --- |
| 30 | Lost 36.90 s | Won 15.40 s | Won / won |
| 60 | Lost 35.33 s | Won 14.48 s | Won / won |
| 120 | Lost 34.82 s | Won 14.67 s | Won / won |

All three initial losses left the spearman at 49.2/49.2. In the corrected runs the defender held the target until the first enemy died and stayed within 69.33 px of the anchor during that engagement. All three completed card III. No Windows visual pass.

GUT 40/40 across planning, battle unit, combat report and result UI. New tests use real units, both update orders and three rates. They check mutual damage, retention, radius, approach without early damage and retreat inside minimum range. Campaign save 484/484, Southern Road 3505/3505 and combat readability 332/332.

Next check defense with two heroes crowding the same spear target, including separation and re-acquisition on the second wave. Preserve the 90 px constraint and genuinely unreachable enemies.
