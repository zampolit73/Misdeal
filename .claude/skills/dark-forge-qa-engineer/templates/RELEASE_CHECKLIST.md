# DARK FORGE — Release Gate Checklist

Use `PASS / FAIL / NOT RUN / BLOCKED`; every PASS needs evidence. For features not in product scope, mark `N/A` with reason.

- [ ] Exact build ID and commit frozen, checksum recorded.
- [ ] Clean install + main menu + new run + controls smoke on supported OS.
- [ ] Victory/defeat/restart flow completed.
- [ ] Save/load, corrupted save behavior, migration tested.
- [ ] No S0/S1 open; every S2 risk has disposition.
- [ ] Card/combat/procgen regression seeds recorded.
- [ ] UI readable at specified viewport/input modes; localization check.
- [ ] Animator asset manifest matches imported files and in-game clips.
- [ ] Perf metrics from built game on target hardware recorded, not guessed.
- [ ] Asset licenses/attributions and secrets in archive reviewed.
- [ ] Build run logs, crashes, bugs and QA report linked.
- [ ] Release decision `GO / CONDITIONAL GO / NO GO` reviewed by owner.

A checked item is not automatically PASS; fill evidence and status in QA_REPORT.md.
