# Q03a — Native combat visual pilot (2026-12-10)

Candidate only, based on accepted Q01 main `ae571adfa42354ab2c5ec1123e0e9cd3c0813914`. Q02 #165 ongoing in separate branch. No production script, resource, art, hitbox, floor, balance, save schema, or approved visual modified.

## Rationale
D412 already fixes relative Knight/Ranger/Mage art scale. The owner previously accepted Mill scale-v2 plates; see docs/qa/act2_arena_mills_pilot/scale_v2.md. Do not globally multiply unit scales or replace these approved backgrounds. First inspect actual frozen deployment: A baseline, B +10%, C +20% sprite/rim only, anchored to the existing visual sole or static ground contact. A/B/C use the same instance, pose, camera, floor, lighting and UI, not independently rolled fights. HP anchors intentionally unchanged for this first comparison; overlap is measured, not automatically corrected. AABB intersections are screening indicators, not proof of pixel overlap. Static art and animated cel padding differ. Do not approve based on measurements alone.

## Scope
- Registered cursed_armory, cursed_kennels: both authored formations, Knight solo/trio, 8 base cases.
- Actual Act II deck card act2_mill_channel (Мельничный рукав): one authored formation, Knight solo/trio, 2 base cases. No fabricated alternate.
- 10 base cases × 3 variants = 30 native 1280×720 PNGs, metrics JSON, exact actor state unchanged, isolated empty save and profile paths.
- First phase is frozen preparation only. Not combat replay, movement, impact, audio or 1× video evidence. A/B/C numbers are proposals, not owner approval. If larger variants harm props, HP or silhouette separation, keep A. Compare actual screenshots before proposing narrower corrections.

## Reproduction
Dedicated branch workflow .github/workflows/q03-native-scale-pilot.yml uses verified Godot, Xvfb/GL compatibility and scripts/dev/q03_native_scale_capture.gd. Uploads small scoped evidence, not whole previous 1GB release archive. Result pending. Review native captures, then decide whether any visual candidate warrants a real combat A/B with exact event/HP/position ledger and owner review before rollout. Q02 must independently pass prior to any production integration.
