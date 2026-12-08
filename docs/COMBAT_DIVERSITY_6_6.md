# Combat Diversity 6.6 — one-axis Last Battery damage pressure

2026-12-07. Draft PR #163, branch `art/battery-role-concepts`, base `56ef9efbd70f9e3126ee101774c19dee61ac9d73`. 6.5 [CI 47895552656](https://github.com/zampolit73/Misdeal/actions/runs/47895552656) passed 88 actual fights / 3,631 checks. Main remains 46 cards. The independent Kennels PR #162 remains draft: revised native cohort had five wins (minimum six).

## Implementation and isolated comparison

Retain the selected A operator/sentries, B arena/card direction and the original B fixed-lane additional bolt. The original QA hazard now exposes a virtual damage multiplier defaulting to 1.70. Two inherited QA scenes override only that value (1.35 or 1.15); no shared stat or timing changes. Each candidate records source damage, multiplier, victim's ordinary mitigation and HP before/after the original hit routine. The original scene is the actual 1.70 control, not a reconstructed approximation. Warning 1.8s, lock-to-resolve 1.3s, visual discharge 0.2s, cycle 3s, lane width 46px (half-width 23px) unchanged. Later contacts and casualty sequences can diverge naturally after the first damage.

F6 → Act I / БОЙ:
- `diversity63:battery_original_b` — original 1.70.
- `diversity66:battery_damage_135` — recommended candidate.
- `diversity66:battery_damage_115` — lower candidate.
Both actual enemy layouts, normal preparation, labelled results, F9 fresh replay, F10 return. No F5, save/schema, deck/pool, card identity, art, arena, global stats or live registration change.

Exactly the same 11 real carried pre-battle profiles from 6.5 (five VI–VII, three early solo stress profiles, two wounded late, one late Jack duo), two legal layouts, two defensible neutral policies (spread Defense 4s or quick Defense 2s, then Assault nearest), three factors: 132 actual battles, 44 exact start triplets. Preserve the earlier documented Mage x512→464 overlap correction in six rows; no setup changes between corresponding factors and no mutations after start. Fixed seed 713, 60Hz. Retain all original 44 compact baseline rows bit-exact. 88 matching first locks and pre-resolve ordinary damage. These are paired tests over a selected cohort, not an unbiased prevalence estimate.

## Results

Godot 4.7.2 local headless: 132 battles / 5,808 checks, zero failures. 847 correct ordinary enemy contacts; 421,739 caption rectangles with zero body/owner errors; 186 verified candidate bolt contacts, all unmitigated and nonlethal in this sample. A lower damage factor may change later movement/deaths and allow more contacts; identical first lock and cadence does not mean identical later battle duration.

| Factor | Wins | Mean human carried HP loss | Human downs | Wounded mean HP loss (8) | VI–VII mean HP loss (20) |
|---|---:|---:|---:|---:|---:|
| 1.70 | 44/44 | 41.225% | 13 | 51.757% | 35.103% |
| 1.35 | 44/44 | 36.844% | 8 | 42.680% | 31.413% |
| 1.15 | 44/44 | 35.257% | 8 | 40.423% | 30.145% |

All candidates 24/24 solo wins/no solo downs, 8/8 wounded wins; wounded downs 5/4/4. All 20/20 mid wins; mid downs 8/4/4. Early solo stress mean loss 50.928/47.752/45.938%; not evidence for early insertion. Matched VI–VII spread (10 cases each): ordinary identical roster without bolt from 6.4 mean 22.014%, original 34.423%, 1.35 30.851%, 1.15 29.652%. Historical ordinary control is not a new rerun.

Independent diagnostic gate: all 44 wins, no more total/solo/wounded/mid downs, wounded benefit ≥5 percentage points or fewer downs, VI–VII spread remains ≥5pp over ordinary control. Both candidates pass. Choose the **highest passing factor 1.35**: −20.6% raw coefficient, −4.381pp mean loss, −9.077pp wounded loss, five fewer human down instances; mid spread remains +8.837pp above ordinary. Not a guarantee each seed improves. Candidate for further isolated review, not production tuning or owner acceptance.

Regression: original 6.3 exact A/B 32 fights / 16 pairs / 60,461 checks, zero failures. Six actual F6 route launches/natural terminal/F9 resets/F10 returns: 91/91. Hub navigation-only 51/51 (known two-object exit leak). Headless checks are not native visual or player acceptance.

## Replay and next gate

```sh
XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --editor --import --quit
XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --fixed-fps 60 --script res://scripts/dev/battery_damage_pressure_audit.gd -- /tmp/battery66-cases.json
python3 scripts/ci/verify_battery_damage_pressure.py /tmp/battery66-cases.json /tmp/battery66-summary.json
XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --fixed-fps 60 --script res://scripts/dev/battery_damage_route_smoke.gd
```

[Compact per-case evidence](qa/combat_diversity_66/cases.json), [summary](qa/combat_diversity_66/summary.json), [exact-revision CI](../.github/workflows/battery-damage-pressure.yml) with full raw logs/ledgers. Exact CI 47897999058 subsequently passed; no native comparison in 6.6. Next 6.7: actual natural isolated VI/VII campaign continuation with ordinary/original B/1.35 paired starts, real rewards/Continue and later XIII terminal outcomes, with divergent routes explicitly distinguished. Never add mandatory slot or mutate live deck/save before independent campaign and owner/native gates.
