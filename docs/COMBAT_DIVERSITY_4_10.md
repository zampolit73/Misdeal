# Combat Diversity 4.10 — natural pressure and player readability

2026-12-07 · Godot 4.7.2 · base `00d68930914fac0b01c02f7c67862c948a0d303a`.

## Actual campaign experiment

The 4.8 driver is reused, with one explicit policy change: before target III/IV select the first naturally visible tier-0 ordinary combat if offered, otherwise follow the existing baseline/recruit policy; on the target select the first eligible naturally offered fight. No mutations to HP, equipment, offers, training, rewards, combat result or formation draw. Both arms traverse the actual game and stop after the target reward, real Main Continue and next-table checkpoint. Production and F6 routes are unchanged.

Fixed [18 pairs](qa/combat_diversity_410/cases.txt): nine hero/seed/policy combinations crossed with III and IV; all three protagonists and both formations. [Verifier](../scripts/ci/verify_armory_pressure.py), [local evidence](qa/combat_diversity_410/results.json), [new CI](../.github/workflows/armory-pressure.yml). 36 actual local runs exited 0, all won target, all 36 reward/Continue/table checkpoints valid; none of the initial runs downed a human at the target. All initial logs retained in compact results (SHA-256, real build/carry, actual prefix/offer/formation, sweep and reward). No relic at entry in this cohort; no natural target defeat, no target relic-payment claim. These are not player playtests or proof of balance.

17 of 18 pairs strictly match target offers, card, carried build and formation. One IV Ranger seed 29005 had identical preceding cards and carried HP but diverging target offers: control lost_purse/bone_swarm layout 0 vs forge borrowed_boots/bone_shepherd layout 1. Both won; **excluded from matched aggregates, retained in results**. Separate sequential replay of the same two inputs matched bone_swarm layout 0; reported separately, not substituted. Existing global RNG is shared by RunState shuffles and unit idle/cooldown code (potential timing-sensitive coupling, cause not proven); record as reproducibility debt rather than silently changing all production random streams.

Mean human HP removed as % of actual carried starting HP, before reward; Jack excluded. Wounded = below 99% total effective max HP.

| Position | Strict pairs | Wounded pairs | Min entry HP | Overall loss control / forge | Wounded loss control / forge |
|---|---:|---:|---:|---:|---:|
| III | 9 | 2 | 67.50% | 23.18% / 21.84% | 37.94% / 35.73% |
| IV | 8 | 3 | 64.45% | 27.51% / 19.53% | 39.66% / 32.42% |

17 resolved sweeps across matched forge fights, no target defeats. All 18 forge fights won, including the unmatched one. In 4.8, ordinary policy also found forge cheaper (III 35.32→23.75%, IV 34.35→21.90%). Some seeds overlap; do not pool as independent observations. Recommend **III as provisional earliest integration slot**: ordinary-sized, mechanically distinctive encounter with less relative difficulty deficit than IV in the combat-first cohort. Keep IV QA comparison. No blind stat buff and no definitive promotion until card art/identity and owner decision. Natural low-HP (<50%) and relic-bearing loss/retry remain unmeasured; 4.9 explicit 1 HP stress verified the loss branch, not natural balance.

## Readability

Inspected exact previous 4.9 [native run 47819694532](https://github.com/zampolit73/Misdeal/actions/runs/47819694532): native job success, 162/162 checks across 8 processes; 15 decoded 1280×720 captures, archive SHA-256 matched GitHub, [manifest](qa/combat_diversity_410/native49.json). Actual table/prep/reward/Last Deal stills show candidate identity and actual sequence. Prior native 4.7.2 warning frames show clearly bounded orange wedge and readable source/captions; sampled stills, not normal-speed owner approval. The 4.9 card body was truncated and prep hint only said not to expose everyone. Shortened actual QA card to the mechanism and +25% effect (within DS3 56 character cap); accurate A/B/C planning hints (A unchanged, B 110°, C 70°), tooltip explains 1.1s warning and 1.6s recovery/+25% damage. Not a guarantee that spread wins. No changes to art, timings, stats, layout, shader, production encounters, save or gameplay RNG.

Previous 4.9 headless GitHub job failed on first async forge scene wait (20,000 fixed-fps frames elapsed in 1.8 wall seconds, followed by resource-load errors during quit); native matrix arm completed all 8 phases. Adjust observer only: real 30-second scene deadline, 1 ms wall yield while headless transition busy, actual scene and busy state in timeout log. Local Godot retest constrained to two CPUs: **158/158 checks in eight independent processes**, including actual compact card text/font fit and planner tooltip/width, both slots, win and stress loss/retry/restarts. [Evidence](qa/combat_diversity_410/manual.json). New native/headless replay pending; Godot immediate-exit cleanup warnings remain, not a leak fix. Previous 4.9 actual campaign paired CI 47819694569, slot pressure 47819694233, forge living 47819694274 and pointer regression 47819694161 success.

No new binary art/assets or asset provenance changes. Local `check_licenses.py --inventory` cannot validate the historical ancestor in the shallow scratch checkout (merge-base exit 128); the last full DEV rights run was 844/844, strict release still has 10 legacy findings. No new full-history or release rights pass is claimed.

## Next gate — 4.11

Create original, candidate-specific card illustration (no empty arena crop, no new character redesign) fitting DS3 artwork aperture and same dark-fantasy visual identity. Validate F6 card and RMB reader, retain temporary crop as rollback, then prepare actual card/encounter IDs and pool integration with save compatibility; recommend III, not a guaranteed forced offer. No F5 promotion today. Maintain 12+XIII, other selected arenas and demo 14.4.
