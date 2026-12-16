# Travel 2.17 · Whispering Well

The offering was missing from the paid shots. The ordinary three-person stop also put the party over the aperture and the returned item. Use the right-hand path and keep the last traveler facing the well. This preserves marching order and leaves a lane to the water.

The face of the tumbling coin comes from the existing pay_refund painting. Its 0.60 s flight ends at the existing 3.22 s cue, with no added splash. On a gold rescue the throw and small ripple go to the right of the Mage instead of through his head. On the three pay_* branches the original reward layer rises and lands back at its exact authored coordinates. No imported assets, save, reward, event text, audio or duration changes. Blood, gift and leave do not throw coins. Entry positions were also adjusted for caption clearance. The approved climb cels and their timestamps remain intact.

## Verification and replay

- [Native comparison](https://github.com/zampolit73/Misdeal/actions/runs/49769976056) at [a8872a3](https://github.com/zampolit73/Misdeal/commit/a8872a3d1ac781f62533d491935374f0809a6790) based on 7baac2b. The three old shots restore the parent road and transition scripts. The recording driver and workflow stay on qa/travel-217-well. [Eight runs and logs](https://github.com/zampolit73/Misdeal/actions/runs/49769976056/artifacts/16983944631), 14-day retention, ZIP SHA-256 `2321999f46559ef0818fddbad09c57e65175f6552ea248dbe24496649af92225`.
- Godot 4.7.2, Linux GL Compatibility, Xvfb and MovieWriter at 24 fps. Seed 17127, opening whispering_well / moon_seal, 50 gold provided by the test driver. The driver presses the real Table, event and Continue buttons. Each run verified resolution and save status, party and reward changes, one card resolved and return to a settled Table.
- Clearance is the minimum logical distance from visible actor bounds to the caption rectangle while its opacity exceeds the visibility threshold. Negative values indicate intrusion into that area. All new shots showed the caption once. Resolution 1280×720, except leave at 960×540.

| Action | Setup and result | Old clearance | New clearance |
| --- | --- | ---: | ---: |
| pay_relic | Mage, −25 gold, one relic | −12.8 | 31.8 |
| pay_upgrade | Ranger, Mage, Knight and Jack, exhausted relic pool, −25 gold, one upgrade | −97.0 | 17.2 |
| rescue_gold | Knight, −25 gold, Mage joins | −7.1 | 41.1 |
| gift_upgrade | Mage, −15 party HP bonus, one upgrade | — | 43.1 |
| leave | Mage, no purchase or upgrade | — | 43.1 |

The upgrade fixture preloads all 25 artifacts to exercise the fallback. It is not a natural first deal. Refund is a defensive event branch normally blocked by the disabled payment button. Check it in the road preview. Refund, rescue_blood and leave_lost were covered by automated scene and transition tests only in this pass.

Road smoke passed 13,288 checks across 109 contexts. Live transition smoke passed 2,245 checks across 112 contexts including pause, one-shot audio, skip and the legacy direct preview. The local supplemental 30 Hz staging scan sampled 44 lineup and action combinations, including alternate party orders. This is automated evidence. Windows input, hardware audio and frame time remain unverified.
