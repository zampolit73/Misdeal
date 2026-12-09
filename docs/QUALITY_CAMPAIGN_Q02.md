# Q02b — Act I Table pre-choice save guard

2026-12-10. Stacked on Q01c `340f48c6386262ba09dc2490dd887d6a955f1ce3`; branch `qa/quality-q02-campaign-reliability`. [Q02 static preflight](https://docs.google.com/document/d/1dGrWgGdWxypF3qto8jnmsf871UnrI2LEqmRQmYcg6t0/edit). Q01 #164 still running full smoke at implementation. Do not merge Q02 before Q01 is accepted.

## Change and boundary
Table._choose_card previously ignored write_slot. A fresh choice now requires successful existing pre-choice checkpoint before RunState.choose_card, animation, selection lock or ledger feedback clearing. On failure, keep offer and input unchanged and display retry guidance using the existing wizard line; hover/exit preserves it and tooltip carries service diagnostic. No new screen or artwork. Successful retry clears the message and follows the original choice path. Act I QA path="" retains its intentional no-write behavior. Already-active card continuation remains unchanged: TABLE schema explicitly rejects active unfinished cards, and gating that old path would strand a valid retry. No schema/service change.

## Verification
New GUT test uses real Table, an isolated unique user:// slot and in-memory memory/archive profiles; forces actual temp write failure via directory at .tmp. Checks all persisted fields, RNG, bytes, input, error visibility across hover/exit, repeated failed click and successful retry with one mark reward/rejection. The successful branch checks immediate real selection before animation (does not navigate; full smoke covers navigation). Local Godot NOT RUN. No personal file access. Verify focused test, full GUT and actual Table/Reward flow in CI. Do not claim fault injection reproduced until executed.

## Next
Finish Q01 CI, integrate this candidate on accepted main, then bounded Q02c event/reward/battle result retry (do not replay side effects) and Q02d scene-load recovery. Act II already has rollback fault tests; retain them. Separate memory/archive atomicity not established. No production balance, authored art, deck contents or ordinary RNG policy changes. No commercial clearance.
