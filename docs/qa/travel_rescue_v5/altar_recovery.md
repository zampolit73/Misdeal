# Black Altar — Mage identity and physical descent (2026-11-29)

Player rejected the rescued mage's previous appearance. The original pre-event entry painting depicts a dark-haired man, whereas the playable Mage has white hair/beard and a crystal staff. The previous generic upright recovery on top of the altar also looked misplaced. For the two actual recruitment outcomes only, use six bespoke registered poses of the canonical playable Mage: asleep → awake → seated at the front edge → supported slide → grounded crouch → standing on the upper dais. The same silhouette appears from the first shot, keeps the staff, and changes to the existing HD walk after 4.34s. The sole contacts the dais before standing; stable left-facing step-down and established shared exit lane. Original master, bowl, all outcome paintings, other actions, Chained Prisoner and Jack untouched. No live opt-in.

Godot 4.7.2 isolated smoke: **128 contexts / 21,419 checks / zero failures**, including exact pose binding, same Mage on either side of handoff, no upright pose on altar, grounded soles, facing and previous rescue/gate/Jack checks. [Log](altar_recovery_smoke.log). [Sampled layer composites](altar_recovery_review.jpg) are not a native framebuffer; native F6 motion and audio review pending.

## Provenance and preparation

Built-in ChatGPT ImageGen, single transparent six-pose sheet, project-only references pinned to main `c12dfe1d44a0d1a119ea5664183231677dba9c63`. Input crop derived from original plate and entry, second input existing HD idle Mage. No external image. Prompt: exact aged white-haired long white-bearded canonical Mage, tarnished gold trim, muted purple worn robe/cloak, leather boots and violet crystal staff; six distinct isolated poses, as described above, physically correct left-facing three-quarter perspective, matching painterly candlelit source art, transparent backdrop, no extra scene/text. No new card art. Source image SHA-256 `ab6aaa08b1d3280c057c592619782952fce32f9dddf0dff95016f2f94894738f`.

- Source master `assets/pixel/travel/batch_03/scene_01_black_altar/master/scene.webp` SHA-256 `6357cc53eb685063a0c3f9eb6232f80c362108902ff30ae6ca313a8bd2296241`.
- Source entry `assets/pixel/travel/batch_03/scene_01_black_altar/layers/entry.png` SHA-256 `482c3fc196f426ed6238e87cb7c65dfdab9667744001729f3e8a2f341ca924ea`.
- Canonical actor atlas `assets/pixel/travel/actors_hd/side_mage.webp.b64` SHA-256 `ae8b38ac052b8a19e1a9c6be14a5efb824e66b6d61dad6dd763ba4575ddac1c8`.
- Runtime `assets/pixel/travel/cinematic_v5/rescue_batch/altar_recovery.webp.b64`: 864×576 WebP encoded base64, six 288px cells, 96px logical size, one common proportional source scale 0.549, cleared sub-8 alpha fringe, aligned pose bases, final source cel mirrored toward left passage. SHA-256 `7d17d7eef3dad0edaad515341528209468ecdc5dea305b694c6fac3e89ee7ad4`.
- Review image `docs/qa/travel_rescue_v5/altar_recovery_review.jpg` SHA-256 `19fd5180b39132fe1769cd60fbe5cc98f28ea4013eab9db53c64c85600bdb24c`.

Project-origin only; reference provenance and generation tool/terms review remain open for commercial release per License Compliance 1.0. No external dependency. Previous offline rescue-review image also registered separately with its original evidence, without alteration.


## All outcomes — follow-up (2026-11-29)

At player request, the abandoned Mage uses the approved same reclining cel at the exact recovery anchor and scale before and after handoff. The registered original abandon overlay has differences from the original entry exclusively in the pouch bounds x=916..1005, y=298..347; preserve only these source differences, no old dark-haired body. The original two rescue branches retain their approved recovery, while ordinary rites/leave use the actual party without spawning a second Mage or resurrecting one who was lost. All 24 V5 IDs remain live; separate Well revision still staged.

Godot 4.7.2: 128 preview contexts / 21,490 checks; 86 live contexts / 1,360 checks; 9 missing-atlas fallback checks, all PASS. Sampled scene-layer composites of abandonment before/after, rescue opening and ordinary knight rite inspected; native F6 motion not performed here. [Log](altar_all_outcomes.log). No new art or media.
