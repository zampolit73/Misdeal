# Combat Diversity 4.4 — directional armorer hammer contact

2026-12-07 · exact base `cb924f9b9c76c379e947103e901eb0d40be15cd4`. Owner-selected mechanical B (110°) and all three original B role identities remain unchanged. This pass is a paired QA presentation candidate, not a new mechanic, arena or campaign promotion.

## Targeted authored correction

4.3 measured 84 natural ordinary armorer contacts with a systematic painted-weapon gap when the victim was lower on screen. The [source receipt](../assets/source_archive/combat_diversity_armory_armorer_contact/README.md) retains the exact model prompt, lossless original source, two exact internal grip-master references, layout and deterministic packer. Four separate drawn cels: far lower contact and follow-through, close lower contact and follow-through. 160×104 cells with common scale/anchored soles; no opaque red/magenta fringe pixels by the narrow saturated-color diagnostic, binary alpha, no clipped material, all 465933 source material pixels accounted. Original atlas intact; no synthesized duplicate cels or transformed whole-body reach.

`armorer_contact_candidate.gd` installs two six-frame alternatives in the actual QA armorer's instance-local frames only. The existing 0/1/2 windup and 5 exit remain canonical; authored 3/4 replace impact/recovery. At real diagnostic_attack (before the existing contact flash/damage), select from actual source-to-target screen displacement: lower close (dy ≥48, |dx| <70), lower far (dy ≥24, |dx| ≥70), otherwise canonical. The selected clip is reused through recovery; next strike selects independently. No scene movement, stat, target, timer or RNG changes, no fake hits/VFX, no shared role registration. Existing A/B/C `diversity42` retained. New F6 I/БОЙ `diversity44` — ПРОКЛЯТАЯ ОРУЖЕЙНАЯ · B · УДАР МОЛОТОМ, both layouts.

## Paired natural-battle evidence

Godot 4.7.2 headless 60 Hz: 40 cases (36 B and four untouched A/C), **109032/109032**, all 40 exact 4.2 mechanics and 4.3 mechanical rows, actor samples, stop/death/facing and sweep resolution data identical. 154726 caption rectangles, zero painted-body/owner errors, 223 ordinary positive damage and 62 sweep damage contacts across 56 resolutions. All non-armorer and control contacts byte-for-value equal, as are ordinary canonical armorer contacts. Both alternative authored clips naturally observed (far 55, close 1). [Per-case evidence](qa/combat_diversity_44/cases.json); [strict regression](../scripts/ci/verify_armorer_contact.py) asserts exact event identity and other roles/controls unchanged, expected geometry-based selection, strictly improved gap per new strike and ≤3px, total median <1 and >20px count 0.

| Armorer ordinary hits | Count | 4.3 median px | 4.4 median px | 4.3 max px | 4.4 max px | ≤3px before → after | >20px before → after |
|---|---:|---:|---:|---:|---:|---:|---:|
| All | 84 | 15.01 | 0.185 | 24.82 | 16.45 | 20 → 75 | 15 → 0 |
| Far/down | 55 | 15.84 | 0.11 | 21.51 | 0.29 | 1 → 55 | 14 → 0 |
| Close/down | 1 | 24.82 | 0.08 | 24.82 | 0.08 | 0 → 1 | 1 → 0 |
| Canonical (including A/C) | 28 | 1.21 | 1.21 | 16.45 | 16.45 | 19 → 19 | 0 → 0 |

Metric is nearest opaque painted pixel distance in screen space at actual positive damage callback, not collision, anatomy or a depth simulation; regions chosen from the actual authored hammer heads; victim paint can include shield/clothing. 9 canonical gaps still >3 px (including unmodified A/C); one close variant sample is not broad coverage. No native speed/pose continuity approval asserted.

## Regression and gates

- Full original matched Armory regression 284508/284508, 216 fights/108 exact pairs, all 216 historical compact 4.2 rows identical; 426462 caption rectangles, zero intersections/owner errors.
- F6 QA hub: 480 live routes; pointer start/target/replay/return: 980/980. Legacy Kennels matched audit 1495/1495, 24/24 pairs, 68/68 contacts.
- 4.3 exact base native Armory matched run [47799513006](https://github.com/zampolit73/Misdeal/actions/runs/47799513006), pointer [47799513091](https://github.com/zampolit73/Misdeal/actions/runs/47799513091), Kennels [47799513148](https://github.com/zampolit73/Misdeal/actions/runs/47799513148), Court [47799513073](https://github.com/zampolit73/Misdeal/actions/runs/47799513073) SUCCESS as of this pass. Continuous native workflow now registered [47799513321](https://github.com/zampolit73/Misdeal/actions/runs/47799513321), still running when checked; no continuous native verification claimed. 4.4 extends that movie matrix with both candidate B formations in addition to all 4.3 controls, and adds a strict headless contact comparison to the established original matched battle workflow. CI pending for this commit; local renderer unavailable.
- License DEV strict exact-HEAD delta diagnostic: 6 new relevant paths, 831 registered hashes, 8 preexisting warnings, zero errors. Normal historical preflight cannot resolve its old baseline in this shallow checkout; full-history CI remains authoritative. Existing 14.4 ten legacy release findings not cleared.
- No production/campaign/card/reward/save/arena changes; F5/12+XIII, Battery/Orchard B, Kennels alternatives untouched.

## Next

Review continuous native artifacts (especially both directional and original B, real normal-speed transitions and grip); owner can compare the new `diversity44` against `diversity42` B. Then original Cursed Armory arena A/B/C candidates under D168; no unrequested arena selection or promotion. Maintain distinct inherited pressure/balance/slot/campaign gates.
