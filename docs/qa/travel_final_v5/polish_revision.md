# Final five V5 — continuous visual polish

Player rejected both the noisy regenerated wide plates and the close source-master pass. Reference target: accepted V5 Forge/merchant/Boots/relic/ritual continuous staging, coherent human scale, clean traversable floor and localized action.

Five separately generated reframes from the project's own masters and approved V5 environment references. Generated master receipts (ImageGen built-in, 2026-11-28):
- Posthouse `e0cd34b9-4532-4f7d-baba-3a64a5883d87`: sign/door/perch and misty outgoing road.
- Seamstress `a5e05d7c-41ad-4e85-93cb-7f295cc6d96d`: wall-side dressing station and clear road; localized original station states.
- Granary `59fdf153-de90-4b73-baa4-2872770059fa`: clean aisle, same quartermaster/balance, queue against storage. Five individually registered original scarecrow head/torso masks, source quartermaster head, and original fair/bribe patches.
- Signal `98effd41-fcec-439a-9d1e-af92a1fbd0cd`: closer guard, original guard pixels and three authored salvage poses; guarded footprint fixed, state mask covers full moved basket.
- Faceless Card `513c8531-d5fb-4120-abcc-668f93ecb99a`: consistent non-pixel environment finish and original 15 source outcome overlays registered to the actual table.

Authoring prompt: extend original source composition to a medium-distance 16:9 continuous V5 plate, preserve costume/pose/motifs, simplify stone/props and lighting, open walkable ground, no new characters or effects; source image and approved V5 environment montage supplied as project references. Deterministic projection/alpha masks are in `scripts/dev/pack_final_polish_v5.py` (takes named generated PNG inputs). Original art and two previous revisions retained. `final_polish_props_v5.gd` keeps the original bird atlas/beak anchors, local station cloth/props, five source scarecrows, original fair/bribe patches, registered three watchman poses plus paper and settled state, and exact original card outcome textures. No new action IDs, rule data, audio, saves, or live routing.

QA (Godot 4.7.2 headless):
- final preview: 79 contexts / 6,530 checks, zero failures.
- live ritual regression: 54 / 1,410, zero failures.
- live relic regression: 39 / 1,020, zero failures.
- `polish_review.jpg`: offline compositing of sampled Godot sprite textures/transforms, not a native GPU screenshot; shader lighting/reflections not represented. Native F6 visual/audio approval still required.
- Development license inventory only; historical release audit remains open.

F6 `scenes/dev/travel_final_v5_preview.tscn`, previous controls unchanged. Production 16/24 V5, eight staged. Do not opt in on assistant-only review.

## Granary spill animation — local follow-up

Player requested improved falling grain, other four scenes unchanged. Fair only: original open sack stays anchored; deterministic, gravity-driven ochre kernels spill through the shelf gap and disappear behind the counter. Low bouncing/rolling floor kernels begin 0.48s after impact, a few settled kernels bridge the edge, and the exact original floor texture is revealed progressively by its own path, reaching full coverage at impact+2.18s. At impact+2.62s no animated kernels remain; grounded spill persists. No global RNG, timers, gameplay, sound-cue or allowlist changes.
Godot 4.7.2 smoke: 79 contexts / 6,650 checks / 0 failures. Original texture and deterministic rewind verified; offline sample geometry inspected. Native graphical F6 review still pending. [Log](grain_smoke.log).

## Granary storage door and aperture correction

Player accepted grain motion, requested a believable door opening and removal of the sticker-like sack overlay. Keep the exact plate and all other scenes. The actual source aperture (original rect 295,130,530,430) was locally edited with project-only references (ImageGen built-in receipt `78b3a729-f854-40e7-8f2a-3c6306169ea4`, 2026-11-28): preserve frame, lantern, shelf, scale, scarecrow and lighting; open one existing sack inside the storage. `pack_granary_door_v5.py` registers only the 402–465 x 239–322 feathered interior, retains the original foreground jamb and bronze balance, and assembles transparent door bars from the plate's actual timber. Earlier `storage_fair.webp` remains archived. New `granary_storage_v5.gd` projects the 72×112 gate as a hinged quad around the fixed left jamb from t=2.54–3.22; it remains visibly open after 117° rotation. Interior is revealed t=2.88–3.22; the existing grain timeline and floor trail remain, with only origin re-registered to (445,300). Pass/bribe keep the gate shut.
QA Godot 4.7.2: 79 contexts / 6,938 checks / 0 failures; fixed hinge, intermediate and final positions, unchanged non-fair and deterministic rewind. [Door review](door_review.jpg) is an offline composition of sampled Godot geometry, not a GPU screenshot. Native F6 review pending. [Log](door_smoke.log).
