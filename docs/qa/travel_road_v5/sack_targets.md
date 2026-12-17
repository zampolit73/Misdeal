# Travel 2.61 · Sack under Canvas

Both card views identify the cleaver and shield bearer. The planning hint describes a single heavy hit. The paired readout now uses actual enemy names, including when the second actor carries a shield. Deployment uses native target selection, then tracks live targets until each attacker falls. No changes to AI, damage, timing, rewards, saves or artwork.

## Verification

Godot 4.7.2 Linux headless on eb5df14 with this patch. Start the normal Southern Road deck review with three heroes and route seed 713. Select card 3 directly. Rotate the lead hero through x=440, 340 and 240 at y=370 with default orders, running each layout at 30, 60 and 120 fixed FPS. Record diagnostic_attack and diagnostic_damage for the cleaver.

| Lead | Observed cleaver hits in three fights | Damage per hit |
| --- | --- | --- |
| Knight | 3 | 17 |
| Ranger | 1 | 17 |
| Mage | 3 | 17 |

All seven hits affected the displayed lead only. Both enemies initially targeted the lead in all nine fights. The shield bearer retained its own readout after the cleaver fell. With Ranger ahead, the 30 and 60 Hz runs had no cleaver strike. The 120 Hz run had one. Route seed alone does not pin the randomized opening cooldown. Three further Ranger runs reseeded the global RNG at combat_beginning with 713. The cleaver died before striking in all three, with 31, 48 and 64 ms left on the attack cooldown respectively. This does not establish a frame-rate effect.

Southern Road 3549/3549, enemy diversity 290/290, enemy roles batch 2 328/328 and production save 484/484. No Windows visual review.
