# Travel 2.53 · Water Gate wave briefing

The first-wave spearman notice remained on screen after his death. The deployment field and plan board only offered generic instructions. Water Gate now hides the old notice at intermission, identifies the incoming crossbowman and suggests Assault to close the distance. Classic briefing explains the range risk. The player retains all order choices. No AI, stat, movement or save changes.

## Reproduction

Godot 4.7.2 Linux headless. Use campaign save smoke fixture index 1, Ranger and Knight, no relics or Jack, seed 34. Resolve I and use the controlled victory on II to reach Water Gate on III. Reopen this single checkpoint for each run. Both waves of III use live combat. Deploy Knight at (400,370), Ranger at (282,370). Assign both Defense / nearest with the spearman selected. At intermission check target references and slot assignments cleared. Keep both orders or change only Knight to Assault in the editor.

| Fixed Hz | Minimum center distance I / II, px | Both defend, seconds | Knight switches, seconds |
| --- | --- | --- | --- |
| 30 | 70.05 / 120.28 | 61.80 | 12.87 |
| 60 | 68.85 / 119.08 | 60.92 | 12.70 |
| 120 | 69.45 / 119.68 | 61.72 | 12.76 |

In these six runs both heroes acquired the spear without overlapping bodies. After redeployment the incoming crossbowman stayed outside both hold areas. With unchanged orders the Knight died before the Ranger acquired the crossbowman and won. With Assault the Knight acquired the new enemy and both survived. Durations include both waves. Results depend on formation. This is not a general balance comparison.

Southern Road 3513/3513, campaign save 484/484, four focused GUT suites 40/40. Eight additional checks cover notice lifetime, explicit target cleanup, order retention, classic text, both planning labels and widths. Windows visual review pending.

Next check the two-crossbow reserve at Two Captains Yard. Verify the banner notice clears when the standard bearer dies and the next briefing names both shooters. Test separate priorities and wave target cleanup.
