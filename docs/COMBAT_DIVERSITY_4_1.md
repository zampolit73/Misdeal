# Combat Diversity 4.1 — original B watchman candidate

2026-12-07 · exact base `bbc944882c9ad734e42d6e7934e12ac0743e47e0`.

## Delivered

Third owner-chosen B design, skeletal watchman with bronze wide-brim helmet, tattered red cape, single short curved sword. 25 individual original full-body poses: idle 4, walk 6, sword 6, hit 3, death 6. All isolated B roles now have 75 authored poses. [Source and receipts](../assets/source_archive/combat_diversity_armory_watchman/README.md); source-only immutable alpha master, exact selected concept and manifest. Packed 960×520, 160×104 cell, 5 clear, fixed sole y100 and common scale 86/218; original polished bone_thrall idle height 86px and battle scale 1.022775 retained. Complete weapon in attack cel 3 and collapse. Source has semitransparent fringes removed by established alpha threshold; walk passing poses visually similar, actual continuous native motion review still required.

New isolated F6 I/АНИМАЦИИ route `diversity41:armory_watchman_b`, **КАРАУЛЬНЫЙ · B · 25 КАДРОВ (QA)**, existing strict loader with independent role paths and same four sprites/controls. No production role cache registration or attack ownership. Existing plate and armorer layout, routes, assets and controls retained; gallery smoke now explicitly checks stand-in scale. Native gallery CI expanded to three real screenshots archives, 25 each, frame digest lists. No changes to combat, mechanical radius/reach, risk, F5, save/reward or campaign.

## Local verification

Godot 4.7.2 headless editor import clean, actual fixed 60Hz gallery smoke: watchman 1635/1635, armorer 1635/1635, plate 1635/1635. All 75 distinct cels checked at both facings and 1×/3×; exact sole and scale, no AABB intersection/clipping, actual synchronized playback visits all frames, loops only idle/walk, one-shots stop correctly. F6 476 routes. The new native framebuffer CI is pending; headless tests are not proof of visual or real-combat approval. Re-running the source pack exactly reproduced the atlas and export JSON hashes. Immutable full-history license baseline unavailable in the shallow workspace, so the unchanged validator was run as a separate exact-HEAD changed-path diagnostic: 6 changed resources / 825 registered paths / 8 existing warnings / 0 errors. Full-history CI pending.

## Verified prior 4.0 exact CI

- [Native galleries 47791299552](https://github.com/zampolit73/Misdeal/actions/runs/47791299552) SUCCESS; downloaded armorer artifact 16046904215, 25,671,980 bytes, SHA-256 `feee0df6f37cfac7285a2ec59f18d75e11c6c12d1d8efe442d51fd2c88046b91` matches service digest, all 25 image hashes and 1280×720 decodes verified. Actual 1682/1682. Inspected native idle, attack contact cel 3, collapsed death cel 5 at both display scales, whole hammer and no pane collision in samples. Not a native motion or owner approval.
- Kennels pair 47791299468 and Court 47791299566 green; broad 47791299517 and mechanics 47791299473 still running at this check. [Rights 47791299447](https://github.com/zampolit73/Misdeal/actions/runs/47791299447) exact 4.0 DEV 819/819 registered, 8 prior warnings, 0 errors; strict release blocked by 10 unchanged legacy/evidence findings, do not distribute.

## Next — 4.2 matched three-role Armory battle

Integrate all three visual candidates **per QA encounter instance**, retain previous A/B/C mechanical controls with temporary art. Same encounter positions, team sizes, stats, target selection, timing, authoritative damage/sweep behavior and RNG; verify exact matched outcomes, damage ledger, paths, sector membership/warning/recovery (including narrow sweep C) against control. Bind attack and sweep contact to actual damage authority, not atlas clock; preserve art scale/sole and ensure caption readability. Capture real native just before/at/after contact and sector phases at both layouts, then motion review before any acceptance. Do not promote arena or mechanics. Preserve F5/12+XIII, saves/rewards, Battery/Orchard B, Kennels alternatives and strict 14.4 release gate.
