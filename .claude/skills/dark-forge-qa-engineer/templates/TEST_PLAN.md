# QA TEST PLAN — `PROJECT / BUILD`

- `project_id`: TBD
- `build_id` / `commit`: TBD
- `engine_version`, `platform`: TBD
- `scope / out_of_scope`: явный список
- `owner / QA`: TBD
- `risk_summary`: угрозы, вероятность, охват
- `entry_criteria`: build installed, docs agreed, test data seeded, controls known
- `exit_criteria`: обязательные smoke PASS; S0/S1=0; все NO GO риски устранены/эскалированы

| test_id | requirement | layer | scenario | expected / invariant | evidence | status | owner |
|---|---|---|---|---|---|---|---|
| QA-001 | START-01 | smoke | fresh install → start game | main menu and new run available | pending | NOT RUN | developer |
| QA-002 | RUN-01 | integration | death → restart | previous status is cleared | pending | NOT RUN | developer |

## Test data and environments
Build + OS + hardware/input, `seed`, `save slot`, start configuration, exact test command, log location. Avoid testing on production save copies without backups.

## Coverage gaps & release gate
Enumerate explicitly: NOT RUN/BLOCKED, risk acceptance by user/Producer; `GO / CONDITIONAL GO / NO GO`. Planned cases are not executed evidence.
