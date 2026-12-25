# Release QA & CI gate

## Перед выдачей кандидата
1. Freeze build_id/commit, game version, dependencies & game data hash.
2. Automated tests: unit/integration smoke; record exact command, exit code, logs. Mark skipped explicitly.
3. Install/launch on each supported OS/hardware class; verify controller/input, resolution, fullscreen/windowed, locale, frame rates.
4. Complete critical loop: fresh profile → tutorial → combat → save/resume → victory/defeat → retry. Recheck updates from previous release.
5. Stress/recovery: corrupted save, disk full behavior (only in safe test environment), intermittent network if game uses network, crash recovery, interrupted exit.
6. Import/asset checks: missing texture/audio, invalid animation clip, material/shader compile, UI overflow; settings minimum quality.
7. Crash and perf counters + open issue review (S0/S1 NO GO by default).
8. Legal/content: permission to distribute third-party files, licenses/attribution, no secrets/PII included in package. Не обещай legal audit без оснований.
9. Release artifact: manifest, checksums, tested environment, known issues, rollback/recovery plan.

## Exit statuses
- `GO`: mandatory gates executed and passed, no open blockers, accepted low-risk items recorded.
- `CONDITIONAL GO`: minor/major gaps or incomplete coverage with explicit approver and mitigation, не скрывать обязательные NOT RUN.
- `NO GO`: S0/S1 defects, corrupted saves, failed critical smoke, severe unaccepted unknown; owner may make final informed decision.

Never claim deployment or store review complete if no evidence; packaging ≠ submission ≠ approval ≠ release.
