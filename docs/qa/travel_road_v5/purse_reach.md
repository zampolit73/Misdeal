# Travel 2.16 · The dead man's purse

In the old greedy insert the coins disappeared without a hand in shot. The other two pickups started with a loaded glove. All three now show the approach and contact. The dead hand and its purse remain the focus.

The existing grip paintings supply the empty fingers through a polygon mask in texture coordinates. At HANDOFF the background changes and the loaded drawing replaces the empty one at the same transform. The shadow follows the hand as it approaches and fades during lift. The safe reach stops at the rim, the greedy reach goes deeper and recoils, and the bag gets a slower lift. The refusal keeps the untouched painting without a glove. No reward, timing, text, audio, import or route changes.

## Replay and evidence

- Base 078016b2bcf31440413cd42b4a0ce1d3cb6717da. The [QA branch revision](https://github.com/zampolit73/Misdeal/commit/d5e288b79789e5b7a6e06c1a7d434de3fe7cdc38) includes a capture driver and workflow for this comparison only. The three baseline captures restore the parent road and transition scripts.
- [Godot 4.7.2 run 49758094781](https://github.com/zampolit73/Misdeal/actions/runs/49758094781) and [recordings, logs and audio](https://github.com/zampolit73/Misdeal/actions/runs/49758094781/artifacts/16980615395) (14-day retention). Archive SHA-256 `6c701dd579d1a279bb03303d3cbbe4c736ce733f044cd1c1da864a2ab2575be8`.
- Knight alone, seed 17143, opening pair lost_purse / moon_seal. Select lost_purse and use the event buttons. Compare old-safe, old-greedy and old-all_in against the matching new shots at 1280×720. The refusal is an additional 960×540 control. Check the 2.48–4.15 s detail shot, especially the fingers immediately before and after contact.
- The driver checks the saved choice, card count, state changes and return to a settled table. All seven runs passed. Each new recording has one caption reveal. Health bonus deltas below are internal values, distinct from the Knight's displayed HP.

| Choice | Gold delta | party_hp_bonus delta | Knight HP after (from 330) |
| --- | ---: | ---: | ---: |
| safe | +15 | 0 | 330 |
| greedy | +35 | −10 | 308 |
| all_in | +55 | −25 | 275 |
| untouched | 0 | 0 | 330 |

## Regression coverage

Road smoke passed 13,019 checks across 109 contexts, including exclusive hand visibility, no early loot, aligned contact transforms, reverse seeking and cleanup. Live transitions passed 2,245 checks across 112 contexts. No script, shader or cleanup errors were reported in the campaign captures. Linux Xvfb, GL Compatibility, fixed 24 fps with MovieWriter. The display driver warned that VSync could not be changed. The captures do not measure interactive performance or physical Windows input.
