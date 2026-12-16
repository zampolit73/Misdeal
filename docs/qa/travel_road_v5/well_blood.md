# Travel 2.19 · Whispering Well · Blood rescue

## Replay

Open the Well in the first deal with seed 17127 as Knight. Choose the blood rescue, then continue through Travel to the table. Also replay the Well in `scenes/dev/travel_road_v5_preview.tscn` with the Mage rescue enabled. Compare the gold rescue for timing.

- From 1.90 to 3.22 seconds the camera frames the existing Mage and the hand. The cloth compresses, the drop separates at 2.44 and the water responds at 2.71. The ripple darkens as the cloth settles on the rim by 3.09.
- At 3.22 the original cloth takes over at the same position and opacity. The six existing recovery poses and the walk at 4.42 are unchanged. Only the V5 recovery path for `rescue_blood` gets this insert.
- The [2.18 check](https://github.com/zampolit73/Misdeal/actions/runs/49781402365) flagged a magnified adult at 2.50 seconds in `gift_upgrade`. Its camera zoom applied to party nodes outside the frame. Both close-ups now use a separate scenery transform. The party keeps its road scale, hides during the insert and returns under the same transform as the scenery. The Batch 03 size assertion remains unchanged.
- Keep the coin and gift timing, the original Mage, party routes, captions, event costs and persistence rules. The smoke suite checks the two cameras, drop registration, live handoff, reverse seek and reset.

## Source art

Runtime geometry reuses the unmodified artwork at `8d51e6c`. The rear glove and thumb use the same texture masks as the flask. The drop and water arcs draw in local Well coordinates.

| File | SHA-256 |
| --- | --- |
| `assets/pixel/travel/batch_03/scene_04_whispering_well/outcomes/rescue_blood.png` | `c3551a9ff8fe7bc1beedfcba289ba1a0ec9903ef8d76b8bbfd94f0a37ecefed7` |
| `assets/pixel/travel/pilot_01/lost_purse/animation/safe_grip.png` | `9d06e882d92926dc66540a6321322934e815cc0ab553e97997f3a0494fafbe81` |

## Verification

[Native workflow](https://github.com/zampolit73/Misdeal/actions/runs/49787850362/attempts/2) at [a486aa5](https://github.com/zampolit73/Misdeal/commit/a486aa580ac6eda4b37a341a37f0fcf511738d2f) compared with 8d51e6c. The first runner aborted in editor import. The clean retry imported and completed. Automated Godot 4.7.2 on Linux with Xvfb, GL Compatibility and 24 fps campaign capture. Windows input was not tested.

- V5 smoke passed 13,579 checks in 109 contexts. Live smoke passed 2,245 in 112 contexts.
- Native Batch 03 completed 72/72 Event → Travel → Table routes, 288 V4 samples, 576 V5 samples and 360 saved frames. All 40 archived Well JPG hashes verified. The aggregate runner still reported two ObjectDB instances and one resource in use on shutdown after the pass. This remains open. Neither the F6 preview nor any of the eight verbose campaign captures reported that issue.
- F6 sampled 15 points including a reverse seek and restart. Reviewed the cloth, falling drop, water and return to the original framing. The automated campaign used the actual offer, choice and continue button signals with 50 gold in the fixture, plus Knight and Jack for the compact Ranger case. Each run returned to the table after one resolution with the outcome saved and the same companion flag. Each clip contained 162 frames and one continuous caption reveal.
- The scar is a 12 max HP penalty on the protagonist. The result panel also recalculates party stats on recruitment. The scar does not describe the complete change in displayed stats.

| Campaign pair | Result in both takes | Review |
| --- | --- | --- |
| Knight, blood, 1280×720 | Mage joins, scar, no gold spent | 41.1 px minimum caption gap |
| Ranger with Knight and Jack, blood, 960×540 | Mage joins, scar, no gold spent | 10.8 px minimum caption gap |
| Knight, gold, 1280×720 | Mage joins, 25 gold spent, no scar | Identical MP4 and WAV hashes across the pair |
| Mage, gift, 1280×720 | One upgrade, −15 party HP bonus, no scar | Identical MP4 and WAV hashes across the pair |

[Evidence archive](https://github.com/zampolit73/Misdeal/actions/runs/49787850362/artifacts/16995537955) · SHA-256 `921bcce75a3a6160b9b21d03f01f6cb6cdddcd90ea8e9d1ed1e8c09fed31098d`. The archive has limited retention. The capture workflow and campaign harness remain on the QA revision. The permanent checks are in `scripts/dev/travel_road_v5_smoke.gd` and the original native Batch 03 gate.
