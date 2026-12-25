# Combat Diversity 4.7 — actual Act I pre-slot pressure

**4.7.1 update (2026-12-07):** the owner selected the exact original forge B background from 4.5 after this audit. This resolves the art selection only; prior pressure data and provisional slot recommendation remain unchanged. Use B for the forthcoming isolated trial, with native readability and a restrained plate-specific living profile as the next visual gate. No production promotion.

2026-12-07 · Godot 4.7.2 · baseline `48ac1d92fa23785e849409a221aa610b995119ad`.

## Question and scope

4.6 used post-XIII survivors, not the builds that would enter an Act I replacement
battle. Here we ask where the selected 110° sweep B actually fits on the Act I
pressure curve. All production cards, encounter resources, timings, art, reward
and campaign rules remain unchanged. A is the ordinary control; B is the
owner-selected sweep with the 4.4 directional contact improvement, on the
existing temporary arena. The separate 4.5 original-arena A/B/C art decision
remains open (forge B recommended, not selected).

## Source and exact matched test

- 12 completed ordinary campaign control routes through real table/card/event/
  battle code, using `act1_control_run.gd`: 8 XIII victories, 4 run defeats.
  This is a selected diagnostic sample, not a player win-rate estimate.
- 15 pre-slot profiles: 14 actual first `battle_start` records and one actual
  table checkpoint (late Mage trio + Jack). No constructed party or artificial
  full-health control. Included solo Knight/Ranger/Mage, duos, wounded trios
  and Jack; next indices II–III, VI–VII, IX–XI.
- Preserve protagonist/recruitment order, carried human HP, upgrades, artifacts,
  effects, rescue scars, event state including Jack, and effective stats. All
  mounted stats agree with source traces; no historic drift. Isolated projection
  clears the active card, uses QA gold 200, progression 0 and no save; it is
  **not** an injection into the actual slot. No rewards or inherited HP mutation.
- 15 × 2 formations × 3 planner policies × A/B = 180 real battles, 90 paired
  exact starting actor arrays; fixed 60 Hz, seed 713. Packed Assault, separated
  non-Knight Defense 4s → Assault, and identical separated positions with Hunt.
  The latter two isolate order choice; packed/spread also change placement and
  plan. Capture complete starting stats/positions, end HP, warning/resolve/hit
  counts, ordinary and sweep damage, motion and event hashes.
- A separate 16 real original-encounter context controls: eight source profiles,
  native encounter from the original record, formation 0, packed Assault and
  separated Hunt. The same mounted human and pet stats were compared field by
  field, including exact human carried HP. Native arena positions are legally
  clamped; enemy roster/hazards/arena differ. Two-wave encounters use the real
  second-wave planner. Isolated, no Last Deal, rewards, healing or save writes.
  These are contextual comparisons, not identical enemy/geometry pairs nor
  replays of the original campaign policy. The unmodified original results
  are separately present in the fixture.

## Result

Armory: **180/180 wins**, 397745/397745 checks, 586751 caption rectangles,
zero reported caption-body intersections/ownership errors. Reference:
12/16 wins, 207/207 checks, repeat identical byte-for-byte locally.
The combined verification validates recorded source lines, exact pair starts
and full expected case rows. Source extraction also reproduced byte-for-byte.

Mean human HP removed as percentage of **carried** human HP per fight (not
max HP, excludes Jack, unweighted per case, before any healing).

| Stage (next slots sampled) | Cases per A/B | A HP % | B HP % | Human downs A/B | B warnings/hits |
|---|---:|---:|---:|---:|---:|
| Early II–III | 24 | 36.1 | 31.2 | 0 / 0 | 36 / 28 |
| Mid VI–VII | 30 | 21.2 | 23.3 | 0 / 0 | 41 / 36 |
| Late IX–XI | 36 | 24.3 | 23.9 | 4 / 4 | 62 / 54 |
| All | 90 | 26.4 | 25.6 | 4 / 4 | 139 / 118 |

