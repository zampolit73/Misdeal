# Travel 2.28 · Save & Exit during Death Wager

On bc89570 the previous wager survived an idle timer, then Save & Exit copied the identical bonus screen over it. The regression test failed on the backup byte comparison. Explicit saves still write the primary. A repeat of the same Act I snapshot, ignoring only saved_at, now retains a readable backup. Missing or invalid backups are rebuilt. Changed phases and states rotate normally. Campaign schema 4 retains its own behavior.

## Four fresh processes per build

Godot 4.7.2 Linux headless, disposable profiles. Start from a controlled Knight victory with death_wager active. Use real reward buttons from the major upgrade onward. The combat result was supplied. The headless driver emitted the render completion signal during scene changes.

1. Take the major upgrade, choose Double the Wager, wait for autosave, then press Pause / Save & Exit. The primary held knight_cleaver and knight_executioner in order. Before the fix both files held bonus_upgrade. After the fix the backup held death_wager.
2. Press Main Continue, wait for the same choices and repeat Save & Exit. The revised backup still held death_wager.
3. Continue and press the first bonus twice. Inspect the write before leaving the reward scene. The primary targeted Table with one resolved card. The backup held bonus_upgrade.
4. Continue to Table. Both builds had knight_iron_oath and exactly one knight_cleaver, no extra gold and no pending bonus. Dealing the next hand is a state change and may rotate the backup again. No duplicate award was observed on either build.

## Permanent coverage

test_run_save.gd covers pending choices, the prior phase, single award and missing or corrupt backup repair. test_q02_outcome_save_guard.gd blocks the temporary write on a resumed choice. A double press and another failed retry leave the pending slot intact with no navigation. A successful retry persists one upgrade, one resolved wager and a single return to Table.

Act II production save smoke passed 373/373 checks with controlled battle results. The headless compiler reported custom sampler errors in the burning hay backdrop. This is not a visual pass. The separate menu probes also reported resources still in use at process exit. Windows was not tested.

Focused GUT run passed 68/68 tests in 11 scripts with 3,366 assertions and six warnings.
