# Combat Diversity 4.5 — original Cursed Armory background candidates

**Owner selection, 2026-12-07:** B forge confirmed from the user-supplied matching image; retain this exact archived master/runtime export, not the compressed attachment. A/C remain comparison controls. D168 background selection only; no release or campaign acceptance. Original generation receipt below is historical.

2026-12-07. Three independently generated project-original landscape backgrounds, no external intake. User approval is pending and this is a development-only provenance receipt. A/B/C correspond to backdrops, never mechanics.

## References and source preservation

Each exact prompt is archived as a_prompt.txt, b_prompt.txt and c_prompt.txt. The same two internal project references were attached to each independent generation:
- Exact Iron Wall temporary background `assets/pixel/battle/arenas/arena_redraw_v2/iron_wall.webp` SHA-256 `b1ce3b2f46641f06172b84e979d5c2ec7c0bf53da98bbc24c132b670b62a7a88`; resized RGB PNG 960×540 (Pillow default resampling) attached, SHA-256 `12532727951890d7d35d504db3fe153cbf7ae77b16fd5308d8a4c7f44836ca44`. Camera/projection/material reference only.
- Exact actual native 4.2 CI run 47796226281, `original_b_knight_ranger_mage_0_packed_prep.png`, SHA-256 `0cc7c23a79bca401399de247b4e613bbbadc2e4dfd0ba696603646f4edec90ed`. Resized 960×540 PNG reference SHA-256 `fbb2408718668032d2225cebb6c3f2aa178a45fbc0cbd247a3b5380968eb5c2d`. Actual actor scale and camera only. No HUD/actors rendered into new plates.

Original generation outputs were 1672×941. Complete pixel-exact decoded RGB masters retained as lossless WebP (original PNG file hashes/lengths, decoded RGB hash, master hash in export.json). Crop box (4,2,1668,938) and resize LANCZOS to 1280×720, export lossless RGB WebP, no added painted props, UI, actors or retouch. The decoded runtime pixels exactly match the resized raster. Reproducible parameters: Python Pillow WebP lossless=True, quality=100, method=6, exact=True. No baked gameplay geometry; no altered image reuse. Output location `assets/pixel/battle/arenas/qa_combat_diversity_armory/{a,b,c}.webp`.

- A: vaulted armory treasury, wooden weapon storage, hanging shields and inert displayed suits.
- B: forge, rear furnace and anvil, workbench and armor-parts shelves.
- C: repair/fitting hall, cold clerestory, cabinet and partial armor on wall-side stands.

All static QA plates, old Iron Wall remains exact 4.4 control. [Technical static comparison of actual prepared actor textures and transforms](../../../docs/qa/combat_diversity_45/comparison.jpg), not engine framebuffers. See [implementation and evidence](../../../docs/COMBAT_DIVERSITY_4_5.md). No owner acceptance or commercial distribution clearance claimed.
