# Act I · Normal difficulty recheck · 2026-12-20

**Recommendation:** keep overall difficulty. Investigate the Mage and three-hero Warden matchups, then make changing an unsuccessful plan easier to discover on Last Deal. No tuning in this pass.

Game revision 438bf44, Godot 4.7.2 Linux headless, 60 fixed FPS, fresh profiles, 2D table fallback. [Main run](https://github.com/zampolit73/Misdeal/actions/runs/50669772113) and [rematch follow-up](https://github.com/zampolit73/Misdeal/actions/runs/50670782108). QA-only scripts on qa/act1-check-285. Intervening changes through 0d067ec were limited to the 3D dealer and its tools. No Windows or human playtest. Existing resource and ObjectDB teardown warnings occurred after runs. No script errors recorded.

## Campaign

36 primary trials, four seeds 29002–29005, three protagonists, three card policies. Baseline prefers events, recruit prioritizes eligible companions, risk prefers combat when available. All decline the wizard wager, use default combat plans, accept Last Deal if offered and take automated event and reward choices. No forced battle results. These are correlated test scenarios (31 distinct card sequences), not an estimate of human completion probability.

| Group | Reached XIII | Completed | Used Last Deal |
|---|---:|---:|---:|
| Knight | 9/12 | 6/12 | 6 |
| Ranger | 12/12 | 9/12 | 3 |
| Mage | 10/12 | 4/12 | 8 |
| Baseline | 11/12 | 6/12 | 6 |
| Recruit | 12/12 | 7/12 | 5 |
| Risk | 8/12 | 6/12 | 6 |

216 battle attempts. Ordinary encounters won on first try 162/168, median living HP 65.3% of team maximum before healing (excluding Jack). Five runs ended before XIII, two at Firing Square. Warden won by heroes 19/31 on first attempt. Median surviving HP in wins 25.8%, at least one hero down in 12/19 wins. The boss ended 12 of 17 failed runs. Solo 5/8, duo 10/11, trio 4/12. The two-scar profile occurred in eight trios with two wins. Party composition, gear, route and scars vary together. Do not infer a causal penalty from party size alone.

## Plans and retries

All 19 clears were clean. Of 17 paid retries with unchanged plans only Gallows Volley succeeded, followed by a later loss. Warden retries 0/12. Standard Last Deal pays an artifact or maximum HP without giving a free heal.

Of 12 additional recruit runs using staged at XIII, 10 matched both route and initial boss snapshot. Default won 6/10 and staged 5/10, with two wins lost and one loss recovered. No universal preset advantage.

34 extra runs attempted to change only the paid rematch. Match requires identical pre-loss and post-payment battle-start snapshots and one logged plan change. Nine unmatched attempts excluded. Hunt won 0/13 versus 1/13 unchanged. Staged won 3/12 versus 1/12 unchanged. On the eight matched Warden retries staged won three versus zero unchanged. Test a player-facing reminder to change plan before changing enemy stats.

[Campaign rows](runs.csv) · [All primary and initial staged battle rows](battles.csv) · [Primary boss arrivals](boss.csv) · [Rematch pairs](rematches.csv). The primary selection in the first two files is plan=assault. Only matched=1 rows in the last file are comparisons.
