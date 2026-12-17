# Travel 2.44 · Horn and guard

The horn always sends a crossbowman in wave II. Intercepting the scout removes the shield escort. The scout is marked during deployment and both planning views report the actual reserve during intermission. The objective panel clears when the second wave starts. Campaign time stays at eight seconds even with quiet_road. Only the opt-in F6 experiment extends that window to ten seconds after a successful watchtower intercept.

Guard choices name the crossbow lane. The banner multiplies the attack interval by 0.8, equivalent to 25% more attacks per unit time. No formation, reward, enemy stat or timing changes.

The horn description previously expanded to 1057 px. Set label bounds before assigning text and wrap using the actual font. In the 1280×720 layout the horn and guard descriptions occupied three and two lines respectively in a 466×139 box. Reserve hints used 120 and 195 px of 401 available. The Southern Road suite now checks the description bounds for all 22 battle cards including Gart.

## Campaign checks

Godot 4.7.2 Linux headless, boosted profiles, fixed 60 FPS. Continue from IX after wagon hire, passage, book or guide. Choose either X card, restart, then enter combat. For the near lane also restart from deployment to check variant persistence. Block the temporary save path before victory, verify the checkpoint remains intact, retry and restart. The four paths reached XI with ten history entries.

| Route | Result | Gold |
| --- | --- | --- |
| Horn with quiet_road | Natural intercept, lone crossbowman | 17 → 32 |
| Horn without quiet_road | Forced expiry at 8 s, crossbowman and shield | 55 → 70 |
| Guard far lane | Crossbow y ≈ 364 | 39 → 48 |
| Guard near lane | Crossbow y ≈ 403 after restart | 11 → 20 |

The previous watchtower result does not determine horn success. The expiry fixture controls the combat clock deliberately. No Windows visual pass. Next check act2_gart_last_offer and act2_convoy_in_ditch, including choice costs, carrier objective and restoration of XII.

Passed 4,132 checks across Southern Road (3490), enemy roles (203), production saves (391) and intercept (48).
