# Combat Diversity 5.10 — independent Guard Kennels registration

2026-12-07 · Godot 4.7.2 · base `7af6bc2f7e9cd0d5836a9458c724e366c2c136d5`. **Registered candidate for player/native review, not live deck activation.**

## Implementation contract

- `cursed_kennels` is a distinct RunCardData/EncounterData identity, using the exact owner-selected card B and living courtyard B, both original layouts and selected 5.0 hound/handler atlases. Two new `UnitData` identities: `kennels_hound` (two actors, 93 base HP versus historical 62; +50% only) and `kennels_handler` (74 base HP, unchanged combat parameters). Normal slot scaling still applies. No shared unit resource changed. Original visual roles are retained solely for matching scale/animation/timing; Archive IDs and portraits are distinct.
- Canonical `SceneTransition` dispatch requires protagonist, exact active card and exact encounter; no legacy alias or process-local HP multiplier for this route. Ordinary combat planning, contact, reward, defeat, Last Deal and save schema reused. Missing exact art/roster fails closed before tactical start. Existing F6 laboratory and 5.5 aliases remain separate. No art bytes changed.
- `RunState.CARD_PATHS` registers the card, eligibility starts at deal III (two resolved cards), tier 0. `ACT1_CARD_IDS` remains 46, no new ordinary F5 draw, no guaranteed slot, no migration. Bestiary adds the two distinct discoveries only on actual observation; no change to legacy achievement threshold.
- F6 → Act I / БОЙ → `diversity510`: ПСАРНЯ · III/IV · НОВАЯ КАРТА or ПРОДОЛЖИТЬ НОВУЮ КАРТУ. Two actual selectable cards (Kennels / Bone Shepherd), four layout/health options, ordinary table reader. Start/replay only own slot; Continue goes via real Main. Profile files isolated under `user://qa_hub/kennels_registered_v1/slot_3` or `slot_4`. Direct card lookup `card:cursed_kennels` also uses the registered start (III). Staged pre-slot history and two-card fixture are deliberately synthetic: no natural offer frequency or natural progression claim. Interventions removed only from this staged slot, future milestones remain normal.

## Evidence

[Local machine-readable phase and regression summary](qa/combat_diversity_510/results.json) · [new independent headless/native 1280×720 workflow](../.github/workflows/kennels-registered.yml).

| Local test | Result |
| --- | ---: |
| Registered F6 actual separate processes | 12 phases / 353 checks, zero failures |
| Legacy 5.5 F6 real manual campaign regression | 10 phases / 228 checks |
| Live F6 catalog/control smoke | 508 routes |
| HP pressure same-session variants / isolation | 54/54 |
| 5.9 natural campaign strict replay | 27 terminal routes / 9 exact triples |

New actual phases cover direct route, genuine two-card rejection (chosen different card, canonical Fate record), offer and restart, III victory → reward checkpoint → restart → table, IV alternative formation → table → restart, IV at 1 HP → defeat → restart/paid Last Deal → actual retry defeat. Both full-HP knight fights produce one warning, launch, contact, normal lunge hit (8 damage), victory in 8.10s; both 1 HP attempts produce a real single 1 HP hit, defeat in 1.65s. Candidate identities, no alias, HP/bars, actual command/contact atlas, exact court, archive/portrait and three protected personal save files checked. This is a bounded fixture, not a balance sample.

5.9 strict CI on base [47863077115](https://github.com/zampolit73/Misdeal/actions/runs/47863077115) passed 27/27 and all nine triples, with unchanged initial damage means 28.459/13.680/19.797% (ordinary/B/B+50). Local replay on the newly registered revision independently passes the same gate and target damage means; downstream choices may diverge, not a deterministic causal boss comparison. Old branch single unexpected engine error did not recur; do not infer its cause. Latest old 5.5 [47863076813](https://github.com/zampolit73/Misdeal/actions/runs/47863076813): native success, headless editor import aborts exit 134 (`double free or corruption (!prev)` after actors.csv), before gameplay. Add `.gdignore` to the evidence-only `docs/qa/combat_counterplay_2026-12-02` folder so Godot never treats statistical CSVs as localization; no runtime references to this folder. Fresh CI confirmation required; no retry or error suppression. Prior Court real 54-case matrix and live Armory policy green on base. Broader Armory natural wounded/progression red separately; broad PR smoke not yet settled at observation. Not a release clearance.

Local editor import passes; legacy non-runtime image imports and GUT version network check remain; ObjectDB/resource-in-use teardown warnings remain in actual logs. Native rendering unavailable locally (no Xvfb); new independent workflow captures real 1280×720 frames, both matrix modes must pass. Local license inventory blocked by shallow checkout missing historical audit anchor; no visual asset changes, previous provenance gate remains unchanged, commercial clearance still open.

## Next gate

Owner review of III/IV new F6 card, role readability, early pressure with +50% HP and genuine save/reward/Last Deal behavior. Inspect actual new native/headless CI, investigate any new failure; only then 5.11 may allow natural tier-0 draw from III without forced slot, through separate deck policy and genuine early eligible live-run comparison. Do not silently interpret candidate registration as owner approval of live deck. Maintain 5.5/5.8/5.9 diagnostics and original ordinary encounter identities.
