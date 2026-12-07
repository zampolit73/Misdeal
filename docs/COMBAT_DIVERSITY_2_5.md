# Combat Diversity 2.5 — Chain Ferry guard follow-up

2026-12-07. Isolated unverified QA candidate. Base `76a30238c5287b948961fdced5abb65dee58f740`.

## Design

Original 1.10 recorded ten completed pulls, six interceptions and zero guard hits on the caught body during pull or immediate recovery. B all wins, lower aggregate HP loss than A. The new experiment C keeps A/B routes and the actual hook controller, fixed ray, warning, first living body, obstruction, clamp, recovery, death cleanup, native stats and temporary Water Gate plate. No campaign or approved art change.

Only when a pull actually completes, choose one living, active enemy guard other than carrier with estimated strike time at most 2.5s: straight-line distance to native min/max range, current move speed, remaining cooldown and hit stop. Choose fastest estimate (not a guarantee; obstacles and moving actors remain native). Set its target to the landed victim, including a genuinely intercepted Jack. No new attempt after a miss, blocked or interrupted pull. No movement or HP modifications, no new attack call, no cooldown reset. At most one native attack attempt on that victim; positive HP loss is recorded through the normal diagnostic damage signal. End on that attempt, timeout, guard/target/carrier death, battle result or exit. A separate pre-impact record preserves lethal native hit telemetry across synchronous cleanup. Clear the override if still owned. The carrier retains its original recovery; new warning cannot begin until the guard's active attempt releases. Mark the actual target/guard while active. This may alter later cadence; compare full outcomes, not a single-variable claim.

## Verification plan

F6 Act II / БОЙ search `diversity26`. A ordinary, B original hook, C follow-up. New matrix reuses real prior 40 A/B pair cases with C (120 planned natural fights), same 8 party profiles, two formations, lane/safe and Hunt plans, fixed 60 fps seed 713. Original A/B boundary fixtures remain. Additional C fixture requires completed landing, actual live-to-live redirect, no direct HP loss or guard movement, ordinary legal-range strike and release. Natural rows verify each follow-up has a completed matching cast, at most one hit, no leftover override. Log each row and `DIVERSITY26_SUMMARY` (wins, HP loss, completed pulls, coordinated attempts, native hits, actual redirected hits, actual loss). Technical pass alone is not natural pressure proof. No local runtime in this session; CI configured, not confirmed. No measured new counts. Add authentic inherited Act II cohorts and native visual review before promotion.

Orchard 2.4 exact CI import and prior audits passed; new step in progress last observed. Review both revisions before more implementation. Preserve selected art B for Battery/Orchard, unresolved Kennels art, F5, 12+XIII, saves/rewards, 14.4 rights lane.

## Verified CI

**Verified Ferry 2.5:** exact main 3a7cfcb [CI 47764879737](https://github.com/zampolit73/Misdeal/actions/runs/47764879737), 2227/2227, 120 natural fights/40 triples, 467 live F6 routes. A/B/C 40 wins each; human loss 1005.4/899.4/879.4; B/C 10 completed pulls each. C 10 attempts, 4 ordinary hits/34 HP, zero hits after confirmed live-to-live redirect. Partial behavior, pressure hypothesis not established; diagnostic only. [Actual cases](qa/combat_diversity_26/cases.json). Court green; broad smoke cancelled by later revision.
