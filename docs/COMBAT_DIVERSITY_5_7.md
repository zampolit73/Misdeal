# Combat Diversity 5.7 — real pre-III Kennels counterplay

2026-12-07 · Godot 4.7.2 · based on `8a94d8e85f0b56327cab38105c1ef8552d746b3d`. Diagnostic; no approval of combat balance or campaign registration.

## Cohort and method

[Source manifest](qa/combat_diversity_57/prefix_cases.txt) · [27 exact campaign-derived profiles](qa/combat_diversity_57/profiles.json) · [verified per-case evidence](qa/combat_diversity_57/results.json) · [driver](../scripts/dev/kennels_tactical_audit.gd) · [independent verifier](../scripts/ci/verify_kennels_tactical_audit.py) · [replay workflow](../.github/workflows/kennels-tactical-audit.yml).

Nine actual 5.6 pre-III battle starts plus eighteen predeclared new seeds (30101–30118, rotating all three protagonists, recruit/baseline). The new driver plays the real first two cards and stops on the actual selectable III offer, validates the native checksum/party/HP/resolved-card checkpoint and captures original build. All 18 retained and reproduced exactly after the checkpoint repair; seed 30114 exposed the stale Well checkpoint (see below), then succeeded on the same live build. 27 unique profiles, 12 solo/15 duo, seven wounded, no fabricated early trio; an HP penalty that already reduced maximum HP is not counted as a wound. Both enemy layouts, unchanged actual F6 living B route, original role art, same build/starting carried HP and seed 713 per battle. Do not confuse the isolated mirrored B formation runs with natural campaign card choice or downstream routes.

- **Default**: native starting positions and actual Assault / Nearest orders.
- **Offset**: same Assault orders, pre-position back/opposite the first hound line, staggered ranged pair. No active manual dodge.
- **Handler Hunt**: identical default positions, each hero explicitly assigned the real handler using actual Hunt orders. Runtime planner journal confirms assignment. Not a conditional delayed Hunt.
- **Screen**: only seven real knight+ranged profiles (14 matched layout contexts); knight ahead on the first hound's line, ranged companion behind, Defense 3s then Assault for both. Position and opening orders change together by design. The actual drag region, no overlap by native radii + clearance, and original mounted stats checked. No post-start repositioning or hand-authored hit. All battles isolated: no campaign rewards or save mutations.

## Observations

176 actual fights; 5,395/5,395 local runtime checks (170 + 6 cases after the Well repair), 1,258/1,258 real enemy damage events on the correct original contact cel/facing; 469,633 caption rect observations, zero caption-body or ownership errors. The independent verifier checks exact source provenance, case coverage, matched stats, native placement clearance, actual journal assignments, terminal and contact/damage ledgers. The final CI runner additionally invokes the native drag overlap predicate for every case.

| Policy | Fights won | Human downs | Mean carried human HP loss | Matched default loss | Warnings / launches / contacts | Intercepts / misses |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Default | 54/54 | 0 | 12.738% | 12.738% | 76 / 55 / 51 | 1 / 0 |
| Offset | 54/54 | 0 | 13.847% | 12.738% | 89 / 57 / 53 | 3 / 0 |
| Handler Hunt | 52/54 | 11 | 55.639% | 12.738% | 99 / 84 / 83 | 14 / 1 |
| Screen | 14/14 | 0 | 13.446% | 10.908% | 27 / 15 / 15 | 8 / 0 |

- The staged **screen protects ranged units from special lunges** in this cohort: all 15 contacts land on the knight; eight intended ranged targets intercepted (six Ranger, two Mage), all eight under layout 0; layout 1 has seven knight contacts but no redirection from a ranged mark. Mean party loss +2.538 percentage points vs the same contexts' native Assault—protection is a tradeoff, not a universal damage saving. Default has one actual mage→ranger incidental intercept over 54.
- Offset alone does not demonstrate avoidance: no misses, 6/54 lower loss, 18/54 higher, mean +1.110 pp. Actual hit redirection (3 ranger→knight) is not proof of active dodge. Only one natural miss across the complete matrix, under Hunt.
- Immediate all-hero handler Hunt is a trap with current stats/geometry: all 54 lose more HP, mean +42.901 pp, two actual losses, eleven human downs. Fifteen warnings cancel due to handler death (genuine tactical mechanic), but hounds land more ordinary/special hits while heroes bypass them. Handler death at mean 5.735s in victories/death-observed cases vs 6.189s under Assault; total fight 8.575s vs 6.189s. The natural Hunt intercepts usually redirect to a fragile teammate, not a screen. Do not advertise the full-party early Hunt as optimal.
- Wounded profiles: 14/14 wins under Assault (14.164% loss), offset (16.460%) and Hunt (63.296%); four applicable screen cases win (15.862%). Wounded subset is small; no real early trio. Sample means over contexts, not pooled HP or independent route win probabilities.

## Incidental regressions and CI status

- 5.5 manual replay `47849205863` and `47851046947` failed the narrow header width check. Shorten QA-only hint to «ЛИНИЯ РЫВКА: ПЕРЕХВАТ ИЛИ УХОД.»; preserve actual detail tooltip and same mechanic, update only semantic text test. Local all ten independent headless offer/win/reward/table/Last Deal phases passed (228 checks with 5.6 terminal repair). Native CI must verify fonts/render; original art unchanged.
- Seed 30114 (Ranger → Candle Seller → Whispering Well blood rescue) did complete II but validated save still held I/solo. `whispering_well.gd` omitted the post-resolution checkpoint present in `act_choice.gd`. Write at the same point before travel, preserving native save schema, existing outcome/party/HP and checkpoint guard. Exact pre-fix rejection retained, exact same post-fix build now saved with two resolved cards. This is a production persistence bugfix, not a new encounter.
- 5.6 remote run [47851046782](https://github.com/zampolit73/Misdeal/actions/runs/47851046782): all 36 terminal routes, but verifier rejected one actual headless engine error in Mage 29002 recruit IV Kennels at reward texture initialization (`Parameter "t" is null`, dummy renderer, `reward.gd:795`). Downloaded uploaded artifact and confirmed exact error; not reproducible in local previous run. Separate from this counterplay test; no guard weakened or rendering code changed blindly. Existing import failures for three legacy comparison WebPs and one legacy concept JPEG as well as exit resource leaks remain; exact 5.6 replay and new 5.7 headless and separate 5.5 native replay not claimed green. Workflow now retriggers on event script changes.

## Decision and next gate

Keep III provisional and the owner-selected B unchanged. Real tactical agency is present for deliberate knight screen, yet natural default is very forgiving (54/54 wins, 12.738% loss) and warning avoidance / handler-first are not robust alternatives. Next 5.8: a small QA-only pressure A/B prototype against this frozen B baseline. First compare actual staged split orders (front handles dogs, ranged conditional/delayed handler focus) and reduced default triviality via one scoped tuning variable at a time; target a useful, readable early encounter without making deliberate screening mandatory or punishing solo/wounded builds. Recheck real paired ordinary III comparison and later path impact before independent production identity/slot registration. No new production card, F5/deck/stats, combat shader, role assets, encounter timing or save schema changes in 5.7.
