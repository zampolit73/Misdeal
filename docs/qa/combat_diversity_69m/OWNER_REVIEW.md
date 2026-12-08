# Last Battery — remaining owner review

Branch `art/battery-role-concepts`, draft PR #163 stacked on draft #162.
Do not merge while the native and registration gates are pending.

1. Pull the branch locally, run Godot 4.7.x, open F6 → Act I → БОЙ →
   `diversity66:battery_damage_135` or search «Последняя батарея» and select «ПОСЛЕДНЯЯ БАТАРЕЯ · УРОН ЗАЛПА ×1,35» (approved A role sprites / B arena,
   1.35 damage). F9 resets, F10 returns. The older
   `diversity63:battery_original_b` remains an art/mechanics control.
2. At 1× view both existing enemy layouts. Confirm the 1.8s delay,
   locked amber floor lane, exact warning/discharge synchronization,
   no diagonal fake projectile, readable right-edge port/sentry/crew
   bodies, weapons/HP captions and normal sounds. Watch a real complete
   fight, not only a still.
3. Compare legal default placement against the tactical QA's robust
   near-level rear pair: source-side healthy Knight, opposite lane rear,
   preserve body separation; front DEFEND nearest 2s, rear DEFEND
   nearest 4s, then rear ASSAULT support. If a rear has current HP no
   greater than two actual bolt hits, use the more conservative front4
   nearest/nearest audited formation instead. These are a proven
   diagnostic player preparation strategy, not automatically imposed rules.
4. Ensure hover, plan navigation, dragging, start, ordinary battle
   Continue/reward and F9/F10 are readable/native. Confirm two tactile
   card sounds remain quiet and distinct, with the same shared cooldown.
5. State actual player-facing visual/feel approval or concrete defects.
   Native CI archives actual pointer/Continue/captures for the cases
   29228 / 29402. F6 alone is not approval of a new live F5 card.

No live deck registration or real F5 RNG migration performed by this
pass. Draft base #162 has the known 47-vs-46 card-gallery gate; resolve
that with owner approval before changing ordinary card counts.

**Exact follow-up evidence:** [Native 6.9m post-audio CI](https://github.com/zampolit73/Misdeal/actions/runs/48017196759) and [strict dual-loader CI](https://github.com/zampolit73/Misdeal/actions/runs/48017196732), queued at the last check. [Archived 6.3 visual control review](README.md#exact-post-audio-ci-and-archived-native-frame-review) is not a substitute for current real input or player approval.

## 6.10 follow-up

Both original 6.9m X11 cases subsequently matched, but remain hygiene blocked. See [recheck](../combat_diversity_610/native_69m_recheck.json). Canonical staged Table is now `diversity610:battery_registered_table` (VI/VII, two layouts); direct `card:last_battery`. Separate card art is temporary, ordinary live deck still unchanged. See [6.10](../../COMBAT_DIVERSITY_6_10.md).
