# Travel 2.49 · Road defeat and new-game recovery

## Reproduction and fix

A temporary failure creating memory_glass.json.tmp made every subsequent Reset attempt return the first error, even after the directory became writable again. The profile now allows a fresh attempt on a writable profile path. A rejected or newer profile has no path and remains protected. Backup-copy failure now reports a reason. A new attempt clears stale service errors. No save format or game rules changed.

## Verification

Godot 4.7.2 Linux headless. Isolated copies only. Start with the previous division record, the campaign handoff fixture (solo Knight, index 0, 1 HP, last deal already used), eight memory fragments and route seed 34. Take the wheel and fight Two Uniforms. The real fight ended in defeat. Restart Godot and enter the Chronicle through Main. Continue was disabled. The reached card was II with one completed card and five relics. The other row still showed grain division.

- Next Run retained 8/24 and the old run ledger.
- Reset started at 0/24 with an empty ledger. The archived glass matched the previous contents.
- Block the temporary glass file with a directory, choose Reset, check the restored run and glass, remove the obstruction and repeat in the same process. Before the fix both attempts stayed at Main. After the fix the second attempt entered Intro. Each attempt creates a separate glass backup, both verified identical.

All successful branches had a fresh run ID, no prior cards, relics, event outcomes or plan drafts, no active slot, a byte-identical .previous and an unchanged archive with two records. No Windows visual check or ordinary party balance claim.

Campaign save smoke passed 401/401. Focused GUT suites test_run_save, test_a1v2_memory, test_wizard_archive and test_memory_viewer_chronicle passed 34/34 (785 assertions). Regression cases cover retry after rollback and repeated refusal to overwrite a future schema.

Next follow a road loss with the last deal still available. Check refusal, payment and restart at the rematch, including interrupted writes and a single final archive record per run.
