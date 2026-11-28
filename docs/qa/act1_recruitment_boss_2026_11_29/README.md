# Act I — recruitment-focused campaign routes and matched XIII battles

Baseline main `05607190842698b5ad315d83f48930028ae55576`, Godot 4.7.2 Linux headless, fixed 60 fps. Actual production UI/actions/scenes/combat, **automated observation, not human play or measured win rates**. No production gameplay, save format, art or balance changes. Two clearly separate scopes follow.

## Three natural recruitment routes

Extend the existing control driver with opt-in `recruit` policy: prefer a naturally offered eligible recruitment event, prefer gold rescue when possible, otherwise original event-first/default plan policy, first enabled choices/rewards, refuse wager, accept Last Deal when offered. No injected cards, party members, HP or victories. Previous baseline policy is retained. Separate clean profiles; see full logs.

| Protagonist / seed | Natural recruits (resolved slot) | Final size | Slot / boss result | Fights / wins |
|---|---|---:|---|---:|
| Knight / 29004 | Ranger (I, bridge), Mage (VIII, altar) | 3 | XII; XIII lost twice | 5 / 3 |
| Ranger / 29001 | Knight (VIII, prisoner) | 2 | XII; XIII lost twice | 5 / 3 |
| Mage / 29002 | Ranger (III, ash rest), Knight (XI, last camp) | 3 | XII; XIII lost twice | 5 / 3 |

All three reached actual defeat RunEnd following a genuine Last Deal. 15 fights, 9 wins, 6 boss attempts; no observed script errors or progression lock. In particular, Knight started at full 330 HP; the first bridge rescue left Knight 172 and Ranger 108 (280 total, **50 fewer HP** despite adding a hero). The 8 HP scar and party compensation changes explain the arithmetic: 150×2.2 → 150×1.2−8, plus 90×1.2. Party size also increases enemy HP/damage multipliers. This is a demonstrated cost of recruitment, not by itself proof of unfairness. Three campaigns differ in route, gear, scar and health; their outcomes cannot isolate the cause.

Evidence: [Knight](knight-29004.log), [Ranger](ranger-29001.log), [Mage](mage-29002.log). Against the previous three solo routes, six automated campaigns in total: five reached XIII, one won; do not extrapolate win probabilities.

## Matched XIII fixture only

`scripts/dev/act1_boss_comparison.gd` creates a synthetic clean XII checkpoint, uses actual recruit/upgrade/artifact APIs, fills current HP to the appropriate maximum for the fixture, chooses the real XIII offer, plays the normal Warden intro and presses the production Start button. Never injects damage, deaths, phase changes, result or reward. No scars, debt, mark, Jack, wager, persistent draft, oath or special style; identical seed 29100, default reckoning, authored boss and formation, default deployment. Party order is protagonist first then Knight/Ranger/Mage as needed (duo pair is Knight+Ranger or Mage+Knight). This is **not** a full playthrough, and fixtures are not guaranteed campaign builds.

Two profiles:
- Bare: no upgrades/artifacts.
- Equipped: one real upgrade per present hero (Knight Iron Oath, Ranger Longshot, Mage Wildfire), one protagonist-specific artifact (Dead Man's Shield / Blind Quiver / Cracked Focus). Same protagonist build within each size comparison; extra members add their corresponding upgrade.

18 battles with the default one-step Assault plan, 9 more with the production `staged` preset applied to the editable plan data on equipped fixtures (same positions; the Start button and all combat are real). The second plan changes only tactics, not stats.

| Profile / plan | Party size | Wins | Reached phase II | Mean boss HP left (% of actual initial boss HP) |
|---|---:|---:|---:|---:|
| Bare / Assault | 1 | 0/3 | 3/3 | 36.4% |
| Bare / Assault | 2 | 0/3 | 0/3 | 62.9% |
| Bare / Assault | 3 | 0/3 | 0/3 | 56.7% |
| Equipped / Assault | 1 | 1/3 | 3/3 | 14.0% |
| Equipped / Assault | 2 | 0/3 | 2/3 | 31.7% |
| Equipped / Assault | 3 | 0/3 | 3/3 | 20.9% |
| Equipped / Staged | 1 | 0/3 | 3/3 | 13.7% |
| Equipped / Staged | 2 | 0/3 | 3/3 | 33.5% |
| Equipped / Staged | 3 | 0/3 | 3/3 | 32.8% |

27/27 completed, no runtime script errors. The only win is equipped solo Ranger with Assault (23.3 combat seconds). Equipped solo Knight with Staged killed the boss but still lost to surviving hostiles; boss HP zero alone is not victory. Staged did allow the previously failing equipped Mage+Knight case to enter phase II, but did not reliably improve results. This supports **P1 recruitment/difficulty inversion** in these matched default-profile cases; cannot certify balance from one seed, two simplified builds, one different plan and unchanged default placement. Actual individual results, health, units, phase and selected input are in [Assault log](boss_assault.log) and [Staged log](boss_staged.log). Initial Assault run predates the extra plan/order log fields; it uses the same default plan.

### Triage and next experiment

- P0: no replicated route/progression blocker; not a release guarantee.
- P1: recruited parties are disadvantaged in this comparison even when full at XIII. Current solo damage ×1.9 and interval ×0.8 combine into **×2.375 raw DPS** before other effects; solo HP ×2.2 and enemy HP/damage ×0.82/0.80 versus trio ×1.0. AoE Warden radius 92, splash ×0.6 and phase reinforcements can affect multiple heroes, unlike solo. These are candidate contributors, not isolated causal estimates.
- Next, isolate inputs one at a time in QA: hold the equipped fixture, add separate placement/targeting comparisons (spread back line, rehearse the phase-II targets), then test a small alternative duo/trio compensation **only in a fixture** against XIII and representative tier-II ordinary fight. Preserve viable solo design and don't change live stats or encounter rules before a design decision. Human F5, larger independent campaign sampling (at least 12 additional), save/reload and perception of pacing/readability are still open.
- Exit-only ObjectDB/resource warnings remain in headless runs; no witnessed in-run leak or crash. Native Windows motion/audio not assessed.

## Reproduction

From current main with imports, Godot 4.7.2, separate isolated user-data directories:

```bash
for spec in 'knight 29004' 'ranger 29001' 'mage 29002'; do
  set -- $spec
  XDG_DATA_HOME="$(mktemp -d /tmp/misdeal-control-XXXXXX)" \
    godot --headless --fixed-fps 60 --path . --script scripts/dev/act1_control_run.gd -- "$1" "$2" recruit
done
for plan in assault staged; do
  XDG_DATA_HOME="$(mktemp -d /tmp/misdeal-control-boss-XXXXXX)" \
    godot --headless --fixed-fps 60 --path . --script scripts/dev/act1_boss_comparison.gd -- "$plan"
done
```

For manual test, normal F5, pursue natural companions and note actual current/max HP at recruitment, pre-boss healthy build, default vs separately prepared tactical plans and second-phase behavior. Don't treat fixture inputs as obtainable campaign rewards.
