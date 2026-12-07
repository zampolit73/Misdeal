# Combat Diversity 5.6 — natural Act I III/IV Kennels campaign comparison

2026-12-07 · Godot 4.7.2 · base `0c6d46202f2e2c8d10f5e1146e6c87be6ee5daee` plus this change. Diagnostic, not player balance approval.

## Contract

Run actual Main → Intro → Class → Table → Battle → Reward → Travel → Table → Run End. Eighteen predeclared matched pairs (nine at III, nine at IV; all three protagonists, baseline/recruit and assault/staged boss policies), each in a fresh isolated process/data directory. At the selected position both branches choose the first naturally offered ordinary tier-0 combat, explicitly excluding already promoted Cursed Armory. Control uses that real battle, Kennels substitutes only the exact living B arena, two original hounds, handler and sequential fixed-path lunge. Keep the registered offered card, chosen encounter path, formation key, reward mode and save schema. One-layout control requires Kennels layout 0, avoiding an extra formation RNG draw. No injected offer, HP, result or reward. Real prior decisions, rewards, battle results, offers, selected card, mounted human/pet stats and carried save match across each pair before the fight. This is a silently substituted *diagnostic* battle (not the player-facing F6 route); control title/art and associated castle narrative facts remain in the campaign. Do not treat it as a new independent card.

The separate SceneTransition seam is opt-in, debug/headless-only, restricted to isolated `/tmp/misdeal-control-*` paths, and callback requires exact card/path/slot. F5 has no resolver; manual `diversity55` retains both formations and own QA saves. No deck, art, stat, reward/save schema or gameplay mechanic changes.

## Actual evidence

[Predeclared cases](qa/combat_diversity_56/cases.txt) · [verified compact pair ledger and aggregate](qa/combat_diversity_56/results.json) · [driver](../scripts/dev/kennels_campaign_trial_run.gd) · [verifier](../scripts/ci/verify_kennels_campaign_trial.py) · [CI replay](../.github/workflows/kennels-campaign-trial.yml).

Local headless 36/36 terminal routes, 18/18 eligible exact pairs, all target wins in both branches. Ten solo and eight duo starts, three naturally wounded profiles, no trio. Both layouts at III (8/1) and IV (7/2); alternate layout still sparse. Five ordinary references: Bone Patrol, Bone Swarm, Graveyard Ambush, Bone Shepherd, Grave Crossfire. 36 actual validated victory reward checkpoints → Main Continue → real reward → card resolves once; 26 downstream paid Last Deals (12 control/14 Kennels), same-card retry and exact one-payment validation. No target death/retry in natural cohort (manual 5.5 already covers stress fixture). No changes to the 46-card ordinary pool and sealed XIII.

Relative loss is actual human HP spent before healing, divided by carried human HP at start (Jack excluded). Net after reward can be negative from real healing/upgrades. Equal-weight means across pairs:

| Position | Pairs | Mean in-battle HP loss control / Kennels | Net after reward control / Kennels | XIII reached control / Kennels | XIII won control / Kennels |
|---|---:|---:|---:|---:|---:|
| III | 9 | 28.459% / 13.680% | 16.352% / 8.107% | 8 / 7 | 4 / 2 |
| IV | 9 | 30.210% / 9.813% | 9.954% / −0.022% | 6 / 6 | 4 / 2 |
| All | 18 | 29.334% / 11.747% | 13.153% / 4.043% | 14 / 13 | 8 / 4 |

Kennels easier in 16/18 pairs; the two harder pairs were against Bone Shepherd. No human downs vs two in control. Mean actual fight time 7.983s → 5.883s. Kennels warnings in 18/18, 26 warnings, 19 launches, 15 contacts/hits (14 fights with contacts), 134.25 actual lunge damage; **zero intercepts under default route policy** (not proof that deliberate interception is impossible). III loss range 8.174–17.182%, IV 0–20.185%. All subsequent selected-card sequences diverged (0/18 identical); later drawn routes and actual rewards are not held fixed. The XIII win result is an observed end-to-end policy outcome, not a causal boss difficulty estimate. Downstream selected combat counts tier 1/2 identical (18/18 each), but identities differ; event counts tier 0/1/2 9/54/46 vs 9/54/47. Existing ordinary pool by tier: 0 = 6 combats, 9 events; 1 = 11 combats, 9 events; 2 = 5 combats, 6 events. No reason to edit that composition before final slot decision.

## Regression / separate known gaps

- Terminal action in `run_end.gd` previously checked Armory only. Use the existing persistent-campaign guard for both owned profiles: terminal button now reads В QA HUB and returns there (no Act II or New Run action). Actual Kennels IV low-HP separate stress processes: 28 + 19 + 26 = 73/73, including restored defeat, paid retry, terminal action and release of owned QA profile, sentinels unchanged. Local 501 live QA Hub routes. Existing selected living B 692/692 headless, 16 fights/8 exact static/live pairs, 48/48 contacts, zero caption-body/owner errors, no native frames. Local import succeeds, no parse errors. Independent verifier rejected an intentionally altered mounted HP row; no fabricated result in ledger.
- Local teardown: ObjectDB warnings in 36/36 natural route logs, resources-at-exit in 12/36. No other engine errors or functional failures. Not a shutdown fix or clean release claim.
- Exact 5.5 native [47849205863](https://github.com/zampolit73/Misdeal/actions/runs/47849205863) still queued when inspected; native review not claimed. New 5.6 replay pending. Human normal-speed visual/counterplay review and commercial rights gate remain separate.

## Provisional recommendation and next step

Prefer earliest III rather than IV for a lighter early tactical fight: III loses 13.68% vs IV 9.81%, with ~8% vs ~0% net carry loss. Still materially weaker than the ordinary references; do not make a blind stat increase or choose a mandatory fixed slot. 5.7: expand genuinely wounded/recruited and underrepresented alternate-layout III cases, deliberately contrast default plan against warning-aware line interception/avoidance and handler Hunt (same real builds), measure actual threat and successful counterplay. If tension remains insufficient, propose a scoped QA pressure adjustment against the selected B baseline, not a redesign or silent production stat change. Consider a locked downstream comparison before drawing a conclusion about XIII effects; registered independent role/encounter/card and normal deck gate remain later. Keep F5 unchanged until this evidence and owner review.
