# Enemy Art & Motion — next focused pass

2026-12-12. Owner requested shifting focus from cards to enemy animations or sprites. Proposed approach (not a new approved art style): sprite-first, then motion. Do not restart broad reference research or redraw every approved enemy.

## Existing baseline

- [D420 V2](../ENEMY_VISUAL_POLISH_V2_REVIEW.md): 24 approved roles, 600 authentic poses, all 22 Act I encounters, production release PR #126. Historic Unit Animation Pack 2 is superseded for those roles.
- [Enemy Motion 12.0](anti_slop_combat_audio/enemy120_47538379215.json): five paired natural routes, 5,231 frames per side, 27,111 equal gameplay rows, five equal PCM pairs, 42 display-only grounded-stop corrections. Do not change its logical hysteresis or distance clock.
- Act II human-role atlases and Gart already exist; see [diversity](act2_enemy_diversity/README.md), [Gart](act2_gart_animation_pilot/README.md). Preserve human identity and scale.

## Proposed pilot (not yet implemented)

1. Reuse actual production atlas and existing F6 recordings; compare skeleton, crypt guard and Gart at native arena scale alongside heroes. These are representative candidates, not proven defects. Select one concrete weakest silhouette/pose from evidence, not a wholesale style replacement.
2. Preserve approved identities, palette, equipment, relative scale and ground contact. Compare original vs one targeted visual correction at 1x; no extra detail/noise or artificial squash/rotation. Reuse authentic existing frames where good; any changed atlas must retain 96x96 cell and 4/6/6/3/6 state contract, source provenance and license registration.
3. Once sprite direction is accepted, check readable attack anticipation/contact/recovery, natural footfalls, hit and grounded death in actual F6 battle at normal speed. Preserve hit timing, stats, AI, RNG, audio and collision. Separate distinct boss and ordinary enemy checks; do not enlarge Gart or change balance without owner direction.
4. Use isolated QA branch, exact before/after native videos, gameplay/state comparisons and asset validator; integrate only verified, accepted changes. No Kennels promotion or Q08 restart. Card engineering work integrated 70799c0; remaining visual owner acceptance and rights separate.

No new enemy assets, code or native captures produced at this checkpoint.

## Enemy Visual Upgrade 1.0 — Act II pilot (2026-12-12)

Following continuation, narrowed the pilot to `road_firepot`, `royal_deserter_shield`, `gart` (ranged thrower, frontline, boss). Exact live `ACT2_HUMAN_DIR` atlas blobs inspected at main `468f8af`: Firepot `1f6fe575b10e27cb85f230f0af86a95b4a24b438`, Shield `70ae7d9631c1dd6961f3ce66ab35a6fe8dbf36fb`, Gart `c0abd36b8a174b6f531264f042c1579eddd9496f`. All three identical to Enemy Motion 12.0 candidate revision. Preliminary source review: Firepot cloth/pots share similar values; Gart cloak/body merge, axe small relative to silhouette; Shield source preview showed anomalous saturated horizontal strips, not yet confirmed visible in decoded RGBA or Godot (possible transparent RGB/display artifact). Do not assume a runtime defect. Preserve identity and approved scale. Dedicated QA [9c9270d](https://github.com/zampolit73/Misdeal/commit/9c9270da728b092d0371fb2d758d03272291f365) on `qa/enemy-visual-upgrade-10` reuses existing natural 60Hz video verifier for `two_uniforms`, `gart`, `firepot_trio` and adds decoded atlas inspection with opaque stone/parchment composites, per-cel alpha bounds/saturation counts and unique/unused-cell checks. No new gameplay/art/runtime changed; results pending. Next inspect exact artifact, identify one real visual defect, produce a targeted art candidate and compare at 1x in Godot before any promotion. Do not repeat broad audit or redraw all enemies; preserve D420 and existing motion timing. Q08 paused, Kennels gated.
