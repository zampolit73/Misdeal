# Travel 2.35 · First Southern Road payment

Paid choices show the remaining balance using the final option price from the route. Insufficient funds show the exact shortfall. Illustrated cards share their cost with the reader. The plain layout uses the same calculation and a restriction tooltip. No pricing, draw or save schema changes.

## Verification

Godot 4.7.2 Linux headless, based on 64abe8f. The production campaign smoke now checks the first repair choice on seed 713 at 88 gold, one coin short and exact funds. It also attempts a blocked purchase and checks the final debit after a write failure. Three new expectations failed before the change. All 378 checks passed after it. Market, road favor and run save unit suites passed 19/19 with six float/int comparison warnings.

A separate four-process run used the disposable Act I victory profile from Travel 2.34 and Main Menu Continue each time. To block a write, create a directory at the temporary slot path. Remove it before retrying.

1. Restore Silent Millstone and Seed Sack at 45 gold. Press Enter with writing blocked, verify the same pair and slot, retry and exit at the mill.
2. Restore the repair choice. Its price and projected balance fit one line (220 × 20 label, 19 px line). Block payment and exit with 45 gold and the same active card.
3. Resume the same choice. Fail once, unblock and submit twice in the same frame. The resulting slot contains 37 gold and one history entry.
4. Continue to Night Collectors and Broken Signpost with the same run ID, 37 gold and Blind Quiver.

Some abrupt driver exits reported resources still in use. No Windows or rendered screenshot check in this pass.
