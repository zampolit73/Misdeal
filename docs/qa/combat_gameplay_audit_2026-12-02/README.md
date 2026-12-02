# Combat Gameplay Audit 1.0 · 2026-12-02

**Baseline:** `a435e3722cefa1477249465d353ec7adeb33359e` (`main` before this docs/dev-only package), Godot 4.7.2.stable.official.ed1daf0bf. **Scope:** measured headless engine fixtures + scripted campaign, not human playtest, native render/audio review or full balance clearance. Sparse checkout included current runtime resources; source-only archives and historical QA media omitted. Import exit 0 (GUT version network warning). No balance, assets, player-facing UI, saves or campaign rules changed. No P0 softlock observed in tested cases; cleanup ObjectDB/resource-in-use warnings remain and need separate lifecycle diagnosis. **Conditional GO for private demo preparation only; do not infer that public build/release gates pass.**

## Reproduction

`res://scripts/dev/combat_gameplay_audit.gd` uses the actual Battle scene and the same Act II battle adapter as the live campaign for selected non-native encounters. Starts healthy, Knight-led, Knight→Ranger→Mage, no Jack, oath 0, default placement, formation 0, seed 29100, no additional story facts; bare Last Bell, equipped elsewhere (one real upgrade per present role: Iron Oath, Longshot, Wildfire; Dead Man's Shield on Knight). Synthetic fixture startup only; no injected damage, victory, healing between waves, or rewards. All battles run at game time scale 1, fixed FPS 60; live plan executor, actual enemy AI, phase transitions. HP in rows is actual terminal battle HP before recovery, sum divided by actual starting max HP; fallen members count zero. Wave II repeats the same policy, without moving units manually. `staged` is the built-in QA preset, not an optimized or universally recommended plan. Comparisons constrain initial inputs; not representative win probabilities.

```sh
XDG_DATA_HOME=$(mktemp -d /tmp/misdeal-combat-audit-XXXXXX) godot --headless --path . --fixed-fps 60 --script res://scripts/dev/combat_gameplay_audit.gd -- act1 29100
XDG_DATA_HOME=$(mktemp -d /tmp/misdeal-combat-audit-XXXXXX) godot --headless --path . --fixed-fps 60 --script res://scripts/dev/combat_gameplay_audit.gd -- act2 29100
XDG_DATA_HOME=$(mktemp -d /tmp/misdeal-combat-audit-XXXXXX) godot --headless --path . --fixed-fps 60 --script res://scripts/dev/combat_gameplay_audit.gd -- act1 29100 last_bell focus,classic_hunt,hunt 0
XDG_DATA_HOME=$(mktemp -d /tmp/misdeal-combat-audit-XXXXXX) godot --headless --path . --fixed-fps 60 --script res://scripts/dev/combat_gameplay_audit.gd -- act1 29147 ossuary_gate assault,hunt 1
```

All four series completed, exit 0: 24 + 36 + 9 + 6 = **75/75**. Initial 60 cases use Assault vs Hunt or Staged, 6 per encounter (one of each per party size). Nine diagnostics compare explicit common target, classic Hunt and planner Hunt for Last Bell. Six more examine alternate Ossuary formation and a different seed (not an isolated seed-only experiment). Initial pilot six is a duplicate, excluded. Logs: [I](act1.jsonl), [II](act2.jsonl), [Last Bell](last_bell_diagnostics.jsonl), [Ossuary formation 1](ossuary_alternate.jsonl). Journal data added for diagnostic passes, not retroactively fabricated for baseline.

| Case | Assault solo/duo/trio | Alternative solo/duo/trio | Notes |
|---|---|---|---|
| I Last Bell | W/W/W | Hunt L/L/L | Assault survivors aggregate HP 81%/55%/65%; Hunt all defeated. |
| I Ossuary Gate | W/L/L | Hunt L/L/L | Inversion repeated on alternate formation/seed. |
| I Firing Square | W/W/W | Staged W/L/L | Staged duo/trio lost in wave 1, Assault reached wave II. |
| I Bone Warden | L/L/L | Staged L/L/L | Phase/enrage reached, healthy fixture not sufficient. Real Ranger campaign wins; do not globally nerf. |
| II Pine Marks | W/W/W | Hunt W/W/W | 89–95% HP. |
| II Three Stone Knocks | W/W/W | Hunt W/W/W | All reached wave II; 90–95% HP. |
| II Sealed Granary | W/W/W | Hunt W/W/W | 93–100% HP. |
| II Guard Change | W/W/W | Hunt W/W/W | 89–96% HP. |
| II False Pass | W/W/W | Staged W/W/W | 89–96% HP. |
| II Gart | W/W/W | Staged W/W/L | All reach wave II/enrage. 28–56% HP in wins. |

Totals I 8/24 wins; II 35/36; II ordinary 30/30, 89.1–100% terminal health, equipped fixture only. Both boss fixtures are not equivalent to late-campaign builds. No statistical inference from these small samples.

## Scripted production route (additional, independent from fixtures)

Same baseline, existing real scene drivers `act1_control_run.gd -- ranger 29002 baseline` then `act2_campaign_natural_smoke.gd` with identical isolated `/tmp/misdeal-control-...` XDG data path, seed II 713. No scripted combat result. Act I 4/4 wins, no Last Deal; 12 slots + XIII; 131.11 HP/55 gold on entry to II; Act II 4/4 wins, all 12 slots + XIII, same archive UID, Continue after event and battle; 126/126 checks, exit 0. [Act I summary](campaign_act1_summary.json) and [Act II result](campaign_act2_result.txt). Act II reported HP is after recovery, unlike fixture terminal HP. This reproduces known route, not an unscripted blind human playtest. Native visual/audio not run.

## Findings and next decision

1. **P0 gameplay priority – Hunt direction in I.** In Last Bell, nearest Assault 3/3 vs planner Hunt 0/3; explicit common healer target 0/3, classic Hunt 1/3. This is a counterplay failure for this fixture, not a universal verdict. Classic `_find_hunt_enemy()` has shared support focus and a near-threat safety rule for melee; planned `choose_target()` uses per-unit priority/distance with locked target and local steering, not the same safety rule. Explicit same target failure shows split focus alone cannot explain it. Next: measure pursuit/attack uptime, target switches, received damage by role, first death, and test a minimal F6-only mixed plan (Knight intercept/Assault or Defense, ranged focus on healer); then possibly a narrow melee safety change that does not override explicit target intent. Preserve original plan types/target assignment, no automatic gameplay rewrite. Measure both formations and protagonist types before selecting any live fix.
2. **P0 gameplay priority – recruitment incentive.** Ossuary Assault solo won twice (27% and 39% remaining health), duo/trio both lost twice in the two tested formations/seeds with identical Knight-led fixture policy. Current solo HP x2.2, damage x1.9, interval x0.8, enemy HP x0.82/damage x0.80; duo +20% HP/+15% damage with -8%/-10% enemy modifiers; trio authored. Solo nominal DPS x2.375. Compensation should preserve viability, not disincentivize companions. Compare real progression, protagonist HP on recruitment, effective stats, attack uptime and enemy focus. Evaluate small isolated candidate changes only after more evidence; don't remove solo compensation or globally inflate enemy stats.
3. **P0 gameplay priority – Act II pressure.** Five ordinary equipped fixtures, 30/30 wins and high remaining HP; both tested policies win in all 15 matched encounter/party-size pairs. Known live solo Ranger route also won all II fights, initially hurt but recovery restored HP after each one. Gart retains meaningful pressure (5/6, enrage in all). Investigate ordinary fights at inherited health/gear, including wounded and unupgraded profiles, then selectively tune 2–3 distinct encounters (marksmanship/crossfire, medic, banner) via data and formation/role mechanics; avoid across-the-board HP tax. Keep Gart unchanged initially. Do not treat I Warden 0/6 Knight fixture as impossibility: Ranger actual route won.
4. **P1 – report & first-run clarity.** Existing warnings and order journal should explain actual counterplay and cause of defeat. No additional full-screen UI redesign, no new art, no extra roles until evidence. Add concise cues only after gameplay decisions are stable.

User acceptance after targeted F6 tests, human complete campaign F5 and native visual/audio remain separate gates. Recommended next package `Combat Counterplay 1.1`: one tightly scoped Last Bell matched pilot first, then recruitment and II progression sensitivity. No production balance/gameplay change in this audit.
