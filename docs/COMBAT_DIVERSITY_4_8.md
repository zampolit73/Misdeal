# Combat Diversity 4.8 — actual Act I campaign progression trial

2026-12-07 · Godot 4.7.2 · base `c204927a52eca9ad0823b785daea96edcd236d7a`.

## Scope and implementation

Owner chose the exact forge B background and previously selected the original 110° sweep and three B enemy designs. The 4.7.2 living material is a technical candidate, **not** an owner approval of motion. Keep it on this exact plate; do not promote any new card, art, arena or enemy IDs in F5.

The experimental driver uses the actual Main → Intro → Class → Table → Battle → Reward → Travel → Table → end route. At the chosen III or IV position only, both arms select the first naturally offered tier-0 ordinary combat card (same card and pre-battle build). The control loads the unmodified encounter; forge loads the exact B/110° living scene with the three original roles. The original card identity, selected encounter path, reward mode, formation cache key, and save schema remain registered production values. Preserve the original number of formation choices to avoid introducing a new formation RNG draw; for a one-layout control use B layout 0. No injection of offers, damage, HP, rewards or results. Other combats, event selection, camps, wagers and boss strategy follow the existing control driver.

A narrowly scoped resolver is disabled by default; only explicit debug/headless execution in a fresh `/tmp/misdeal-control-*` data directory can attach it. The nested trial scene also rejects unregistered entry. Ordinary F5, F6 catalog and isolated B preview are not redirected. `Battle._registered_encounter_id()` defaults to its previous encounter ID; only this trial overrides it for persisted formation and defeat-memory identity. Reward and save code are unchanged. Both arms leave the real Reward checkpoint for Main and press its existing Continue button before selecting any reward, verifying the original state and save, then resolve the original card exactly once. The QA route is **not** an interactive player preview; the card art/title is still the control card by design. No claim of process-restart recovery for the substituted battle itself.

## Results

[Exact compact paired evidence](qa/combat_diversity_48/results.json), [predeclared case list](qa/combat_diversity_48/cases.txt), [verifier](../scripts/ci/verify_armory_campaign_trial.py), [CI](../.github/workflows/armory-campaign-trial.yml).

15 matched pairs, 30 end-to-end routes, all three heroes, 10 solo and 5 duo profiles (no natural trio), 6 pairs at III / 9 at IV, baseline/recruit and assault/staged boss policies. Control references: Bone Patrol, Bone Shepherd, Bone Swarm and Grave Crossfire, both real formation indices (alternate at III once). Exact eligible offer and initial build matched in every pair. All 30 target fights won. All 30 victory checkpoints passed save checksum/schema validation, real Main Continue restored the carried build, reward was selected and saved, and the original card was resolved exactly once. No experimental formation ID persisted or second replacement occurred. 14 real downstream Last Deals (7 control/7 forge; each arm six relic payments and one max-HP payment) paid via the existing relic or max-HP path and retried the same unresolved battle. 14 actual forge sweeps resolved over the 15 target fights; four fights had zero sweep resolutions. No target defeat occurred, so its Last Deal branch, restart during a substituted fight, and alternate layout IV remain explicit gaps. Raw logs were checked for script errors; compact evidence retains each SHA-256, concrete pre-battle stats, actor HP, formation, reward, checkpoint, downstream decisions and terminal state.

Equal-weight per-pair mean loss (%) relative to **carried starting human HP**, before victory healing; Jack excluded. Net carry loss after reward can be negative due to healing/upgrades.

| Position | Matched pairs | Initial battle loss control / forge | Post-reward net carry loss control / forge | XIII victories control / forge |
|---|---:|---:|---:|---:|
| III | 6 | 35.32% / 23.75% | 20.22% / 12.57% | 3 / 4 |
| IV | 9 | 34.35% / 21.90% | 10.03% / 4.25% | 5 / 5 |
| Total | 15 | 34.74% / 22.64% | 14.11% / 7.58% | 8 / 9 |

One human down in control vs zero in forge. Mean target fight duration 8.20s vs 7.00s. Real normal victory rewards can diverge because later offers/choices and RNG are not held fixed after the replacement; this is an end-to-end policy comparison, not a guarantee of balance or a causal estimate of boss win probability. Individual pairs sometimes get harder with forge. Overall the present B candidate is less costly in this cohort on both III and IV; no reason to raise its stats blindly or choose a definitive slot on these observations alone. Keep the 110° design and accepted plate unchanged.

## Additional checks

- After the registered-ID helper also covered defeat memory, local Godot 4.7.2: 484 F6 routes, ordinary control reaches valid terminal, alternate-layout forge retest reaches XIII victory; all exited 0 without script errors. New full CI replay pending.
- Exact prior 4.7.2 [living preview CI 47814928958](https://github.com/zampolit73/Misdeal/actions/runs/47814928958) completed green. Both X11 native archive hashes match GitHub; independently verified all listed per-file hashes and 22 decoded 1280×720 PNGs. Native checks 2221/2221 + 2116/2116, 7626 caption rectangles, zero intersections/owner errors, 8s loop max delta zero. Inspected native warning and preparation stills at full resolution: correct B artwork, readable orange sector and prep role names. These are sampled stills, not human normal-speed approval. Prior [slot pressure CI 47814928841](https://github.com/zampolit73/Misdeal/actions/runs/47814928841) green.
- Exact 4.7.2 [distribution rights 47814928964](https://github.com/zampolit73/Misdeal/actions/runs/47814928964) artifact: DEV 844/844 registered, zero errors; release remains blocked by 10 pre-existing findings. No new art in 4.8.

## Next gate (4.9)

Preserve F5/12+XIII, Battery/Orchard B, Kennels alternatives and demo 14.4. Build a player-reviewable isolated Act I trial with clear candidate card identity (not a silent replacement in the player's own save); test both layouts and genuinely dangerous plans/target defeat/Last Deal/retry/restart, plus native 1× motion owner review. Determine III vs IV and pressure target from the expanded evidence before actual card/pool/arena ID promotion. Only then prepare own card art, localized text and campaign migration; do not silently swap the production combat or alter the owner's selected artwork.
