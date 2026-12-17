# Travel 2.36 · Southern Road battle results

On 38efcd8 a second failed result save placed the error over the encounter title. A successful victory retry skipped the payout panel. The defeat retry left a stale warning, omitted the review button from layout and could leave payment focused after a failed purchase.

The campaign now rebuilds the appropriate result on retry. Continue is a separate input. A failed deal transaction restores safe focus. Refusal locks both options until the deferred callback completes. A failed refusal unlocks both. Combat, checkpoint boundaries, prices and payouts are unchanged.

## Verification

Godot 4.7.2 Linux headless. Five new expectations failed on the parent. The expanded production save smoke passed 391/391 with controlled outcomes, including duplicate retry signals on victory and defeat, failed payment and failed refusal. Ten GUT suites passed 75/75 tests (6,889 assertions).

Separate processes used Main Menu Continue on the Travel 2.35 disposable profile, including its boosted party. Night Collectors ran through the actual autobattler at fixed 60 FPS. Block writes by creating a directory at the temporary slot path.

1. Choose Night Collectors. A blocked battle entry stays on the card. Unblock and enter preparation with three heroes and two opponents.
2. Close during preparation, then interrupt a fresh attempt one second into combat. Both resumes restore the card with 37 gold and HP 64.8, 70, 43.2. In a separate copy, simulated mouse input moved the Knight from x=185 to 247. Reload restored 185. The driver offset the canvas for the fixed headless pointer. Deployment and partial combat remain transient.
3. Block victory and retry while blocked. The encounter ends at y=281 and the message begins at y=350. The slot retains the card. Unblock and retry with Enter. The panel shows +9 gold and recovered village rations. Continue leaves the saved data unchanged.
4. Reopen with 46 gold, two history entries, the same run ID, HP 100.8, 97, 67.2 and the same Mill Channel / Borrowed Bed pair.

Some abrupt probe exits reported live resources. Windows rendering, physical mouse input and encounter balance were outside this check.
