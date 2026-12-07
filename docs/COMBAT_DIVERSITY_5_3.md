# Combat Diversity 5.3 — real Act I pre-slot Kennels pressure

2026-12-07. Base `31c694aed800a5da3517e35e3155aa2b5d5b5202`. Owner selected exact courtyard B and asked to continue after the living profile. Do not treat the automated balance sample as direct player playtesting, or infer approval of a specific slot or new card illustration.

## Verified 5.2

[Run 47838348922](https://github.com/zampolit73/Misdeal/actions/runs/47838348922) on `31c694a` completed successfully. Headless 692/692 checks, 16 real fights, 8/8 exact static/live pairs, 48/48 contacts, 30,956 caption rects. Native 574/574 checks, 8 fights, 4/4 exact pairs, 28/28 contacts, 18,596 rects, 74 real battle frames; five isolated material samples plus static, both regions vary, protected pixels exactly equal, 12s loop max delta 0.0. No caption intersections or ownership errors. Preserve selected B and prior alternatives, stills/automated motion evidence not independent human normal-speed inspection.

## Question and cohort

Where does Kennels B fit compared to real ordinary Act I encounters? No change to mechanics, stats, original art, card pool, campaign, rewards, save schema or F5. The new runner extends the tested 4.7 slot reference auditor and uses identical authentic `docs/qa/combat_diversity_47/profiles.json` inputs: 15 recorded pre-slot states from 12 actual campaign routes; 14 battle starts and one late table checkpoint. Early II–III, middle VI–VII and late IX–XI; no fabricated IV or simulated human player. Restore recorded hero order, recruitment, current carried HP, effective stats, artifacts, upgrades, scars, wizard effects and Jack, verify historical equality. Do not set HP to maximum or mutate native source records. QA-local gold 200, no resolved card or save, original isolated route `diversity52`.

- 60 real selected B fights: 15 profiles × 2 enemy layouts × 2 real planner policies (packed Assault, separated Hunt). 28 fresh native-context reference fights: each of the 14 actual battle-start profiles × same two policies at layout 0; actual original encounter resource, same recorded build, legally clamped positions in each arena, real native hazards and second-wave planner when relevant. One table checkpoint has no native battle reference. Same seed 713 at 60Hz.
- The separated/packed policies differ in order and position; they do not isolate a particular action. The native context is not an identical enemy/arena comparison or replay of the old campaign AI. Match the hero/pet stats, not different enemy geometry.
- Record actual start/end unit rows, human carried HP loss (net, prior to reward), downs, wins, seconds, ordered damage ledger, warning/launch/contact/intercept/recovery, and lunge path/damage plus native original encounter outcome. Jack excluded from human HP denominator and reported separately. Every source line is independently SHA-256 checked against raw CONTROL record.
- Compare relative HP loss per actual fight, mean/range by sampled early/mid/late, both policies, solo/duo/trio, wounded cohort and identical-build native layout-0 context pairs. All losses retained; no forced win or excluded defeats. Contact cels and caption ownership audited. This is a diagnostic fixture projection, not the full III/IV campaign replacement/continuation gate.

## Reproduce

```sh
XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --fixed-fps 60 \
  --script res://scripts/dev/kennels_slot_pressure_audit.gd -- /tmp/kennels-cases.json
python3 scripts/ci/verify_kennels_slot_pressure.py /tmp/kennels-cases.json /tmp/kennels-summary.json
```

[Workflow](../.github/workflows/kennels-slot-pressure.yml) imports exact GitHub revision, runs the actual cohort, validates exact source/hero/pet comparison and uploads full JSON and log, with compact pressure summary in the log. Local full project checkout is unavailable; runtime and placement result **pending**. No balance conclusion or slot approval until actual evidence lands. F6 static/live review remains `diversity50` / `diversity52`.

## Next

Read the real pressure summary; identify a provisional earliest III/IV or later slot and whether any distinct tactical pressure needs tuning (no blind stat changes). Test the selected slot in an isolated actual campaign flow plus natural wounded/retry cases; along that path prepare original D168 card art A/B/C and actual separate card/unit identity without substituting existing Bone Swarm or Cursed Armory. Preserve approved arena, B lunge, 12+XIII, other encounters and separate strict release gate.
