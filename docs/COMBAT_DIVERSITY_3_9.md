# Combat Diversity 3.9 — owner-selected Armory B, hollow armor candidate

2026-12-07 · base `d8c524bc1ced048159dbda10e4194cff8978bf88`.

## Decision and result

Owner explicitly selected B from the [3.8 A/B/C concept family](COMBAT_DIVERSITY_3_8.md). All three original roles follow B (hollow plate / armorer / watchman); keep A/C source alternatives and do not infer final animation, arena or gameplay approval. This stage delivers the first full D238 role candidate. [Source and exact export receipt](../assets/source_archive/combat_diversity_armory_plate/README.md).

- Original 25 individually authored full-body poses, 4 idle / 6 walk / 6 attack / 3 hit / 6 death; five transparent cells. True alpha source, one 0.44 scale, 960×520 strict WebP atlas with 160×104 cels; split attack at actual x1052 to preserve complete crescent poleaxe. 25 material fingerprints and exact source/packing hashes. No body translation as invented frames.
- The wider QA-only contract preserves the ordinary 96×96 library and current active roles. Art scale exactly original stand-in 1.25×1.08×1.043 = 1.40805; measured idle height 78 → 109.8px (same stand-in 78px), not enlarged body radius. Candidate attack cel 3 is extended two-hand strike, not a damage override.
- F6 → I → АНИМАЦИИ → search `diversity39` → **ПУСТЫЕ ДОСПЕХИ · B · 25 КАДРОВ (QA)**. Both facings and 1×/3×, playback and pause/step controls. Fixed padded whole-weapon cells and sole pivot. Bottom controls left of QA toolbar; no change to session toolbar outside this gallery. Temporary Iron Wall backdrop, no new arena selection.

## Actual validation

Godot 4.7.2 local headless import (no parse error), `armory_plate_animation_smoke.gd` with --fixed-fps 60: **1,631 checks / 0 failure**, exact 25 paused cels per four sprites, clip durations and loop flags, real normal cadence advancement through all five clips, actual sole/ground geometry, painted AABB within gallery and without overlap, one-shot final cel, no live role registration. `qa_hub_smoke.gd` PASS 474 routes. Native local X server startup blocked by sandbox socket/listener restriction, not interpreted as visual/runtime failure. [New native workflow](../.github/workflows/armory-plate-gallery.yml) captures actual 25 1280×720 frames with checksums and the same controls; CI pending. Source walk poses 2/4/5 similar in support leg silhouette; review 1× motion and contact in natural fights before approval. No production code or actual combat change. Local license check: shallow clone lacks immutable historical baseline; separate exact-HEAD changed-path diagnostic 5 changed resources / 811 registered paths / 8 existing warnings / 0 errors. Registry baseline unchanged; full-history development CI pending.

Verified preceding exact 3.8 CI [broad smoke 47782696044](https://github.com/zampolit73/Misdeal/actions/runs/47782696044) SUCCESS. [Rights 47782696027](https://github.com/zampolit73/Misdeal/actions/runs/47782696027) development inventory 806/806, eight legacy warnings, zero errors; release still fails same ten legacy/commercial evidence items. All 3.7 specific Court/DS3/hub/pointer/mechanics/pair/motion workflows succeeded, broad cancelled before 3.8 broad success. Native Kennels independent remaining video reviews and D168 gate still open; not owner selected.

**Later evidence (4.0):** exact 3.9 native gallery succeeded; independent ZIP/25 native PNGs and hashes verified, 1682/1682. [Full 4.0 record](COMBAT_DIVERSITY_4_0.md).

## Next

Native gallery review; continue selected B armorer (25 authored poses), then watchman (25), then isolated actual Armory A/B/C matched art/sector comparisons. Verify facing, grounding, attack reach/contact, warning/recovery state ownership, HP/name anchors and normal-speed movement against untouched mechanics. Preserve exact sector parameters, roster/stats/radius, old A/B/C controls, F5/12+XIII, saves/rewards, approved Battery/Orchard B, Kennels alternatives and strict 14.4 rights lane.