Hit count is per impacted actor, not a probability per warning.
All eight human downs are Knight in the same late Mage/Ranger/Knight
source with 117/36/108 HP and separated plans (both layouts, both policies).
Jack reached 0 HP in 6/18 A and 10/18 B cases with him; separate from human
downs. The sweep B remains distinct but not reliably harder than A.

| B policy | Cases | Mean human HP loss % | Warnings / hits | Human downs |
|---|---:|---:|---:|---:|
| Packed Assault | 30 | 21.1 | 38 / 34 | 0 |
| Spread staged Assault | 30 | 27.7 | 50 / 42 | 2 |
| Same spread Hunt | 30 | 28.2 | 51 / 42 | 2 |

Spreading is **not** a demonstrated universal counter in this particular policy
sample; longer approach and target choice can expose units to more warnings.
Hunt versus spread staged Assault has only a small aggregate difference.
Do not infer a causal advantage of a single move from mixed opening policies.

### Compared to existing encounters on the same eight profiles

| Stage | Native wins | Native mean HP % | Matched B mean HP % |
|---|---:|---:|---:|
| Early | 4/4 | 20.2 | 35.7 |
| Mid | 4/6 | 59.4 | 29.0 |
| Late | 4/6 | 68.9 | 26.5 |

Examples: early solo Ranger packed B loses 43.2% vs Bone Shepherd 7.2%;
early solo Mage packed B 23.8% vs Bone Patrol 13.6%. Mid Knight spread Hunt
loses Threadbare Theatre, and wounded mid trio loses Last Bell; both win
Armory. Late solo Knight loses Death Wager on both policies, wins Armory
at 19.1% cost. Jack and a two-wave native encounter also enter the controls.
See every actual row, not just group averages.

## Decision / next gate

Keep selected B 110° and its stats. The sample supports a **provisional
early ordinary battle candidate**, preferably testing III–IV first rather
than treating it as late elite or boss pressure; II–III is the actually
sampled early range, IV is an untested hypothesis. Early solo pressure may
already be materially above current ordinary references. Do not make it a
mandatory opener, replace a campaign card, buff damage or choose arena art
from this evidence. The next meaningful test is a QA-only constrained
slot III–IV swap with actual campaign progression, same seed/party/reward
policy and downstream health/defeat/Last Deal/continuation comparisons
against the unchanged campaign; include weak solo and injured parties.
Then review the original arena at native 1× and decide eligibility/pool with
the owner. No promotion until those gates are met.

Preserve F5, 12+XIII, Battery/Orchard B, Kennels alternatives, all Armory
controls and the 14.4 rights lane. No new art, game mechanics or player
distribution in this pass. Native visual/human playtest not performed.
Remote CI is required; local runs are headless. 4.6 exact CI 47805516434
and broad smoke 47805516351 were still running when checked.

## Reproduce

Evidence: [authentic raw source rows](qa/combat_diversity_47/profiles.json),
[180 matched cases](qa/combat_diversity_47/cases.json),
[16 native-scene controls](qa/combat_diversity_47/reference.json).
The fixture includes original route metadata and full log hashes; source
records are verbatim CONTROL lines, not the complete logs. The extractor
selection and original run seeds/policies are explicit.

From the imported project, with an isolated data directory and Godot 4.7.2:

```sh
XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --fixed-fps 60 \
  --script res://scripts/dev/armory_slot_pressure_audit.gd -- /tmp/armory-cases.json
XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --fixed-fps 60 \
  --script res://scripts/dev/armory_slot_reference_audit.gd -- /tmp/armory-reference.json
python3 scripts/ci/verify_armory_slot_pressure.py /tmp/armory-cases.json /tmp/armory-reference.json
```

Independent workflow `.github/workflows/armory-slot-pressure.yml` replays
and checks exact committed rows, and uploads both actual ledgers/logs.

Orders 1.0 (25 December 2026) changed Hunt, so all 60 spread_hunt cases and
8 spread_hunt controls were re-recorded on bd7225e7. The packed and
spread_assault rows stayed identical. Conclusions above describe the
original run.
