# Travel 2.21 · From the Whispering Well back to the Table

## Reproduction

On 1f3f8a5 the Well remembered that the event had been resolved, but the choice itself only reached the film. A later Act II summary could attribute the Mage's fate to this visit even if the hero had simply walked away from an empty well. Both forms of rescue also collapsed to the same generic answer.

The result commits the choice in the existing `event_outcomes` dictionary before the first save attempt. The decision survives disabled Travel, a write retry, a skipped shot and Continue. No animation clock, camera, input state, price or new save field is serialized. The previous gateway fallback remains available for older checkpoints without a Well entry. Their missing payment history cannot be reconstructed.

The Wizard uses the existing one-shot memory when the party returns. His line about paying for the Mage only plays for `rescue_gold`. The remark about the final grip requires `leave_lost`. The rescue scar and higher-priority interventions keep their previous lines. A normal `leave` adds no companion memory.

## Verification

[Godot 4.7.2 comparison](https://github.com/zampolit73/Misdeal/actions/runs/49832604266) on [295bd74](https://github.com/zampolit73/Misdeal/commit/295bd74b57a94bc2dde0679d70633bdce38fb338). Linux, Xvfb, GL Compatibility, 24 fps. The automation and capture driver stay on the QA branch. [32 stills and logs](https://github.com/zampolit73/Misdeal/actions/runs/49832604266/artifacts/17016887121), limited retention, ZIP SHA-256 `eb2fcccac64b8d90644a28571c92977e719e3405f5073f054823597dc14b065f`. CRC verified. Windows and human input were not tested.

Seed 17127, initial offer Well / Moon Seal, fixture gold 50. Each choice ran through five routes. Double choice and Continue signals must not duplicate the resolution. The menu reader runs in a new process for each cold resume.

| Route | Check |
| --- | --- |
| Full watch | One finish and one usable Table, no residual overlay |
| Double Esc at 3.41 s | Identical hand to full watch, no pause menu, 960×540 |
| Double skip button at 3.41 s | One return and the same hand as full watch |
| Continue from result | Restore the committed outcome before the next deal and show the pending line once, 960×540 |
| Continue after autosave at Table | Restore the two displayed cards and do not replay the consumed line |

All 20 passed. A result checkpoint precedes the next draw and contains no offers. Continuing at that point can generate different cards. A settled Table checkpoint includes the actual hand. The automation verified these two contracts separately.

| Choice | Party after resolution | Gold | Scar |
| --- | --- | ---: | --- |
| Knight refuses | Knight, Mage lost | 50 | No |
| Knight pays | Knight and Mage | 25 | No |
| Knight offers blood | Knight and Mage | 50 | Yes |
| Mage walks away | Mage | 50 | No |

Focused GUT passed 4 tests and 54 assertions, including a blocked temporary save and retry. The gateway smoke passed 193/193. The isolated GUT process reported four instances and two resources at shutdown. The 20 campaign processes had no such errors.

Supplemental Godot 4.8 headless checks compared the original and revised scripts using the real event, disk writer and restored checkpoint. For each of six cases, later resolutions and a victory over XIII were simulated via RunState to inspect the gateway summary. The two controlled prior-fate fixtures now give a neutral recap. The Mage protagonist remains neutral. Refusal and the two payments preserve their exact keys. This check did not simulate combat difficulty or establish the natural frequency of these histories.

Batch 03 passed 72/72 routes with 288 legacy and 576 current samples. It now checks all eight Well actions before Travel and after snapshot restore. Campaign handoff passed 715/715 across seven rosters. The separate campaign save test passed 373/373 and retained a defeat sound on shutdown in the local run.

[Native Batch 03 on a5f266b](https://github.com/zampolit73/Misdeal/actions/runs/49834970193) passed all 72 routes with 360 frames in Godot 4.7.2. That run predates the Altar follow-up.

## Black Altar follow-up

A controlled Knight offer with 50 gold exposed a second mismatch on a5f266b. After paying blood at the Altar and restoring the result, the Wizard said the Mage climbed out of the Well. The scar is shared. It cannot identify the location on its own.

The event records the existing Altar action in event_outcomes before the save. The Table uses that record when consuming a pending memory. For old scar checkpoints without an Altar entry it can still identify a just-completed Altar from the last resolved card. No new fields, prices, scar values or changes to the deck.

| Altar choice | Gold left | Mage | One-time remark |
| --- | ---: | --- | --- |
| Pay blood | 50 | Joined, protagonist loses 12 maximum HP | The ritual circle burns on the skin |
| Bribe the ritual | 15 | Joined | 35 coins without bargaining |
| Take the offering | 90 | Lost | Counting 40 coins while the Mage still breathed |

Godot 4.8 headless, Linux. The focused GUT suite passed 5 tests and 99 assertions on three runs. It covers the old scar fallback, reading the saved outcome, one-shot lines, a later empty Well, and preserving an intervening Wizard mark refusal. The isolated runner still reports four instances and two resources on shutdown.

A separate comparison triggered the actual Altar buttons, reloaded from disk, consumed the memory, then triggered a normal Well departure. All three controlled histories kept a neutral Well recap through a simulated Act I finish. All six Well controls were rechecked. These fixtures force the offers and do not establish how often they occur. Batch 03 now checks seven Altar actions as well as eight Well actions before Travel and after snapshot restore.

## Verification on a9afbf4

[Godot 4.7.2 native Batch 03](https://github.com/zampolit73/Misdeal/actions/runs/49836640531) passed 72/72 routes, 360 frames and 98 source checks. The headless Road and Rescue router suites on 4.8 passed 2,245 and 1,360 checks respectively. Eight forced Well-first histories verified the later Altar exit or upgrade buttons. At eight time samples per history the Rescue renderer showed one Mage after rescue and none after refusal. No waiting body or new recruitment appeared. The restored Well decision survived the simulated Act I finish.

[Guard Kennels pre-III evidence](https://github.com/zampolit73/Misdeal/actions/runs/49836640498) failed its historical record comparison. Comparing all 18 campaign logs against the 5.7 records found exactly four new fields, all whispering_well decisions. The verification now builds an expected current record from the archived line, requires the exact choice for those four seeds, cross-checks the original Mage fate and scar, then compares the whole replay. No archived profile, HP, combat result or raw log changed.

The original ZIP (artifact 17017578912) matched SHA-256 10315eb262a243070bf9bf7ede0fc9dee16c48871a92d4e7a08675015b5ffa00. The revised verifier passed on that unmodified evidence with 27 profiles, 176 battles, 5,660 runtime checks and 1,258 correct contacts. It rejected 16 mutated copies covering missing choice, wrong payment, changed gold and unrelated extra outcomes for all four cases.
