# Combat Physicality 4.0 — authored pose grounding and death continuity

Baseline: [128ea38](https://github.com/zampolit73/Misdeal/commit/128ea38946c0d969cb4b379152797232eb5afcaa). Runtime: [6eb3f7a](https://github.com/zampolit73/Misdeal/commit/6eb3f7acf1b380fa8f25098ef1af09ab2daadf96). Focused technical presentation regression using approved C3/D412, polished enemy and D418 Jack sprite packs. No new or edited artwork/effects, no combat mechanics or timings altered.

## Findings and changes

- **P1 / AS-02 — hit versus ground/attack transform:** `scripts/battle/unit.gd`, `scenes/battle/unit.tscn`: hit cel already replaces attack on the actual damage tick, but the attack tween still writes position/rotation/scale; `_update_idle_visual` skips recoil until that stale attack ends. The old directional kick also added a screen-vertical lift even on grounded cels. Actual Warden and Jack fixtures show stale attack flags during HIT (3 sampled frames) and 34/318 departures from the nominal grounded plane beyond 0.6 px. On authored packs, interrupt the obsolete presentation tween and immediately apply the hit cel at the original scale/orientation, preserving lateral recoil only. A new strike clears old hit displacement. Do not change damage, target, attack cadence, one-shot frame mappings, hit-stop or F6 approval state. Legacy archived/fallback art retains previous feedback.
- **P1 — Jack's painted bite, recoil and death changed by rubber-body transforms:** D418 contains 25 distinct original poses including airborne bite cels, but the runtime treated the pet as legacy art, scaling the unit root on damage and leaving inherited 1.16 scale and temporary tint on lethal HIT → DEATH. Native Last Bell with recruited Jack, simulation frame 178, before: enlarged red dog. After: original painted pose, color and scale. Jack now uses existing authored-motion path, without changing its size, source cels, grounded/airborne authored offsets, bite timing or stats.
- **P1 — premature disappearance:** existing heroes and Jack started fading 0.30 s into the 0.60 s six-cel death animation (polished enemies already held the full clip). Restore complete authored duration before fade; reset transient root/rotation/color on Jack's death as for other approved packs. Native final death poses of Knight, Mage and Jack previously drew at alpha 0.16–0.35; now alpha 1 until the sequence finishes. A dead actor immediately stops displaying active team/support/boss floor rings; the same contact shadow remains and fades with the corpse. Revival restores live rings naturally. This is not a new death animation. The longer visible fall can still be occluded by other combatants; no separation or z-order changes.

## Native comparison

Godot 4.7.2 stable, Linux X11 llvmpipe Compatibility actual framebuffer, Russian, 1280×720, fixed simulation 30 fps, every second frame captured (15 fps, normal simulation speed). Seed 713 and same trio plus upgrades. Existing live ranged rendering, no QA-only melee pilot enabled. Both bosses' phases exercised by the same controlled QA damage injection at frame 221; not natural victories. Optional `jack_case` sets the same legitimate recruit fact in the isolated QA profile and opens the real Last Bell scene, uses actual fight start, observes Jack's natural bite then explicitly injects a hit at frame 157, lethal Knight damage at 170 and lethal Jack damage at 178. Those artificial values are not gameplay stats. Normal battle death also occurred for Mage.

| Route | JPEG frames per version | Living HIT observations | Nominal sole error > 0.6 px before → after | Stale ATTACK while HIT before → after |
| --- | ---: | ---: | ---: | ---: |
| `card:last_bell` | 149 | 70 | 7 → 0 | 0 → 0 |
| `road_battle:act2_two_uniforms` | 180 | 49 | 7 → 0 | 0 → 0 |
| `card:bone_warden` | 157 | 72 | 8 → 0 | 2 → 0 |
| `road_battle:act2_gart_xiii` | 157 | 51 | 6 → 0 | 0 → 0 |
| `jack_case` | 161 | 76 | 6 → 0 | 1 → 0 |
| Total | 804 | 318 | 34 → 0 | 3 → 0 |

Nominal sole error measures `ArtSprite.to_global(Vector2(0, sole_y - 48)).y - unit.global_position.y - FLOOR_CONTACT_Y` from post-draw real transforms, not actual painted per-pixel footfall (Jack's aerial poses remain intentionally airborne). Threshold 0.6 px covers integer rest positioning. Max absolute error 1.631 → 0.375 px. Jack ATTACK/HIT/DEATH non-unit root or non-base art scale (tolerance .001): 74/77 → 0/77. Six sampled final death-cel observations within 0.62 s: Knight at 184/186 and Jack at 192/194 in Jack fixture; Mage at 224 in Two Uniforms and 258 in Warden. Alpha 0.16–0.35 → 1.00. Ranger's actual death not observed in these five routes; direct unit fixture covers its clip. All 5,170 paired post-draw actor-state records incl. dead units match route/frame/role/team/position/HP/alive/enraged exactly. Natural gameplay rules, RNG and unit positions unchanged in this sample.

A/B video 53.6 s, 2560×752, 804 paired frames at 15 fps, H.264 silent, and six-pair native pixel-crop contact sheet provided outside Git. Representative captures: Jack case 0078, 0089, 0096; Two Uniforms 0112; Warden 0129. Audio driver Dummy; no subjective human motion, hardware frame pacing or mix acceptance. Existing shader cache/V-Sync environment warnings are unrelated to sampled frames. Do not score the full game from these data.

```sh
godot --path . --rendering-method gl_compatibility --audio-driver Dummy --resolution 1280x720 --fixed-fps 30 --script res://scripts/dev/anti_slop_motion_capture.gd -- /absolute/output/directory card:last_bell road_battle:act2_two_uniforms card:bone_warden road_battle:act2_gart_xiii jack_case
```

The enhanced capture script writes `physicality.jsonl` after each captured native frame alongside existing JPEG/actor/readout records. Four normal routes are the default; Jack fixture is opt-in. Use the same enhanced script on the baseline and new revision in separate isolated profiles. Capture explicitly reports unfinished Jack fixture as failure.

## Regression and limits

- Focused GUT 8/8, 1,896 assertions: full C3/Jack HIT → ATTACK and ATTACK → HIT transform interruption, final death pose and full-opacity hold, all 24 Act I polished enemy packs, fallback guard.
- Full GUT 458/458 on Godot 4.7.2, 102,794 assertions across 89 scripts (20 warnings), 135.931 s. Existing Combat Readability smoke 233/233. No new assets/dependencies. License inventory preflight attempted but shallow checkout cannot verify required ancestry (merge-base status 128); release rights gate remains.
- Remaining: full-size body occlusion and attack/weapon contact evaluation, footfall/stride actual painted-pixel motion and audio sync; F6-only Knight/Gart variants remain unpromoted. No dynamic separation, weapon redraw, boss choreographic change, human F5 approval, full campaign render or commercial visual score claim. Next: audio and pose/target study in existing F6 comparisons and critical-path F5 playtest.
