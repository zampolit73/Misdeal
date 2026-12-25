# Example: roguelike vertical slice — illustrative plan, NOT executed

**Target game**: original fantasy PC 2D top-down Godot prototype, one arena, basic attack/dodge, two enemies, reward, boss, restart; `build=example`, `engine=unspecified`. Everything below `NOT RUN` until a project/build is supplied.

| Test | Stimulus | Assert | Layer | Result |
|---|---|---|---|---|
| VS-001 | fresh launch + new run | actor spawns; controls work | smoke | NOT RUN |
| VS-002 | attack once at valid target | only one damage application per hit window | unit/integration | NOT RUN |
| VS-003 | death + restart | current HP/state reset, valid starting position | integration | NOT RUN |
| VS-004 | generate 1000 seeded routes | required exit reachable in every tested seed | generator property | NOT RUN |
| VS-005 | same seed + same inputs twice | matching map/events under design's deterministic contract | integration | NOT RUN |
| VS-006 | pause during attack windup | no accidental damage during paused time | integration | NOT RUN |
| VS-007 | equipped asset in-game | pivot stable, no missing sprite frames | visual smoke | NOT RUN |
| VS-008 | load saved run | seed, room, resources and statuses restored | end-to-end | NOT RUN |
| VS-009 | boss defeat simultaneous player death | result defined and matches GDD | edge case | NOT RUN |
| VS-010 | packed build on target device | actual frame-time meets approved budget | perf smoke | NOT RUN |

**Cross-role sample:** Designer specifies `attack_active=0.12–0.26 s` from attack start; Tech Artist supplies animation events at approved times; Developer integrates authoritative collision; QA logs test state and checks hit window under 30/60/variable FPS. If spec/asset disagree, file `spec-gap` rather than silently changing combat rules.

**No GO until** critical flows tested in actual engine on release platform and failure seeds reviewed. A clean JSONL sample report is not proof that an actual game ran.
