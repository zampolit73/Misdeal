# Travel 2.62 · Mill Channel

Both card views name the shield bearer and crossbowman. Deployment previews native target selection, combat follows live targets, and the plan explains that a cornered shooter can fire up close. The paired notice distinguishes a shield beside a cleaver from one beside a crossbowman. No changes to unit behavior, stats, rewards, saves, artwork or caption placement.

## Verification

Godot 4.7.2 Linux headless on 3b08eb5 with this patch. Open the normal Southern Road review with three heroes, seed 713. Select card 12. Rotate the lead through Knight, Ranger and Mage at x=440, 340 and 240 on y=370. Repeat at 30, 60 and 120 fixed FPS with default orders. All nine first shots matched the displayed lead. The notice cleared after combat. With Knight leading, the third shot occurred at x=1149, about 77 px from the Knight at all three rates.

A separate controlled probe placed the shooter at x=1139 with a stationary Knight at x=1059 and a ready attack. The shooter retreated before firing. At 30 Hz a preliminary assertion requiring a gap below 0.51 px failed. Movement rejects a blocked next step, so the follow-up checked that the shooter stayed inside the floor, stopped within one movement step and could not retreat another step. All three passed. Observed x was 1148.07 at 30 Hz and 1149 at 60 and 120 Hz. The gameplay code was unchanged.

Southern Road 3559/3559, enemy diversity 290/290, enemy roles batch 2 328/328, production save 484/484 and Travel II deck 500/500 across 27 cases. No Windows visual review.
