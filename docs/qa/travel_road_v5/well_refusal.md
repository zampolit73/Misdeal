# Travel 2.20 · Whispering Well · Last grip

## Replay and scope

Choose the Well on the first deal with seed 17127 as Knight. Leave the Mage behind. Alternatively open `scenes/dev/travel_road_v5_preview.tscn` in F6, choose the Well, set the party without the Mage and select «Оставить мага». Replay with the Ranger, Knight and Jack.

- The shot cuts in at 2.46 s. At 3.22 s the grip on screen left starts slipping. The body pivots around the knuckles on screen right until that hand releases. The stone covers the falling figure, the existing water rings follow at 3.78 s and the opening is empty by 4.07 s. At 4.59 s the view returns to the party.
- Only the canonical `leave_lost` uses the insert. The party retains its road transform and the camera follows the Mage on a separate scenery layer. Keep the full cel above the narration even while the front stones hide it. The first camera pass failed this conservative bounds check. The revised pass follows the fall and eases out. The smoke test samples the complete 0.85 s interval at 10 ms steps, then seeks backward and resets.
- Keep the ordinary departure, gold and blood rescues, gift, event costs, save schema and party routing. No additional input or gameplay event. The existing detail-shot rule mutes footsteps while the camera is away from the party.

## Source art

Project artwork from d4b123227ca73c58a9b15f6292241dc3458318a4. No new raster imports. The two front masks sample the first 288 px cell of the [original Mage atlas](well_mage.md). All 98 registered Batch 03 files match their hashes.

| File | SHA-256 |
| --- | --- |
| `assets/pixel/travel/cinematic_v5/road_batch/well_mage_recovery.webp.b64` | `2e3e68585ea5826de74f8468754c263cc4a1f3617f78d78b101b8489b9a75376` |
| `assets/pixel/travel/batch_03/scene_04_whispering_well/layers/handoff_occlusion.png` | `35d375f0db10cdd37bca20ccf2378318a931a87201d2deafa40737bdc66e9651` |

## Local verification

Linux headless Godot 4.8 supplemental runs used an isolated editor import excluding docs after the CSV importer aborted. No editor metadata changes shipped. Road smoke passed 13,715 checks across 109 contexts. Live smoke passed 2,245 across 112 contexts. A separate missing-atlas test passed all nine checks.

The event fixture seeded the first deal, set 50 gold, selected the event, pressed the same choice twice and wrote an isolated disk slot via RunSaveService. Six fresh processes read the slots and continued to the Table target. Each kept one resolved card, the original companions and the expected state.

| Choice | Knight alone and Ranger with Knight and Jack |
| --- | --- |
| Refuse | Mage lost, unavailable for recruitment, 50 gold and no scar |
| Rescue with gold | Mage joined, 25 gold and no scar |
| Rescue with blood | Mage joined, 50 gold and a 12 max HP scar penalty |

The aggregate test was exiting two frames after the last Table loaded. Verbose output identified paper.ogg and d367_deal_b_oak.wav among the retained resources. [3173f13](https://github.com/zampolit73/Misdeal/commit/3173f138e30ad630b7ded1e899e4a4d23e15a25a) calls the same bounded Table audio release as Save & Exit after the last assertion. Both local runs passed 72 routes, 288 V4 and 576 V5 samples. Only the second exited without retained resources. The game audio service is unchanged.

## Godot 4.7.2 on Linux

The [initial comparison](https://github.com/zampolit73/Misdeal/actions/runs/49813155085) measured −183.1 logical px of clearance for the full falling cel, including the part behind the stone. The [revised comparison](https://github.com/zampolit73/Misdeal/actions/runs/49813555498) at [60cfd11](https://github.com/zampolit73/Misdeal/commit/60cfd1164d2c5d69d3e34c3f1064a0b3944d8fed) kept the strict check and compared against d4b1232. Road and live suites passed with the same counts as above. F6 sampled the slip, fall, empty well, reverse seek and restart. Xvfb and GL Compatibility, automated inputs only. No Windows hardware test.

- Eight campaign recordings, each with 162 frames at 24 fps and one uninterrupted caption reveal. Minimum clearance for the new refusal was 41.1 logical px for Knight at 1280×720 and 10.8 for Ranger with Knight and Jack at 960×540. The MP4 and WAV hashes match their respective controls on both rescue paths. This driver uses in-memory QA mode. Disk persistence was checked separately as described above.
- The QA branch predates the mixer drain. Its aggregate capture passed the routes and retained one resource on exit. The [separate native main run](https://github.com/zampolit73/Misdeal/actions/runs/49814040422) with the drain passed all 72 routes and 360 frames with no shutdown diagnostic. The new refusal and corrected exit ran together locally.
- [Comparison archive](https://github.com/zampolit73/Misdeal/actions/runs/49813555498/artifacts/17009885728), limited retention. SHA-256 `d9dfe969381dbf6adfa380493cad73afeeb228558a734098ec3519006d9c10e6`. ZIP CRC and all 40 archived Well still hashes verified.
